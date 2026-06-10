import AVFoundation
import AppKit

// Generates a 3-second 1280x720 mp4 with an animated moving gradient,
// purely to test the wallpaper app. Output: /tmp/livewallpaper_test.mp4
let out = URL(fileURLWithPath: "/tmp/livewallpaper_test.mp4")
try? FileManager.default.removeItem(at: out)

let w = 1280, h = 720, fps: Int32 = 30, seconds = 3
let writer = try! AVAssetWriter(outputURL: out, fileType: .mp4)
let settings: [String: Any] = [
    AVVideoCodecKey: AVVideoCodecType.h264,
    AVVideoWidthKey: w,
    AVVideoHeightKey: h,
]
let input = AVAssetWriterInput(mediaType: .video, outputSettings: settings)
let adaptor = AVAssetWriterInputPixelBufferAdaptor(
    assetWriterInput: input,
    sourcePixelBufferAttributes: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB])
writer.add(input)
writer.startWriting()
writer.startSession(atSourceTime: .zero)

let cs = CGColorSpaceCreateDeviceRGB()
let totalFrames = Int(fps) * seconds
for frame in 0..<totalFrames {
    while !input.isReadyForMoreMediaData { usleep(5000) }
    var pb: CVPixelBuffer?
    CVPixelBufferCreate(kCFAllocatorDefault, w, h, kCVPixelFormatType_32ARGB, nil, &pb)
    let buf = pb!
    CVPixelBufferLockBaseAddress(buf, [])
    let ctx = CGContext(data: CVPixelBufferGetBaseAddress(buf), width: w, height: h,
                        bitsPerComponent: 8, bytesPerRow: CVPixelBufferGetBytesPerRow(buf),
                        space: cs, bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue)!
    let t = CGFloat(frame) / CGFloat(totalFrames)
    let hue = t
    let c1 = NSColor(hue: hue, saturation: 0.8, brightness: 0.9, alpha: 1).cgColor
    let c2 = NSColor(hue: fmod(hue + 0.4, 1), saturation: 0.8, brightness: 0.5, alpha: 1).cgColor
    let grad = CGGradient(colorsSpace: cs, colors: [c1, c2] as CFArray, locations: [0, 1])!
    let angle = t * 2 * .pi
    let start = CGPoint(x: CGFloat(w) * (0.5 + 0.5 * cos(angle)), y: 0)
    let end = CGPoint(x: CGFloat(w) * (0.5 - 0.5 * cos(angle)), y: CGFloat(h))
    ctx.drawLinearGradient(grad, start: start, end: end, options: [])
    CVPixelBufferUnlockBaseAddress(buf, [])
    adaptor.append(buf, withPresentationTime: CMTime(value: CMTimeValue(frame), timescale: fps))
}
input.markAsFinished()
let sem = DispatchSemaphore(value: 0)
writer.finishWriting { sem.signal() }
sem.wait()
print("wrote \(out.path)")
