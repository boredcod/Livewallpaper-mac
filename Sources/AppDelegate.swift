import Cocoa
import UniformTypeIdentifiers

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let manager = WallpaperManager()
    private var statusItem: NSStatusItem!

    private let defaultsKey = "wallpaperPath"

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupStatusItem()

        // Restore the last wallpaper if it still exists on disk.
        if let path = UserDefaults.standard.string(forKey: defaultsKey) {
            let url = URL(fileURLWithPath: path)
            if FileManager.default.fileExists(atPath: url.path) {
                manager.setMedia(url: url)
            }
        }

        // Rebuild windows when displays change (plug/unplug, resolution change).
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screensChanged),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )

        rebuildMenu()
    }

    // MARK: - Menu bar

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.image = NSImage(
                systemSymbolName: "photo.on.rectangle.angled",
                accessibilityDescription: "Live Wallpaper"
            )
        }
    }

    private func rebuildMenu() {
        let menu = NSMenu()

        menu.addItem(withTitle: "Choose Video or GIF…",
                     action: #selector(chooseFile), keyEquivalent: "o")

        if let url = manager.currentURL {
            let label = NSMenuItem(title: "Current: \(url.lastPathComponent)",
                                   action: nil, keyEquivalent: "")
            label.isEnabled = false
            menu.addItem(label)
        }

        menu.addItem(.separator())

        if manager.currentURL != nil {
            let playPause = NSMenuItem(
                title: manager.isPlaying ? "Pause" : "Play",
                action: #selector(togglePlay), keyEquivalent: "")
            menu.addItem(playPause)

            let mute = NSMenuItem(
                title: manager.isMuted ? "Enable Sound" : "Mute",
                action: #selector(toggleMute), keyEquivalent: "")
            menu.addItem(mute)

            menu.addItem(withTitle: "Clear Wallpaper",
                         action: #selector(clearWallpaper), keyEquivalent: "")
            menu.addItem(.separator())
        }

        menu.addItem(withTitle: "Quit Live Wallpaper",
                     action: #selector(quit), keyEquivalent: "q")

        // Keep the targets pointed at us.
        for item in menu.items where item.action != nil {
            item.target = self
        }

        statusItem.menu = menu
    }

    // MARK: - Actions

    @objc private func chooseFile() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.prompt = "Set Wallpaper"
        panel.message = "Choose a video or GIF to use as your live wallpaper"

        panel.allowedContentTypes = [.movie, .video, .mpeg4Movie, .quickTimeMovie, .gif]

        // Bring the panel to the front since we're an accessory app.
        NSApp.activate(ignoringOtherApps: true)

        if panel.runModal() == .OK, let url = panel.url {
            UserDefaults.standard.set(url.path, forKey: defaultsKey)
            manager.setMedia(url: url)
            rebuildMenu()
        }
    }

    @objc private func togglePlay() {
        if manager.isPlaying { manager.pause() } else { manager.resume() }
        rebuildMenu()
    }

    @objc private func toggleMute() {
        manager.isMuted.toggle()
        rebuildMenu()
    }

    @objc private func clearWallpaper() {
        manager.clear()
        UserDefaults.standard.removeObject(forKey: defaultsKey)
        rebuildMenu()
    }

    @objc private func screensChanged() {
        manager.rebuild()
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}
