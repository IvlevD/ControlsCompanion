import SwiftUI

struct GlossaryView: View {
    @State private var viewModel = GlossaryViewModel()

    var body: some View {
        NavigationStack {
            List(viewModel.filtered) { term in
                NavigationLink(value: term) {
                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 6) {
                            Text(term.term).fontWeight(.semibold)
                            if let abbr = term.abbreviation {
                                Text("(\(abbr))")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Text(term.definition)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                    .padding(.vertical, 2)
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
}
