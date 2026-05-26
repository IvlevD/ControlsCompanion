import Foundation

enum AttributionStore {
    private static let key = "CC_EntryAttributions"

    struct Attribution: Codable {
        let name: String
        let date: Date
    }

    static func record(entryID: String, name: String) {
        var dict = load()
        dict[entryID] = Attribution(name: name, date: Date())
        save(dict)
    }

    static func attribution(for entryID: String) -> Attribution? {
        load()[entryID]
    }

    static func remove(entryID: String) {
        var dict = load()
        dict.removeValue(forKey: entryID)
        save(dict)
    }

    private static func load() -> [String: Attribution] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([String: Attribution].self, from: data)
        else { return [:] }
        return decoded
    }

    private static func save(_ dict: [String: Attribution]) {
        if let data = try? JSONEncoder().encode(dict) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
