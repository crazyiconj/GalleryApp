//
//  ProfileViewModel.swift
//  GalleryApp
//
//  Created by Jay Odedara on 02/09/25.
//

import Foundation

struct ProfileUser {
    let name: String
    let email: String
}

class ProfileViewModel {
    private var user: ProfileUser? = ProfileUser(
        name: "Test User",
        email: "test@example.com"
    )
    
    var name: String { user?.name ?? "Guest User" }
    var email: String { user?.email ?? "guest@example.com" }
    
    func logout() {
        print("User logged out")
    }
}
