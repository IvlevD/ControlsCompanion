import Foundation

struct CalibrationTool: Codable, Identifiable, Hashable {
    let id: String
    let category: String
    let categoryIcon: String
    let name: String
    let examples: [String]
    let usedFor: [String]
    let warnings: [String]
    let doNots: [String]
    let tips: [String]
}
