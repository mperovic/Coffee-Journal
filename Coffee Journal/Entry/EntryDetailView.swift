//
//  EntryDetailView.swift
//  Coffee Journal
//
//  Created by Miroslav Perovic on 23. 9. 2025..
//

import SwiftUI
import SwiftData

struct EntryDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var entry: JournalEntry

    @State private var showingEdit = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    StarRatingView(rating: $entry.rating)
                    Toggle("Favorite", isOn: $entry.favorite)
                        .toggleStyle(.switch)
                }

                Group {
                    LabeledContent("Date") { Text(entry.date.formatted(date: .long, time: .omitted)) }
                    LabeledContent("Coffee") { Text(entry.coffee.map { "\($0.name) — \($0.roaster)" } ?? "—") }
                    LabeledContent("Variety") { Text(entry.variety?.name ?? "—") }
                    LabeledContent("Process") { Text(entry.process?.name ?? "—") }
                    LabeledContent("Roast Date") { Text(entry.roastDate?.formatted(date: .long, time: .omitted) ?? "—") }
                }

                Group {
                    LabeledContent("Origins") { Text(entry.origins.map(\.name).joined(separator: ", ").ifEmptyDash) }
                    LabeledContent("Methods") { Text(entry.methods.map(\.name).joined(separator: ", ").ifEmptyDash) }
                    LabeledContent("Paired With") { Text(entry.pairings.map(\.name).joined(separator: ", ").ifEmptyDash) }
                }

                Group {
                    LabeledContent("Roast Level") { Text(String(format: "%.2f", entry.roastLevel)) }
                    LabeledContent("Grind Level") { Text(String(format: "%.2f", entry.grindLevel)) }
                    LabeledContent("Servings") { Text("\(entry.servings)") }
                }

                Group {
                    LabeledContent("Aroma") { Text(entry.aromaNotes.ifEmptyDash) }
                    LabeledContent("Flavor") { Text(entry.flavorNotes.ifEmptyDash) }
                    LabeledContent("Strength") { Text("\(Int(entry.strength.rounded()))/10") }
                    LabeledContent("Acidity") { Text("\(Int(entry.acidity.rounded()))/10") }
                    LabeledContent("Body") { Text("\(Int(entry.bodyLevel.rounded()))/10") }
                }

                Group {
                    LabeledContent("Location") { Text(entry.location.ifEmptyDash) }
                    LabeledContent("Home") { Image(systemName: entry.isHome ? "checkmark.square" : "square") }
                }
            }
            .padding()
        }
        .navigationTitle(entry.coffee?.name ?? "Entry")
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button("Edit") { showingEdit = true }
                Button("Delete", role: .destructive) {
                    modelContext.delete(entry)
                    try? modelContext.save()
                    dismiss()
                }
            }
        }
        .sheet(isPresented: $showingEdit) {
            EntryEditor(mode: .edit(entry))
        }
    }
}

private extension String {
    var ifEmptyDash: String { isEmpty ? "—" : self }
}
