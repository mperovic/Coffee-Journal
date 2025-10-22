//
//  EntryRowView.swift
//  Coffee Journal
//
//  Created by Miroslav Perovic on 23. 9. 2025..
//

import SwiftUI
import SwiftData

struct EntryRowView: View {
    @Bindable var entry: JournalEntry

    var body: some View {
        HStack {
            StarRatingView(rating: .constant(entry.rating))
                .allowsHitTesting(false)
            VStack(alignment: .leading) {
                Text(entry.coffee.map { "\($0.name) — \($0.roaster)" } ?? "—")
                    .font(.headline)
                Text(entry.date.formatted(date: .abbreviated, time: .omitted))
                    .foregroundColor(.secondary)
            }
            Spacer()
            if entry.favorite {
                Image(systemName: "heart.fill").foregroundColor(.pink)
            }
        }
    }
}
