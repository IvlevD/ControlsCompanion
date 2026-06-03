import SwiftUI

struct ToolsView: View {
    @State private var tools = DataLoader.loadTools()
    @State private var procedures = DataLoader.loadProcedures()
    @State private var searchText = ""
    @State private var segment = 0
    @State private var path = NavigationPath()
    private let quickActions = QuickActionManager.shared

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
        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                Picker("", selection: $segment) {
                    Text("Test Equipment").tag(0)
                    Text("Procedures").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)

                Divider()

                if segment == 0 {
                    equipmentList
                } else {
                    procedureList
                }
            }
            .navigationTitle("Tools & Procedures")
            .searchable(text: $searchText, prompt: segment == 0 ? "Search tools, equipment…" : "Search procedures…")
            .navigationDestination(for: CalibrationTool.self) { tool in
                ToolDetailView(tool: tool)
            }
            .navigationDestination(for: CalibrationProcedure.self) { procedure in
                ProcedureDetailView(procedure: procedure)
            }
            .onChange(of: quickActions.pendingToolID) { _, id in
                guard let id else { return }
                if let tool = tools.first(where: { $0.id == id }) {
                    path = NavigationPath()
                    segment = 0
                    path.append(tool)
                }
                quickActions.pendingToolID = nil
            }
        }
    }

    private var equipmentList: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0, pinnedViews: .sectionHeaders) {
                ForEach(grouped, id: \.0) { category, items in
                    Section {
                        VStack(spacing: 10) {
                            ForEach(items) { tool in
                                NavigationLink(value: tool) {
                                    ToolCard(tool: tool)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 20)
                    } header: {
                        CategorySectionHeader(
                            name: category,
                            icon: items.first?.categoryIcon ?? "wrench",
                            color: toolCategoryColor(category)
                        )
                    }
                }
            }
            .padding(.top, 8)
        }
    }

    private var procedureList: some View {
        let filteredProcedures = searchText.isEmpty ? procedures : procedures.filter {
            $0.title.lowercased().contains(searchText.lowercased()) ||
            $0.instrumentType.lowercased().contains(searchText.lowercased())
        }
        return ScrollView {
            VStack(spacing: 10) {
                ForEach(filteredProcedures) { procedure in
                    NavigationLink(value: procedure) {
                        ProcedureCard(procedure: procedure)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
    }
}

// MARK: - Procedure Card

private struct ProcedureCard: View {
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

// MARK: - Category Section Header

private struct CategorySectionHeader: View {
    let name: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: icon)
                .font(.caption.bold())
                .foregroundStyle(color)
            Text(name.uppercased())
                .font(.caption.bold())
                .foregroundStyle(color)
                .kerning(0.5)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Tool Card

private struct ToolCard: View {
    let tool: CalibrationTool
    @Environment(\.colorScheme) private var colorScheme

    private var color: Color { toolCategoryColor(tool.category) }

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.14))
                    .frame(width: 50, height: 50)
                Image(systemName: tool.categoryIcon)
                    .font(.system(size: 21, weight: .semibold))
                    .foregroundStyle(color)
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(tool.name)
                    .font(.subheadline.bold())
                    .foregroundStyle(.primary)

                Text(tool.examples.prefix(2).joined(separator: " · "))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                if !tool.doNots.isEmpty || !tool.warnings.isEmpty {
                    HStack(spacing: 6) {
                        if !tool.doNots.isEmpty {
                            AlertBadge(count: tool.doNots.count,
                                       icon: "xmark.octagon.fill", color: .red)
                        }
                        if !tool.warnings.isEmpty {
                            AlertBadge(count: tool.warnings.count,
                                       icon: "exclamationmark.triangle.fill", color: .orange)
                        }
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

// MARK: - Alert Badge

private struct AlertBadge: View {
    let count: Int
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: icon).font(.system(size: 9))
            Text("\(count)").font(.caption2.bold())
        }
        .foregroundStyle(color)
        .padding(.horizontal, 6)
        .padding(.vertical, 2)
        .background(color.opacity(0.12))
        .clipShape(Capsule())
    }
}
