import SwiftUI

extension Color {
    static let reskalaBackground = Color(red: 0xF5 / 255, green: 0xF1 / 255, blue: 0xEA / 255)
    static let reskalaAccent = Color(red: 0xC4 / 255, green: 0x69 / 255, blue: 0x3B / 255)
    static let reskalaMint = Color(red: 0xC9 / 255, green: 0xDC / 255, blue: 0xCB / 255)
    static let reskalaMintText = Color(red: 0x3E / 255, green: 0x5C / 255, blue: 0x4B / 255)
    static let reskalaText = Color(red: 0x2B / 255, green: 0x26 / 255, blue: 0x22 / 255)
    static let reskalaSecondary = Color(red: 0x8A / 255, green: 0x83 / 255, blue: 0x78 / 255)
}

extension ShapeStyle where Self == Color {
    static var reskalaBackground: Color { Color.reskalaBackground }
    static var reskalaAccent: Color { Color.reskalaAccent }
    static var reskalaMint: Color { Color.reskalaMint }
    static var reskalaMintText: Color { Color.reskalaMintText }
    static var reskalaText: Color { Color.reskalaText }
    static var reskalaSecondary: Color { Color.reskalaSecondary }
}

struct ReskalaCardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Color.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: .reskalaText.opacity(0.06), radius: 10, y: 4)
    }
}

extension View {
    func reskalaCard() -> some View {
        modifier(ReskalaCardStyle())
    }
}

struct CategoryBadge: View {
    let category: CardCategory

    var body: some View {
        Text(category.rawValue)
            .font(.caption.weight(.semibold))
            .foregroundStyle(Color.reskalaMintText)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.reskalaMint, in: Capsule())
    }
}
