import SwiftUI

struct TeamView: View {
    @Environment(CloudKitManager.self) private var ck
    @AppStorage("CC_TeamCode") private var teamCode: String = ""

    var body: some View {
        Group {
            if !teamCode.isEmpty {
                TeamDashboardView()
                    .environment(ck)
            } else {
                SetupTeamView()
            }
        }
        .task {
            if !teamCode.isEmpty, ck.team == nil {
                await ck.loadTeamData(code: teamCode)
            }
        }
    }
}
