import Foundation
import CoreData

@objc(TechCardEntity)
final class TechCardEntity: NSManagedObject {
    @NSManaged var id: UUID?
    @NSManaged var name: String?
    @NSManaged var categoryRawValue: String?
    @NSManaged var yieldModeRawValue: String?
    @NSManaged var baseYield: Int
    @NSManaged var outputWeight: Double
    @NSManaged var modifiedAt: Date?
    @NSManaged var ingredients: Set<IngredientEntity>?
    @NSManaged var preparationSteps: Set<PreparationStepEntity>?
}

@objc(IngredientEntity)
final class IngredientEntity: NSManagedObject {
    @NSManaged var id: UUID?
    @NSManaged var name: String?
    @NSManaged var amount: Double
    @NSManaged var unitRawValue: String?
    @NSManaged var sortOrder: Int
    @NSManaged var techCard: TechCardEntity?
}

@objc(PreparationStepEntity)
final class PreparationStepEntity: NSManagedObject {
    @NSManaged var id: UUID?
    @NSManaged var text: String?
    @NSManaged var sortOrder: Int
    @NSManaged var techCard: TechCardEntity?
}

final class CoreDataStack {
    let container: NSPersistentContainer

    init() {
        container = NSPersistentContainer(name: "Reskala", managedObjectModel: CoreDataStack.makeModel())
    }

    func load(completion: @escaping (Error?) -> Void) {
        container.loadPersistentStores { description, error in
            guard let error = error else {
                completion(nil)
                return
            }
            // Пользовательских данных нет: при несовместимой схеме хранилище пересоздаётся.
            if let url = description.url {
                try? self.container.persistentStoreCoordinator.destroyPersistentStore(
                    at: url,
                    ofType: NSSQLiteStoreType,
                    options: nil
                )
            }
            self.container.loadPersistentStores { _, secondError in
                completion(secondError ?? error)
            }
        }
    }

    private static func makeModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()
        let card = NSEntityDescription()
        let ingredient = NSEntityDescription()
        let step = NSEntityDescription()
        card.name = "TechCardEntity"
        ingredient.name = "IngredientEntity"
        step.name = "PreparationStepEntity"
        card.managedObjectClassName = NSStringFromClass(TechCardEntity.self)
        ingredient.managedObjectClassName = NSStringFromClass(IngredientEntity.self)
        step.managedObjectClassName = NSStringFromClass(PreparationStepEntity.self)

        func attribute(_ name: String, _ type: NSAttributeType, optional: Bool = false) -> NSAttributeDescription {
            let value = NSAttributeDescription()
            value.name = name
            value.attributeType = type
            value.isOptional = optional
            return value
        }

        card.properties = [
            attribute("id", .UUIDAttributeType),
            attribute("name", .stringAttributeType),
            attribute("categoryRawValue", .stringAttributeType),
            attribute("yieldModeRawValue", .stringAttributeType),
            attribute("baseYield", .integer64AttributeType),
            attribute("outputWeight", .doubleAttributeType),
            attribute("modifiedAt", .dateAttributeType)
        ]
        ingredient.properties = [
            attribute("id", .UUIDAttributeType),
            attribute("name", .stringAttributeType),
            attribute("amount", .doubleAttributeType),
            attribute("unitRawValue", .stringAttributeType),
            attribute("sortOrder", .integer64AttributeType)
        ]
        step.properties = [
            attribute("id", .UUIDAttributeType),
            attribute("text", .stringAttributeType),
            attribute("sortOrder", .integer64AttributeType)
        ]

        let cardIngredients = NSRelationshipDescription()
        cardIngredients.name = "ingredients"
        cardIngredients.destinationEntity = ingredient
        cardIngredients.minCount = 0
        cardIngredients.maxCount = 0
        cardIngredients.isOptional = true
        cardIngredients.deleteRule = .cascadeDeleteRule

        let ingredientCard = NSRelationshipDescription()
        ingredientCard.name = "techCard"
        ingredientCard.destinationEntity = card
        ingredientCard.minCount = 1
        ingredientCard.maxCount = 1
        ingredientCard.isOptional = false
        ingredientCard.deleteRule = .nullifyDeleteRule
        cardIngredients.inverseRelationship = ingredientCard
        ingredientCard.inverseRelationship = cardIngredients

        let cardSteps = NSRelationshipDescription()
        cardSteps.name = "preparationSteps"
        cardSteps.destinationEntity = step
        cardSteps.minCount = 0
        cardSteps.maxCount = 0
        cardSteps.isOptional = true
        cardSteps.deleteRule = .cascadeDeleteRule

        let stepCard = NSRelationshipDescription()
        stepCard.name = "techCard"
        stepCard.destinationEntity = card
        stepCard.minCount = 1
        stepCard.maxCount = 1
        stepCard.isOptional = false
        stepCard.deleteRule = .nullifyDeleteRule
        cardSteps.inverseRelationship = stepCard
        stepCard.inverseRelationship = cardSteps

        card.properties.append(contentsOf: [cardIngredients, cardSteps])
        ingredient.properties.append(ingredientCard)
        step.properties.append(stepCard)
        model.entities = [card, ingredient, step]
        return model
    }
}
