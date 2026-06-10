import CoreGraphics
import Foundation

var count: UInt32 = 0
CGGetOnlineDisplayList(0, nil, &count)
var ids = [CGDirectDisplayID](repeating: 0, count: Int(count))
CGGetOnlineDisplayList(count, &ids, &count)

for id in ids {
    let w = CGDisplayPixelsWide(id)
    let h = CGDisplayPixelsHigh(id)
    let vendor = CGDisplayVendorNumber(id)
    // DeskPad vendorID = 0x3456
    let isDeskPad = (vendor == 0x3456)
    print("Display id=\(id) vendor=0x\(String(vendor, radix:16)) current=\(w)x\(h)\(isDeskPad ? "  <== DeskPad" : "")")
    if isDeskPad {
        let opts = [kCGDisplayShowDuplicateLowResolutionModes as String: true] as CFDictionary
        if let modes = CGDisplayCopyAllDisplayModes(id, opts) as? [CGDisplayMode] {
            print("  可用模式(点 / 像素):")
            for m in modes {
                print("    \(m.width)x\(m.height)  (px \(m.pixelWidth)x\(m.pixelHeight))")
            }
        }
    }
}
