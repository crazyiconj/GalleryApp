//
//  GalleryViewModel.swift
//  GalleryApp
//

import Foundation

class GalleryViewModel {
    private(set) var images: [ImageItem] = []
    private var currentPage = 1
    private let limit = 20
    var isLoading = false
    private var hasMoreData = true
    
    var onImagesUpdated: (() -> Void)?
    
    init() {
        images = PersistenceService.shared.loadMetadata()
    }
    
    func loadImages(reset: Bool = false) {
        guard !isLoading, hasMoreData else { return }
        isLoading = true
        
        if reset {
            currentPage = 1
            images.removeAll()
            hasMoreData = true
        }
        
        NetworkService.shared.fetchImages(page: currentPage, limit: limit) { [weak self] result in
            guard let self = self else { return }
            self.isLoading = false
            
            switch result {
            case .success(let newImages):
                if newImages.isEmpty {
                    self.hasMoreData = false
                } else {
                    self.images.append(contentsOf: newImages)
                    self.currentPage += 1
                    PersistenceService.shared.saveMetadata(self.images)
                }
                self.onImagesUpdated?()
                
            case .failure(let error):
                print("Error fetching images: \(error.localizedDescription)")
            }
        }
    }
    
    func numberOfItems() -> Int {
        return images.count
    }
    
    func image(at index: Int) -> ImageItem {
        guard index >= 0, index < images.count else {
            // Return placeholder if out of bounds
            return ImageItem(id: UUID().uuidString,
                             url: "https://via.placeholder.com/300x300?text=No+Image")
        }
        return images[index]
    }
    
    func loadMoreIfNeeded(at index: Int) {
        if index == images.count - 5 {
            loadImages()
        }
    }
}
