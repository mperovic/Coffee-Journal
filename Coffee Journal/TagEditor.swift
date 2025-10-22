//
//  TagEditor.swift
//  Coffee Journal
//
//  Created by Miroslav Perovic on 23. 9. 2025..
//

import SwiftUI
import SwiftData

struct TagEditor<T: NamedEntity>: View where T: PersistentModel {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name: String
    private var item: T?
    let title: String

    init(item: T?, title: String) {
        _name = State(initialValue: item?.name ?? "")
        self.item = item
        self.title = title
    }

    // Svi postojeći entiteti radi provere duplikata
    @Query private var allOrigin: [OriginTag]
    @Query private var allMethod: [MethodTag]

    var body: some View {
        NavigationStack {
            Form { TextField("Name", text: $name) }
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
        func existsOrigin(_ n: String) -> Bool {
            allOrigin.contains { $0.name.compare(n, options: .caseInsensitive) == .orderedSame &&
                (item as? OriginTag)?.persistentModelID != $0.persistentModelID
            }
        }
        func existsMethod(_ n: String) -> Bool {
            allMethod.contains { $0.name.compare(n, options: .caseInsensitive) == .orderedSame &&
                (item as? MethodTag)?.persistentModelID != $0.persistentModelID
            }
        }

        if T.self == OriginTag.self && existsOrigin(trimmed) { return }
        if T.self == MethodTag.self && existsMethod(trimmed) { return }

        if var item {
            item.name = trimmed
        } else {
            switch T.self {
            case is OriginTag.Type: modelContext.insert(OriginTag(name: trimmed) as! T)
            case is MethodTag.Type: modelContext.insert(MethodTag(name: trimmed) as! T)
            default:
                assertionFailure("Unsupported NamedEntity in TagEditor")
            }
        }
        try? modelContext.save()
        dismiss()
    }
}
