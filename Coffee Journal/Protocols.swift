//
//  Protocols.swift
//  Coffee Journal
//
//  Created by Miroslav Perovic on 23. 9. 2025..
//

import SwiftData

// Jednostavan protokol za entitete sa "name" poljem da bismo mogli imati generički editor/list.
protocol NamedEntity: PersistentModel {
    var name: String { get set }
}

extension Coffee: NamedEntity {}
extension Variety: NamedEntity {}
extension Process: NamedEntity {}
extension OriginTag: NamedEntity {}
extension MethodTag: NamedEntity {}
// PairingTag ima i isNone, ali i dalje je "NamedEntity":
extension PairingTag: NamedEntity {}
