//
//  StarRatingView.swift
//  Coffee Journal
//
//  Created by Miroslav Perovic on 23. 9. 2025..
//

import SwiftUI

struct StarRatingView: View {
    @Binding var rating: Int
    var max: Int = 5
    var body: some View {
        HStack(spacing: 4) {
            ForEach(1...max, id: \.self) { idx in
                Image(systemName: idx <= rating ? "star.fill" : "star")
                    .onTapGesture { rating = idx }
            }
        }
        .font(.caption)
        .foregroundColor(.yellow)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Rating")
        .accessibilityValue("\(rating) of \(max)")
    }
}
