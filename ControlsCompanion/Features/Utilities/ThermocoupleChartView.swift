import SwiftUI

struct ThermocoupleChartView: View {

    private let glossaryTerms = DataLoader.loadGlossary()

    // MARK: - Static TC Data (ANSI wire colors)

    private struct TCEntry: Identifiable {
        let id: String           // matches GlossaryTerm.term prefix e.g. "Type K Thermocouple"
        let type: String         // "K", "J", etc.
        let materials: String    // conductor materials
        let posColor: Color
        let posLabel: String
        let negColor: Color
        let negLabel: String
        let range: String
        let badgeColor: Color
    }

    private let entries: [TCEntry] = [
        TCEntry(id: "Type K Thermocouple", type: "K",
                materials: "Chromel / Alumel",
                posColor: .yellow,      posLabel: "Yellow",
                negColor: .red,         negLabel: "Red",
                range: "−200 to 1260°C",
                badgeColor: .orange),

        TCEntry(id: "Type J Thermocouple", type: "J",
                materials: "Iron / Constantan",
                posColor: .white,       posLabel: "White",
                negColor: .red,         negLabel: "Red",
                range: "−40 to 750°C",
                badgeColor: .brown),

        TCEntry(id: "Type T Thermocouple", type: "T",
                materials: "Copper / Constantan",
                posColor: .blue,        posLabel: "Blue",
                negColor: .red,         negLabel: "Red",
                range: "−200 to 350°C",
                badgeColor: .blue),

        TCEntry(id: "Type E Thermocouple", type: "E",
                materials: "Chromel / Constantan",
                posColor: .purple,      posLabel: "Purple",
                negColor: .red,         negLabel: "Red",
                range: "−200 to 900°C",
                badgeColor: .purple),

        TCEntry(id: "Type R Thermocouple", type: "R",
                materials: "Pt-13%Rh / Pt",
                posColor: Color(.darkGray), posLabel: "Black",
                negColor: .red,             negLabel: "Red",
                range: "−50 to 1480°C",
                badgeColor: .teal),

        TCEntry(id: "Type S Thermocouple", type: "S",
                materials: "Pt-10%Rh / Pt",
                posColor: Color(.darkGray), posLabel: "Black",
                negColor: .red,             negLabel: "Red",
                range: "−50 to 1480°C",
                badgeColor: .teal),

        TCEntry(id: "Type B Thermocouple", type: "B",
                materials: "Pt-30%Rh / Pt-6%Rh",
                posColor: .gray,        posLabel: "Gray",
                negColor: .red,         negLabel: "Red",
                range: "+200 to 1820°C",
                badgeColor: .indigo),
    ]

    // MARK: - Body

    var body: some View {
        List {
            Section {
                HStack(spacing: 6) {
                    Image(systemName: "info.circle")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("ANSI wire colors shown. Tap a type for full specs.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }

            Section {
                // Column header
                HStack(spacing: 0) {
                    Text("Type")
                        .frame(width: 48, alignment: .leading)
                    Text("+ Wire")
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text("– Wire")
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text("Range")
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
                .font(.caption.bold())
                .foregroundStyle(.secondary)
                .listRowBackground(Color(.tertiarySystemBackground))
                .listRowSeparator(.hidden)

                ForEach(entries) { entry in
                    NavigationLink(destination: glossaryDestination(for: entry)) {
                        tcRow(entry)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Thermocouple Chart")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Row View

    @ViewBuilder
    private func tcRow(_ entry: TCEntry) -> some View {
        HStack(spacing: 0) {
            // Type badge
            Text(entry.type)
                .font(.subheadline.bold())
                .foregroundStyle(.white)
                .frame(width: 32, height: 32)
                .background(entry.badgeColor)
                .clipShape(Circle())
                .padding(.trailing, 8)

            // + wire color
            wireColorCell(color: entry.posColor, label: entry.posLabel, polarity: "+")
                .frame(maxWidth: .infinity, alignment: .leading)

            // - wire color
            wireColorCell(color: entry.negColor, label: entry.negLabel, polarity: "−")
                .frame(maxWidth: .infinity, alignment: .leading)

            // Range
            Text(entry.range)
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private func wireColorCell(color: Color, label: String, polarity: String) -> some View {
        HStack(spacing: 5) {
            Text(polarity)
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(.secondary)

            Circle()
                .fill(color)
                .frame(width: 11, height: 11)
                .overlay(
                    Circle().stroke(Color(.separator), lineWidth: 0.5)
                )

            Text(label)
                .font(.caption)
        }
    }

    // MARK: - Glossary Navigation

    @ViewBuilder
    private func glossaryDestination(for entry: TCEntry) -> some View {
        if let term = glossaryTerms.first(where: { $0.term == entry.id }) {
            GlossaryDetailView(term: term)
        } else {
            ContentUnavailableView("Entry Not Found",
                                   systemImage: "questionmark.circle",
                                   description: Text("No glossary entry for \(entry.id)."))
        }
    }
}
