import Foundation

// MARK: - Team Backup

struct TeamBackupFile: Codable {
    let version: Int
    let timestamp: Date
    let teamName: String
    let teamCode: String
    let units: [UnitRecord]
    let devices: [DeviceRecord]
    let notes: [NoteRecord]

    struct UnitRecord: Codable {
        let id: String
        let name: String
    }
    struct DeviceRecord: Codable {
        let id: String
        let unitID: String
        let name: String
    }
    struct NoteRecord: Codable {
        let id: String
        let deviceID: String
        let unitID: String
        let title: String
        let note: String
        let date: Date
        let authorID: String
        let authorName: String
        let photos: [String]   // base64-encoded JPEG data
    }
}

// MARK: - Member Backup

struct MemberBackupFile: Codable {
    let version: Int
    let timestamp: Date
    let authorName: String
    let notes: [NoteRecord]

    struct NoteRecord: Codable {
        let title: String
        let note: String
        let date: Date
        let deviceName: String
        let unitName: String
        let photos: [String]   // base64-encoded JPEG data
    }
}

// MARK: - Results & Errors

struct BackupResult {
    let units: Int
    let devices: Int
    let notes: Int

    var summary: String {
        var parts: [String] = []
        if units > 0   { parts.append("\(units) unit\(units == 1 ? "" : "s")") }
        if devices > 0 { parts.append("\(devices) device\(devices == 1 ? "" : "s")") }
        if notes > 0   { parts.append("\(notes) note\(notes == 1 ? "" : "s")") }
        return parts.isEmpty ? "Nothing new to restore." : "Restored \(parts.joined(separator: ", "))."
    }
}

enum BackupError: LocalizedError {
    case noTeam, invalidFile

    var errorDescription: String? {
        switch self {
        case .noTeam:    return "No team loaded. Join or create a team first."
        case .invalidFile: return "The selected file is not a valid backup."
        }
    }
}
