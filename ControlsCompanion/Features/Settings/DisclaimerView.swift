import SwiftUI

struct DisclaimerView: View {
    var acceptLabel: String = "I Understand & Agree"
    let onAccept: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    headerSection
                    disclaimerSection(
                        icon: "book.closed.fill",
                        color: .cyan,
                        title: "Reference Tool Only",
                        body: "ControlsCompanion is a reference guide designed to support qualified instrumentation and controls technicians. It is not a substitute for formal training, site-specific procedures, or manufacturer documentation."
                    )
                    disclaimerSection(
                        icon: "shield.fill",
                        color: .orange,
                        title: "Follow Safety Protocols",
                        body: "Always follow your facility's safety procedures, lockout/tagout (LOTO) requirements, permit-to-work systems, and all applicable regulations. Never perform work in a live process environment without proper authorization, PPE, and precautions."
                    )
                    disclaimerSection(
                        icon: "person.badge.key.fill",
                        color: .purple,
                        title: "Qualified Personnel",
                        body: "Verify all diagnostic steps, readings, and corrective actions with a qualified engineer or supervisor before proceeding. This app does not account for site-specific conditions, hazardous area classifications, or process criticality."
                    )
                    disclaimerSection(
                        icon: "exclamationmark.octagon.fill",
                        color: .red,
                        title: "No Liability",
                        body: "The developer assumes no responsibility or liability for any damage, injury, process upset, or loss resulting from the use of information provided in this app. Use at your own discretion."
                    )
                    disclaimerSection(
                        icon: "t.square.fill",
                        color: .gray,
                        title: "Trademarks & Brand References",
                        body: "Product names, brand names, and model numbers mentioned in this app are the property of their respective owners and are referenced for identification purposes only. ControlsCompanion is not affiliated with, endorsed by, or sponsored by any equipment manufacturer."
                    )

                    Button(action: onAccept) {
                        Text(acceptLabel)
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.cyan)
                    .padding(.top, 8)
                    .padding(.bottom, 4)
                }
                .padding(24)
            }
            .navigationTitle("Safety & Disclaimer")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var headerSection: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(Color.orange.opacity(0.15))
                    .frame(width: 72, height: 72)
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(.orange)
            }
            Text("Important Notice")
                .font(.title3.bold())
            Text("Please read before using this app in the field.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, 8)
    }

    @ViewBuilder
    private func disclaimerSection(icon: String, color: Color, title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon)
                .font(.subheadline.bold())
                .foregroundStyle(color)
            Text(body)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(color.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(color.opacity(0.2), lineWidth: 1))
    }
}
