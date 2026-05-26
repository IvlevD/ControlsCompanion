import Foundation

enum DataLoader {
    static func loadTools() -> [CalibrationTool] {
        load("tools")
    }

    static func loadGlossary() -> [GlossaryTerm] {
        load("glossary")
    }

    static func loadProcedures() -> [CalibrationProcedure] {
        load("procedures")
    }

    static func loadTroubleshooting() -> [TroubleshootingIssue] {
        load("troubleshooting")
    }

    private static func load<T: Decodable>(_ filename: String) -> [T] {
        guard let url = Bundle.main.url(forResource: filename, withExtension: "json"),
              let data = try? Data(contentsOf: url)
        else { return [] }
        return (try? JSONDecoder().decode([T].self, from: data)) ?? []
    }
}
