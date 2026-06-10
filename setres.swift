import CoreGraphics
import Foundation

// 用法: setres <宽> <高> [1x]
//  默认选高清(HiDPI/retina)那一版; 加 1x 则选非高清版
let args = CommandLine.arguments
guard args.count >= 3, let tw = Int(args[1]), let th = Int(args[2]) else {
    FileHandle.standardError.write("用法: setres <宽> <高> [1x]\n".data(using: .utf8)!)
    exit(1)
}
let want1x = args.count >= 4 && args[3] == "1x"

var count: UInt32 = 0
CGGetOnlineDisplayList(0, nil, &count)
var ids = [CGDirectDisplayID](repeating: 0, count: Int(count))
CGGetOnlineDisplayList(count, &ids, &count)

guard let target = ids.first(where: { CGDisplayVendorNumber($0) == 0x3456 }) else {
    print("找不到 DeskPad 显示器，请先打开 DeskPad iPhone。")
    exit(2)
}

let opts = [kCGDisplayShowDuplicateLowResolutionModes as String: true] as CFDictionary
guard let modes = CGDisplayCopyAllDisplayModes(target, opts) as? [CGDisplayMode] else {
    print("读取不到模式")
    exit(3)
}

let matches = modes.filter { $0.width == tw && $0.height == th }
if matches.isEmpty {
    print("没有 \(tw)x\(th) 这个尺寸。当前可用的竖屏尺寸(点 / 像素)：")
    for m in modes.sorted(by: { $0.width < $1.width }) where m.height > m.width {
        let tag = (m.pixelWidth == 2 * m.width) ? "  [高清]" : ""
        print("  \(m.width)x\(m.height)  (px \(m.pixelWidth)x\(m.pixelHeight))\(tag)")
    }
    exit(4)
}

let chosen: CGDisplayMode = want1x
    ? (matches.first { $0.pixelWidth == $0.width } ?? matches[0])
    : (matches.first { $0.pixelWidth == 2 * $0.width } ?? matches[0])

var config: CGDisplayConfigRef?
let beginErr = CGBeginDisplayConfiguration(&config)
CGConfigureDisplayWithDisplayMode(config, target, chosen, nil)
let err = CGCompleteDisplayConfiguration(config, .permanently)
let kind = (chosen.pixelWidth == 2 * chosen.width) ? "高清(retina)" : "1x(非高清)"
if err == .success && beginErr == .success {
    print("已设置为 \(chosen.width)x\(chosen.height)  像素 \(chosen.pixelWidth)x\(chosen.pixelHeight)  [\(kind)]")
} else {
    print("设置失败 begin=\(beginErr.rawValue) complete=\(err.rawValue) (尝试 \(chosen.width)x\(chosen.height))")
}
