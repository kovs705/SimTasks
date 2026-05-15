import CoreGraphics

extension CGRect {
    var area: CGFloat {
        width * height
    }

    func isApproximatelyEqual(to other: CGRect, tolerance: CGFloat = 2) -> Bool {
        abs(origin.x - other.origin.x) <= tolerance
            && abs(origin.y - other.origin.y) <= tolerance
            && abs(size.width - other.size.width) <= tolerance
            && abs(size.height - other.size.height) <= tolerance
    }

    func interpolated(to target: CGRect, progress: CGFloat) -> CGRect {
        CGRect(
            x: origin.x + (target.origin.x - origin.x) * progress,
            y: origin.y + (target.origin.y - origin.y) * progress,
            width: size.width + (target.size.width - size.width) * progress,
            height: size.height + (target.size.height - size.height) * progress
        )
    }
}
