//
//  Semar_PustakaApp.swift
//  Semar_Pustaka
//
//  Created by Dimitry on 27/08/26.
//

import SwiftUI
import CoreData

@main
struct Semar_PustakaApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
