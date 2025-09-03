//
//  NetworkService.swift
//  GalleryApp
//
//  Created by Jay Odedara on 02/09/25.
//

import Foundation

class PersistenceService {
    static let shared = PersistenceService()
    private init() {}
    
    private var fileURL: URL {
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        return paths[0].appendingPathComponent("images.json")
    }
    
    func saveMetadata(_ items: [ImageItem]) {
        do {
            let data = try JSONEncoder().encode(items) // always saves as plain array
            try data.write(to: fileURL)
            print("Metadata saved successfully at: \(fileURL.path)")
        } catch {
            print("Failed to save metadata: \(error)")
        }
    }
    
    func loadMetadata() -> [ImageItem] {
        do {
            let data = try Data(contentsOf: fileURL)
            return try JSONDecoder().decode([ImageItem].self, from: data)
        } catch let error as NSError {
            if error.domain == NSCocoaErrorDomain && error.code == NSFileReadNoSuchFileError {
                // First launch, file doesn’t exist → return empty
                return []
            } else {
                print("Failed to load metadata: \(error)")
                return []
            }
        }
    }
}
