//
//  VarietyListView.swift
//  Coffee Journal
//
//  Created by Miroslav Perovic on 23. 9. 2025..
//

import SwiftUI
import SwiftData

struct VarietyListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Variety.name) private var items: [Variety]
    @State private var showingNew = false
    @State private var editing: Variety?

    var body: some View {
        List {
            ForEach(items) { item in
                Text(item.name)
                    .onTapGesture { editing = item }
                    .swipeActions {
                        Button("Delete", role: .destructive) { modelContext.delete(item); try? modelContext.save() }
                    }
            }
        }
        .navigationTitle("Variety")
        .toolbar { Button { showingNew = true } label: { Label("Add", systemImage: "plus") } }
        .sheet(isPresented: $showingNew) { VarietyEditor() }
        .sheet(item: $editing) { VarietyEditor(variety: $0) }
    }
}

struct VarietyEditor: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    private var variety: Variety?

    init(variety: Variety? = nil) {
        _name = State(initialValue: variety?.name ?? "")
        self.variety = variety
    }

    var body: some View {
        NavigationStack {
            Form { TextField("Name", text: $name) }
                .navigationTitle(variety == nil ? "New Variety" : "Edit Variety")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) { Button("Save") { save() } }
                }
        }
    }

    private func save() {
        if let variety {
            variety.name = name
        } else {
            modelContext.insert(Variety(name: name))
        }
        try? modelContext.save()
        dismiss()
    }
}
