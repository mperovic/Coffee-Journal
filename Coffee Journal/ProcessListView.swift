//
//  ProcessListView.swift
//  Coffee Journal
//
//  Created by Miroslav Perovic on 23. 9. 2025..
//

import SwiftUI
import SwiftData

struct ProcessListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Process.name) private var items: [Process]
    @State private var showingNew = false
    @State private var editing: Process?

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
        .navigationTitle("Process")
        .toolbar { Button { showingNew = true } label: { Label("Add", systemImage: "plus") } }
        .sheet(isPresented: $showingNew) { ProcessEditor() }
        .sheet(item: $editing) { ProcessEditor(process: $0) }
    }
}

struct ProcessEditor: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    private var process: Process?

    init(process: Process? = nil) {
        _name = State(initialValue: process?.name ?? "")
        self.process = process
    }

    var body: some View {
        NavigationStack {
            Form { TextField("Name", text: $name) }
                .navigationTitle(process == nil ? "New Process" : "Edit Process")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) { Button("Save") { save() } }
                }
        }
    }

    private func save() {
        if let process {
            process.name = name
        } else {
            modelContext.insert(Process(name: name))
        }
        try? modelContext.save()
        dismiss()
    }
}
