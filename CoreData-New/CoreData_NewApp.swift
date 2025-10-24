//
//  CoreData_NewApp.swift
//  CoreData-New
//
//  Created by Aadhil Abdulla on 24/10/25.
//

import SwiftUI
import CoreData

@main
struct CoreData_NewApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
