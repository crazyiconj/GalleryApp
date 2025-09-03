//
//  NetworkService.swift
//  GalleryApp
//
//  Created by Jay Odedara on 02/09/25.
//

import Foundation
import UIKit

class ImageCacheService {
    static let shared = ImageCacheService()
    private let memoryCache = NSCache<NSString, UIImage>()
    private init() {}
    
    private var directoryURL: URL {
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        return paths[0].appendingPathComponent("SavedImages")
    }
    
    func saveImage(_ image: UIImage, withName name: String) {
        memoryCache.setObject(image, forKey: name as NSString)
        if !FileManager.default.fileExists(atPath: directoryURL.path) {
            try? FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        }
        let fileURL = directoryURL.appendingPathComponent("\(name).png")
        if let data = image.pngData() {
            try? data.write(to: fileURL)
        }
    }
    
    func loadImage(withName name: String) -> UIImage? {
        if let cached = memoryCache.object(forKey: name as NSString) {
            return cached
        }
        let fileURL = directoryURL.appendingPathComponent("\(name).png")
        if let data = try? Data(contentsOf: fileURL) {
            return UIImage(data: data)
        }
        return nil
    }
}
