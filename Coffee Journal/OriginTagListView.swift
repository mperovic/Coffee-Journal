//
//  OriginTagListView.swift
//  Coffee Journal
//
//  Created by Miroslav Perovic on 23. 9. 2025..
//

import SwiftUI
import SwiftData

struct OriginTagListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \OriginTag.name) private var items: [OriginTag]
    @State private var showingNew = false
    @State private var editing: OriginTag?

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
        .navigationTitle("Origin")
        .toolbar { Button { showingNew = true } label: { Label("Add", systemImage: "plus") } }
        .sheet(isPresented: $showingNew) { TagEditor<OriginTag>(item: nil, title: "New Origin") }
        .sheet(item: $editing) { TagEditor<OriginTag>(item: $0, title: "Edit Origin") }
    }
}
