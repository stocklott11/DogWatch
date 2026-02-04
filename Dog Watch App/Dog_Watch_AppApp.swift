//
//  Dog_Watch_AppApp.swift
//  Dog Watch App
//
//  Created by Stockton Lott on 2/4/26.
//

import SwiftUI
import CoreData

@main
struct Dog_Watch_AppApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
