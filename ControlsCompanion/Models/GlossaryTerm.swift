import Foundation

struct GlossaryTerm: Codable, Identifiable, Hashable {
    let id: String
    let term: String
    let abbreviation: String?
    let definition: String
    let category: String
}
