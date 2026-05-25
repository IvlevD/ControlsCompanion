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
    let persistence = PersistenceController.shared
    @AppStorage("isDarkMode") private var isDarkMode = true

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(\.managedObjectContext, persistence.container.viewContext)
                .preferredColorScheme(isDarkMode ? .dark : .light)
                .tint(.cyan)
                .onAppear { persistence.seedIfNeeded() }
        }
    }
}
