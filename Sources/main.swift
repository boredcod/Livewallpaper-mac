import Cocoa

// Entry point. We run as an "accessory" app: no Dock icon, just a menu bar item.
MainActor.assumeIsolated {
    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.delegate = delegate
    app.setActivationPolicy(.accessory)
    app.run()
}
