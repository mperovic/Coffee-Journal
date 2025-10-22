//
//  CoffeeJournalCommands.swift
//  Coffee Journal
//
//  Created by Miroslav Perovic on 23. 9. 2025..
//

import SwiftUI

extension Notification.Name {
    static let cjNewEntry = Notification.Name("cjNewEntry")
    static let cjDuplicate = Notification.Name("cjDuplicate")
    static let cjDelete = Notification.Name("cjDelete")
    static let cjFocusSearch = Notification.Name("cjFocusSearch")
}

struct CoffeeJournalCommands: Commands {
    var body: some Commands {
        CommandGroup(after: .newItem) {
            Button("New Entry") {
                NotificationCenter.default.post(name: .cjNewEntry, object: nil)
            }
            .keyboardShortcut("n", modifiers: .command)

            Button("Duplicate") {
                NotificationCenter.default.post(name: .cjDuplicate, object: nil)
            }
            .keyboardShortcut("d", modifiers: .command)

            Button("Delete") {
                NotificationCenter.default.post(name: .cjDelete, object: nil)
            }
            .keyboardShortcut(.delete, modifiers: [])

            Divider()

            Button("Focus Search") {
                NotificationCenter.default.post(name: .cjFocusSearch, object: nil)
            }
            .keyboardShortcut("f", modifiers: .command)
        }
    }
}
