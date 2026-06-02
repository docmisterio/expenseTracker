import Foundation
import SwiftData

@Model
final class Category {
    var id: UUID
    var name: String
    var colorHex: String
    var symbolName: String

    @Relationship(deleteRule: .cascade)
    var expenses: [Expense]

    init(
        id: UUID = UUID(),
        name: String,
        colorHex: String,
        symbolName: String
    ) {
        self.id = id
        self.name = name
        self.colorHex = colorHex
        self.symbolName = symbolName
        self.expenses = []
    }
}

extension Category {
    static let defaults: [(name: String, colorHex: String, symbolName: String)] = [
        ("Food & Drink",  "#FF6B6B", "fork.knife"),
        ("Transport",     "#4ECDC4", "car.fill"),
        ("Shopping",      "#45B7D1", "bag.fill"),
        ("Entertainment", "#96CEB4", "ticket.fill"),
        ("Health",        "#FFEAA7", "cross.fill"),
        ("Utilities",     "#DDA0DD", "bolt.fill"),
        ("Travel",        "#98D8C8", "airplane"),
        ("Other",         "#B0B0B0", "ellipsis.circle.fill"),
    ]
}
