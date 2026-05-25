import UIKit

enum PhotoStorage {

    static func save(_ images: [UIImage], entryID: String) {
        delete(entryID: entryID)
        for (index, image) in images.prefix(3).enumerated() {
            if let data = image.jpegData(compressionQuality: 0.85) {
                try? data.write(to: photoURL(entryID: entryID, index: index))
            }
        }
    }

    static func load(entryID: String) -> [UIImage] {
        (0..<3).compactMap { index in
            guard let data = try? Data(contentsOf: photoURL(entryID: entryID, index: index)) else { return nil }
            return UIImage(data: data)
        }
    }

    static func delete(entryID: String) {
        (0..<3).forEach { index in
            try? FileManager.default.removeItem(at: photoURL(entryID: entryID, index: index))
        }
    }

    private static func photoURL(entryID: String, index: Int) -> URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let folder = docs.appendingPathComponent("EntryPhotos", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appendingPathComponent("\(entryID)_\(index).jpg")
    }
}
