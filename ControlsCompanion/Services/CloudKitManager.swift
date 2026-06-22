import Foundation
import CloudKit
import Observation
import UIKit
import UserNotifications

private extension DateFormatter {
    static let backupStamp: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyyMMdd_HHmmss"
        return f
    }()
}

@Observable
@MainActor
final class CloudKitManager {
    static let shared = CloudKitManager()

    var team: CCTeam?
    var teamCode: String = UserDefaults.standard.string(forKey: "CC_TeamCode") ?? ""
    var members: [CCTeamMember] = []
    var activities: [CCActivity] = []
    var units: [CCPlantUnit] = []
    var devices: [CCPlantDevice] = []
    var jobNotes: [CCJobNote] = []
    var isLoading = false
    var error: String?
    var newActivityCount: Int = 0

    private let container = CKContainer(identifier: "iCloud.com.danielivlev.ControlsCompanion")
    private var db: CKDatabase { container.publicCloudDatabase }

    private static let inviteCodeChars = Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789")

    init() {
        NotificationCenter.default.addObserver(
            forName: UIApplication.willEnterForegroundNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                guard let self, !self.teamCode.isEmpty else { return }
                await self.loadTeamData(code: self.teamCode)
            }
        }
    }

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
            _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.badge])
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
            _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.badge])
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

        // Load activity feed (last 50) — query by CKRecord.Reference (always indexed,
        // unlike a plain String field which requires manual CloudKit schema setup)
        let teamRef = CKRecord.Reference(recordID: teamRecordID, action: .none)
        let activityQuery = CKQuery(
            recordType: CCActivity.recordType,
            predicate: NSPredicate(format: "teamRef == %@", teamRef)
        )
        if let result = try? await db.records(matching: activityQuery, resultsLimit: 50) {
            activities = result.matchResults
                .compactMap { try? $0.1.get() }
                .map { CCActivity(record: $0) }
                .sorted { $0.timestamp > $1.timestamp }
        }

        await loadJobsData(teamCode: code)
        updateNewActivityCount()
    }

    func markTeamViewed() {
        UserDefaults.standard.set(Date(), forKey: "CC_LastTeamView")
        newActivityCount = 0
        setBadge(0)
    }

    private func updateNewActivityCount() {
        let lastViewed = UserDefaults.standard.object(forKey: "CC_LastTeamView") as? Date ?? .distantPast
        let myID = UserDefaults.standard.string(forKey: "CC_UserID")
        let count = activities.filter { $0.timestamp > lastViewed && $0.userID != myID }.count
        newActivityCount = count
        setBadge(count)
    }

    private func setBadge(_ count: Int) {
        Task { try? await UNUserNotificationCenter.current().setBadgeCount(count) }
    }

    // MARK: - Jobs Browser

    func loadJobsData(teamCode: String) async {
        let unitQuery = CKQuery(recordType: CCPlantUnit.recordType,
                                predicate: NSPredicate(format: "teamCode == %@", teamCode))
        unitQuery.sortDescriptors = [NSSortDescriptor(key: "name", ascending: true)]
        if let result = try? await db.records(matching: unitQuery, resultsLimit: 200) {
            units = result.matchResults.compactMap { try? $0.1.get() }.map { CCPlantUnit(record: $0) }
        }

        let deviceQuery = CKQuery(recordType: CCPlantDevice.recordType,
                                  predicate: NSPredicate(format: "teamCode == %@", teamCode))
        deviceQuery.sortDescriptors = [NSSortDescriptor(key: "name", ascending: true)]
        if let result = try? await db.records(matching: deviceQuery, resultsLimit: 500) {
            devices = result.matchResults.compactMap { try? $0.1.get() }.map { CCPlantDevice(record: $0) }
        }

        let noteQuery = CKQuery(recordType: CCJobNote.recordType,
                                predicate: NSPredicate(format: "teamCode == %@", teamCode))
        noteQuery.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]
        if let result = try? await db.records(matching: noteQuery, resultsLimit: 500) {
            jobNotes = result.matchResults.compactMap { try? $0.1.get() }.map { CCJobNote(record: $0) }
        }
    }

    func createUnit(name: String) async {
        guard let code = UserDefaults.standard.string(forKey: "CC_TeamCode") else { return }
        let record = CKRecord(recordType: CCPlantUnit.recordType,
                              recordID: CKRecord.ID(recordName: UUID().uuidString))
        record["teamCode"] = code
        record["name"] = name
        if let saved = try? await db.save(record) {
            units.append(CCPlantUnit(record: saved))
            units.sort { $0.name < $1.name }
        }
    }

    func deleteUnit(_ unit: CCPlantUnit) async {
        let unitDevices = devices.filter { $0.unitID == unit.id }
        for device in unitDevices { await deleteDevice(device) }
        _ = try? await db.deleteRecord(withID: unit.record.recordID)
        units.removeAll { $0.id == unit.id }
    }

    func createDevice(name: String, unitID: String) async {
        guard let code = UserDefaults.standard.string(forKey: "CC_TeamCode") else { return }
        let record = CKRecord(recordType: CCPlantDevice.recordType,
                              recordID: CKRecord.ID(recordName: UUID().uuidString))
        record["teamCode"] = code
        record["unitID"] = unitID
        record["name"] = name
        if let saved = try? await db.save(record) {
            devices.append(CCPlantDevice(record: saved))
            devices.sort { $0.name < $1.name }
        }
    }

    func deleteDevice(_ device: CCPlantDevice) async {
        let deviceNotes = jobNotes.filter { $0.deviceID == device.id }
        for note in deviceNotes { await deleteJobNote(note) }
        _ = try? await db.deleteRecord(withID: device.record.recordID)
        devices.removeAll { $0.id == device.id }
    }

    func createJobNote(title: String, note: String, date: Date,
                       deviceID: String, unitID: String, photos: [UIImage]) async {
        guard let code = UserDefaults.standard.string(forKey: "CC_TeamCode"),
              let authorID = await currentUserID() else { return }
        let authorName = UserDefaults.standard.string(forKey: "CC_DisplayName") ?? "Unknown"

        let record = CKRecord(recordType: CCJobNote.recordType,
                              recordID: CKRecord.ID(recordName: UUID().uuidString))
        record["teamCode"] = code
        record["deviceID"] = deviceID
        record["unitID"] = unitID
        record["title"] = title
        record["note"] = note
        record["date"] = date
        record["authorID"] = authorID
        record["authorName"] = authorName
        setPhotos(photos, on: record)

        if let saved = try? await db.save(record) {
            let newNote = CCJobNote(record: saved)
            jobNotes.insert(newNote, at: 0)
            let deviceName = devices.first(where: { $0.id == deviceID })?.name ?? ""
            await publishActivity(entryID: saved.recordID.recordName,
                                  entryTitle: title, deviceName: deviceName)
        }
    }

    func updateJobNote(_ jobNote: CCJobNote, title: String, note: String,
                       date: Date, photos: [UIImage]) async {
        let record = jobNote.record
        record["title"] = title
        record["note"] = note
        record["date"] = date
        setPhotos(photos, on: record)
        if let saved = try? await db.save(record) {
            if let idx = jobNotes.firstIndex(where: { $0.id == jobNote.id }) {
                jobNotes[idx] = CCJobNote(record: saved)
            }
        }
    }

    func deleteJobNote(_ note: CCJobNote) async {
        _ = try? await db.deleteRecord(withID: note.record.recordID)
        jobNotes.removeAll { $0.id == note.id }
    }

    private func setPhotos(_ images: [UIImage], on record: CKRecord) {
        let assets: [CKAsset] = images.prefix(3).compactMap { image in
            guard let data = image.jpegData(compressionQuality: 0.85) else { return nil }
            let url = FileManager.default.temporaryDirectory
                .appendingPathComponent(UUID().uuidString + ".jpg")
            try? data.write(to: url)
            return CKAsset(fileURL: url)
        }
        if assets.isEmpty {
            record["photos"] = nil
        } else {
            record["photos"] = assets as NSArray
        }
    }

    // MARK: - Publish Activity

    func publishActivity(entryID: String, entryTitle: String, deviceName: String) async {
        guard let teamCode = UserDefaults.standard.string(forKey: "CC_TeamCode"),
              let userID = await currentUserID() else { return }
        let displayName = UserDefaults.standard.string(forKey: "CC_DisplayName") ?? "Unknown"

        let teamRef = CKRecord.Reference(
            recordID: CKRecord.ID(recordName: teamCode), action: .none)
        let record = CKRecord(recordType: CCActivity.recordType)
        record["teamRef"] = teamRef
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

    // MARK: - Backup & Restore

    func exportTeamBackup() async throws -> URL {
        guard let team else { throw BackupError.noTeam }
        let backup = TeamBackupFile(
            version: 1,
            timestamp: Date(),
            teamName: team.name,
            teamCode: team.inviteCode,
            units:   units.map { .init(id: $0.id, name: $0.name) },
            devices: devices.map { .init(id: $0.id, unitID: $0.unitID, name: $0.name) },
            notes:   jobNotes.map { n in
                let photos = n.photoAssets.compactMap { a -> String? in
                    guard let url = a.fileURL, let data = try? Data(contentsOf: url) else { return nil }
                    return data.base64EncodedString()
                }
                return .init(id: n.id, deviceID: n.deviceID, unitID: n.unitID,
                             title: n.title, note: n.note, date: n.date,
                             authorID: n.record["authorID"] as? String ?? "",
                             authorName: n.authorName, photos: photos)
            }
        )
        return try writeBackup(backup, filename: "TeamBackup_\(team.name)")
    }

    func importTeamBackup(from url: URL) async throws -> BackupResult {
        guard let code = UserDefaults.standard.string(forKey: "CC_TeamCode") else {
            throw BackupError.noTeam
        }
        let backup: TeamBackupFile = try readBackup(from: url)
        let existingUnitIDs   = Set(units.map(\.id))
        let existingDeviceIDs = Set(devices.map(\.id))
        let existingNoteIDs   = Set(jobNotes.map(\.id))
        var r = (units: 0, devices: 0, notes: 0)

        for u in backup.units where !existingUnitIDs.contains(u.id) {
            let rec = CKRecord(recordType: CCPlantUnit.recordType, recordID: .init(recordName: u.id))
            rec["teamCode"] = code; rec["name"] = u.name
            if let saved = try? await db.save(rec) {
                units.append(CCPlantUnit(record: saved)); r.units += 1
            }
        }
        units.sort { $0.name < $1.name }

        for d in backup.devices where !existingDeviceIDs.contains(d.id) {
            let rec = CKRecord(recordType: CCPlantDevice.recordType, recordID: .init(recordName: d.id))
            rec["teamCode"] = code; rec["unitID"] = d.unitID; rec["name"] = d.name
            if let saved = try? await db.save(rec) {
                devices.append(CCPlantDevice(record: saved)); r.devices += 1
            }
        }
        devices.sort { $0.name < $1.name }

        for n in backup.notes where !existingNoteIDs.contains(n.id) {
            let rec = CKRecord(recordType: CCJobNote.recordType, recordID: .init(recordName: n.id))
            rec["teamCode"] = code; rec["deviceID"] = n.deviceID; rec["unitID"] = n.unitID
            rec["title"] = n.title; rec["note"] = n.note; rec["date"] = n.date
            rec["authorID"] = n.authorID; rec["authorName"] = n.authorName
            let assets: [CKAsset] = n.photos.compactMap { b64 in
                guard let data = Data(base64Encoded: b64) else { return nil }
                let tmpURL = FileManager.default.temporaryDirectory
                    .appendingPathComponent(UUID().uuidString + ".jpg")
                try? data.write(to: tmpURL)
                return CKAsset(fileURL: tmpURL)
            }
            if !assets.isEmpty { rec["photos"] = assets as NSArray }
            if let saved = try? await db.save(rec) {
                jobNotes.insert(CCJobNote(record: saved), at: 0); r.notes += 1
            }
        }

        return BackupResult(units: r.units, devices: r.devices, notes: r.notes)
    }

    func exportMemberBackup() async throws -> URL {
        guard let myID = await currentUserID() else { throw BackupError.noTeam }
        let myName = UserDefaults.standard.string(forKey: "CC_DisplayName") ?? "Member"
        let myNotes = jobNotes.filter { $0.record["authorID"] as? String == myID }
        let backup = MemberBackupFile(
            version: 1,
            timestamp: Date(),
            authorName: myName,
            notes: myNotes.map { n in
                let deviceName = devices.first(where: { $0.id == n.deviceID })?.name ?? ""
                let unitName   = units.first(where:  { $0.id == n.unitID })?.name ?? ""
                let photos = n.photoAssets.compactMap { a -> String? in
                    guard let url = a.fileURL, let data = try? Data(contentsOf: url) else { return nil }
                    return data.base64EncodedString()
                }
                return MemberBackupFile.NoteRecord(
                    title: n.title, note: n.note, date: n.date,
                    deviceName: deviceName, unitName: unitName, photos: photos)
            }
        )
        return try writeBackup(backup, filename: "MyNotes_\(myName)")
    }

    func importMemberBackup(from url: URL) async throws -> BackupResult {
        guard let code = UserDefaults.standard.string(forKey: "CC_TeamCode"),
              let myID = await currentUserID() else { throw BackupError.noTeam }
        let myName = UserDefaults.standard.string(forKey: "CC_DisplayName") ?? "Member"
        let backup: MemberBackupFile = try readBackup(from: url)
        var restored = 0

        for n in backup.notes {
            let unit   = units.first(where: { $0.name == n.unitName })
            let device = devices.first(where: { $0.name == n.deviceName && ($0.unitID == unit?.id ?? "") })
                      ?? devices.first(where: { $0.name == n.deviceName })
            let rec = CKRecord(recordType: CCJobNote.recordType, recordID: .init(recordName: UUID().uuidString))
            rec["teamCode"]   = code
            rec["deviceID"]   = device?.id ?? ""
            rec["unitID"]     = unit?.id ?? device?.unitID ?? ""
            rec["title"]      = n.title
            rec["note"]       = n.note
            rec["date"]       = n.date
            rec["authorID"]   = myID
            rec["authorName"] = myName
            let assets: [CKAsset] = n.photos.compactMap { b64 in
                guard let data = Data(base64Encoded: b64) else { return nil }
                let tmpURL = FileManager.default.temporaryDirectory
                    .appendingPathComponent(UUID().uuidString + ".jpg")
                try? data.write(to: tmpURL)
                return CKAsset(fileURL: tmpURL)
            }
            if !assets.isEmpty { rec["photos"] = assets as NSArray }
            if let saved = try? await db.save(rec) {
                jobNotes.insert(CCJobNote(record: saved), at: 0)
                restored += 1
            }
        }
        return BackupResult(units: 0, devices: 0, notes: restored)
    }

    // MARK: - Backup Helpers

    private func writeBackup<T: Encodable>(_ value: T, filename: String) throws -> URL {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = .prettyPrinted
        let data = try encoder.encode(value)
        let stamp = DateFormatter.backupStamp.string(from: Date())
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(filename)_\(stamp).json")
        try data.write(to: url)
        return url
    }

    private func readBackup<T: Decodable>(from url: URL) throws -> T {
        let accessing = url.startAccessingSecurityScopedResource()
        defer { if accessing { url.stopAccessingSecurityScopedResource() } }
        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let value = try? decoder.decode(T.self, from: data) else {
            throw BackupError.invalidFile
        }
        return value
    }
}
