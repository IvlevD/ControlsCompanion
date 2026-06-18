//
//  ControlsCompanionApp.swift
//  ControlsCompanion
//
//  Created by Daniel Ivlev on 5/24/26.
//

import SwiftUI
import CoreData

@main
struct ControlsCompanionApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    private let _watchSession = WatchSessionManager.shared
    let persistence = PersistenceController.shared
    @AppStorage("isDarkMode") private var isDarkMode = true
    @AppStorage("hasAcceptedDisclaimer") private var hasAcceptedDisclaimer = false
    @State private var showSplash = true
    @State private var showDisclaimer = false

    var body: some Scene {
        WindowGroup {
            ZStack {
                RootTabView()
                    .environment(\.managedObjectContext, persistence.container.viewContext)
                    .environment(CloudKitManager.shared)
                    .environment(EntitlementManager.shared)
                    .preferredColorScheme(isDarkMode ? .dark : .light)
                    .tint(.cyan)

                if showSplash {
                    SplashView()
                        .transition(.opacity)
                        .zIndex(1)
                }
            }
            .onAppear {
                if QuickActionManager.shared.pendingAction != nil {
                    showSplash = false
                } else {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                        withAnimation(.easeOut(duration: 0.7)) {
                            showSplash = false
                        }
                    }
                }
            }
            .onChange(of: showSplash) { _, isSplash in
                if !isSplash && !hasAcceptedDisclaimer {
                    showDisclaimer = true
                }
            }
            .fullScreenCover(isPresented: $showDisclaimer) {
                DisclaimerView {
                    hasAcceptedDisclaimer = true
                    showDisclaimer = false
                }
                .interactiveDismissDisabled(true)
            }
        }
    }
}
