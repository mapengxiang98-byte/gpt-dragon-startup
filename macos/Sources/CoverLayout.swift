import Foundation
import CoreGraphics

// All bundled media uses the same 1920:1080 composition. Keep the right edge
// attached to the viewport; split any vertical overflow equally above/below.
func rightAnchoredCoverFrame(in viewport: CGRect) -> CGRect {
    let scale = max(viewport.width / 1920, viewport.height / 1080)
    let width = 1920 * scale, height = 1080 * scale
    return CGRect(x: viewport.maxX - width, y: viewport.midY - height / 2,
                  width: width, height: height)
}
