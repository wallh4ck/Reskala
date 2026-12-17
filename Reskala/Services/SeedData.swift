import Foundation

struct SeedData {
    static func makeCards() -> [TechCard] {
        [
            make(
                name: "Сироп солёная карамель",
                category: .prep,
                yieldMode: .grams,
                yield: 500,
                outputWeight: 650,
                ingredients: [("Вода", 300, .milliliters), ("Сахар", 400, .grams)],
                steps: [
                    "Растопить сахар в сотейнике до янтарного цвета.",
                    "Тонкой струйкой влить воду, постоянно помешивая.",
                    "Добавить соль по вкусу, остудить и перелить в чистую ёмкость."
                ]
            ),
            make(
                name: "Фильтр V60",
                category: .coffee,
                yieldMode: .portions,
                yield: 1,
                outputWeight: 250,
                ingredients: [("Кофейное зерно", 18, .grams), ("Вода", 300, .milliliters)],
                steps: [
                    "Промыть фильтр и прогреть воронку.",
                    "Смолоть зерно, влить 50 мл воды и дать кофе расцвести 30 секунд.",
                    "Влить оставшуюся воду круговыми движениями и дождаться конца экстракции."
                ]
            ),
            make(
                name: "Матча латте",
                category: .coffee,
                yieldMode: .portions,
                yield: 1,
                outputWeight: 220,
                ingredients: [("Матча", 4, .grams), ("Вода", 30, .milliliters), ("Молоко", 180, .milliliters)],
                steps: ["Растереть матчу с водой до однородности.", "Добавить молоко и перемешать."]
            ),
            make(
                name: "Эспрессо",
                category: .coffee,
                yieldMode: .portions,
                yield: 1,
                outputWeight: 36,
                ingredients: [("Кофейное зерно", 18, .grams), ("Эспрессо-шот", 1, .pieces)],
                steps: ["Приготовить эспрессо из 18 г зерна.", "Подать сразу после экстракции."]
            ),
            make(
                name: "Сырники",
                category: .kitchen,
                yieldMode: .portions,
                yield: 4,
                outputWeight: 480,
                ingredients: [("Творог", 400, .grams), ("Яйцо", 1, .pieces), ("Мука", 80, .grams), ("Сахар", 40, .grams)],
                steps: ["Смешать ингредиенты до однородной массы.", "Сформировать сырники и обжарить с двух сторон."]
            )
        ]
    }

    private static func make(
        name: String,
        category: CardCategory,
        yieldMode: YieldMode,
        yield: Int,
        outputWeight: Double,
        ingredients: [(String, Double, IngredientUnit)],
        steps: [String]
    ) -> TechCard {
        TechCard(
            name: name,
            category: category,
            yieldMode: yieldMode,
            baseYield: yield,
            outputWeight: outputWeight,
            ingredients: ingredients.enumerated().map {
                Ingredient(name: $0.element.0, amount: $0.element.1, unit: $0.element.2, sortOrder: $0.offset)
            },
            preparationSteps: steps.enumerated().map {
                PreparationStep(text: $0.element, sortOrder: $0.offset)
            }
        )
    }
}
