import Foundation

struct ProcedureStep: Codable, Hashable {
    let title: String
    let details: String
}

struct CalibrationProcedure: Codable, Identifiable, Hashable {
    let id: String
    let title: String
    let instrumentType: String
    let icon: String
    let overview: String
    let requiredTools: [String]
    let steps: [ProcedureStep]
    let commonMistakes: [String]
    let warnings: [String]
}
