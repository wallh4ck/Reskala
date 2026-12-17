import Foundation

struct ReskalaBackup: Codable {
    static let currentVersion = 2

    let schemaVersion: Int
    let exportedAt: Date
    let techCards: [TechCard]
}

enum BackupError: LocalizedError {
    case unsupportedVersion
    case invalidData

    var errorDescription: String? {
        switch self {
        case .unsupportedVersion:
            return "Эта версия резервной копии не поддерживается."
        case .invalidData:
            return "Файл содержит некорректные данные техкарт."
        }
    }
}

struct BackupService {
    static func makeBackup(cards: [TechCard]) throws -> Data {
        let backup = ReskalaBackup(
            schemaVersion: ReskalaBackup.currentVersion,
            exportedAt: Date(),
            techCards: cards
        )
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(backup)
    }

    @discardableResult
    static func restore(from data: Data, into store: TechCardStore) throws -> Int {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        print("[ReskalaImport] Парсинг JSON")
        let backup = try decoder.decode(ReskalaBackup.self, from: data)
        print("[ReskalaImport] JSON разобран: версия \(backup.schemaVersion), техкарт \(backup.techCards.count)")
        guard backup.schemaVersion == ReskalaBackup.currentVersion else {
            throw BackupError.unsupportedVersion
        }
        try validate(backup)
        print("[ReskalaImport] Данные валидны, заменяем базу")
        try store.replaceAll(with: backup.techCards)
        print("[ReskalaImport] CoreData сохранила импортированную базу")
        return backup.techCards.count
    }

    private static func validate(_ backup: ReskalaBackup) throws {
        var cardIDs = Set<UUID>()
        var ingredientIDs = Set<UUID>()
        var stepIDs = Set<UUID>()
        for card in backup.techCards {
            guard cardIDs.insert(card.id).inserted,
                  !card.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                  card.baseYield > 0,
                  card.outputWeight >= 0,
                  card.outputWeight.isFinite else { throw BackupError.invalidData }
            for ingredient in card.ingredients {
                guard ingredientIDs.insert(ingredient.id).inserted,
                      !ingredient.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                      ingredient.amount > 0,
                      ingredient.amount.isFinite else { throw BackupError.invalidData }
            }
            for step in card.preparationSteps {
                guard stepIDs.insert(step.id).inserted,
                      !step.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                    throw BackupError.invalidData
                }
            }
        }
    }
}
