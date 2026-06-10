# Live Wallpaper

A tiny native macOS menu-bar app that plays a looping **video** or **GIF** as your
desktop wallpaper — behind your icons, on every Space and every display.

## Get Started

```bash
./build.sh && open LiveWallpaper.app
```

That's it. This compiles the Swift sources and launches the app — no Xcode
project, no dependencies, ad-hoc signed.

A 🖼️ icon appears in the menu bar. From its menu:

- **Choose Video or GIF…** — pick the file to use as your wallpaper
- **Pause / Play** — freeze or resume playback
- **Mute / Enable Sound** — videos start muted
- **Clear Wallpaper** — remove it
- **Quit**

Your chosen file is remembered and restored on next launch. The wallpaper
automatically rebuilds when you plug/unplug a display or change resolution.

> The app has no Dock icon (it's a menu-bar "accessory" app). To make it start
> automatically, add `LiveWallpaper.app` under
> System Settings → General → Login Items.

## Notes

- **Video** is the recommended format: GPU-accelerated, smooth, and scaled with
  aspect-fill (cover) so it fills the screen with no letterboxing. Formats:
  `.mp4`, `.mov`, `.m4v`, and anything else AVFoundation supports.
- **GIF** works too (scaled to fit). For best quality, convert a GIF to mp4.
- `maketest.swift` generates a 3-second animated test clip at
  `/tmp/livewallpaper_test.mp4` (`swift maketest.swift`).

## How it works

Each display gets a borderless, click-through `NSWindow` pinned to the desktop
window level (`CGWindowLevelForKey(.desktopWindow)`) — above the system wallpaper
but below the icon layer. Video is rendered by an `AVPlayerLayer` driven by an
`AVQueuePlayer` + `AVPlayerLooper`; GIFs use an animating `NSImageView`.

## Source layout

| File | Role |
|------|------|
| `Sources/main.swift` | Entry point; runs as a menu-bar accessory app |
| `Sources/AppDelegate.swift` | Menu bar item, menu, file picker, persistence |
| `Sources/WallpaperManager.swift` | One window per screen; playback + looping |
| `Sources/WallpaperWindow.swift` | The desktop-level, click-through window |
