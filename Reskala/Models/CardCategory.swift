import Foundation

enum CardCategory: String, Codable, CaseIterable, Identifiable {
    case coffee = "Кофе"
    case tea = "Чай"
    case kitchen = "Кухня"
    case bar = "Бар"
    case prep = "Заготовки"

    var id: String { rawValue }
}
