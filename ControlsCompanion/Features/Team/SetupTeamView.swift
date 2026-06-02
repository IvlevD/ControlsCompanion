import SwiftUI

struct SetupTeamView: View {
    @Environment(CloudKitManager.self) private var ck
    @State private var mode: Mode = .choose
    @State private var showError = false
    @State private var isWorking = false
    @State private var displayName = ""
    @State private var teamName = ""
    @State private var joinCode = ""
    @State private var iCloudAvailable = false
    @State private var checkingiCloud = true
    @State private var showingScanner = false

    enum Mode { case choose, create, join }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {
                    headerSection

                    if checkingiCloud {
                        ProgressView("Checking iCloud…")
                    } else if !iCloudAvailable {
                        iCloudWarning
                    } else {
                        switch mode {
                        case .choose: chooseMode
                        case .create: createForm
                        case .join:   joinForm
                        }
                    }

                }
                .padding(24)
            }
            .navigationTitle("Team Setup")
            .navigationBarTitleDisplayMode(.inline)
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) { ck.error = nil }
            } message: {
                Text(ck.error ?? "")
            }
            .onChange(of: ck.error) { _, new in showError = new != nil }
        }
        .task { await checkiCloud() }
    }

    private var headerSection: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle().fill(Color.cyan.opacity(0.15)).frame(width: 72, height: 72)
                Image(systemName: "person.3.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(.cyan)
            }
            Text("Team Collaboration")
                .font(.title2.bold())
            Text("Share job notes and history entries\nwith your crew in real time.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    private var iCloudWarning: some View {
        VStack(spacing: 12) {
            Image(systemName: "icloud.slash")
                .font(.system(size: 40))
                .foregroundStyle(.orange)
            Text("iCloud Required")
                .font(.headline)
            Text("Sign in to iCloud in Settings > [your name] to use Team features.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .background(Color.orange.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var chooseMode: some View {
        VStack(spacing: 14) {
            Button { mode = .create } label: {
                HStack(spacing: 14) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.cyan)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Create a Team")
                            .font(.headline)
                        Text("Start a new team and invite others")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundStyle(.secondary)
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .buttonStyle(.plain)

            Button { mode = .join } label: {
                HStack(spacing: 14) {
                    Image(systemName: "person.badge.plus")
                        .font(.title2)
                        .foregroundStyle(.purple)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Join a Team")
                            .font(.headline)
                        Text("Enter an invite code from your supervisor")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundStyle(.secondary)
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .buttonStyle(.plain)
        }
    }

    private var createForm: some View {
        VStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Label("Your Name", systemImage: "person")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                TextField("e.g. Daniel", text: $displayName)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
            }

            VStack(alignment: .leading, spacing: 8) {
                Label("Team Name", systemImage: "person.3")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                TextField("e.g. North Plant Controls", text: $teamName)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
            }

            Button {
                isWorking = true
                Task {
                    await ck.createTeam(name: teamName, ownerName: displayName)
                    isWorking = false
                }
            } label: {
                Group {
                    if isWorking {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Create Team")
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.cyan)
            .disabled(displayName.trimmingCharacters(in: .whitespaces).isEmpty ||
                      teamName.trimmingCharacters(in: .whitespaces).isEmpty ||
                      isWorking)

            Button("Back") { mode = .choose }
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var joinForm: some View {
        VStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Label("Your Name", systemImage: "person")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                TextField("e.g. Daniel", text: $displayName)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
            }

            VStack(alignment: .leading, spacing: 8) {
                Label("Invite Code", systemImage: "key")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                HStack(spacing: 10) {
                    TextField("6-character code", text: $joinCode)
                        .textFieldStyle(.roundedBorder)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.characters)
                        .font(.system(.body, design: .monospaced))
                    Button {
                        showingScanner = true
                    } label: {
                        Image(systemName: "qrcode.viewfinder")
                            .font(.title2)
                            .foregroundStyle(.purple)
                    }
                    .buttonStyle(.plain)
                }
            }
            .sheet(isPresented: $showingScanner) {
                NavigationStack {
                    QRScannerView { code in
                        joinCode = code
                        showingScanner = false
                    }
                    .ignoresSafeArea()
                    .navigationTitle("Scan QR Code")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            Button("Cancel") { showingScanner = false }
                        }
                    }
                }
            }

            Button {
                isWorking = true
                Task {
                    await ck.joinTeam(code: joinCode, displayName: displayName)
                    isWorking = false
                }
            } label: {
                Group {
                    if isWorking {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Join Team")
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.purple)
            .disabled(displayName.trimmingCharacters(in: .whitespaces).isEmpty ||
                      joinCode.trimmingCharacters(in: .whitespaces).count < 6 ||
                      isWorking)

            Button("Back") { mode = .choose }
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private func checkiCloud() async {
        iCloudAvailable = await ck.checkiCloudAccount()
        checkingiCloud = false
    }
}
