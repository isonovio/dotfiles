#!/usr/bin/env swift  // Chooses "More Space" on the built-in screen: its largest sharp (2x) mode.
import CoreGraphics
import Foundation

func builtInScreen() -> CGDirectDisplayID? {
    var screens = [CGDirectDisplayID](repeating: 0, count: 16)
    var count: UInt32 = 0
    CGGetActiveDisplayList(UInt32(screens.count), &screens, &count)
    return screens.prefix(Int(count)).first { CGDisplayIsBuiltin($0) != 0 }
}

func largestSharpMode(of screen: CGDirectDisplayID) -> CGDisplayMode? {
    let options = [kCGDisplayShowDuplicateLowResolutionModes: true] as CFDictionary
    let modes = CGDisplayCopyAllDisplayModes(screen, options) as? [CGDisplayMode] ?? []
    return
        modes
        .filter { $0.isUsableForDesktopGUI() && $0.pixelWidth == 2 * $0.width }
        .max { ($0.width, $0.height, $0.refreshRate) < ($1.width, $1.height, $1.refreshRate) }
}

func use(_ mode: CGDisplayMode, on screen: CGDirectDisplayID) -> Bool {
    var change: CGDisplayConfigRef?
    guard CGBeginDisplayConfiguration(&change) == .success else { return false }
    guard CGConfigureDisplayWithDisplayMode(change, screen, mode, nil) == .success else {
        CGCancelDisplayConfiguration(change)
        return false
    }
    return CGCompleteDisplayConfiguration(change, .permanently) == .success
}

guard let screen = builtInScreen() else {
    print("[INFO] no built-in screen in use")
    exit(0)
}
guard let mode = largestSharpMode(of: screen) else {
    fputs("[ERROR] no sharp mode found for the built-in screen\n", stderr)
    exit(1)
}

let name = "\(mode.width) x \(mode.height) at \(Int(mode.refreshRate)) Hz"
guard CGDisplayCopyDisplayMode(screen)?.ioDisplayModeID != mode.ioDisplayModeID else {
    print("[INFO] the built-in screen already uses \(name)")
    exit(0)
}
guard use(mode, on: screen) else {
    fputs("[ERROR] could not switch the built-in screen to \(name)\n", stderr)
    exit(1)
}
print("[INFO] the built-in screen now uses \(name)")
