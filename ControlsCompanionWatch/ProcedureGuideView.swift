import SwiftUI

struct ProcedureGuideView: View {
    @Environment(WatchReceiver.self) private var receiver
    @State private var currentIndex = 0
    @State private var crownValue: Double = 0

    var body: some View {
        if receiver.steps.isEmpty {
            emptyState
        } else {
            stepsView
                .onChange(of: receiver.steps) { _, _ in
                    currentIndex = 0
                    crownValue = 0
                }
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

    private var stepsView: some View {
        TabView(selection: $currentIndex) {
            ForEach(receiver.steps.indices, id: \.self) { i in
                StepPageView(
                    step: receiver.steps[i],
                    index: i,
                    total: receiver.steps.count
                )
                .tag(i)
            }
        }
        .tabViewStyle(.page)
        .focusable()
        .digitalCrownRotation(
            $crownValue,
            from: 0,
            through: Double(receiver.steps.count - 1),
            by: 1.0,
            sensitivity: .medium,
            isContinuous: false,
            isHapticFeedbackEnabled: true
        )
        .onChange(of: crownValue) { _, v in
            let i = Int(v.rounded())
            if i != currentIndex { withAnimation { currentIndex = i } }
        }
        .onChange(of: currentIndex) { _, i in
            let target = Double(i)
            if abs(crownValue - target) > 0.5 { crownValue = target }
        }
        .navigationTitle(receiver.procedureTitle)
    }
}

private struct StepPageView: View {
    let step: WatchStep
    let index: Int
    let total: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("STEP \(index + 1) / \(total)")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(.cyan)
                .kerning(0.5)

            Text(step.title)
                .font(.system(size: 14, weight: .bold))
                .fixedSize(horizontal: false, vertical: true)

            Text(step.details)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .lineLimit(7)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(.horizontal, 8)
        .padding(.top, 4)
    }
}
