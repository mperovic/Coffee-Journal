//
//  Models.swift
//  Coffee Journal
//
//  Created by Miroslav Perovic on 23. 9. 2025..
//

import Foundation
import SwiftData

@Model
final class Coffee {
    var name: String
    var roaster: String
    // Roast date je deo unosa (JournalEntry), ne ovde.

    init(name: String, roaster: String) {
        self.name = name
        self.roaster = roaster
    }
}

@Model
final class Variety {
    @Attribute(.unique) var name: String
    init(name: String) { self.name = name }
}

@Model
final class Process {
    @Attribute(.unique) var name: String
    init(name: String) { self.name = name }
}

@Model
final class OriginTag {
    @Attribute(.unique) var name: String      // država ili region
    @Relationship(inverse: \JournalEntry.origins) var entries: [JournalEntry] = []
    init(name: String) { self.name = name }
}

@Model
final class MethodTag {
    @Attribute(.unique) var name: String
    @Relationship(inverse: \JournalEntry.methods) var entries: [JournalEntry] = []
    init(name: String) { self.name = name }
}

@Model
final class PairingTag {
    @Attribute(.unique) var name: String
    var isNone: Bool = false                  // specijalni „None“
    @Relationship(inverse: \JournalEntry.pairings) var entries: [JournalEntry] = []
    init(name: String, isNone: Bool = false) {
        self.name = name
        self.isNone = isNone
    }
}

@Model
final class JournalEntry {
    // Reference na master liste (po jedan)
    var coffee: Coffee?
    var variety: Variety?
    var process: Process?

    // Više izbora (many-to-many)
    @Relationship var origins: [OriginTag] = []
    @Relationship var methods: [MethodTag] = []
    @Relationship var pairings: [PairingTag] = []

    // Datumi
    var date: Date
    var roastDate: Date?

    // Slideri 0…1
    var roastLevel: Double = 0.5
    var grindLevel: Double = 0.5

    // Ostala polja
    var servings: Int = 1                     // 1…5
    var aromaNotes: String = ""
    var flavorNotes: String = ""

    // Skale 0…10
    var strength: Double = 5
    var acidity: Double = 5
    var bodyLevel: Double = 5

    // Ocena 1…5 + favorit
    var rating: Int = 3
    var favorite: Bool = false

    // Lokacija
    var location: String = ""
    var isHome: Bool = false

    init(date: Date = .now) {
        self.date = date
    }
}
