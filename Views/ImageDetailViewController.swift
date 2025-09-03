//
//  ImageDetailViewController.swift
//  GalleryApp
//
//  Created by Jay Odedara on 03/09/25.
//

import UIKit

class ImageDetailViewController: UIViewController {
    
    private let imageItem: ImageItem
    private let imageView = UIImageView()
    private var panGesture: UIPanGestureRecognizer!
    
    init(item: ImageItem) {
        self.imageItem = item
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        setupImageView()
        loadImage()
        
        // ✅ Add swipe down gesture
        panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        view.addGestureRecognizer(panGesture)
    }
    
    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        let translation = gesture.translation(in: view)
        
        switch gesture.state {
        case .changed:
            if translation.y > 0 { // only drag down
                view.transform = CGAffineTransform(translationX: 0, y: translation.y)
            }
        case .ended, .cancelled:
            if translation.y > 150 { // threshold to dismiss
                navigationController?.popViewController(animated: true)
            } else {
                // spring back if not enough
                UIView.animate(withDuration: 0.3,
                               delay: 0,
                               usingSpringWithDamping: 0.7,
                               initialSpringVelocity: 0.7,
                               options: .curveEaseOut,
                               animations: {
                    self.view.transform = .identity
                })
            }
        default:
            break
        }
    }
    
    private func setupImageView() {
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(imageView)
        
        NSLayoutConstraint.activate([
            imageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            imageView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            imageView.widthAnchor.constraint(lessThanOrEqualTo: view.widthAnchor),
            imageView.heightAnchor.constraint(lessThanOrEqualTo: view.heightAnchor)
        ])
    }
    
    private func loadImage() {
        if let cachedImage = ImageCacheService.shared.loadImage(withName: imageItem.id) {
            self.imageView.image = cachedImage
            return
        }
        
        if let url = URL(string: imageItem.url) {
            URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
                guard let self = self else { return }
                if let data = data, let image = UIImage(data: data) {
                    DispatchQueue.main.async {
                        self.imageView.image = image
                    }
                    ImageCacheService.shared.saveImage(image, withName: self.imageItem.id)
                }
            }.resume()
        }
    }
}
