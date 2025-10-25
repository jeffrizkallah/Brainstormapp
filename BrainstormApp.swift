//
//  BrainstormApp.swift
//  BrainstormApp
//
//  Created by Claude
//

import SwiftUI

@main
struct BrainstormApp: App {
    let persistenceController = PersistenceController.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
