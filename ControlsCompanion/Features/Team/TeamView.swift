import SwiftUI

struct TeamView: View {
    private let ck = CloudKitManager.shared

    var body: some View {
        Group {
            if ck.team != nil {
                TeamDashboardView()
            } else {
                SetupTeamView()
            }
        }
        .task {
            if let code = UserDefaults.standard.string(forKey: "CC_TeamCode"), ck.team == nil {
                await ck.loadTeamData(code: code)
            }
        }
    }
}
