//
//  ControlsCompanionApp.swift
//  ControlsCompanion
//
//  Created by Daniel Ivlev on 5/24/26.
//

import SwiftUI

@main
struct ControlsCompanionApp: App {
    let persistence = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(\.managedObjectContext, persistence.container.viewContext)
        }
    }
}
