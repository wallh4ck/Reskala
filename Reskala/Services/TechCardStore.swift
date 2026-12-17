import Foundation
import Combine
import CoreData

final class TechCardStore: ObservableObject {
    @Published private(set) var cards: [TechCard] = []
    @Published var storageError: String?

    private let stack: CoreDataStack
    private var context: NSManagedObjectContext { stack.container.viewContext }

    init() {
        stack = CoreDataStack()
        stack.load { [weak self] error in
            DispatchQueue.main.async {
                guard let self = self else { return }
                if let error = error {
                    self.storageError = error.localizedDescription
                    return
                }
                self.context.automaticallyMergesChangesFromParent = true
                do {
                    if try self.context.count(for: NSFetchRequest<TechCardEntity>(entityName: "TechCardEntity")) == 0 {
                        for card in SeedData.makeCards() { self.insert(card) }
                        try self.context.save()
                    }
                    self.reload()
                } catch {
                    self.storageError = error.localizedDescription
                }
            }
        }
    }

    func card(id: UUID) -> TechCard? {
        cards.first { $0.id == id }
    }

    func save(_ card: TechCard) throws {
        if let entity = try fetchEntity(id: card.id) { context.delete(entity) }
        insert(card)
        try commit()
    }

    func delete(_ card: TechCard) throws {
        if let entity = try fetchEntity(id: card.id) { context.delete(entity) }
        try commit()
    }

    func replaceAll(with newCards: [TechCard]) throws {
        let request = NSFetchRequest<TechCardEntity>(entityName: "TechCardEntity")
        let existing = try context.fetch(request)
        print("[ReskalaImport] Удаляем текущие техкарты: \(existing.count)")
        for entity in existing { context.delete(entity) }
        for card in newCards { insert(card) }
        print("[ReskalaImport] Подготовлено к сохранению: \(newCards.count)")
        try commit()
    }

    private func commit() throws {
        do {
            try context.save()
            reload()
        } catch {
            context.rollback()
            reload()
            throw error
        }
    }

    private func reload() {
        let request = NSFetchRequest<TechCardEntity>(entityName: "TechCardEntity")
        request.sortDescriptors = [NSSortDescriptor(key: "modifiedAt", ascending: false)]
        do {
            cards = try context.fetch(request).map(TechCardStore.map)
        } catch {
            storageError = error.localizedDescription
        }
    }

    private func fetchEntity(id: UUID) throws -> TechCardEntity? {
        let request = NSFetchRequest<TechCardEntity>(entityName: "TechCardEntity")
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try context.fetch(request).first
    }

    private func insert(_ card: TechCard) {
        let entity = TechCardEntity(context: context)
        entity.id = card.id
        entity.name = card.name
        entity.categoryRawValue = card.category.rawValue
        entity.yieldModeRawValue = card.yieldMode.rawValue
        entity.baseYield = card.baseYield
        entity.outputWeight = card.outputWeight
        entity.modifiedAt = card.modifiedAt
        for value in card.sortedIngredients {
            let ingredient = IngredientEntity(context: context)
            ingredient.id = value.id
            ingredient.name = value.name
            ingredient.amount = value.amount
            ingredient.unitRawValue = value.unit.rawValue
            ingredient.sortOrder = value.sortOrder
            ingredient.techCard = entity
        }
        for value in card.sortedSteps {
            let step = PreparationStepEntity(context: context)
            step.id = value.id
            step.text = value.text
            step.sortOrder = value.sortOrder
            step.techCard = entity
        }
    }

    private static func map(_ entity: TechCardEntity) -> TechCard {
        let ingredients = (entity.ingredients ?? []).map { value in
            Ingredient(
                id: value.id ?? UUID(),
                name: value.name ?? "",
                amount: value.amount,
                unit: IngredientUnit(rawValue: value.unitRawValue ?? "") ?? .grams,
                sortOrder: value.sortOrder
            )
        }
        let steps = (entity.preparationSteps ?? []).map { value in
            PreparationStep(id: value.id ?? UUID(), text: value.text ?? "", sortOrder: value.sortOrder)
        }
        return TechCard(
            id: entity.id ?? UUID(),
            name: entity.name ?? "",
            category: CardCategory(rawValue: entity.categoryRawValue ?? "") ?? .kitchen,
            yieldMode: YieldMode(rawValue: entity.yieldModeRawValue ?? "") ?? .portions,
            baseYield: entity.baseYield,
            outputWeight: entity.outputWeight,
            modifiedAt: entity.modifiedAt ?? Date(),
            ingredients: ingredients,
            preparationSteps: steps
        )
    }
}
