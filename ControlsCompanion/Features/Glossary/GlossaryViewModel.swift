import Foundation
import Observation

@Observable
final class GlossaryViewModel {
    var terms: [GlossaryTerm] = []
    var searchText = ""

    var filtered: [GlossaryTerm] {
        guard !searchText.isEmpty else { return terms }
        let q = searchText.lowercased()
        return terms.filter {
            $0.term.lowercased().contains(q) ||
            ($0.abbreviation?.lowercased().contains(q) ?? false) ||
            $0.definition.lowercased().contains(q) ||
            $0.category.lowercased().contains(q)
        }
    }

    func load() {
        terms = DataLoader.loadGlossary()
    }
}
