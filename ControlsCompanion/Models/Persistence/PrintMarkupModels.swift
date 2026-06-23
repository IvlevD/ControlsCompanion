import Foundation
import CoreGraphics

/// Normalized (0...1) rect in top-left-origin image space.
struct NormalizedRect: Codable, Equatable {
    var x: Double
    var y: Double
    var width: Double
    var height: Double

    /// Vision reports boundingBox as 0...1 with origin bottom-left; flip to top-left.
    static func fromVisionBoundingBox(_ box: CGRect) -> NormalizedRect {
        NormalizedRect(x: box.minX, y: 1 - box.minY - box.height,
                       width: box.width, height: box.height)
    }

    /// Scales into a point-space rect matching the given content size
    /// (e.g. the print image view's native, unzoomed bounds).
    func pointRect(in size: CGSize) -> CGRect {
        CGRect(x: x * size.width, y: y * size.height,
               width: width * size.width, height: height * size.height)
    }
}

struct OCRTextResult: Codable, Identifiable, Equatable {
    var id = UUID()
    let text: String
    let boundingBox: NormalizedRect
    let confidence: Float
}

enum MarkupTool: String, Codable {
    case highlight
    case mask
}

enum HighlightColor: String, Codable, CaseIterable {
    case yellow, pink, blue, green
}

struct MarkupStroke: Codable, Identifiable, Equatable {
    var id = UUID()
    let tool: MarkupTool
    /// Points in normalized image space (0...1, top-left origin) so strokes stay
    /// correct regardless of zoom level or the rendered image's point size.
    var points: [CGPoint]
    /// Only meaningful when tool == .highlight; nil (e.g. strokes saved before
    /// this field existed) defaults to yellow.
    var highlightColor: HighlightColor?

    var resolvedHighlightColor: HighlightColor { highlightColor ?? .yellow }

    func pointPath(in size: CGSize) -> [CGPoint] {
        points.map { CGPoint(x: $0.x * size.width, y: $0.y * size.height) }
    }

    /// Whether `point` (normalized image space) falls within `tolerance`
    /// (normalized units) of any segment of this stroke — used by the eraser.
    func isHit(by point: CGPoint, tolerance: CGFloat) -> Bool {
        guard points.count > 1 else {
            guard let only = points.first else { return false }
            return hypot(only.x - point.x, only.y - point.y) <= tolerance
        }
        for i in 0..<(points.count - 1) {
            if Self.distance(from: point, toSegment: points[i], points[i + 1]) <= tolerance {
                return true
            }
        }
        return false
    }

    private static func distance(from point: CGPoint, toSegment a: CGPoint, _ b: CGPoint) -> CGFloat {
        let dx = b.x - a.x, dy = b.y - a.y
        let lengthSquared = dx * dx + dy * dy
        if lengthSquared == 0 { return hypot(point.x - a.x, point.y - a.y) }
        var t = ((point.x - a.x) * dx + (point.y - a.y) * dy) / lengthSquared
        t = max(0, min(1, t))
        let projX = a.x + t * dx, projY = a.y + t * dy
        return hypot(point.x - projX, point.y - projY)
    }
}
