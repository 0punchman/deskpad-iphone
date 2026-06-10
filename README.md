# DeskPad iPhone

A fork of [DeskPad](https://github.com/Stengo/DeskPad) — a virtual monitor for
macOS — that adds **portrait / iPhone-style resolutions** to the virtual
display, so you can mirror, record, or screen-share an iPhone-shaped screen.

It also ships a small command‑line tool (`res.sh`) to switch the virtual
display's resolution reliably, because the macOS System Settings UI tends to
hide / mis-handle the resolution list for virtual displays.

> This is an unofficial fork. All credit for DeskPad goes to its author,
> Bastian Andelefski. Licensed under MIT (see `LICENSE`).

## What's different from upstream

- Added portrait resolutions to the virtual display modes in
  `DeskPad/Frontend/Screen/ScreenViewController.swift` (iPhone 15 Pro Max
  1290×2796 and a range of smaller portrait sizes).
- Raised `maxPixelsHigh` and the window's `contentMaxSize` so tall portrait
  resolutions are not clipped.
- Build / install scripts that work with **Command Line Tools only** (no full
  Xcode required).
- `res.sh` / `setres.swift`: switch the DeskPad display resolution from the
  terminal, preferring crisp HiDPI (Retina) variants.

## Requirements

- Apple Silicon Mac (arm64), macOS 13+.
- (Building only) Xcode Command Line Tools (`xcode-select --install`). Full Xcode not required.

## Download (prebuilt, no source needed)

Grab the latest `.zip` from the [Releases page](../../releases), then:

1. Unzip and move **DeskPad iPhone.app** to `/Applications`.
2. The app is ad-hoc signed (not notarized), so macOS Gatekeeper will block it
   on first run. Clear the quarantine flag once:

   ```bash
   xattr -dr com.apple.quarantine "/Applications/DeskPad iPhone.app"
   ```

   (Alternatively: right-click the app → **Open** → **Open**.)
3. Launch it, then grant **Screen Recording** permission
   (`System Settings → Privacy & Security → Screen Recording`), and quit &
   reopen. The mirror window stays blank until this is granted.

> Apple Silicon (arm64) only. Use the switcher below to pick a resolution.

## Build & install (from source)

```bash
bash build.sh      # 编译成 build/DeskPad.app（首次会自动拉取 ReSwift 依赖）
bash install.sh    # 安装到 /Applications/DeskPad iPhone.app 并启动
```

After first launch, grant **Screen Recording** permission:
`System Settings → Privacy & Security → Screen Recording → enable DeskPad iPhone`,
then quit & reopen the app. The mirror window is blank until this is granted.

The app is self-contained (ReSwift is bundled inside the `.app`) and is fully
independent from the original DeskPad (different bundle id `com.deskpadiphone.app`).

## Switching resolution

Use the helper instead of System Settings (more reliable, forces crisp HiDPI):

```bash
bash res.sh 540 1170      # 540×1170 HiDPI (smallest crisp portrait)
bash res.sh 645 1398      # 645×1398 HiDPI
bash res.sh 480 1040 1x   # 480×1040 (smallest possible, not crisp)
bash res.sh               # list all available portrait sizes
```

## macOS resolution limits (important)

macOS enforces a hard minimum size for any settable display mode
(`CGDisplayMode.isUsableForDesktopGUI`):

- **Smallest crisp (HiDPI) portrait: `540×1170`.**
- **Smallest possible (1x, not crisp): `480×1040`.**
- Anything narrower (430×932, 390×844, …) is rejected by macOS and will not
  appear or apply, regardless of the virtual display's physical size.

To get a **smaller on-screen footprint while staying crisp**, keep the display
at a crisp resolution (e.g. `540×1170`) and just **drag the DeskPad window
smaller** — the mirror is downscaled and stays sharp.

## Uninstall

Drag `/Applications/DeskPad iPhone.app` to the Trash. (The original DeskPad, if
installed via Homebrew, is removed separately with `brew uninstall --cask deskpad`.)

## Credits & license

- Original project: [Stengo/DeskPad](https://github.com/Stengo/DeskPad) by
  Bastian Andelefski (MIT).
- Private `CGVirtualDisplay` API headers from the DeskPad project.
- MIT License — see `LICENSE`.
