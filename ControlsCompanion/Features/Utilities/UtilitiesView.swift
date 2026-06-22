import SwiftUI

enum UtilityRoute: Hashable {
    case maTool
    case thermocoupleChart
    case ovationCheatSheet
    case printsSearch
}

struct UtilitiesView: View {
    @Binding var route: UtilityRoute?
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            List {
                Section {
                    NavigationLink(value: UtilityRoute.maTool) {
                        utilityRow(icon: "arrow.left.arrow.right",
                                   color: .cyan,
                                   title: "mA Tool",
                                   subtitle: "Loop converter & signal calculator")
                    }

                    NavigationLink(value: UtilityRoute.thermocoupleChart) {
                        utilityRow(icon: "thermometer.medium",
                                   color: .red,
                                   title: "Thermocouple Chart",
                                   subtitle: "Wire colors, polarity & temperature ranges")
                    }

                    NavigationLink(value: UtilityRoute.ovationCheatSheet) {
                        utilityRow(icon: "cpu",
                                   color: .blue,
                                   title: "Ovation Cheat Sheet",
                                   subtitle: "I/O address format & module status LEDs")
                    }

                    NavigationLink(value: UtilityRoute.printsSearch) {
                        utilityRow(icon: "doc.text.magnifyingglass",
                                   color: .indigo,
                                   title: "Prints Search",
                                   subtitle: "Photograph, OCR-search & mark up schematics")
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Utilities")
            .navigationDestination(for: UtilityRoute.self) { destination in
                switch destination {
                case .maTool:            MAToolView()
                case .thermocoupleChart: ThermocoupleChartView()
                case .ovationCheatSheet: OvationCheatSheetView()
                case .printsSearch:      PrintsSearchListView()
                }
            }
        }
        .onChange(of: route) { _, incoming in
            guard let incoming else { return }
            path = NavigationPath()
            path.append(incoming)
            route = nil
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
