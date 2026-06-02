import Foundation
import CloudKit
import UIKit

// MARK: - Jobs Browser CloudKit Models

struct CCPlantUnit: Hashable, Identifiable {
    let record: CKRecord
    var id: String { record.recordID.recordName }
    var teamCode: String { record["teamCode"] as? String ?? "" }
    var name: String { record["name"] as? String ?? "" }

    static let recordType = "CCPlantUnit"
    init(record: CKRecord) { self.record = record }

    static func == (lhs: CCPlantUnit, rhs: CCPlantUnit) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

struct CCPlantDevice: Hashable, Identifiable {
    let record: CKRecord
    var id: String { record.recordID.recordName }
    var teamCode: String { record["teamCode"] as? String ?? "" }
    var unitID: String { record["unitID"] as? String ?? "" }
    var name: String { record["name"] as? String ?? "" }

    static let recordType = "CCPlantDevice"
    init(record: CKRecord) { self.record = record }

    static func == (lhs: CCPlantDevice, rhs: CCPlantDevice) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

struct CCJobNote: Identifiable {
    let record: CKRecord
    var id: String { record.recordID.recordName }
    var teamCode: String { record["teamCode"] as? String ?? "" }
    var deviceID: String { record["deviceID"] as? String ?? "" }
    var unitID: String { record["unitID"] as? String ?? "" }
    var title: String { record["title"] as? String ?? "" }
    var note: String { record["note"] as? String ?? "" }
    var date: Date { record["date"] as? Date ?? Date() }
    var authorName: String { record["authorName"] as? String ?? "" }

    var photoAssets: [CKAsset] { record["photos"] as? [CKAsset] ?? [] }

    static let recordType = "CCJobNote"
    init(record: CKRecord) { self.record = record }
}

// MARK: - Team CloudKit Models

struct CCTeam {
    let record: CKRecord
    var name: String { record["name"] as? String ?? "" }
    var inviteCode: String { record.recordID.recordName }
    var ownerID: String { record["ownerID"] as? String ?? "" }
    var ownerName: String { record["ownerName"] as? String ?? "" }

    static let recordType = "CCTeam"

    init(record: CKRecord) { self.record = record }
}

struct CCTeamMember {
    let record: CKRecord
    var teamCode: String { record["teamCode"] as? String ?? "" }
    var userID: String { record["userID"] as? String ?? "" }
    var displayName: String { record["displayName"] as? String ?? "" }
    var joinDate: Date { record["joinDate"] as? Date ?? Date() }

    static let recordType = "CCTeamMember"

    init(record: CKRecord) { self.record = record }
}

struct CCActivity {
    let record: CKRecord
    var teamCode: String { record["teamCode"] as? String ?? "" }
    var userID: String { record["userID"] as? String ?? "" }
    var userName: String { record["userName"] as? String ?? "" }
    var entryID: String { record["entryID"] as? String ?? "" }
    var entryTitle: String { record["entryTitle"] as? String ?? "" }
    var deviceName: String { record["deviceName"] as? String ?? "" }
    var timestamp: Date { record["timestamp"] as? Date ?? Date() }

    static let recordType = "CCActivity"

    init(record: CKRecord) { self.record = record }
}
