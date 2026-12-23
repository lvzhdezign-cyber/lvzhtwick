import UIKit

final class PasscodeEngine {
    static let shared = PasscodeEngine()

    /// Позиции кнопок 1..9 и 0 в нормализованных координатах (0..1) для нарезки цельного кадра
    private let normalizedCenters: [Int: CGPoint] = [
        1: CGPoint(x: 0.22, y: 0.44), 2: CGPoint(x: 0.50, y: 0.44), 3: CGPoint(x: 0.78, y: 0.44),
        4: CGPoint(x: 0.22, y: 0.56), 5: CGPoint(x: 0.50, y: 0.56), 6: CGPoint(x: 0.78, y: 0.56),
        7: CGPoint(x: 0.22, y: 0.68), 8: CGPoint(x: 0.50, y: 0.68), 9: CGPoint(x: 0.78, y: 0.68),
        0: CGPoint(x: 0.50, y: 0.80)
    ]

    func cropFromOverlay(overlayImage: UIImage, digit: Int, size: CGSize = CGSize(width: 246, height: 246)) -> UIImage {
        let center = normalizedCenters[digit] ?? CGPoint(x: 0.5, y: 0.5)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0
        format.opaque = false

        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            let rect = CGRect(origin: .zero, size: size)
            UIBezierPath(ovalIn: rect).addClip()

            let srcW = overlayImage.size.width
            let srcH = overlayImage.size.height
            let cropSide = min(srcW, srcH) * 0.22
            let cropRect = CGRect(
                x: max(0, min(srcW - cropSide, center.x * srcW - cropSide / 2)),
                y: max(0, min(srcH - cropSide, center.y * srcH - cropSide / 2)),
                width: cropSide,
                height: cropSide
            )

            if let cg = overlayImage.cgImage?.cropping(to: cropRect) {
                UIImage(cgImage: cg).draw(in: rect)
            }
        }
    }

    func exportOverlayTiles(overlayImage: UIImage) throws -> [URL] {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("lvzhtwick_tiles", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)

        var urls: [URL] = []
        for digit in 0...9 {
            let tile = cropFromOverlay(overlayImage: overlayImage, digit: digit)
            guard let data = tile.pngData() else { continue }
            let url = dir.appendingPathComponent("en-\(digit)---white.png")
            try data.write(to: url, options: .atomic)
            urls.append(url)
        }
        return urls
    }
}
