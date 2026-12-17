import Foundation
import Combine

struct TransferAlert: Identifiable {
    let id = UUID()
    let title: String
    let message: String
}

final class DataTransferViewModel: ObservableObject {
    @Published private(set) var jsonFiles: [URL] = []
    @Published var alert: TransferAlert?

    private let fileManager = FileManager.default
    private var documentsURL: URL {
        fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    func reload() {
        do {
            let urls = try fileManager.contentsOfDirectory(
                at: documentsURL,
                includingPropertiesForKeys: [.isRegularFileKey],
                options: [.skipsHiddenFiles]
            )
            jsonFiles = try urls.filter { url in
                guard url.pathExtension.lowercased() == "json" else { return false }
                return try url.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true
            }.sorted { $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending }
        } catch {
            jsonFiles = []
            alert = TransferAlert(title: "Ошибка", message: error.localizedDescription)
        }
    }

    func export(cards: [TechCard]) {
        do {
            let data = try BackupService.makeBackup(cards: cards)
            let url = documentsURL.appendingPathComponent("Reskala-backup.json")
            try data.write(to: url, options: .atomic)
            reload()
            alert = TransferAlert(title: "Экспорт завершён", message: "Reskala-backup.json сохранён в Files → Reskala.")
        } catch {
            alert = TransferAlert(title: "Ошибка экспорта", message: error.localizedDescription)
        }
    }

    func importFile(_ url: URL, store: TechCardStore) {
        do {
            let data = try Data(contentsOf: url)
            let count = try BackupService.restore(from: data, into: store)
            do {
                try moveToImported(url)
            } catch {
                reload()
                alert = TransferAlert(
                    title: "Импортировано \(count) техкарт",
                    message: "База обновлена, но файл не перемещён: \(error.localizedDescription)"
                )
                return
            }
            reload()
            alert = TransferAlert(title: "Импортировано \(count) техкарт", message: "Файл перемещён в папку Imported.")
        } catch {
            // Файл остаётся на месте при чтении, парсинге, валидации или ошибке CoreData.
            reload()
            alert = TransferAlert(title: "Ошибка импорта", message: error.localizedDescription)
        }
    }

    private func moveToImported(_ url: URL) throws {
        let importedURL = documentsURL.appendingPathComponent("Imported", isDirectory: true)
        try fileManager.createDirectory(at: importedURL, withIntermediateDirectories: true)
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        let baseName = url.deletingPathExtension().lastPathComponent
        let destination = importedURL.appendingPathComponent(
            "\(baseName)-\(formatter.string(from: Date())).json"
        )
        try fileManager.moveItem(at: url, to: destination)
    }
}
