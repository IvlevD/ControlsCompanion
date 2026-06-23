import SwiftUI
import UIKit

enum CanvasMode: Equatable {
    case navigate
    case markup(MarkupTool)
    case erase
}

extension HighlightColor {
    var uiColor: UIColor {
        switch self {
        case .yellow: return .systemYellow
        case .pink:   return .systemPink
        case .blue:   return .systemBlue
        case .green:  return .systemGreen
        }
    }
}

/// Plain UIScrollView only reports a meaningful bounds once UIKit actually lays
/// it out, which can happen after SwiftUI's first updateUIView call — racing
/// that timing left zoom stuck at the unfitted default. layoutSubviews() is the
/// reliable signal that real bounds are available.
final class PrintScrollView: UIScrollView {
    var onLayoutSubviews: (() -> Void)?

    override func layoutSubviews() {
        super.layoutSubviews()
        onLayoutSubviews?()
    }
}

struct PrintCanvasView: UIViewRepresentable {
    let image: UIImage
    @Binding var strokes: [MarkupStroke]
    @Binding var mode: CanvasMode
    let highlightColor: HighlightColor
    @Binding var zoomRequest: NormalizedRect?
    var onStrokesChanged: () -> Void

    func makeUIView(context: Context) -> UIScrollView {
        let scrollView = PrintScrollView()
        scrollView.delegate = context.coordinator
        scrollView.bouncesZoom = true
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.showsVerticalScrollIndicator = false
        // UIScrollView defaults both to 1.0 (zoom disabled) until the fit-to-screen
        // scale is computed below; set a permissive placeholder range up front so
        // pinch-zoom is never locked in the meantime.
        scrollView.minimumZoomScale = 0.1
        scrollView.maximumZoomScale = 8

        let contentView = UIView(frame: CGRect(origin: .zero, size: image.size))

        let imageView = UIImageView(image: image)
        imageView.frame = contentView.bounds
        imageView.contentMode = .scaleToFill
        contentView.addSubview(imageView)

        let overlay = MarkupOverlayView(frame: contentView.bounds)
        overlay.coordinator = context.coordinator
        overlay.strokes = strokes
        contentView.addSubview(overlay)

        scrollView.addSubview(contentView)
        scrollView.contentSize = image.size

        context.coordinator.scrollView = scrollView
        context.coordinator.contentView = contentView
        context.coordinator.overlayView = overlay

        let imageSize = image.size
        let coordinator = context.coordinator
        scrollView.onLayoutSubviews = { [weak scrollView] in
            guard let scrollView, !coordinator.hasSetInitialZoom,
                  scrollView.bounds.width > 0, scrollView.bounds.height > 0 else { return }
            let widthScale = scrollView.bounds.width / imageSize.width
            let heightScale = scrollView.bounds.height / imageSize.height
            let fitScale = min(widthScale, heightScale, 1)
            scrollView.minimumZoomScale = fitScale
            scrollView.maximumZoomScale = max(fitScale * 8, 8)
            scrollView.zoomScale = fitScale
            coordinator.hasSetInitialZoom = true
        }

        return scrollView
    }

    func updateUIView(_ scrollView: UIScrollView, context: Context) {
        let coordinator = context.coordinator
        coordinator.parent = self
        coordinator.currentMode = mode
        coordinator.activeHighlightColor = highlightColor

        if coordinator.overlayView?.strokes != strokes {
            coordinator.overlayView?.strokes = strokes
            coordinator.overlayView?.setNeedsDisplay()
        }

        let isMarkupMode = mode != .navigate
        scrollView.panGestureRecognizer.isEnabled = !isMarkupMode
        coordinator.overlayView?.isUserInteractionEnabled = isMarkupMode

        if let target = zoomRequest, let contentView = coordinator.contentView {
            let rect = target.pointRect(in: contentView.bounds.size)
            let padding = max(rect.width, rect.height) * 1.5 + 40
            scrollView.zoom(to: rect.insetBy(dx: -padding, dy: -padding), animated: true)
            DispatchQueue.main.async { self.zoomRequest = nil }
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    final class Coordinator: NSObject, UIScrollViewDelegate {
        var parent: PrintCanvasView
        weak var scrollView: UIScrollView?
        weak var contentView: UIView?
        weak var overlayView: MarkupOverlayView?
        var currentMode: CanvasMode = .navigate
        var activeHighlightColor: HighlightColor = .yellow
        var hasSetInitialZoom = false

        init(parent: PrintCanvasView) {
            self.parent = parent
        }

        func viewForZooming(in scrollView: UIScrollView) -> UIView? {
            contentView
        }

        /// Called by MarkupOverlayView whenever a stroke is finished or erased.
        func commit(strokes: [MarkupStroke]) {
            parent.strokes = strokes
            parent.onStrokesChanged()
        }
    }
}

// MARK: - Markup Overlay

final class MarkupOverlayView: UIView {
    weak var coordinator: PrintCanvasView.Coordinator?
    var strokes: [MarkupStroke] = []

    private var activePoints: [CGPoint] = []

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isUserInteractionEnabled = false
        addGestureRecognizer(UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:))))
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard let coordinator, bounds.width > 0, bounds.height > 0 else { return }
        let location = gesture.location(in: self)
        let normalized = CGPoint(x: location.x / bounds.width, y: location.y / bounds.height)

        switch coordinator.currentMode {
        case .navigate:
            return

        case .markup(let tool):
            switch gesture.state {
            case .began:
                activePoints = [normalized]
            case .changed:
                activePoints.append(normalized)
                setNeedsDisplay()
            case .ended, .cancelled:
                defer { activePoints = [] }
                guard activePoints.count > 1 else { return }
                let color: HighlightColor? = tool == .highlight ? coordinator.activeHighlightColor : nil
                strokes.append(MarkupStroke(tool: tool, points: activePoints, highlightColor: color))
                setNeedsDisplay()
                coordinator.commit(strokes: strokes)
            default:
                break
            }

        case .erase:
            switch gesture.state {
            case .began, .changed:
                eraseStrokes(near: normalized)
            case .ended, .cancelled:
                coordinator.commit(strokes: strokes)
            default:
                break
            }
        }
    }

    private func eraseStrokes(near point: CGPoint, tolerance: CGFloat = 0.02) {
        let before = strokes.count
        strokes.removeAll { $0.isHit(by: point, tolerance: tolerance) }
        if strokes.count != before {
            setNeedsDisplay()
        }
    }

    override func draw(_ rect: CGRect) {
        for stroke in strokes {
            draw(stroke)
        }
        if case .markup(let tool) = coordinator?.currentMode, activePoints.count > 1 {
            let color: HighlightColor? = tool == .highlight ? coordinator?.activeHighlightColor : nil
            draw(MarkupStroke(tool: tool, points: activePoints, highlightColor: color))
        }
    }

    private func draw(_ stroke: MarkupStroke) {
        stroke.strokeIntoCurrentContext(size: bounds.size)
    }
}

// MARK: - Stroke Rendering (shared by the live overlay and exported snapshots)

extension MarkupStroke {
    /// Strokes this markup into whatever graphics context is currently active —
    /// works both inside a UIView's draw(_:) and inside a UIGraphicsImageRenderer
    /// closure, so the live overlay and exported/shared images render identically.
    func strokeIntoCurrentContext(size: CGSize) {
        let points = pointPath(in: size)
        guard points.count > 1 else { return }

        let path = UIBezierPath()
        path.move(to: points[0])
        for point in points.dropFirst() { path.addLine(to: point) }
        path.lineCapStyle = .round
        path.lineJoinStyle = .round

        switch tool {
        case .highlight:
            path.lineWidth = max(size.width, size.height) * 0.012
            resolvedHighlightColor.uiColor.withAlphaComponent(0.35).setStroke()
        case .mask:
            path.lineWidth = max(size.width, size.height) * 0.018
            UIColor(white: 0.88, alpha: 1.0).setStroke()
        }

        path.stroke()
    }
}

// MARK: - Export

enum PrintExportRenderer {
    /// Flattens the base photo and the user's current strokes into a single
    /// image suitable for sharing/saving — visually identical to what's on screen.
    static func flatten(image: UIImage, strokes: [MarkupStroke]) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: image.size)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: image.size))
            for stroke in strokes {
                stroke.strokeIntoCurrentContext(size: image.size)
            }
        }
    }
}
