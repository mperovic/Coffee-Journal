//
//  EntryFormView.swift
//  Coffee Journal
//
//  Created by Miroslav Perovic on 23. 9. 2025..
//

import SwiftUI
import SwiftData

struct EntryFormView: View {
    @Environment(\.modelContext) private var modelContext

    // Master lists
    @Query(sort: \Coffee.name) private var coffees: [Coffee]
    @Query(sort: \Variety.name) private var varieties: [Variety]
    @Query(sort: \Process.name) private var processes: [Process]
    @Query(sort: \OriginTag.name) private var originTags: [OriginTag]
    @Query(sort: \MethodTag.name) private var methodTags: [MethodTag]
    @Query(sort: \PairingTag.name) private var pairingTags: [PairingTag]

    @Bindable var entry: JournalEntry

    @State private var newMethodName = ""
    @State private var newPairingName = ""
    @State private var newOriginName = ""

    var body: some View {
        Form {
            Section("Coffee") {
                Picker("Coffee", selection: $entry.coffee) {
                    Text("—").tag(Coffee?.none)
                    ForEach(coffees) { c in Text("\(c.name) — \(c.roaster)").tag(Optional(c)) }
                }
                Picker("Variety", selection: $entry.variety) {
                    Text("—").tag(Variety?.none)
                    ForEach(varieties) { v in Text(v.name).tag(Optional(v)) }
                }
                Picker("Process", selection: $entry.process) {
                    Text("—").tag(Process?.none)
                    ForEach(processes) { p in Text(p.name).tag(Optional(p)) }
                }
                DatePicker("Roast date", selection: $entry.roastDate.or(.now), displayedComponents: .date)
            }

            Section("Origin (multi-select)") {
                TagChipsView(items: originTags, selection: $entry.origins, label: { $0.name })
                HStack {
                    TextField("Other…", text: $newOriginName)
                    Button("Add") { addOrigin() }.disabled(newOriginName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }

            Section("Method (multi-select + Other)") {
                TagChipsView(items: methodTags, selection: $entry.methods, label: { $0.name })
                HStack {
                    TextField("Other…", text: $newMethodName)
                    Button("Add") { addMethod() }.disabled(newMethodName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }

            Section("Paired With (multi-select, None exclusive + Other)") {
                TagChipsView(items: pairingTags, selection: $entry.pairings, isNone: { $0.isNone }, label: { $0.name })
                HStack {
                    TextField("Other…", text: $newPairingName)
                    Button("Add") { addPairing() }.disabled(newPairingName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }

            Section("Brew & Notes") {
                DatePicker("Date", selection: $entry.date, displayedComponents: .date)
                Stepper("Servings: \(entry.servings)", value: $entry.servings, in: 1...5)
                LabeledContent("Roast") { Slider(value: $entry.roastLevel, in: 0...1) }
                LabeledContent("Grind") { Slider(value: $entry.grindLevel, in: 0...1) }
                TextField("Aroma notes", text: $entry.aromaNotes, axis: .vertical)
                TextField("Flavor notes", text: $entry.flavorNotes, axis: .vertical)
                LabeledContent("Strength") { Slider(value: $entry.strength, in: 0...10) }
                LabeledContent("Acidity") { Slider(value: $entry.acidity, in: 0...10) }
                LabeledContent("Body") { Slider(value: $entry.bodyLevel, in: 0...10) }
            }

            Section("Rating & Location") {
                Stepper("Rating: \(entry.rating)", value: $entry.rating, in: 1...5)
                Toggle("Favorite", isOn: $entry.favorite)
                TextField("Location", text: $entry.location)
                Toggle("Home", isOn: $entry.isHome)
            }
        }
    }

    // MARK: - Add helpers

    private func addMethod() {
        let name = newMethodName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        let tag = MethodTag(name: name)
        modelContext.insert(tag)
        try? modelContext.save()
        entry.methods.append(tag)
        newMethodName = ""
    }

    private func addPairing() {
        let name = newPairingName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        let tag = PairingTag(name: name)
        modelContext.insert(tag)
        try? modelContext.save()
        entry.pairings.removeAll(where: \.isNone)
        entry.pairings.append(tag)
        newPairingName = ""
    }

    private func addOrigin() {
        let name = newOriginName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        let tag = OriginTag(name: name)
        modelContext.insert(tag)
        try? modelContext.save()
        entry.origins.append(tag)
        newOriginName = ""
    }
}
