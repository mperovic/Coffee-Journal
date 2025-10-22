//
//  SeedData.swift
//  Coffee Journal
//
//  Created by Miroslav Perovic on 23. 9. 2025..
//

import Foundation
import SwiftData

enum SeedData {
    static func performIfNeeded(modelContext: ModelContext) async {
        // Ako već postoji bar jedan MethodTag, pretpostavi da je seed urađen.
        let descriptor = FetchDescriptor<MethodTag>(predicate: #Predicate { _ in true }, sortBy: [])
        if let count = try? modelContext.fetchCount(descriptor), count > 0 { return }

        let methods = ["Drip","Cold Brew","French Press","Café Solo","Pour Over","Espresso","AeroPress","Turkish"]
            .map { MethodTag(name: $0) }
        let pairings = [
            PairingTag(name: "Milk/Cream"),
            PairingTag(name: "Sugar"),
            PairingTag(name: "Creamer"),
            PairingTag(name: "None", isNone: true)
        ]
        methods.forEach(modelContext.insert)
        pairings.forEach(modelContext.insert)

        try? modelContext.save()
    }
}
