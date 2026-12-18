import AVFoundation
import UIKit

/// Writes the screen to a small film, one frame for each game step. Only used when the app is launched to make the store video.
final class Filmer {
    private var writer: AVAssetWriter?
    private var input: AVAssetWriterInput?
    private var adaptor: AVAssetWriterInputPixelBufferAdaptor?
    private var n = 0
    private let w = 1920, h = 886
    private let maxFrames: Int
    private let doneURL: URL
    private(set) var done = false

    init?(name: String, frames: Int) {
        maxFrames = frames
        guard let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else { return nil }
        let url = dir.appendingPathComponent("clip-" + name + ".mp4")
        doneURL = dir.appendingPathComponent("clip-" + name + ".done")
        try? FileManager.default.removeItem(at: url)
        try? FileManager.default.removeItem(at: doneURL)
        guard let wr = try? AVAssetWriter(outputURL: url, fileType: .mp4) else { return nil }
        let settings: [String: Any] = [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: w,
            AVVideoHeightKey: h,
            AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: 9_000_000]
        ]
        let inp = AVAssetWriterInput(mediaType: .video, outputSettings: settings)
        inp.expectsMediaDataInRealTime = false
        let attrs: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: Int(kCVPixelFormatType_32BGRA),
            kCVPixelBufferWidthKey as String: w,
            kCVPixelBufferHeightKey as String: h
        ]
        let ad = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: inp, sourcePixelBufferAttributes: attrs)
        guard wr.canAdd(inp) else { return nil }
        wr.add(inp)
        guard wr.startWriting() else { return nil }
        wr.startSession(atSourceTime: .zero)
        writer = wr
        input = inp
        adaptor = ad
    }

    func add(_ view: UIView) {
        guard !done, let ad = adaptor, let inp = input, let pool = ad.pixelBufferPool, inp.isReadyForMoreMediaData else { return }
        var pb: CVPixelBuffer?
        CVPixelBufferPoolCreatePixelBuffer(nil, pool, &pb)
        guard let buf = pb else { return }
        CVPixelBufferLockBaseAddress(buf, [])
        let info = CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        if let ctx = CGContext(data: CVPixelBufferGetBaseAddress(buf), width: w, height: h, bitsPerComponent: 8,
                               bytesPerRow: CVPixelBufferGetBytesPerRow(buf), space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: info) {
            ctx.translateBy(x: 0, y: CGFloat(h))
            ctx.scaleBy(x: CGFloat(w) / max(1, view.bounds.width), y: -CGFloat(h) / max(1, view.bounds.height))
            UIGraphicsPushContext(ctx)
            view.drawHierarchy(in: view.bounds, afterScreenUpdates: false)
            UIGraphicsPopContext()
        }
        CVPixelBufferUnlockBaseAddress(buf, [])
        ad.append(buf, withPresentationTime: CMTime(value: CMTimeValue(n), timescale: 30))
        n += 1
        if n >= maxFrames { finish() }
    }

    private func finish() {
        done = true
        input?.markAsFinished()
        let mark = doneURL
        writer?.finishWriting {
            try? "done".write(to: mark, atomically: true, encoding: .utf8)
        }
    }
}
