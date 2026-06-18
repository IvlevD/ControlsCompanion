import SwiftUI

struct PaywallView: View {
    @Environment(EntitlementManager.self) private var entitlements
    @Environment(\.dismiss) private var dismiss

    private let proFeatures: [(icon: String, color: Color, title: String, detail: String)] = [
        ("slider.horizontal.3",        .orange, "Utilities",    "mA calculator and thermocouple reference charts"),
        ("applewatch",                  .cyan,   "Watch App",    "Send procedures to Apple Watch for hands-free guidance"),
        ("person.3.fill",               .purple, "Team",         "Shared team notes, job tracking, and CloudKit sync"),
        ("star.fill",                   .yellow, "Favorites",    "Save and organize frequently used references"),
        ("list.bullet.clipboard.fill",  .green,  "Job Notes",    "Device history, calibration records, and field notes"),
        ("bolt.circle",                 .cyan,   "Quick Launch", "Home screen shortcuts to your most-used tools"),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    header
                    featureList
                    actionButtons
                    if let error = entitlements.purchaseError {
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(.red)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    legalText
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 24)
            }
            .navigationTitle("ControlsCompanion Pro")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .onChange(of: entitlements.isProUser) { _, isPro in
            if isPro { dismiss() }
        }
    }

    private var header: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.cyan.opacity(0.15))
                    .frame(width: 80, height: 80)
                Image(systemName: "wrench.and.screwdriver.fill")
                    .font(.system(size: 36, weight: .semibold))
                    .foregroundStyle(.cyan)
            }

            if entitlements.isInTrial {
                VStack(spacing: 6) {
                    Text("\(entitlements.trialDaysRemaining) day\(entitlements.trialDaysRemaining == 1 ? "" : "s") remaining in trial")
                        .font(.title3.bold())
                    Text("Upgrade now to keep full access when your trial ends.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            } else {
                VStack(spacing: 6) {
                    Text("Your free trial has ended")
                        .font(.title3.bold())
                    Text("Upgrade to restore all Pro features.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
        }
    }

    private var featureList: some View {
        VStack(spacing: 10) {
            ForEach(proFeatures, id: \.title) { feature in
                HStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(feature.color.opacity(0.14))
                            .frame(width: 44, height: 44)
                        Image(systemName: feature.icon)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(feature.color)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(feature.title)
                            .font(.subheadline.bold())
                        Text(feature.detail)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.cyan)
                }
                .padding(12)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private var actionButtons: some View {
        VStack(spacing: 12) {
            #if DEBUG
            Button("DEBUG: Unlock Pro (Test Only)") {
                entitlements.debugUnlock()
            }
            .font(.caption)
            .foregroundStyle(.orange)
            #endif

            Button {
                Task { await entitlements.purchase() }
            } label: {
                Group {
                    if entitlements.isLoadingPurchase {
                        ProgressView().tint(.white)
                    } else {
                        Text("Unlock Pro — $0.99 Lifetime")
                            .font(.headline)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.cyan)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .disabled(entitlements.isLoadingPurchase)

            Button("Restore Purchase") {
                Task { await entitlements.restore() }
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .disabled(entitlements.isLoadingPurchase)
        }
    }

    private var legalText: some View {
        Text("One-time purchase. No subscription. Payment is charged to your Apple ID at confirmation.")
            .font(.caption2)
            .foregroundStyle(.tertiary)
            .multilineTextAlignment(.center)
    }
}
