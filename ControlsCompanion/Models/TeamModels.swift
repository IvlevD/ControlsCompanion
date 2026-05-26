import Foundation
import CloudKit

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
