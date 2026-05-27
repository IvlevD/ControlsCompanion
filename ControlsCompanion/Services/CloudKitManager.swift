import Foundation
import CloudKit
import Observation

@Observable
@MainActor
final class CloudKitManager {
    static let shared = CloudKitManager()

    var team: CCTeam?
    var teamCode: String = UserDefaults.standard.string(forKey: "CC_TeamCode") ?? ""
    var members: [CCTeamMember] = []
    var activities: [CCActivity] = []
    var isLoading = false
    var error: String?

    private let container = CKContainer(identifier: "iCloud.com.danielivlev.ControlsCompanion")
    private var db: CKDatabase { container.publicCloudDatabase }

    private static let inviteCodeChars = Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789")

    // MARK: - Account

    func checkiCloudAccount() async -> Bool {
        do {
            let status = try await container.accountStatus()
            return status == .available
        } catch {
            return FileManager.default.ubiquityIdentityToken != nil
        }
    }

    func currentUserID() async -> String? {
        if let stored = UserDefaults.standard.string(forKey: "CC_UserID") {
            return stored
        }
        let newID = UUID().uuidString
        UserDefaults.standard.set(newID, forKey: "CC_UserID")
        return newID
    }

    // MARK: - Create Team

    func createTeam(name: String, ownerName: String) async {
        isLoading = true
        error = nil
        defer { isLoading = false }

        guard let ownerID = await currentUserID() else {
            error = "Could not retrieve iCloud account."
            return
        }

        let code = generateInviteCode()
        let recordID = CKRecord.ID(recordName: code)
        let record = CKRecord(recordType: CCTeam.recordType, recordID: recordID)
        record["name"] = name
        record["ownerID"] = ownerID
        record["ownerName"] = ownerName

        do {
            let saved = try await db.save(record)
            team = CCTeam(record: saved)
            UserDefaults.standard.set(code, forKey: "CC_TeamCode")
            UserDefaults.standard.set(ownerName, forKey: "CC_DisplayName")
            teamCode = code
            await addSelfAsMember(teamCode: code, userID: ownerID, displayName: ownerName)
            await loadTeamData(code: code)
        } catch {
            self.error = "Failed to create team: \(error.localizedDescription)"
        }
    }

    // MARK: - Join Team

    func joinTeam(code: String, displayName: String) async {
        isLoading = true
        error = nil
        defer { isLoading = false }

        guard let userID = await currentUserID() else {
            error = "Could not retrieve iCloud account."
            return
        }

        let recordID = CKRecord.ID(recordName: code.uppercased())
        do {
            let record = try await db.record(for: recordID)
            team = CCTeam(record: record)
            UserDefaults.standard.set(code.uppercased(), forKey: "CC_TeamCode")
            UserDefaults.standard.set(displayName, forKey: "CC_DisplayName")
            teamCode = code.uppercased()
            await addSelfAsMember(teamCode: code.uppercased(), userID: userID, displayName: displayName)
            await loadTeamData(code: code.uppercased())
        } catch {
            self.error = "Team not found. Check your invite code."
        }
    }

    // MARK: - Load Team Data

    func loadTeamData(code: String) async {
        isLoading = true
        defer { isLoading = false }

        // Load team record
        let teamRecordID = CKRecord.ID(recordName: code)
        if let record = try? await db.record(for: teamRecordID) {
            team = CCTeam(record: record)
        }

        // Load members
        let memberQuery = CKQuery(
            recordType: CCTeamMember.recordType,
            predicate: NSPredicate(format: "teamCode == %@", code)
        )
        memberQuery.sortDescriptors = [NSSortDescriptor(key: "joinDate", ascending: true)]
        if let result = try? await db.records(matching: memberQuery, resultsLimit: 100) {
            members = result.matchResults.compactMap { try? $0.1.get() }.map { CCTeamMember(record: $0) }
        }

        // Load activity feed (last 50)
        let activityQuery = CKQuery(
            recordType: CCActivity.recordType,
            predicate: NSPredicate(format: "teamCode == %@", code)
        )
        activityQuery.sortDescriptors = [NSSortDescriptor(key: "timestamp", ascending: false)]
        if let result = try? await db.records(matching: activityQuery, resultsLimit: 50) {
            activities = result.matchResults.compactMap { try? $0.1.get() }.map { CCActivity(record: $0) }
        }
    }

    // MARK: - Publish Activity

    func publishActivity(entryID: String, entryTitle: String, deviceName: String) async {
        guard let teamCode = UserDefaults.standard.string(forKey: "CC_TeamCode"),
              let userID = await currentUserID() else { return }
        let displayName = UserDefaults.standard.string(forKey: "CC_DisplayName") ?? "Unknown"

        let record = CKRecord(recordType: CCActivity.recordType)
        record["teamCode"] = teamCode
        record["userID"] = userID
        record["userName"] = displayName
        record["entryID"] = entryID
        record["entryTitle"] = entryTitle
        record["deviceName"] = deviceName
        record["timestamp"] = Date()

        if let saved = try? await db.save(record) {
            activities.insert(CCActivity(record: saved), at: 0)
        }
    }

    // MARK: - Admin

    func removeMember(member: CCTeamMember) async {
        do {
            try await db.deleteRecord(withID: member.record.recordID)
            members.removeAll { $0.record.recordID == member.record.recordID }
        } catch {
            self.error = "Failed to remove member."
        }
    }

    func regenerateInviteCode() async {
        guard let currentTeam = team else { return }
        guard let userID = await currentUserID(), currentTeam.ownerID == userID else {
            error = "Only the team owner can regenerate the invite code."
            return
        }

        isLoading = true
        defer { isLoading = false }

        let newCode = generateInviteCode()
        let newRecordID = CKRecord.ID(recordName: newCode)
        let newRecord = CKRecord(recordType: CCTeam.recordType, recordID: newRecordID)
        newRecord["name"] = currentTeam.name
        newRecord["ownerID"] = currentTeam.ownerID
        newRecord["ownerName"] = currentTeam.ownerName

        do {
            // Save new team record
            let saved = try await db.save(newRecord)
            // Update all members' teamCode
            for member in members {
                let updated = member.record
                updated["teamCode"] = newCode
                _ = try? await db.save(updated)
            }
            // Delete old team record
            _ = try? await db.deleteRecord(withID: currentTeam.record.recordID)

            team = CCTeam(record: saved)
            UserDefaults.standard.set(newCode, forKey: "CC_TeamCode")
            teamCode = newCode
        } catch {
            self.error = "Failed to regenerate invite code."
        }
    }

    func leaveTeam() {
        UserDefaults.standard.removeObject(forKey: "CC_TeamCode")
        teamCode = ""
        team = nil
        members = []
        activities = []
    }

    // MARK: - Helpers

    private func addSelfAsMember(teamCode: String, userID: String, displayName: String) async {
        // Check if already a member
        let query = CKQuery(
            recordType: CCTeamMember.recordType,
            predicate: NSPredicate(format: "teamCode == %@ AND userID == %@", teamCode, userID)
        )
        if let result = try? await db.records(matching: query, resultsLimit: 1),
           !result.matchResults.isEmpty { return }

        let record = CKRecord(recordType: CCTeamMember.recordType)
        record["teamCode"] = teamCode
        record["userID"] = userID
        record["displayName"] = displayName
        record["joinDate"] = Date()
        _ = try? await db.save(record)
    }

    private func generateInviteCode() -> String {
        String((0..<6).map { _ in Self.inviteCodeChars.randomElement()! })
    }
}
