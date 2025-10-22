//
//  EntryQueryBuilder.swift
//  Coffee Journal
//
//  Created by Miroslav Perovic on 23. 9. 2025..
//

import Foundation
import SwiftData

struct EntryQueryBuilder {

    static func descriptor(from filters: EntryFilters, sort: EntrySort) -> FetchDescriptor<JournalEntry> {
        let predicate = Self.predicate(from: filters)
        return FetchDescriptor<JournalEntry>(predicate: predicate, sortBy: sort.descriptors)
    }

    static func predicate(from filters: EntryFilters) -> Predicate<JournalEntry> {
        // Pre-calc (van #Predicate)
        let favoriteOnly = filters.favoriteOnly
        let minRating = filters.minRating

        let coffeeName = filters.coffee?.name
        let coffeeRoaster = filters.coffee?.roaster
        let useCoffee = (coffeeName != nil) && (coffeeRoaster != nil)

        let useRange = filters.useDateRange
        let cal = Calendar.current
        let fromStart = filters.dateFrom.map { cal.startOfDay(for: $0) }
        let toExclusive = filters.dateTo.map { cal.date(byAdding: .day, value: 1, to: cal.startOfDay(for: $0))! }
        let useFrom = useRange && fromStart != nil
        let useTo   = useRange && toExclusive != nil

        // Jedan izraz u #Predicate
        return #Predicate<JournalEntry> { e in
            (!useCoffee || ((e.coffee?.name == coffeeName!) && (e.coffee?.roaster == coffeeRoaster!)))
            &&
            (!favoriteOnly || e.favorite == true)
            &&
            (e.rating >= minRating)
            &&
            (!useFrom || e.date >= fromStart!)
            &&
            (!useTo || e.date < toExclusive!)
        }
    }
}
