import SwiftUI

/// Plays the full splash sequence — static image, shrink to a point, blinking
/// terminal cursor, typing "IVLEVDEV.io", a white shimmer, then collapse —
/// and calls `onFinished` once it's done so the caller can reveal the app.
struct SplashView: View {
    var onFinished: () -> Void

    private enum Phase {
        case image, point, cursorBlink, typing, shimmer, collapse
    }

    @State private var phase: Phase = .image
    @State private var imageScale: CGFloat = 1
    @State private var pointScale: CGFloat = 0.01
    @State private var cursorAppearScale: CGFloat = 0.2
    @State private var cursorOn = true
    @State private var typedLength = 0
    @State private var shimmerOn = false
    @State private var contentScale: CGFloat = 1
    @State private var contentOpacity: Double = 1

    private let fullText = "IVLEVDEV.io"
    private let accent = Color.cyan

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.black.ignoresSafeArea()

                if phase == .image {
                    Image("SplashImage")
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                        .scaleEffect(imageScale)
                }

                if phase == .point {
                    brightPoint
                        .scaleEffect(pointScale)
                }

                if phase == .cursorBlink || phase == .typing || phase == .shimmer || phase == .collapse {
                    terminalRow
                        .scaleEffect(contentScale)
                        .opacity(contentOpacity)
                }
            }
            .ignoresSafeArea()
        }
        .task { await runSequence() }
    }

    private var brightPoint: some View {
        Circle()
            .fill(accent)
            .frame(width: 10, height: 10)
            .shadow(color: accent, radius: 18)
            .shadow(color: .white, radius: 6)
    }

    private var terminalRow: some View {
        HStack(spacing: 2) {
            shimmerText
            cursorBlock
                .scaleEffect(cursorAppearScale)
        }
    }

    private var shimmerText: some View {
        let visible = Array(String(fullText.prefix(typedLength)))
        return HStack(spacing: 0) {
            ForEach(visible.indices, id: \.self) { i in
                ZStack {
                    Text(String(visible[i]))
                        .foregroundStyle(accent)
                    // A staggered white overlay sweeps across the characters
                    // to create the shimmer, then sweeps back to cyan.
                    Text(String(visible[i]))
                        .foregroundStyle(.white)
                        .opacity(shimmerOn ? 1 : 0)
                        .animation(.easeInOut(duration: 0.18).delay(Double(i) * 0.02), value: shimmerOn)
                }
            }
        }
        .font(.system(size: 28, weight: .semibold, design: .monospaced))
        .shadow(color: accent.opacity(0.8), radius: 8)
    }

    private var cursorBlock: some View {
        RoundedRectangle(cornerRadius: 2)
            .fill(accent)
            .frame(width: 14, height: 30)
            .opacity(cursorOn ? 1 : 0)
            .shadow(color: accent.opacity(0.9), radius: 10)
    }

    private func runSequence() async {
        // Hold the static splash image briefly.
        try? await Task.sleep(nanoseconds: 1_100_000_000)

        // Shrink the image down to a bright point at center.
        withAnimation(.easeIn(duration: 0.3)) {
            imageScale = 0.01
        }
        try? await Task.sleep(nanoseconds: 220_000_000)
        phase = .point
        withAnimation(.easeOut(duration: 0.12)) {
            pointScale = 1
        }
        try? await Task.sleep(nanoseconds: 120_000_000)

        // The point grows into the blinking terminal cursor.
        phase = .cursorBlink
        withAnimation(.easeOut(duration: 0.15)) {
            cursorAppearScale = 1
        }
        for _ in 0..<2 {
            cursorOn = true
            try? await Task.sleep(nanoseconds: 180_000_000)
            cursorOn = false
            try? await Task.sleep(nanoseconds: 180_000_000)
        }
        cursorOn = true

        // Type the characters, cursor sliding right after each one.
        phase = .typing
        for i in 1...fullText.count {
            typedLength = i
            try? await Task.sleep(nanoseconds: 65_000_000)
        }

        // Shimmer the typed text white, sweeping across and back.
        phase = .shimmer
        shimmerOn = true
        try? await Task.sleep(nanoseconds: 380_000_000)
        shimmerOn = false
        try? await Task.sleep(nanoseconds: 380_000_000)

        // Collapse everything back to a single bright point, then finish.
        phase = .collapse
        withAnimation(.easeOut(duration: 0.3)) {
            contentScale = 0.01
            contentOpacity = 0
        }
        try? await Task.sleep(nanoseconds: 320_000_000)

        onFinished()
    }
}
