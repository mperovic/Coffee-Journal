//
//  PairingTagListView.swift
//  Coffee Journal
//
//  Created by Miroslav Perovic on 23. 9. 2025..
//

import SwiftUI
import SwiftData

struct PairingTagListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PairingTag.name) private var items: [PairingTag]
    @State private var showingNew = false
    @State private var editing: PairingTag?

    var body: some View {
        List {
            ForEach(items) { item in
                HStack {
                    Text(item.name)
                    if item.isNone { Text("(None)").foregroundStyle(.secondary) }
                }
                .onTapGesture { editing = item }
                .swipeActions {
                    Button("Delete", role: .destructive) {
                        // Spreči brisanje ako je to jedini "None" u sistemu
                        if !(item.isNone && items.filter(\.isNone).count == 1) {
                            modelContext.delete(item); try? modelContext.save()
                        }
                    }
                }
            }
        }
        .navigationTitle("Paired With")
        .toolbar { Button { showingNew = true } label: { Label("Add", systemImage: "plus") } }
        .sheet(isPresented: $showingNew) { PairingEditor(item: nil, title: "New Pairing") }
        .sheet(item: $editing) { PairingEditor(item: $0, title: "Edit Pairing") }
    }
}
