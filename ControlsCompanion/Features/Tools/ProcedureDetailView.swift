import SwiftUI
import WatchConnectivity

struct ProcedureDetailView: View {
    let procedure: CalibrationProcedure
    @Environment(EntitlementManager.self) private var entitlements
    @State private var sentToWatch = false
    @State private var showingPaywall = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Hero Header
                heroHeader

                VStack(alignment: .leading, spacing: 24) {
                    // Overview
                    Text(procedure.overview)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)

                    // Required Tools
                    CardSection(title: "Required Tools", icon: "wrench.and.screwdriver", color: .blue) {
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(procedure.requiredTools, id: \.self) { tool in
                                HStack(alignment: .top, spacing: 10) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.caption)
                                        .foregroundStyle(.blue)
                                        .padding(.top, 2)
                                    Text(tool)
                                        .font(.subheadline)
                                }
                            }
                        }
                    }

                    // Procedure Steps
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Procedure", systemImage: "list.number")
                            .font(.headline)
                            .foregroundStyle(.primary)

                        ForEach(Array(procedure.steps.enumerated()), id: \.offset) { index, step in
                            StepCard(number: index + 1, step: step)
                        }
                    }

                    // Common Mistakes
                    if !procedure.commonMistakes.isEmpty {
                        CardSection(title: "Common Mistakes", icon: "exclamationmark.triangle.fill", color: .orange) {
                            VStack(alignment: .leading, spacing: 8) {
                                ForEach(procedure.commonMistakes, id: \.self) { mistake in
                                    HStack(alignment: .top, spacing: 10) {
                                        Image(systemName: "exclamationmark.triangle.fill")
                                            .font(.caption)
                                            .foregroundStyle(.orange)
                                            .padding(.top, 2)
                                        Text(mistake)
                                            .font(.subheadline)
                                    }
                                }
                            }
                        }
                    }

                    // Warnings
                    if !procedure.warnings.isEmpty {
                        CardSection(title: "Warnings", icon: "xmark.octagon.fill", color: .red) {
                            VStack(alignment: .leading, spacing: 8) {
                                ForEach(procedure.warnings, id: \.self) { warning in
                                    HStack(alignment: .top, spacing: 10) {
                                        Image(systemName: "xmark.octagon.fill")
                                            .font(.caption)
                                            .foregroundStyle(.red)
                                            .padding(.top, 2)
                                        Text(warning)
                                            .font(.subheadline)
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(20)
            }
        }
        .navigationTitle(procedure.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if WCSession.isSupported() {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        if entitlements.hasAccess {
                            WatchSessionManager.shared.send(procedure: procedure)
                            withAnimation { sentToWatch = true }
                        } else {
                            showingPaywall = true
                        }
                    } label: {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: "applewatch")
                            if !entitlements.hasAccess {
                                Image(systemName: "lock.fill")
                                    .font(.system(size: 7, weight: .bold))
                                    .padding(2)
                                    .background(Color.gray)
                                    .clipShape(Circle())
                                    .offset(x: 6, y: -6)
                            }
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showingPaywall) {
            PaywallView().environment(entitlements)
        }
        .overlay(alignment: .bottom) {
            if sentToWatch {
                Text("Open Watch App to View")
                    .font(.caption.bold())
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(.ultraThinMaterial)
                    .clipShape(Capsule())
                    .padding(.bottom, 16)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            withAnimation { sentToWatch = false }
                        }
                    }
            }
        }
        .animation(.easeInOut, value: sentToWatch)
    }

    private var heroHeader: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(
                colors: [.cyan.opacity(0.8), .blue.opacity(0.6)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .frame(height: 160)

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(.white.opacity(0.2))
                            .frame(width: 48, height: 48)
                        Image(systemName: procedure.icon)
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(procedure.instrumentType.uppercased())
                            .font(.caption.bold())
                            .foregroundStyle(.white.opacity(0.75))
                            .kerning(0.5)
                        Text("\(procedure.steps.count) Steps")
                            .font(.caption.bold())
                            .foregroundStyle(.white.opacity(0.75))
                    }
                }
            }
            .padding(20)
        }
    }
}

// MARK: - Step Card

private struct StepCard: View {
    let number: Int
    let step: ProcedureStep

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                Circle()
                    .fill(.cyan.opacity(0.15))
                    .frame(width: 32, height: 32)
                Text("\(number)")
                    .font(.subheadline.bold())
                    .foregroundStyle(.cyan)
            }
            .padding(.top, 2)

            VStack(alignment: .leading, spacing: 5) {
                Text(step.title)
                    .font(.subheadline.bold())
                Text(step.details)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Card Section

private struct CardSection<Content: View>: View {
    let title: String
    let icon: String
    let color: Color
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(color)

            content()
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(color.opacity(0.07))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(color.opacity(0.2), lineWidth: 1)
                )
        }
    }
}
