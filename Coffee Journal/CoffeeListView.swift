//
//  CoffeeListView.swift
//  Coffee Journal
//
//  Created by Miroslav Perovic on 23. 9. 2025..
//

import SwiftUI
import SwiftData

struct CoffeeListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Coffee.name) private var items: [Coffee]
    @State private var showingNew = false
    @State private var editing: Coffee?

    var body: some View {
        List {
            ForEach(items) { item in
                HStack {
                    Text(item.name).font(.headline)
                    Text("— \(item.roaster)").foregroundStyle(.secondary)
                }
                .onTapGesture { editing = item }
                .swipeActions {
                    Button("Delete", role: .destructive) { modelContext.delete(item); try? modelContext.save() }
                }
            }
        }
        .navigationTitle("Coffee")
        .toolbar {
            Button { showingNew = true } label: { Label("Add", systemImage: "plus") }
        }
        .sheet(isPresented: $showingNew) {
            CoffeeEditor()
        }
        .sheet(item: $editing) { coffee in
            CoffeeEditor(coffee: coffee)
        }
    }
}

struct CoffeeEditor: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query(sort: \Coffee.name) private var allCoffees: [Coffee]

    @State private var name: String
    @State private var roaster: String

    private var coffee: Coffee?

    init(coffee: Coffee? = nil) {
        _name = State(initialValue: coffee?.name ?? "")
        _roaster = State(initialValue: coffee?.roaster ?? "")
        self.coffee = coffee
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $name)
                TextField("Roaster", text: $roaster)
            }
            .navigationTitle(coffee == nil ? "New Coffee" : "Edit Coffee")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save") { save() } }
            }
        }
        .presentationDetents([.medium])
    }

    private func save() {
        // Case-insensitive validacija jedinstvenosti (name, roaster)
        let n = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let r = roaster.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !n.isEmpty, !r.isEmpty else { return }

        let exists = allCoffees.contains { c in
            // ako je edit, preskoči isti zapis
            if let coffee, c.persistentModelID == coffee.persistentModelID { return false }
            return c.name.compare(n, options: .caseInsensitive) == .orderedSame
                && c.roaster.compare(r, options: .caseInsensitive) == .orderedSame
        }
        if exists { return } // možeš dodati alert po želji

        if let coffee {
            coffee.name = n
            coffee.roaster = r
        } else {
            modelContext.insert(Coffee(name: n, roaster: r))
        }
        try? modelContext.save()
        dismiss()
    }
}
