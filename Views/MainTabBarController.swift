//
//  MainTabBarController.swift
//  GalleryApp
//
//  Created by Jay Odedara on 02/09/25.
//

import UIKit
import GoogleSignIn

class MainTabBarController: UITabBarController {
    
    private let headerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let welcomeLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 22, weight: .bold)
        label.textColor = .label
        label.textAlignment = .left
        label.text = "Welcome 👋"
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textColor = .secondaryLabel
        label.textAlignment = .left
        label.text = "Explore your gallery below"
        return label
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupTabs()
        setupHeader()
        loadUserInfo()
        styleTabBar()
    }
    
    private func setupTabs() {
        // Gallery
        let galleryVC = GalleryViewController()
        let galleryNav = UINavigationController(rootViewController: galleryVC)
        galleryNav.tabBarItem = UITabBarItem(title: "Gallery",
                                             image: UIImage(systemName: "photo.on.rectangle"),
                                             selectedImage: UIImage(systemName: "photo.on.rectangle.fill"))
        
        // Profile
        let profileVC = ProfileViewController()
        let profileNav = UINavigationController(rootViewController: profileVC)
        profileNav.tabBarItem = UITabBarItem(title: "Profile",
                                             image: UIImage(systemName: "person.circle"),
                                             selectedImage: UIImage(systemName: "person.circle.fill"))
        
        viewControllers = [galleryNav, profileNav]
        
        // Load dynamic profile image
        if let user = GIDSignIn.sharedInstance.currentUser,
           let imageURL = user.profile?.imageURL(withDimension: 100) {
            DispatchQueue.global().async {
                if let data = try? Data(contentsOf: imageURL),
                   let image = UIImage(data: data) {
                    
                    let circularImage = self.makeCircularImage(image, size: CGSize(width: 30, height: 30))
                    
                    DispatchQueue.main.async {
                        let profileImage = circularImage.withRenderingMode(.alwaysOriginal)
                        profileNav.tabBarItem.image = profileImage
                        profileNav.tabBarItem.selectedImage = profileImage
                    }
                }
            }
        }
    }
    
    private func setupHeader() {
        view.addSubview(headerView)
        headerView.addSubview(welcomeLabel)
        headerView.addSubview(subtitleLabel)
        
        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            headerView.heightAnchor.constraint(equalToConstant: 60),
            
            welcomeLabel.topAnchor.constraint(equalTo: headerView.topAnchor),
            welcomeLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor),
            welcomeLabel.trailingAnchor.constraint(equalTo: headerView.trailingAnchor),
            
            subtitleLabel.topAnchor.constraint(equalTo: welcomeLabel.bottomAnchor, constant: 4),
            subtitleLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: headerView.trailingAnchor),
            subtitleLabel.bottomAnchor.constraint(equalTo: headerView.bottomAnchor)
        ])
    }
    
    private func loadUserInfo() {
        if let user = GIDSignIn.sharedInstance.currentUser {
            welcomeLabel.text = "Welcome, \(user.profile?.givenName ?? "User") 👋"
        }
    }
    
    private func styleTabBar() {
        if #available(iOS 15.0, *) {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundEffect = UIBlurEffect(style: .systemMaterial)
            appearance.stackedLayoutAppearance.selected.iconColor = .systemBlue
            appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor.systemBlue]
            
            tabBar.standardAppearance = appearance
            tabBar.scrollEdgeAppearance = appearance
        }
        
        //tabBar.layer.cornerRadius = 20
        tabBar.layer.masksToBounds = true
        tabBar.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
    }
    
    /// Helper: Convert image into circular shape
    private func makeCircularImage(_ image: UIImage, size: CGSize) -> UIImage {
        let rect = CGRect(origin: .zero, size: size)
        UIGraphicsBeginImageContextWithOptions(size, false, 0)
        UIBezierPath(ovalIn: rect).addClip()
        image.draw(in: rect)
        let result = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return result ?? image
    }
}
