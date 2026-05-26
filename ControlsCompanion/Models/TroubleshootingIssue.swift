import Foundation

struct TroubleshootStep: Codable, Hashable {
    let title: String
    let details: String
    let tool: String?
}

struct TroubleshootingIssue: Codable, Identifiable, Hashable {
    let id: String
    let deviceType: String
    let deviceTypeIcon: String
    let issue: String
    let symptoms: [String]
    let likelyCauses: [String]
    let steps: [TroubleshootStep]
    let relatedTools: [String]
}
