import SwiftUI

struct CategoryBadge: View {

    let category: Category?

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(color.opacity(0.2))
            Image(systemName: category?.symbolName ?? "questionmark.circle.fill")
                .foregroundStyle(color)
                .font(.system(size: 18))
        }
    }

    private var color: Color {
        guard let hex = category?.colorHex else { return .gray }
        return Color(hex: hex)
    }
}
