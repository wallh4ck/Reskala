import Foundation

enum YieldMode: String, Codable, CaseIterable, Identifiable {
    case portions
    case grams

    var id: String { rawValue }
    var title: String { self == .portions ? "Порции" : "Граммы" }
    var sliderTitle: String { self == .portions ? "Выход (порций)" : "Выход (граммов)" }
}

enum IngredientUnit: String, Codable, CaseIterable, Identifiable {
    case grams
    case milliliters
    case pieces

    var id: String { rawValue }
    var title: String {
        switch self {
        case .grams: return "Граммы"
        case .milliliters: return "Миллилитры"
        case .pieces: return "Штуки"
        }
    }

    func shortName(ingredientName: String) -> String {
        switch self {
        case .grams: return "г"
        case .milliliters: return "мл"
        case .pieces:
            return ingredientName.localizedCaseInsensitiveContains("шот") ? "шот" : "шт."
        }
    }
}

struct TechCard: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var category: CardCategory
    var yieldMode: YieldMode
    var baseYield: Int
    var outputWeight: Double
    var modifiedAt: Date
    var ingredients: [Ingredient]
    var preparationSteps: [PreparationStep]

    init(
        id: UUID = UUID(),
        name: String,
        category: CardCategory,
        yieldMode: YieldMode = .portions,
        baseYield: Int,
        outputWeight: Double,
        modifiedAt: Date = Date(),
        ingredients: [Ingredient] = [],
        preparationSteps: [PreparationStep] = []
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.yieldMode = yieldMode
        self.baseYield = baseYield
        self.outputWeight = outputWeight
        self.modifiedAt = modifiedAt
        self.ingredients = ingredients
        self.preparationSteps = preparationSteps
    }

    var sortedIngredients: [Ingredient] {
        ingredients.sorted { $0.sortOrder < $1.sortOrder }
    }

    var sortedSteps: [PreparationStep] {
        preparationSteps.sorted { $0.sortOrder < $1.sortOrder }
    }

    func scaledAmount(for ingredient: Ingredient, desiredYield: Double) -> Int {
        guard baseYield > 0 else { return 0 }
        return Int((ingredient.amount * desiredYield / Double(baseYield)).rounded())
    }

    func scaledOutputWeight(desiredYield: Double) -> Int {
        guard baseYield > 0 else { return 0 }
        return Int((outputWeight * desiredYield / Double(baseYield)).rounded())
    }

    func yieldDescription() -> String {
        if yieldMode == .grams { return "\(baseYield) г" }
        return "на \(baseYield) \(portionWord(for: baseYield))"
    }

    private func portionWord(for count: Int) -> String {
        if (11...14).contains(count % 100) { return "порций" }
        switch count % 10 {
        case 1: return "порцию"
        case 2...4: return "порции"
        default: return "порций"
        }
    }
}

struct Ingredient: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var amount: Double
    var unit: IngredientUnit
    var sortOrder: Int

    init(
        id: UUID = UUID(),
        name: String,
        amount: Double,
        unit: IngredientUnit = .grams,
        sortOrder: Int
    ) {
        self.id = id
        self.name = name
        self.amount = amount
        self.unit = unit
        self.sortOrder = sortOrder
    }
}

struct PreparationStep: Identifiable, Codable, Hashable {
    var id: UUID
    var text: String
    var sortOrder: Int

    init(id: UUID = UUID(), text: String, sortOrder: Int) {
        self.id = id
        self.text = text
        self.sortOrder = sortOrder
    }
}
