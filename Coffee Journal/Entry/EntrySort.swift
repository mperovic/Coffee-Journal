//
//  EntrySort.swift
//  Coffee Journal
//
//  Created by Miroslav Perovic on 23. 9. 2025..
//

import SwiftData
import Foundation

enum EntrySort: String, CaseIterable, Identifiable {
    case dateDesc = "Date ↓"
    case dateAsc  = "Date ↑"
    case ratingDesc = "Rating ↓"

    var id: String { rawValue }
}

extension EntrySort {
    var descriptors: [SortDescriptor<JournalEntry>] {
        switch self {
        case .dateDesc:
            [SortDescriptor(\.date, order: .reverse)]
        case .dateAsc:
            [SortDescriptor(\.date, order: .forward)]
        case .ratingDesc:
            [SortDescriptor(\.rating, order: .reverse),
             SortDescriptor(\.date, order: .reverse)]
        }
    }
}
