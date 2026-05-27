import SwiftUI

struct TeamView: View {
    @Environment(CloudKitManager.self) private var ck

    var body: some View {
        Group {
            if !ck.teamCode.isEmpty {
                TeamDashboardView()
                    .environment(ck)
            } else {
                SetupTeamView()
            }
        }
        .task {
            if !ck.teamCode.isEmpty, ck.team == nil {
                await ck.loadTeamData(code: ck.teamCode)
            }
        }
    }
}
