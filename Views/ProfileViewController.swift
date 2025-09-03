//
//  ProfileViewController.swift
//  GalleryApp
//
//  Created by Jay Odedara on 02/09/25.
//

import UIKit
import GoogleSignIn

class ProfileViewController: UIViewController {
    
    private let profileImageView = UIImageView()
    private let nameLabel = UILabel()
    private let emailLabel = UILabel()
    private let logoutButton = UIButton(type: .system)
    
    private let viewModel = ProfileViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupGradientBackground()
        setupUI()
        bindViewModel()
    }
    
    private func setupGradientBackground() {
        let gradient = CAGradientLayer()
        gradient.colors = [UIColor.systemPurple.cgColor, UIColor.systemIndigo.cgColor]
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        gradient.frame = view.bounds
        view.layer.insertSublayer(gradient, at: 0)
    }
    
    private func setupUI() {
        // Profile Image
        profileImageView.contentMode = .scaleAspectFill
        profileImageView.layer.cornerRadius = 60
        profileImageView.layer.borderWidth = 3
        profileImageView.layer.borderColor = UIColor.white.cgColor
        profileImageView.layer.shadowColor = UIColor.black.cgColor
        profileImageView.layer.shadowOpacity = 0.3
        profileImageView.layer.shadowRadius = 6
        profileImageView.layer.shadowOffset = CGSize(width: 0, height: 4)
        profileImageView.clipsToBounds = true
        profileImageView.alpha = 0 // fade-in animation
        profileImageView.translatesAutoresizingMaskIntoConstraints = false
        
        // Name
        nameLabel.font = .systemFont(ofSize: 24, weight: .bold)
        nameLabel.textAlignment = .center
        nameLabel.textColor = .white
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Email
        emailLabel.font = .systemFont(ofSize: 16, weight: .medium)
        emailLabel.textColor = .white.withAlphaComponent(0.8)
        emailLabel.textAlignment = .center
        emailLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Logout Button
        logoutButton.setTitle("Logout", for: .normal)
        logoutButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .bold)
        logoutButton.setTitleColor(.white, for: .normal)
        logoutButton.backgroundColor = .systemRed
        logoutButton.layer.cornerRadius = 22
        logoutButton.layer.shadowColor = UIColor.black.cgColor
        logoutButton.layer.shadowOpacity = 0.2
        logoutButton.layer.shadowRadius = 4
        logoutButton.layer.shadowOffset = CGSize(width: 0, height: 2)
        logoutButton.addTarget(self, action: #selector(logoutTapped), for: .touchUpInside)
        logoutButton.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(profileImageView)
        view.addSubview(nameLabel)
        view.addSubview(emailLabel)
        view.addSubview(logoutButton)
        
        NSLayoutConstraint.activate([
            profileImageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 60),
            profileImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            profileImageView.widthAnchor.constraint(equalToConstant: 120),
            profileImageView.heightAnchor.constraint(equalToConstant: 120),
            
            nameLabel.topAnchor.constraint(equalTo: profileImageView.bottomAnchor, constant: 24),
            nameLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            emailLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 10),
            emailLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            logoutButton.topAnchor.constraint(equalTo: emailLabel.bottomAnchor, constant: 40),
            logoutButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            logoutButton.heightAnchor.constraint(equalToConstant: 44),
            logoutButton.widthAnchor.constraint(equalToConstant: 180)
        ])
    }
    
    private func bindViewModel() {
        if let user = GIDSignIn.sharedInstance.currentUser {
            let fullName = user.profile?.name ?? "User"
            let firstName = fullName.components(separatedBy: " ").first ?? fullName
            nameLabel.text = "Hi, \(firstName) 👋"
            emailLabel.text = user.profile?.email
            
            if let imageURL = user.profile?.imageURL(withDimension: 200) {
                DispatchQueue.global().async {
                    if let data = try? Data(contentsOf: imageURL), let image = UIImage(data: data) {
                        DispatchQueue.main.async {
                            self.profileImageView.image = image
                            UIView.animate(withDuration: 0.6, delay: 0, options: .curveEaseOut) {
                                self.profileImageView.alpha = 1
                            }
                        }
                    }
                }
            } else {
                profileImageView.image = UIImage(systemName: "person.circle.fill")
                profileImageView.alpha = 1
            }
        }
    }
    
    @objc private func logoutTapped() {
        // Haptic feedback
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        
        let alert = UIAlertController(title: "Logout",
                                      message: "Are you sure you want to log out?",
                                      preferredStyle: .actionSheet)
        
        // Confirm action
        let confirmAction = UIAlertAction(title: "Logout", style: .destructive) { _ in
            GIDSignIn.sharedInstance.signOut()
            
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first {
                let loginVC = LoginViewController()
                window.rootViewController = UINavigationController(rootViewController: loginVC)
                window.makeKeyAndVisible()
            }
        }
        
        // Cancel action
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel, handler: nil)
        
        alert.addAction(confirmAction)
        alert.addAction(cancelAction)
        
        // For iPad (action sheets crash without popover source)
        if let popoverController = alert.popoverPresentationController {
            popoverController.sourceView = logoutButton
            popoverController.sourceRect = logoutButton.bounds
        }
        
        present(alert, animated: true)
    }
}
