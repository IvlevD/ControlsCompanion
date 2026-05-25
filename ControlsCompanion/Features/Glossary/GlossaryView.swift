import SwiftUI

struct GlossaryView: View {
    @State private var viewModel = GlossaryViewModel()

    // Preserve original category order from data
    private var categories: [String] {
        var seen = Set<String>()
        return viewModel.terms.compactMap { seen.insert($0.category).inserted ? $0.category : nil }
    }

    private var isSearching: Bool { !viewModel.searchText.isEmpty }

    var body: some View {
        NavigationStack {
            Group {
                if isSearching {
                    // Flat list while searching
                    List(viewModel.filtered) { term in
                        termRow(term)
                    }
                } else {
                    // Categorised sections while browsing
                    List {
                        ForEach(categories, id: \.self) { category in
                            let terms = viewModel.terms.filter { $0.category == category }
                            let style = glossaryCategoryStyle(category)
                            Section {
                                ForEach(terms) { term in
                                    termRow(term)
                                }
                            } header: {
                                Label(category, systemImage: style.icon)
                                    .foregroundStyle(style.color)
                                    .font(.subheadline.bold())
                            }
                        }
                    }
                }
            }
            .navigationTitle("Glossary")
            .searchable(text: $viewModel.searchText, prompt: "Search terms & abbreviations…")
            .navigationDestination(for: GlossaryTerm.self) { term in
                GlossaryDetailView(term: term)
            }
        }
        .onAppear { viewModel.load() }
    }

    @ViewBuilder
    private func termRow(_ term: GlossaryTerm) -> some View {
        NavigationLink(value: term) {
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 8) {
                    Text(term.term)
                        .font(.subheadline.bold())
                    if let abbr = term.abbreviation {
                        Text(abbr)
                            .font(.caption2.bold())
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(.blue.opacity(0.1))
                            .foregroundStyle(.blue)
                            .clipShape(Capsule())
                    }
                }
                Text(term.definition)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            .padding(.vertical, 3)
        }
    }
}
