//
//  NotesAppApp.swift
//  NotesApp
//
//  Created by Захар Литвинчук on 17.04.2026.
//

import SwiftUI
import SwiftData

@main
struct NotesAppApp: App {
    let sharedModelContainer: ModelContainer = {
        let schema = Schema([Note.self])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(NotesViewModel(modelContext: sharedModelContainer.mainContext))
        }
        .modelContainer(sharedModelContainer)
    }
}
