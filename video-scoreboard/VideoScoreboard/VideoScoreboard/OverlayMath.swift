import CoreGraphics

struct OverlayMath {
    static func constrainedPosition(_ point: CGPoint, in bounds: CGSize, overlaySize: CGSize) -> CGPoint {
        let maxX = max(0, bounds.width - overlaySize.width)
        let maxY = max(0, bounds.height - overlaySize.height)
        return CGPoint(x: min(max(0, point.x), maxX), y: min(max(0, point.y), maxY))
    }

    static func snapPosition(_ point: CGPoint, in bounds: CGSize, overlaySize: CGSize, threshold: CGFloat = 12) -> CGPoint {
        var p = point
        let centerX = (bounds.width - overlaySize.width) / 2
        let centerY = (bounds.height - overlaySize.height) / 2
        let right = bounds.width - overlaySize.width
        let bottom = bounds.height - overlaySize.height

        if abs(p.x) <= threshold { p.x = 0 }
        if abs(p.y) <= threshold { p.y = 0 }
        if abs(p.x - right) <= threshold { p.x = right }
        if abs(p.y - bottom) <= threshold { p.y = bottom }
        if abs(p.x - centerX) <= threshold { p.x = centerX }
        if abs(p.y - centerY) <= threshold { p.y = centerY }

        return p
    }
}
