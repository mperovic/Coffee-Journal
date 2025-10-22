//
//  MethodTagListView.swift
//  Coffee Journal
//
//  Created by Miroslav Perovic on 23. 9. 2025..
//

import SwiftUI
import SwiftData

struct MethodTagListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \MethodTag.name) private var items: [MethodTag]
    @State private var showingNew = false
    @State private var editing: MethodTag?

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
        .navigationTitle("Method")
        .toolbar { Button { showingNew = true } label: { Label("Add", systemImage: "plus") } }
        .sheet(isPresented: $showingNew) { TagEditor<MethodTag>(item: nil, title: "New Method") }
        .sheet(item: $editing) { TagEditor<MethodTag>(item: $0, title: "Edit Method") }
    }
}
