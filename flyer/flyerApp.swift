//
//  flyerApp.swift
//  flyer
//
//  Created by Farhan on 07/03/2026.
//

import SwiftUI
import SwiftData

@main
struct flyerApp: App {
    @StateObject private var sessionManager: SessionManager

    init() {
        // Register services once
        ServiceLocator.bootstrap()
        // Resolve the shared SessionManager instance from the locator
        let sharedSession: SessionManager = ServiceLocator.shared.resolve(SessionManager.self)
        _sessionManager = StateObject(wrappedValue: sharedSession)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(sessionManager)
        }
        .modelContainer(sharedModelContainer)
    }
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
}

