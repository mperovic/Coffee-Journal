//
//  EntryFilters.swift
//  Coffee Journal
//
//  Created by Miroslav Perovic on 23. 9. 2025..
//

import Foundation
import SwiftData

struct EntryFilters: Equatable {
    var coffee: Coffee?
    var favoriteOnly: Bool = false
    var minRating: Int = 1

    // Range filter
    var useDateRange: Bool = false
    var dateFrom: Date? = nil
    var dateTo: Date? = nil

    // Multi selects
    var originSelection: [OriginTag] = []
    var methodSelection: [MethodTag] = []
    var pairingSelection: [PairingTag] = []

    // Text search
    var searchText: String = ""

    func matches(entry: JournalEntry) -> Bool {
        if let coffee, entry.coffee?.persistentModelID != coffee.persistentModelID { return false }
        if favoriteOnly && !entry.favorite { return false }
        if entry.rating < minRating { return false }

        if useDateRange {
            let cal = Calendar.current
            if let from = dateFrom {
                let start = cal.startOfDay(for: from)
                if entry.date < start { return false }
            }
            if let to = dateTo {
                let endExclusive = cal.date(byAdding: .day, value: 1, to: cal.startOfDay(for: to)) ?? cal.startOfDay(for: to)
                if entry.date >= endExclusive { return false }
            }
        }

        if !originSelection.isEmpty {
            let ids = Set(originSelection.map(\.persistentModelID))
            if Set(entry.origins.map(\.persistentModelID)).isDisjoint(with: ids) { return false }
        }
        if !methodSelection.isEmpty {
            let ids = Set(methodSelection.map(\.persistentModelID))
            if Set(entry.methods.map(\.persistentModelID)).isDisjoint(with: ids) { return false }
        }
        if !pairingSelection.isEmpty {
            let ids = Set(pairingSelection.map(\.persistentModelID))
            if Set(entry.pairings.map(\.persistentModelID)).isDisjoint(with: ids) { return false }
        }

        if !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let haystack = [entry.aromaNotes, entry.flavorNotes, entry.location]
                .joined(separator: " ")
                .lowercased()
            if !haystack.contains(searchText.lowercased()) { return false }
        }

        return true
    }
}
