import SwiftUI

struct ToolsView: View {
    @State private var tools = DataLoader.loadTools()
    @State private var searchText = ""

    private var categories: [String] {
        var seen = Set<String>()
        return tools.compactMap { seen.insert($0.category).inserted ? $0.category : nil }
    }

    private var filtered: [CalibrationTool] {
        guard !searchText.isEmpty else { return tools }
        let q = searchText.lowercased()
        return tools.filter {
            $0.name.lowercased().contains(q) ||
            $0.category.lowercased().contains(q) ||
            $0.usedFor.contains { $0.lowercased().contains(q) } ||
            $0.examples.contains { $0.lowercased().contains(q) }
        }
    }

    private var grouped: [(String, [CalibrationTool])] {
        categories.compactMap { cat in
            let items = filtered.filter { $0.category == cat }
            return items.isEmpty ? nil : (cat, items)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(grouped, id: \.0) { category, items in
                    Section {
                        ForEach(items) { tool in
                            NavigationLink(value: tool) {
                                ToolRowView(tool: tool)
                            }
                        }
                    } header: {
                        Label(category, systemImage: items.first?.categoryIcon ?? "wrench")
                    }
                }
            }
            .navigationTitle("Tools & Calibration")
            .searchable(text: $searchText, prompt: "Search tools, equipment…")
            .navigationDestination(for: CalibrationTool.self) { tool in
                ToolDetailView(tool: tool)
            }
        }
    }
}

private struct ToolRowView: View {
    let tool: CalibrationTool

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(tool.name)
                .fontWeight(.medium)
            Text(tool.examples.prefix(3).joined(separator: " · "))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }
}
