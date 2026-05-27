import SwiftUI

struct UtilitiesView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink(destination: MAToolView()) {
                        utilityRow(icon: "arrow.left.arrow.right",
                                   color: .cyan,
                                   title: "mA Tool",
                                   subtitle: "Loop converter & signal calculator")
                    }

                    NavigationLink(destination: ThermocoupleChartView()) {
                        utilityRow(icon: "thermometer.medium",
                                   color: .red,
                                   title: "Thermocouple Chart",
                                   subtitle: "Wire colors, polarity & temperature ranges")
                    }

                    NavigationLink(destination: OvationCheatSheetView()) {
                        utilityRow(icon: "cpu",
                                   color: .blue,
                                   title: "Ovation Cheat Sheet",
                                   subtitle: "I/O address format & module status LEDs")
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Utilities")
        }
    }

    private func utilityRow(icon: String, color: Color, title: String, subtitle: String) -> some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(color.opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(color)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
