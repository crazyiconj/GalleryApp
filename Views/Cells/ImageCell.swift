//
//  ImageCell.swift
//  GalleryApp
//

import UIKit

class ImageCell: UICollectionViewCell {
    
    private var currentTask: URLSessionDataTask?
    
    private let imageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        return iv
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.addSubview(imageView)
        imageView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            imageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor)
        ])
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        currentTask?.cancel()
        currentTask = nil
        imageView.image = nil
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(with item: ImageItem) {
        // Always reset state first
        imageView.contentMode = .scaleAspectFill
        imageView.image = UIImage(systemName: "photo") // placeholder
        
        // Cancel any old request
        currentTask?.cancel()
        currentTask = nil
        
        // Check if it's a placeholder item from API
        if item.url.contains("placeholder.com") {
            imageView.contentMode = .scaleAspectFit
            return
        }
        
        // First check cache
        if let cachedImage = ImageCacheService.shared.loadImage(withName: item.id) {
            self.imageView.image = cachedImage
            return
        }
        
        // Otherwise download
        guard let url = URL(string: item.url) else { return }
        
        currentTask = URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let self = self else { return }
            
            if let data = data, let image = UIImage(data: data) {
                let resized = image.resized(to: CGSize(width: 300, height: 300))
                DispatchQueue.main.async {
                    self.imageView.image = resized
                }
                ImageCacheService.shared.saveImage(resized, withName: item.id)
            } else {
                // keep placeholder if download fails
                DispatchQueue.main.async {
                    self.imageView.image = UIImage(systemName: "exclamationmark.triangle") // fallback error image
                    self.imageView.contentMode = .scaleAspectFit
                }
            }
        }
        currentTask?.resume()
    }
}

extension UIImage {
    func resized(to targetSize: CGSize) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        return renderer.image { _ in
            self.draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }
}
