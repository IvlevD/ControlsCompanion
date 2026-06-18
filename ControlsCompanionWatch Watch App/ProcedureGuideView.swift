import SwiftUI

struct ProcedureGuideView: View {
    @Environment(WatchReceiver.self) private var receiver
    @State private var currentIndex = 0

    var body: some View {
        if receiver.steps.isEmpty {
            emptyState
        } else {
            stepView
                .onChange(of: receiver.steps) { _, _ in currentIndex = 0 }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "iphone.and.applewatch")
                .font(.system(size: 32))
                .foregroundStyle(.cyan)
            Text("Open a procedure on iPhone and tap the watch icon")
                .font(.caption2)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
        }
        .padding()
    }

    private var stepView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text("STEP \(currentIndex + 1) / \(receiver.steps.count)")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(.cyan)
                    .kerning(0.5)

                Text(receiver.steps[currentIndex].title)
                    .font(.system(size: 14, weight: .bold))
                    .fixedSize(horizontal: false, vertical: true)

                Text(receiver.steps[currentIndex].details)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 30, coordinateSpace: .local)
                .onEnded { value in
                    let h = value.translation.width
                    let v = value.translation.height
                    guard abs(h) > abs(v) else { return }
                    withAnimation {
                        if h < 0 {
                            currentIndex = min(currentIndex + 1, receiver.steps.count - 1)
                        } else {
                            currentIndex = max(currentIndex - 1, 0)
                        }
                    }
                }
        )
        .navigationTitle(receiver.procedureTitle)
    }
}
