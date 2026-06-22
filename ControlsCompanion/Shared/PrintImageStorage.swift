import UIKit

enum PrintImageStorage {

    static func save(_ image: UIImage, printID: String) {
        if let data = image.jpegData(compressionQuality: 0.9) {
            try? data.write(to: imageURL(printID: printID))
        }
    }

    static func load(printID: String) -> UIImage? {
        guard let data = try? Data(contentsOf: imageURL(printID: printID)) else { return nil }
        return UIImage(data: data)
    }

    static func delete(printID: String) {
        try? FileManager.default.removeItem(at: imageURL(printID: printID))
    }

    private static func imageURL(printID: String) -> URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let folder = docs.appendingPathComponent("SavedPrints", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appendingPathComponent("\(printID).jpg")
    }
}
