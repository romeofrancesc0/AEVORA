import ImageIO
import UIKit

/// Where cover photos are kept. Injected into the ViewModel so previews and tests can replace it.
protocol CoverImageStoring {
    /// Shrinks and saves a photo. Returns the name to use with `load` and `delete`.
    func save(imageData: Data) throws -> String
    func load(fileName: String) -> UIImage?
    func delete(fileName: String)
}

enum CoverImageError: Error {
    case unreadableImage
}

/// Keeps cover photos as JPEG files on the device. Nothing leaves the phone.
final class FileCoverImageStore: CoverImageStoring {
    /// Longest side of a saved cover, in pixels. Keeps files small even with large photos.
    private static let maxPixelSize = 1600

    private let directory: URL
    private let cache = NSCache<NSString, UIImage>()

    init(directory: URL = URL.applicationSupportDirectory.appending(path: "Covers")) {
        self.directory = directory
    }

    func save(imageData: Data) throws -> String {
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: Self.maxPixelSize,
        ]
        guard let source = CGImageSourceCreateWithData(imageData as CFData, nil),
              let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary),
              let jpeg = UIImage(cgImage: image).jpegData(compressionQuality: 0.8)
        else { throw CoverImageError.unreadableImage }

        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let fileName = UUID().uuidString + ".jpg"
        try jpeg.write(to: directory.appending(path: fileName), options: .atomic)
        return fileName
    }

    func load(fileName: String) -> UIImage? {
        if let cached = cache.object(forKey: fileName as NSString) { return cached }
        guard let image = UIImage(contentsOfFile: directory.appending(path: fileName).path) else { return nil }
        cache.setObject(image, forKey: fileName as NSString)
        return image
    }

    func delete(fileName: String) {
        cache.removeObject(forKey: fileName as NSString)
        try? FileManager.default.removeItem(at: directory.appending(path: fileName))
    }
}

/// Keeps cover photos in memory only. For previews and tests.
final class InMemoryCoverImageStore: CoverImageStoring {
    private var images: [String: UIImage] = [:]

    func save(imageData: Data) throws -> String {
        guard let image = UIImage(data: imageData) else { throw CoverImageError.unreadableImage }
        let fileName = UUID().uuidString
        images[fileName] = image
        return fileName
    }

    func load(fileName: String) -> UIImage? { images[fileName] }

    func delete(fileName: String) { images[fileName] = nil }
}
