import UIKit

/// Stores optional garment photos outside the database.
protocol PhotoStoring: AnyObject {
    func image(for itemID: UUID) -> UIImage?
    func save(_ data: Data, for itemID: UUID)
    func delete(for itemID: UUID)
    func deleteAll()
}

/// Image files (JPEG or transparent PNG) in Application Support, with an in-memory cache.
final class FilePhotoStore: PhotoStoring {
    private let directory: URL
    private let cache = NSCache<NSUUID, UIImage>()

    init(directory: URL = URL.applicationSupportDirectory.appending(path: "Photos", directoryHint: .isDirectory)) {
        self.directory = directory
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    func image(for itemID: UUID) -> UIImage? {
        if let cached = cache.object(forKey: itemID as NSUUID) { return cached }
        guard let data = try? Data(contentsOf: url(for: itemID)), let image = UIImage(data: data) else { return nil }
        cache.setObject(image, forKey: itemID as NSUUID)
        return image
    }

    func save(_ data: Data, for itemID: UUID) {
        try? data.write(to: url(for: itemID), options: .atomic)
        cache.removeObject(forKey: itemID as NSUUID)
    }

    func delete(for itemID: UUID) {
        try? FileManager.default.removeItem(at: url(for: itemID))
        cache.removeObject(forKey: itemID as NSUUID)
    }

    func deleteAll() {
        try? FileManager.default.removeItem(at: directory)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        cache.removeAllObjects()
    }

    private func url(for itemID: UUID) -> URL { directory.appending(path: "\(itemID.uuidString).img") }
}

/// Keeps photos in memory only (previews).
final class InMemoryPhotoStore: PhotoStoring {
    private var images: [UUID: UIImage] = [:]
    func image(for itemID: UUID) -> UIImage? { images[itemID] }
    func save(_ data: Data, for itemID: UUID) { images[itemID] = UIImage(data: data) }
    func delete(for itemID: UUID) { images[itemID] = nil }
    func deleteAll() { images.removeAll() }
}
