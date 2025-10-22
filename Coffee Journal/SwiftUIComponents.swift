//
//  SwiftUIComponents.swift
//  Coffee Journal
//
//  Created by Miroslav Perovic on 23. 9. 2025..
//

import SwiftUI
import SwiftData

// MARK: - Binding helpers

extension Binding where Value == Date? {
    /// Provides a non-optional binding by supplying a default and writing back to the optional.
    func or(_ defaultValue: @autoclosure @escaping () -> Date) -> Binding<Date> {
        Binding<Date>(
            get: { self.wrappedValue ?? defaultValue() },
            set: { self.wrappedValue = $0 }
        )
    }
}

// MARK: - FlowLayout (SwiftUI Layout) — stabilan "wrap" raspored

/// Jednostavan flow raspored koji prelama podview-e u redove.
/// - Podešavaš horizontalni `spacing`, razmak između redova `lineSpacing` i poravnanje reda (`alignment`).
struct FlowLayout: Layout {
    var alignment: HorizontalAlignment = .leading
    var spacing: CGFloat = 8
    var lineSpacing: CGFloat = 8

    // Interni model jednog reda
    private struct Row {
        var indices: [Int] = []
        var sizes: [CGSize] = []
        var contentWidth: CGFloat {
            sizes.map(\.width).reduce(0, +) + max(0, CGFloat(sizes.count - 1)) * 8 // dummy spacing, pravi se u computeRows
        }
        var maxHeight: CGFloat { sizes.map(\.height).max() ?? 0 }
        func totalWidth(spacing: CGFloat) -> CGFloat {
            sizes.map(\.width).reduce(0, +) + max(0, CGFloat(sizes.count - 1)) * spacing
        }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let availableWidth = proposal.width ?? .greatestFiniteMagnitude
        let rows = computeRows(forWidth: availableWidth, subviews: subviews)
        let height = rows.reduce(0) { $0 + $1.maxHeight } + max(0, CGFloat(rows.count - 1)) * lineSpacing
        // Širina je min maksimalne širine redova i dostupne širine.
        let maxRowWidth = rows.map { $0.totalWidth(spacing: spacing) }.max() ?? 0
        return CGSize(width: min(maxRowWidth, availableWidth), height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = computeRows(forWidth: bounds.width, subviews: subviews)
        var y = bounds.minY

        for row in rows {
            let rowWidth = row.totalWidth(spacing: spacing)
            let rowHeight = row.maxHeight

            // Početni x zavisi od horizontalnog poravnanja
            let startX: CGFloat
            switch alignment {
            case .leading:  startX = bounds.minX
            case .center:   startX = bounds.minX + (bounds.width - rowWidth) / 2
            case .trailing: startX = bounds.maxX - rowWidth
            default:        startX = bounds.minX
            }

            var x = startX
            for (i, idx) in row.indices.enumerated() {
                let size = row.sizes[i]
                // Vertikalno centriraj stavke u okviru reda
                let origin = CGPoint(x: x, y: y + (rowHeight - size.height) / 2)
                subviews[idx].place(at: origin, proposal: ProposedViewSize(size))
                x += size.width + spacing
            }

            y += rowHeight + lineSpacing
        }
    }

    // MARK: - Helpers

    private func computeRows(forWidth width: CGFloat, subviews: Subviews) -> [Row] {
        var rows: [Row] = []
        var current = Row()

        for (idx, subview) in subviews.enumerated() {
            // Izmeri prirodnu veličinu "čipa"
            let size = subview.sizeThatFits(.unspecified)

            // Ako stavka ne staje u trenutni red, prelom u novi (osim ako je prvi element reda)
            let nextWidth = (current.totalWidth(spacing: spacing)) + (current.indices.isEmpty ? 0 : spacing) + size.width
            if nextWidth > width, !current.indices.isEmpty {
                rows.append(current)
                current = Row()
            }

            current.indices.append(idx)
            current.sizes.append(size)
        }

        if !current.indices.isEmpty { rows.append(current) }
        return rows
    }
}

// MARK: - Generic chips selector for SwiftData models

struct TagChipsView<T: PersistentModel>: View {
    let items: [T]
    @Binding var selection: [T]
    var isNone: ((T) -> Bool)? = nil
    var label: (T) -> String

    private func contains(_ item: T) -> Bool {
        selection.contains { $0.persistentModelID == item.persistentModelID }
    }

    var body: some View {
        FlowLayout(alignment: .leading, spacing: 8, lineSpacing: 8) {
            ForEach(items, id: \.persistentModelID) { item in
                let selected = contains(item)
                Button {
                    if let isNone, isNone(item) {
                        selection = selected ? [] : [item]
                    } else {
                        selection.removeAll(where: { isNone?($0) == true })
                        if selected {
                            selection.removeAll(where: { $0.persistentModelID == item.persistentModelID })
                        } else {
                            selection.append(item)
                        }
                    }
                } label: {
                    Text(label(item))
                        .lineLimit(1)
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .background(selected ? Color.accentColor.opacity(0.2) : Color.secondary.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
