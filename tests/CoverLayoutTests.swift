import Foundation
import CoreGraphics

@main struct CoverLayoutTests {
    static func near(_ actual: CGFloat, _ expected: CGFloat) {
        precondition(abs(actual - expected) < 0.000001, "Unexpected crop coordinate")
    }
    static func main() {
        let square = rightAnchoredCoverFrame(in: CGRect(x: 0, y: 0, width: 100, height: 100))
        near(square.minX, -700 / 9); near(square.minY, 0)
        let wide = rightAnchoredCoverFrame(in: CGRect(x: 0, y: 0, width: 300, height: 100))
        near(wide.minX, 0); near(wide.minY, -34.375)
        for size in [CGSize(width: 1920, height: 1080), CGSize(width: 1080, height: 1920), CGSize(width: 3440, height: 1440), CGSize(width: 1279, height: 721), CGSize(width: 800, height: 800)] {
            let viewport = CGRect(origin: CGPoint(x: 7, y: 11), size: size)
            let frame = rightAnchoredCoverFrame(in: viewport)
            near(frame.maxX, viewport.maxX); near(frame.midY, viewport.midY)
            near(frame.width / frame.height, 16 / 9)
            precondition(frame.minX <= viewport.minX + 0.000001 && frame.minY <= viewport.minY + 0.000001 && frame.maxY >= viewport.maxY - 0.000001)
        }
        print("Mac: full coverage, right edge, vertical centering and aspect ratio passed.")
    }
}
