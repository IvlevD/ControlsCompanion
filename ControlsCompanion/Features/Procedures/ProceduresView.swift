import SwiftUI

struct ProceduresView: View {
    @State private var procedures = DataLoader.loadProcedures()
    @State private var searchText = ""

    private var filtered: [CalibrationProcedure] {
        guard !searchText.isEmpty else { return procedures }
        let q = searchText.lowercased()
        return procedures.filter {
            $0.title.lowercased().contains(q) ||
            $0.instrumentType.lowercased().contains(q)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 10) {
                    ForEach(filtered) { procedure in
                        NavigationLink(value: procedure) {
                            ProcedureCard(procedure: procedure)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }
            .navigationTitle("Procedures")
            .searchable(text: $searchText, prompt: "Search procedures…")
            .navigationDestination(for: CalibrationProcedure.self) { procedure in
                ProcedureDetailView(procedure: procedure)
            }
        }
    }
}

// MARK: - Procedure Card

struct ProcedureCard: View {
    let procedure: CalibrationProcedure
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.cyan.opacity(0.14))
                    .frame(width: 50, height: 50)
                Image(systemName: procedure.icon)
                    .font(.system(size: 21, weight: .semibold))
                    .foregroundStyle(.cyan)
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(procedure.title)
                    .font(.subheadline.bold())
                    .foregroundStyle(.primary)

                Text(procedure.instrumentType)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                HStack(spacing: 6) {
                    Label("\(procedure.steps.count) steps", systemImage: "list.number")
                        .font(.caption2.bold())
                        .foregroundStyle(.cyan)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.cyan.opacity(0.12))
                        .clipShape(Capsule())

                    if !procedure.warnings.isEmpty {
                        Label("\(procedure.warnings.count)", systemImage: "xmark.octagon.fill")
                            .font(.caption2.bold())
                            .foregroundStyle(.red)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.red.opacity(0.12))
                            .clipShape(Capsule())
                    }
                }
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundStyle(.tertiary)
        }
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(
            color: .black.opacity(colorScheme == .dark ? 0 : 0.05),
            radius: 6, x: 0, y: 2
        )
    }
}
