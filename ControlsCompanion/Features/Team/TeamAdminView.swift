import SwiftUI
import CloudKit

struct TeamAdminView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(CloudKitManager.self) private var ck
    @State private var showRegenConfirm = false
    @State private var memberToRemove: CCTeamMember?

    var body: some View {
        NavigationStack {
            List {
                Section("Invite Code") {
                    if let team = ck.team {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(team.inviteCode)
                                .font(.system(.title2, design: .monospaced, weight: .bold))
                                .foregroundStyle(.cyan)
                                .tracking(4)

                            HStack(spacing: 12) {
                                Button {
                                    UIPasteboard.general.string = team.inviteCode
                                } label: {
                                    Label("Copy", systemImage: "doc.on.doc")
                                        .font(.caption.bold())
                                }
                                .buttonStyle(.bordered)
                                .tint(.cyan)

                                Button(role: .destructive) {
                                    showRegenConfirm = true
                                } label: {
                                    Label("Regenerate", systemImage: "arrow.clockwise")
                                        .font(.caption.bold())
                                }
                                .buttonStyle(.bordered)
                            }
                        }
                        .padding(.vertical, 6)
                    }
                }

                Section("Members") {
                    ForEach(ck.members, id: \.record.recordID) { member in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(member.displayName)
                                    .font(.subheadline.bold())
                                Text("Joined \(member.joinDate.formatted(date: .abbreviated, time: .omitted))")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if member.userID == ck.team?.ownerID {
                                Text("Owner")
                                    .font(.caption.bold())
                                    .foregroundStyle(.cyan)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(Color.cyan.opacity(0.12))
                                    .clipShape(Capsule())
                            } else {
                                Button(role: .destructive) {
                                    memberToRemove = member
                                } label: {
                                    Image(systemName: "person.fill.xmark")
                                        .foregroundStyle(.red)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }

                if let err = ck.error {
                    Section {
                        Text(err)
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Admin")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .confirmationDialog(
                "Regenerate invite code? The old code will stop working.",
                isPresented: $showRegenConfirm,
                titleVisibility: .visible
            ) {
                Button("Regenerate", role: .destructive) {
                    Task { await ck.regenerateInviteCode() }
                }
            }
            .confirmationDialog(
                "Remove \(memberToRemove?.displayName ?? "this member")?",
                isPresented: Binding(
                    get: { memberToRemove != nil },
                    set: { if !$0 { memberToRemove = nil } }
                ),
                titleVisibility: .visible
            ) {
                Button("Remove", role: .destructive) {
                    if let m = memberToRemove {
                        Task { await ck.removeMember(member: m) }
                    }
                    memberToRemove = nil
                }
            }
        }
    }
}
