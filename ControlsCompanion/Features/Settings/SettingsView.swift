import SwiftUI

struct SettingsView: View {
    @AppStorage("isDarkMode") private var isDarkMode = true
    @Environment(\.openURL) private var openURL
    @State private var showDisclaimer = false

    var body: some View {
        NavigationStack {
            List {
                Section("Appearance") {
                    Toggle(isOn: $isDarkMode) {
                        Label("Dark Mode", systemImage: "moon.fill")
                    }
                    .tint(.cyan)
                }

                Section("Feedback") {
                    Button {
                        let subject = "Feature%20Request%20-%20ControlsCompanion"
                        openURL(URL(string: "mailto:daniel.ivlev@gmail.com?subject=\(subject)")!)
                    } label: {
                        Label("Send Feature Request", systemImage: "lightbulb")
                            .foregroundStyle(.primary)
                    }

                    Button {
                        let subject = "Bug%20Report%20-%20ControlsCompanion"
                        openURL(URL(string: "mailto:daniel.ivlev@gmail.com?subject=\(subject)")!)
                    } label: {
                        Label("Report a Bug", systemImage: "ant")
                            .foregroundStyle(.primary)
                    }
                }

                Section("Safety & Legal") {
                    Button {
                        showDisclaimer = true
                    } label: {
                        Label("Safety Disclaimer", systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.orange)
                    }
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showDisclaimer) {
                DisclaimerView(acceptLabel: "Close") {
                    showDisclaimer = false
                }
            }
        }
    }
}
