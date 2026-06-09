import SwiftUI
import CloudKit
import UniformTypeIdentifiers

struct TeamDashboardView: View {
    @Environment(CloudKitManager.self) private var ck
    @State private var showQR = false
    @State private var showAdmin = false
    @State private var showLeaveConfirm = false
    @State private var isOwner = false
    @State private var backupExportURL: URL?
    @State private var showingShare = false
    @State private var showingImporter = false
    @State private var restoreResult: String?
    @State private var backupError: String?
    @State private var isBusy = false

    var body: some View {
        NavigationStack {
            List {
                teamHeaderSection
                membersSection
                activitySection
                myDataSection
            }
            .navigationDestination(for: CCPlantDevice.self) { device in
                DeviceDetailView(device: device)
            }
            .listStyle(.insetGrouped)
            .navigationTitle(ck.team?.name ?? "Team")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(role: .destructive) {
                        showLeaveConfirm = true
                    } label: {
                        Label("Leave", systemImage: "rectangle.portrait.and.arrow.right")
                            .font(.subheadline)
                    }
                    .tint(.red)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    HStack {
                        Button { showQR = true } label: {
                            Image(systemName: "qrcode")
                        }
                        if isOwner {
                            Button { showAdmin = true } label: {
                                Image(systemName: "slider.horizontal.3")
                            }
                        }
                    }
                }
            }
            .sheet(isPresented: $showQR) {
                if let team = ck.team {
                    QRCodeShareView(teamName: team.name, inviteCode: team.inviteCode)
                }
            }
            .sheet(isPresented: $showAdmin) {
                TeamAdminView()
                    .environment(ck)
            }
            .confirmationDialog(
                "Leave this team? You can rejoin later with the invite code.",
                isPresented: $showLeaveConfirm,
                titleVisibility: .visible
            ) {
                Button("Leave Team", role: .destructive) { ck.leaveTeam() }
            }
            .refreshable {
                if let code = ck.team?.inviteCode {
                    await ck.loadTeamData(code: code)
                }
            }
            .sheet(isPresented: $showingShare) {
                if let url = backupExportURL { ShareSheet(url: url) }
            }
            .fileImporter(
                isPresented: $showingImporter,
                allowedContentTypes: [.json]
            ) { result in
                guard let url = try? result.get() else { return }
                isBusy = true
                Task {
                    defer { isBusy = false }
                    do {
                        let r = isOwner
                            ? try await ck.importTeamBackup(from: url)
                            : try await ck.importMemberBackup(from: url)
                        restoreResult = r.summary
                        backupError = nil
                    } catch {
                        backupError = error.localizedDescription
                        restoreResult = nil
                    }
                }
            }
        }
        .task { await checkOwner() }
    }

    private var teamHeaderSection: some View {
        Section {
            HStack(spacing: 16) {
                ZStack {
                    Circle().fill(Color.cyan.opacity(0.15)).frame(width: 52, height: 52)
                    Image(systemName: "person.3.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(.cyan)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(ck.team?.name ?? "")
                        .font(.headline)
                    Text("\(ck.members.count) member\(ck.members.count == 1 ? "" : "s")")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.vertical, 4)

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Invite Code")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(ck.team?.inviteCode ?? "")
                        .font(.system(.body, design: .monospaced, weight: .bold))
                        .foregroundStyle(.cyan)
                        .tracking(3)
                }
                Spacer()
                Button {
                    if let code = ck.team?.inviteCode {
                        UIPasteboard.general.string = code
                    }
                } label: {
                    Image(systemName: "doc.on.doc")
                        .foregroundStyle(.cyan)
                }
                .buttonStyle(.plain)

                Button { showQR = true } label: {
                    Image(systemName: "qrcode")
                        .foregroundStyle(.cyan)
                }
                .buttonStyle(.plain)
                .padding(.leading, 12)
            }
        }
    }

    private var membersSection: some View {
        Section("Members") {
            if ck.members.isEmpty {
                Text("No members yet")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(ck.members, id: \.record.recordID) { member in
                    HStack(spacing: 12) {
                        ZStack {
                            Circle().fill(Color.indigo.opacity(0.15)).frame(width: 36, height: 36)
                            Text(String(member.displayName.prefix(1)))
                                .font(.subheadline.bold())
                                .foregroundStyle(.indigo)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 6) {
                                Text(member.displayName)
                                    .font(.subheadline.bold())
                                if member.userID == ck.team?.ownerID {
                                    Text("Owner")
                                        .font(.caption2.bold())
                                        .foregroundStyle(.cyan)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color.cyan.opacity(0.12))
                                        .clipShape(Capsule())
                                }
                            }
                            Text("Joined \(member.joinDate.formatted(date: .abbreviated, time: .omitted))")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
    }

    private var activitySection: some View {
        Section("Recent Activity") {
            if ck.activities.isEmpty {
                Text("No activity yet. History entries added by team members will appear here.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(ck.activities.prefix(20), id: \.record.recordID) { activity in
                    let device = ck.devices.first(where: { device in
                        ck.jobNotes.first(where: { $0.id == activity.entryID })?.deviceID == device.id
                    })
                    Group {
                        if let device {
                            NavigationLink(value: device) {
                                activityRow(activity)
                            }
                        } else {
                            activityRow(activity)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func activityRow(_ activity: CCActivity) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(activity.userName)
                    .font(.caption.bold())
                    .foregroundStyle(.cyan)
                Spacer()
                Text(activity.timestamp.formatted(.relative(presentation: .named)))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            Text(activity.entryTitle)
                .font(.subheadline)
            if !activity.deviceName.isEmpty {
                Text(activity.deviceName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }

    private var myDataSection: some View {
        let exportLabel  = isOwner ? "Export Team Backup"  : "Export My Notes"
        let restoreLabel = isOwner ? "Restore Team Data"   : "Restore My Notes"
        let sectionTitle = isOwner ? "Team Data"           : "My Data"
        return Section(sectionTitle) {
            Button {
                isBusy = true
                Task {
                    defer { isBusy = false }
                    do {
                        backupExportURL = isOwner
                            ? try await ck.exportTeamBackup()
                            : try await ck.exportMemberBackup()
                        showingShare = true
                    } catch {
                        backupError = error.localizedDescription
                    }
                }
            } label: {
                Label(exportLabel, systemImage: "square.and.arrow.up")
            }
            .disabled(isBusy)

            Button {
                showingImporter = true
            } label: {
                Label(restoreLabel, systemImage: "square.and.arrow.down")
            }
            .disabled(isBusy)

            if let result = restoreResult {
                Text(result).font(.caption).foregroundStyle(.secondary)
            }
            if let err = backupError {
                Text(err).font(.caption).foregroundStyle(.red)
            }
        }
    }

    private func checkOwner() async {
        guard let ownerID = ck.team?.ownerID,
              let userID = await ck.currentUserID() else { return }
        isOwner = ownerID == userID
    }
}
