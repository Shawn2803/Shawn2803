import Foundation
import UIKit

/// Almacén privado de fotografías. Los archivos viven en Application Support/ProgressPhotos,
/// con protección de datos completa y excluidos de las copias de seguridad. Nunca salen del dispositivo.
final class PhotoStore {
    static let shared = PhotoStore()

    private let fileManager: FileManager = .default
    private let folderName: String = "ProgressPhotos"

    private init() {}

    private func directoryURL() throws -> URL {
        let base: URL = try fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        var directory: URL = base.appendingPathComponent(folderName, isDirectory: true)
        if !fileManager.fileExists(atPath: directory.path) {
            try fileManager.createDirectory(at: directory, withIntermediateDirectories: true, attributes: nil)
            var values = URLResourceValues()
            values.isExcludedFromBackup = true
            try? directory.setResourceValues(values)
        }
        return directory
    }

    private func fileURL(named name: String) -> URL? {
        // Solo se aceptan nombres simples generados por `save`, nunca rutas.
        guard !name.isEmpty, !name.contains("/"), !name.contains("..") else { return nil }
        guard let directory = try? directoryURL() else { return nil }
        return directory.appendingPathComponent(name, isDirectory: false)
    }

    /// Guarda los datos JPEG y devuelve el nombre del archivo ("<UUID>.jpg").
    func save(_ data: Data) throws -> String {
        let name: String = UUID().uuidString + ".jpg"
        let directory: URL = try directoryURL()
        let url: URL = directory.appendingPathComponent(name, isDirectory: false)
        try data.write(to: url, options: [.atomic, .completeFileProtection])
        return name
    }

    func image(named: String) -> UIImage? {
        guard let url = fileURL(named: named) else { return nil }
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    func delete(named: String) {
        guard let url = fileURL(named: named) else { return }
        try? fileManager.removeItem(at: url)
    }
}
