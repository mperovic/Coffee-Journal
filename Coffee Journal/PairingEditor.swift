//
//  PairingEditor.swift
//  Coffee Journal
//
//  Created by Miroslav Perovic on 23. 9. 2025..
//

import SwiftUI
import SwiftData

struct PairingEditor: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \PairingTag.name) private var allPairings: [PairingTag]

    @State private var name: String
    @State private var isNone: Bool
    private var item: PairingTag?
    let title: String

    init(item: PairingTag?, title: String) {
        _name = State(initialValue: item?.name ?? "")
        _isNone = State(initialValue: item?.isNone ?? false)
        self.item = item
        self.title = title
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $name)
                Toggle("None (mutually exclusive)", isOn: $isNone)
            }
            .navigationTitle(title)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save") { save() } }
            }
        }
        .presentationDetents([.medium])
    }

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        // Case-insensitive duplikati
        let duplicate = allPairings.contains { p in
            if let item, p.persistentModelID == item.persistentModelID { return false }
            return p.name.compare(trimmed, options: .caseInsensitive) == .orderedSame
        }
        if duplicate { return }

        if let item {
            item.name = trimmed
            item.isNone = isNone
        } else {
            let t = PairingTag(name: trimmed, isNone: isNone)
            modelContext.insert(t)
        }

        // Obezbedi da postoji najviše jedan isNone == true
        if isNone {
            let others = allPairings.filter { $0.isNone && $0.name.compare(trimmed, options: .caseInsensitive) != .orderedSame }
            for o in others { o.isNone = false }
        }

        try? modelContext.save()
        dismiss()
    }
}
