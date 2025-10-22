//
//  EntriesBrowserView.swift
//  Coffee Journal
//
//  Created by Miroslav Perovic on 23. 9. 2025..
//

import SwiftUI
import SwiftData

struct EntriesBrowserView: View {
    @Environment(\.modelContext) private var modelContext

    // Master liste za filtere
    @Query(sort: \Coffee.name) private var coffees: [Coffee]
    @Query(sort: \OriginTag.name) private var originTags: [OriginTag]
    @Query(sort: \MethodTag.name) private var methodTags: [MethodTag]
    @Query(sort: \PairingTag.name) private var pairingTags: [PairingTag]

    // Dinamično učitani rezultati
    @State private var entries: [JournalEntry] = []
    @State private var filters = EntryFilters()
    @State private var sort: EntrySort = .dateDesc

    // UI stanje
    @State private var showingNew = false
    @State private var selection: JournalEntry?

    // Fokus na search
    @State private var searchFieldFocused = false

    var body: some View {
        VStack {
            FiltersView(
                filters: $filters,
                coffees: coffees,
                origins: originTags,
                methods: methodTags,
                pairings: pairingTags,
                searchFieldFocused: $searchFieldFocused
            )
            HStack {
                Text("Sort")
                Picker("", selection: $sort) {
                    ForEach(EntrySort.allCases) { s in
                        Text(s.rawValue).tag(s)
                    }
                }
                .pickerStyle(.segmented)
                Spacer()
                Button {
                    showingNew = true
                } label: { Label("New Entry", systemImage: "plus") }
                .keyboardShortcut("n", modifiers: .command)
            }
            .padding(.horizontal)

            List(selection: $selection) {
                ForEach(displayedEntries) { entry in
                    NavigationLink(value: entry) {
                        EntryRowView(entry: entry)
                    }
                    .contextMenu {
                        Button("Duplicate", systemImage: "doc.on.doc") { duplicate(entry) }
                        Button("Delete", systemImage: "trash", role: .destructive) { delete(entry) }
                    }
                }
                .onDelete { indexSet in
                    for index in indexSet {
                        delete(displayedEntries[index])
                    }
                }
            }
            .navigationDestination(item: $selection) { entry in
                EntryDetailView(entry: entry)
            }
        }
        .navigationTitle("Entries")
        .padding([.horizontal, .top])
        .onAppear { fetch() }
        .onChange(of: filters) { _, _ in fetch() }
        .onChange(of: sort) { _, _ in fetch() }
        .onReceive(NotificationCenter.default.publisher(for: .cjNewEntry)) { _ in showingNew = true }
        .onReceive(NotificationCenter.default.publisher(for: .cjDuplicate)) { _ in if let e = selection { duplicate(e) } }
        .onReceive(NotificationCenter.default.publisher(for: .cjDelete)) { _ in if let e = selection { delete(e) } }
        .onReceive(NotificationCenter.default.publisher(for: .cjFocusSearch)) { _ in searchFieldFocused = true }
        .sheet(isPresented: $showingNew) {
            EntryEditor(mode: .new)
                .presentationDetents([.large])
        }
    }

    // Klijentski filter (tagovi + search); sortiranje radi fetch preko sort.descriptors
    private var displayedEntries: [JournalEntry] {
        entries.filter { e in
            if !filters.originSelection.isEmpty {
                let ids = Set(filters.originSelection.map(\.persistentModelID))
                if Set(e.origins.map(\.persistentModelID)).isDisjoint(with: ids) { return false }
            }
            if !filters.methodSelection.isEmpty {
                let ids = Set(filters.methodSelection.map(\.persistentModelID))
                if Set(e.methods.map(\.persistentModelID)).isDisjoint(with: ids) { return false }
            }
            if !filters.pairingSelection.isEmpty {
                let ids = Set(filters.pairingSelection.map(\.persistentModelID))
                if Set(e.pairings.map(\.persistentModelID)).isDisjoint(with: ids) { return false }
            }
            let q = filters.searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            if !q.isEmpty {
                let hay = "\(e.aromaNotes) \(e.flavorNotes) \(e.location)".lowercased()
                if !hay.contains(q.lowercased()) { return false }
            }
            return true
        }
    }

    private func fetch() {
        let desc = EntryQueryBuilder.descriptor(from: filters, sort: sort)
        do {
            entries = try modelContext.fetch(desc)
        } catch {
            entries = []
        }
    }

    private func duplicate(_ entry: JournalEntry) {
        let copy = JournalEntry(date: .now)
        copy.coffee = entry.coffee
        copy.variety = entry.variety
        copy.process = entry.process
        copy.origins = entry.origins
        copy.methods = entry.methods
        copy.pairings = entry.pairings
        copy.roastDate = entry.roastDate
        copy.roastLevel = entry.roastLevel
        copy.grindLevel = entry.grindLevel
        copy.servings = entry.servings
        copy.aromaNotes = entry.aromaNotes
        copy.flavorNotes = entry.flavorNotes
        copy.strength = entry.strength
        copy.acidity = entry.acidity
        copy.bodyLevel = entry.bodyLevel
        copy.rating = entry.rating
        copy.favorite = entry.favorite
        copy.location = entry.location
        copy.isHome = entry.isHome
        modelContext.insert(copy)
        try? modelContext.save()
    }

    private func delete(_ entry: JournalEntry) {
        modelContext.delete(entry)
        try? modelContext.save()
    }
}

// MARK: - Filters UI (From/To + Use date range)

private struct FiltersView: View {
    @Binding var filters: EntryFilters
    let coffees: [Coffee]
    let origins: [OriginTag]
    let methods: [MethodTag]
    let pairings: [PairingTag]

    @Binding var searchFieldFocused: Bool
    @FocusState private var localSearchFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Picker("Coffee", selection: $filters.coffee) {
                    Text("Any").tag(Coffee?.none)
                    ForEach(coffees) { c in
                        Text("\(c.name) — \(c.roaster)").tag(Optional(c))
                    }
                }
                Toggle("Favorite", isOn: $filters.favoriteOnly)
                Stepper("Min ⭐ \(filters.minRating)", value: $filters.minRating, in: 1...5)
            }
            HStack {
                DatePicker("From", selection: $filters.dateFrom.or(.now), displayedComponents: .date)
                DatePicker("To", selection: $filters.dateTo.or(.now), displayedComponents: .date)
                Toggle("Use date range", isOn: $filters.useDateRange)
            }
            VStack(alignment: .leading, spacing: 8) {
                Text("Origins").font(.subheadline)
                TagChipsView(items: origins, selection: $filters.originSelection, label: { $0.name })
            }
            VStack(alignment: .leading, spacing: 8) {
                Text("Methods").font(.subheadline)
                TagChipsView(items: methods, selection: $filters.methodSelection, label: { $0.name })
            }
            VStack(alignment: .leading, spacing: 8) {
                Text("Paired With").font(.subheadline)
                TagChipsView(items: pairings, selection: $filters.pairingSelection, isNone: { $0.isNone }, label: { $0.name })
            }
            TextField("Search notes (aroma, flavor, location)", text: $filters.searchText)
                .focused($localSearchFocused)
                .onChange(of: searchFieldFocused) { _, shouldFocus in
                    if shouldFocus {
                        localSearchFocused = true
                        DispatchQueue.main.async { searchFieldFocused = false }
                    }
                }
        }
    }
}
