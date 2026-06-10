import Cocoa
import AVFoundation

/// Owns one wallpaper window per screen and drives playback.
/// Supports looping video (mp4/mov/m4v/…) via AVFoundation and animated GIFs
/// via an animating NSImageView.
@MainActor
final class WallpaperManager {
    private var windows: [WallpaperWindow] = []
    private var players: [AVQueuePlayer] = []
    private var loopers: [AVPlayerLooper] = []   // retained so looping keeps working

    private(set) var currentURL: URL?
    private(set) var isPlaying = false
    var isMuted = true { didSet { applyMute() } }

    /// Point the wallpaper at a new file and start playing on all screens.
    func setMedia(url: URL) {
        currentURL = url
        rebuild()
    }

    /// Remove the wallpaper entirely.
    func clear() {
        currentURL = nil
        teardown()
    }

    func pause() {
        isPlaying = false
        players.forEach { $0.pause() }
    }

    func resume() {
        guard currentURL != nil else { return }
        isPlaying = true
        players.forEach { $0.play() }
    }

    /// Tear down and recreate everything — used on first load and whenever the
    /// screen arrangement changes (display added/removed/resized).
    func rebuild() {
        teardown()
        guard let url = currentURL else { return }

        let isGIF = url.pathExtension.lowercased() == "gif"

        for screen in NSScreen.screens {
            let window = WallpaperWindow(screen: screen)

            let container = NSView(frame: NSRect(origin: .zero, size: screen.frame.size))
            container.wantsLayer = true
            container.layer?.backgroundColor = NSColor.black.cgColor

            if isGIF {
                addGIF(url: url, to: container)
            } else {
                addVideo(url: url, to: container)
            }

            window.contentView = container
            window.orderFrontRegardless()
            windows.append(window)
        }

        isPlaying = true
        applyMute()
    }

    // MARK: - Media setup

    private func addVideo(url: URL, to container: NSView) {
        let item = AVPlayerItem(url: url)
        let player = AVQueuePlayer()
        let looper = AVPlayerLooper(player: player, templateItem: item)

        let playerLayer = AVPlayerLayer(player: player)
        playerLayer.frame = container.bounds
        playerLayer.videoGravity = .resizeAspectFill          // cover, no letterbox
        playerLayer.autoresizingMask = [.layerWidthSizable, .layerHeightSizable]
        container.layer?.addSublayer(playerLayer)

        player.play()
        players.append(player)
        loopers.append(looper)
    }

    private func addGIF(url: URL, to container: NSView) {
        let imageView = NSImageView(frame: container.bounds)
        imageView.autoresizingMask = [.width, .height]
        imageView.imageScaling = .scaleProportionallyUpOrDown
        imageView.animates = true
        imageView.image = NSImage(contentsOf: url)
        container.addSubview(imageView)
    }

    // MARK: - Helpers

    private func applyMute() {
        players.forEach { $0.isMuted = isMuted }
    }

    private func teardown() {
        players.forEach { $0.pause() }
        players.removeAll()
        loopers.removeAll()
        windows.forEach { $0.orderOut(nil); $0.close() }
        windows.removeAll()
        isPlaying = false
    }
}
