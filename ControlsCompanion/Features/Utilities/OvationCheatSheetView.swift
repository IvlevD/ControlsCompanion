import SwiftUI

struct OvationCheatSheetView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                addressCard
                ledCard
            }
            .padding(16)
        }
        .navigationTitle("Ovation Cheat Sheet")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - I/O Address Card

    private var addressCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            cardHeader(title: "I/O Address Format",
                       icon: "number",
                       colors: [.cyan.opacity(0.8), .blue.opacity(0.6)])

            VStack(alignment: .leading, spacing: 16) {

                // Format display
                HStack {
                    Spacer()
                    Text("X . Y . Z . W")
                        .font(.system(size: 28, weight: .bold, design: .monospaced))
                        .foregroundStyle(.cyan)
                        .tracking(4)
                    Spacer()
                }
                .padding(.vertical, 4)

                // Address table
                VStack(spacing: 0) {
                    addressHeader
                    Divider()
                    addressRow(position: "X", name: "Local / Remote",
                               description: "1 = Local  ·  4 = Remote",
                               index: 0)
                    Divider().padding(.leading, 16)
                    addressRow(position: "Y", name: "Branch / Node",
                               description: "Branch number on the I/O bus",
                               index: 1)
                    Divider().padding(.leading, 16)
                    addressRow(position: "Z", name: "Slot",
                               description: "Physical slot in the cabinet",
                               index: 2)
                    Divider().padding(.leading, 16)
                    addressRow(position: "W", name: "Channel",
                               description: "Specific channel on the module",
                               index: 3)
                }
                .background(Color(.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color(.separator), lineWidth: 0.5))

                // Examples
                VStack(alignment: .leading, spacing: 8) {
                    Label("Examples", systemImage: "lightbulb")
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)

                    exampleRow(address: "1.5.12.3",
                               meaning: "Local · Branch 5 · Slot 12 · Ch 3")
                    exampleRow(address: "4.3.08.16",
                               meaning: "Remote · Branch 3 · Slot 8 · Ch 16")
                }
                .padding(12)
                .background(Color.cyan.opacity(0.07))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.cyan.opacity(0.2), lineWidth: 1))
            }
            .padding(16)
        }
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var addressHeader: some View {
        HStack(spacing: 0) {
            Text("Pos")
                .frame(width: 44, alignment: .leading)
            Text("Name")
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("Value")
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .font(.caption.bold())
        .foregroundStyle(.secondary)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(.tertiarySystemBackground))
    }

    private func addressRow(position: String, name: String, description: String, index: Int) -> some View {
        HStack(spacing: 0) {
            Text(position)
                .font(.system(.subheadline, design: .monospaced, weight: .bold))
                .foregroundStyle(.cyan)
                .frame(width: 44, alignment: .leading)

            Text(name)
                .font(.subheadline.bold())
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(description)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
        .background(index % 2 == 0
            ? Color(.secondarySystemBackground)
            : Color(.systemBackground))
    }

    private func exampleRow(address: String, meaning: String) -> some View {
        HStack(spacing: 12) {
            Text(address)
                .font(.system(.subheadline, design: .monospaced, weight: .bold))
                .foregroundStyle(.cyan)
                .frame(width: 90, alignment: .leading)
            Text(meaning)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - LED Status Card

    private var ledCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            cardHeader(title: "Module Status LEDs",
                       icon: "light.beacon.max",
                       colors: [.blue.opacity(0.8), .indigo.opacity(0.6)])

            VStack(alignment: .leading, spacing: 16) {

                // LED table
                VStack(spacing: 0) {
                    ledHeader
                    Divider()
                    ledRow(led: "P", color: .green,  colorLabel: "Green",
                           meaning: "Power OK",
                           detail: "Power supply to the module is good",
                           index: 0)
                    Divider().padding(.leading, 16)
                    ledRow(led: "C", color: .green,  colorLabel: "Green",
                           meaning: "Comms OK",
                           detail: "Controller is communicating with the module",
                           index: 1)
                    Divider().padding(.leading, 16)
                    ledRow(led: "E", color: .red,    colorLabel: "Red",
                           meaning: "External Error",
                           detail: "Problem outside the module (e.g. blown fuse)",
                           index: 2)
                    Divider().padding(.leading, 16)
                    ledRow(led: "I", color: .red,    colorLabel: "Red",
                           meaning: "Internal Fault",
                           detail: "Module has an internal failure",
                           index: 3)
                }
                .background(Color(.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color(.separator), lineWidth: 0.5))

                // Important note
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.orange)
                        .font(.subheadline)
                        .padding(.top, 1)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Important")
                            .font(.caption.bold())
                            .foregroundStyle(.orange)
                        Text("If **C** (Comms OK) is OFF and **I** (Internal Fault) is ON, this often indicates a **communication timeout** — not a faulty module. Check controller comms before replacing.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(12)
                .background(Color.orange.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.orange.opacity(0.25), lineWidth: 1))
            }
            .padding(16)
        }
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var ledHeader: some View {
        HStack(spacing: 0) {
            Text("LED")
                .frame(width: 44, alignment: .leading)
            Text("Color")
                .frame(width: 72, alignment: .leading)
            Text("Meaning")
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .font(.caption.bold())
        .foregroundStyle(.secondary)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(.tertiarySystemBackground))
    }

    private func ledRow(led: String, color: Color, colorLabel: String,
                        meaning: String, detail: String, index: Int) -> some View {
        HStack(alignment: .top, spacing: 0) {
            // LED label
            Text(led)
                .font(.system(.subheadline, design: .monospaced, weight: .bold))
                .foregroundStyle(color)
                .frame(width: 44, alignment: .leading)

            // Color indicator
            HStack(spacing: 5) {
                Circle()
                    .fill(color)
                    .frame(width: 10, height: 10)
                    .overlay(Circle().stroke(Color(.separator), lineWidth: 0.5))
                Text(colorLabel)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(width: 72, alignment: .leading)

            // Meaning + detail
            VStack(alignment: .leading, spacing: 2) {
                Text(meaning)
                    .font(.subheadline.bold())
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(index % 2 == 0
            ? Color(.secondarySystemBackground)
            : Color(.systemBackground))
    }

    // MARK: - Shared Header

    @ViewBuilder
    private func cardHeader(title: String, icon: String, colors: [Color]) -> some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                .frame(height: 72)
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.white)
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.white)
            }
            .padding(16)
        }
    }
}
