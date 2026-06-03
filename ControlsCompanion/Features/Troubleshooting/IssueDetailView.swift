import SwiftUI

struct IssueDetailView: View {
    let issue: TroubleshootingIssue

    private var style: (icon: String, color: Color) { troubleshootDeviceStyle(issue.deviceType) }
    private let allTools = DataLoader.loadTools()

    private func toolMatch(named name: String) -> CalibrationTool? {
        allTools.first(where: { $0.name == name })
    }

    private func tapTool(named name: String) {
        guard let tool = toolMatch(named: name) else { return }
        QuickActionManager.shared.pendingToolID = tool.id
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                heroHeader

                VStack(alignment: .leading, spacing: 24) {

                    // Symptoms
                    issueSection(title: "Symptoms", icon: "eye", color: .orange) {
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(issue.symptoms, id: \.self) { symptom in
                                HStack(alignment: .top, spacing: 10) {
                                    Image(systemName: "circle.fill")
                                        .font(.system(size: 5))
                                        .foregroundStyle(.orange)
                                        .padding(.top, 6)
                                    Text(symptom)
                                        .font(.subheadline)
                                }
                            }
                        }
                    }

                    // Likely Causes
                    issueSection(title: "Likely Causes", icon: "questionmark.circle", color: .purple) {
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(issue.likelyCauses, id: \.self) { cause in
                                HStack(alignment: .top, spacing: 10) {
                                    Image(systemName: "circle.fill")
                                        .font(.system(size: 5))
                                        .foregroundStyle(.purple)
                                        .padding(.top, 6)
                                    Text(cause)
                                        .font(.subheadline)
                                }
                            }
                        }
                    }

                    // Diagnostic Steps
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Diagnostic Steps", systemImage: "list.number")
                            .font(.headline)

                        ForEach(Array(issue.steps.enumerated()), id: \.offset) { index, step in
                            DiagnosticStepCard(
                                number: index + 1,
                                step: step,
                                accentColor: style.color,
                                onToolTap: step.tool.flatMap { toolMatch(named: $0) } != nil
                                    ? { [step] in if let name = step.tool { tapTool(named: name) } }
                                    : nil
                            )
                        }
                    }

                    // Related Tools
                    if !issue.relatedTools.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Label("Tools Needed", systemImage: "wrench.and.screwdriver")
                                .font(.headline)

                            FlowLayout(spacing: 8) {
                                ForEach(issue.relatedTools, id: \.self) { toolName in
                                    let linked = toolMatch(named: toolName) != nil
                                    Button { tapTool(named: toolName) } label: {
                                        HStack(spacing: 4) {
                                            Text(toolName)
                                                .font(.caption.bold())
                                            if linked {
                                                Image(systemName: "arrow.up.right")
                                                    .font(.caption2.bold())
                                            }
                                        }
                                        .foregroundStyle(style.color)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(style.color.opacity(0.1))
                                        .clipShape(Capsule())
                                        .overlay(Capsule().stroke(style.color.opacity(linked ? 0.5 : 0.3), lineWidth: 1))
                                    }
                                    .buttonStyle(.plain)
                                    .disabled(!linked)
                                }
                            }
                        }
                    }
                }
                .padding(20)
            }
        }
        .navigationTitle(issue.deviceType)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var heroHeader: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(
                colors: [style.color.opacity(0.75), style.color.opacity(0.4)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            .frame(height: 140)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 10) {
                    ZStack {
                        Circle().fill(.white.opacity(0.2)).frame(width: 44, height: 44)
                        Image(systemName: style.icon)
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                    Text(issue.issue)
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(20)
        }
    }

    @ViewBuilder
    private func issueSection<Content: View>(title: String, icon: String, color: Color, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(color)
            content()
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(color.opacity(0.07))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(color.opacity(0.2), lineWidth: 1))
        }
    }
}

// MARK: - Diagnostic Step Card

private struct DiagnosticStepCard: View {
    let number: Int
    let step: TroubleshootStep
    let accentColor: Color
    var onToolTap: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                Circle()
                    .fill(accentColor.opacity(0.15))
                    .frame(width: 32, height: 32)
                Text("\(number)")
                    .font(.subheadline.bold())
                    .foregroundStyle(accentColor)
            }
            .padding(.top, 2)

            VStack(alignment: .leading, spacing: 6) {
                Text(step.title)
                    .font(.subheadline.bold())
                Text(step.details)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                if let tool = step.tool {
                    if let onToolTap {
                        Button(action: onToolTap) { toolBadge(tool) }
                            .buttonStyle(.plain)
                    } else {
                        toolBadge(tool)
                    }
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    @ViewBuilder
    private func toolBadge(_ name: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: "wrench").font(.caption2)
            Text(name).font(.caption2.bold())
            if onToolTap != nil {
                Image(systemName: "arrow.up.right").font(.system(size: 8, weight: .bold))
            }
        }
        .foregroundStyle(accentColor)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(accentColor.opacity(0.1))
        .clipShape(Capsule())
    }
}

// MARK: - Flow Layout

private struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = layout(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(proposal: ProposedViewSize(bounds.size), subviews: subviews)
        for (index, frame) in result.frames.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY), proposal: ProposedViewSize(frame.size))
        }
    }

    private func layout(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, frames: [CGRect]) {
        let maxWidth = proposal.width ?? .infinity
        var frames: [CGRect] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            frames.append(CGRect(origin: CGPoint(x: x, y: y), size: size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }

        return (CGSize(width: maxWidth, height: y + rowHeight), frames)
    }
}
