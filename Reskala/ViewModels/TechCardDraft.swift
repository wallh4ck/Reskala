import Foundation
import Combine

struct IngredientDraft: Identifiable, Equatable {
    let id: UUID
    var name: String
    var amount: String
    var unit: IngredientUnit

    init(id: UUID = UUID(), name: String = "", amount: String = "", unit: IngredientUnit = .grams) {
        self.id = id
        self.name = name
        self.amount = amount
        self.unit = unit
    }

    init(ingredient: Ingredient) {
        id = ingredient.id
        name = ingredient.name
        amount = ingredient.amount.formatted(.number.precision(.fractionLength(0...2)))
        unit = ingredient.unit
    }

    var parsedAmount: Double? {
        Double(amount.replacingOccurrences(of: ",", with: "."))
    }
}

struct PreparationStepDraft: Identifiable, Equatable {
    let id: UUID
    var text: String

    init(id: UUID = UUID(), text: String = "") {
        self.id = id
        self.text = text
    }
}

struct ValidatedTechCardDraft {
    let name: String
    let baseYield: Int
    let outputWeight: Double
    let ingredients: [(UUID, String, Double, IngredientUnit)]
    let steps: [(UUID, String)]
}

final class TechCardDraft: ObservableObject {
    @Published var name: String
    @Published var category: CardCategory
    @Published var yieldMode: YieldMode
    @Published var baseYield: String
    @Published var outputWeight: String
    @Published var ingredients: [IngredientDraft]
    @Published var steps: [PreparationStepDraft]

    init(card: TechCard?, defaultCategory: CardCategory = .coffee) {
        name = card?.name ?? ""
        category = card?.category ?? defaultCategory
        yieldMode = card?.yieldMode ?? (defaultCategory == .prep ? .grams : .portions)
        baseYield = card.map { String($0.baseYield) } ?? (defaultCategory == .prep ? "500" : "1")
        outputWeight = card?.outputWeight.formatted(.number.precision(.fractionLength(0...2))) ?? ""
        ingredients = card?.sortedIngredients.map(IngredientDraft.init) ?? [IngredientDraft()]
        steps = card?.sortedSteps.map { PreparationStepDraft(id: $0.id, text: $0.text) } ?? []
    }

    func addIngredient() {
        ingredients.append(IngredientDraft())
    }

    func removeIngredient(id: UUID) {
        ingredients.removeAll { $0.id == id }
        if ingredients.isEmpty { ingredients.append(IngredientDraft()) }
    }

    func addStep() {
        steps.append(PreparationStepDraft())
    }

    func removeStep(id: UUID) {
        steps.removeAll { $0.id == id }
    }

    func moveStep(id: UUID, offset: Int) {
        guard let index = steps.firstIndex(where: { $0.id == id }) else { return }
        let destination = index + offset
        guard steps.indices.contains(destination) else { return }
        steps.swapAt(index, destination)
    }

    func validated() -> ValidatedTechCardDraft? {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty,
              let yield = Int(baseYield), yield > 0,
              let output = Double(outputWeight.replacingOccurrences(of: ",", with: ".")),
              output > 0, output.isFinite else { return nil }

        var validIngredients: [(UUID, String, Double, IngredientUnit)] = []
        for ingredient in ingredients {
            let ingredientName = ingredient.name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !ingredientName.isEmpty,
                  let amount = ingredient.parsedAmount,
                  amount > 0, amount.isFinite else { return nil }
            validIngredients.append((ingredient.id, ingredientName, amount, ingredient.unit))
        }

        var validSteps: [(UUID, String)] = []
        for step in steps {
            let text = step.text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty else { return nil }
            validSteps.append((step.id, text))
        }
        return ValidatedTechCardDraft(
            name: trimmedName,
            baseYield: yield,
            outputWeight: output,
            ingredients: validIngredients,
            steps: validSteps
        )
    }
}
