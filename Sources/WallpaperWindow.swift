import Cocoa

/// A borderless, click-through window that sits on the desktop layer:
/// above the system wallpaper but *below* the desktop icons, so it behaves
/// like a live wallpaper. One of these is created per screen.
final class WallpaperWindow: NSWindow {
    init(screen: NSScreen) {
        super.init(
            contentRect: screen.frame,
            styleMask: .borderless,
            backing: .buffered,
            defer: false
        )

        isOpaque = false
        backgroundColor = .black
        hasShadow = false
        ignoresMouseEvents = true          // clicks pass through to the desktop
        isReleasedWhenClosed = false

        // Park the window on the desktop layer (behind icons, above wallpaper).
        level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopWindow)))

        // Show on every Space, don't move, and stay out of the window cycler.
        collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]

        setFrame(screen.frame, display: true)
    }

    // Never steal focus from real windows.
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}
