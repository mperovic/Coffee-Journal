//
//  Coffee_JournalApp.swift
//  Coffee Journal
//
//  Created by Miroslav Perovic on 23. 9. 2025..
//

import SwiftUI
import SwiftData

@main
struct CoffeeJournalApp: App {
    // ⚠️ Zameni OVU vrednost tačnim CloudKit container ID-jem iz Capabilities (npr. "iCloud.com.yourorg.CoffeeJournal")
    private static let cloudKitContainerID = "iCloud.com.mperovic.CoffeeJournal"
    
    // Robustno kreiranje kontejnera: prvo pokušaj CloudKit, u fallback-u koristi lokalni store.
    private static func makeContainer() -> ModelContainer {
        // Pokušaj CloudKit konfiguraciju
        do {
            let ckConfig = ModelConfiguration(
                cloudKitDatabase: .private(Self.cloudKitContainerID)
            )
            return try ModelContainer(
                for: JournalEntry.self,
                Coffee.self, Variety.self, Process.self,
                OriginTag.self, MethodTag.self, PairingTag.self,
                configurations: ckConfig
            )
        } catch {
            // Fallback na lokalni store + log poruke u konzoli
#if DEBUG
            print("⚠️ CloudKit ModelContainer init failed: \(error). Falling back to local store.")
#endif
            do {
                let localConfig = ModelConfiguration() // lokalno, bez CloudKita
                return try ModelContainer(
                    for: JournalEntry.self,
                    Coffee.self, Variety.self, Process.self,
                    OriginTag.self, MethodTag.self, PairingTag.self,
                    configurations: localConfig
                )
            } catch {
                fatalError("❌ Failed to create even local ModelContainer: \(error)")
            }
        }
    }
    
    private let container: ModelContainer = CoffeeJournalApp.makeContainer()
    
    var body: some Scene {
        WindowGroup {
            NavigationShell()
                .task { await SeedData.performIfNeeded(modelContext: ModelContext(container)) }
        }
        .modelContainer(container)
        .commands { CoffeeJournalCommands() }
    }
}
