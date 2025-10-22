//
//  EntryEditor.swift
//  Coffee Journal
//
//  Created by Miroslav Perovic on 23. 9. 2025..
//

import SwiftUI
import SwiftData

struct EntryEditor: View {
    enum Mode {
        case new
        case edit(JournalEntry)
    }

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var draft: JournalEntry

    init(mode: Mode) {
        switch mode {
        case .new:
            _draft = State(initialValue: JournalEntry())
        case .edit(let entry):
            _draft = State(initialValue: entry)
        }
        self.mode = mode
    }

    private let mode: Mode

    var body: some View {
        NavigationStack {
            EntryFormView(entry: draft)
                .navigationTitle(title)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") { save() }.keyboardShortcut(.defaultAction)
                    }
                }
                .padding()
        }
    }

    private var title: String {
        switch mode {
        case .new: return "New Entry"
        case .edit: return "Edit Entry"
        }
    }

    private func save() {
        if case .new = mode {
            modelContext.insert(draft)
        }
        try? modelContext.save()
        dismiss()
    }
}
