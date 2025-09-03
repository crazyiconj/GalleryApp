# 📸 GalleryApp

GalleryApp is an iOS application built with **Swift** and **UIKit** that allows users to:
- Sign in with **Google Sign-In**
- Browse a paginated image gallery
- View images in detail with zoom and swipe gestures
- Cache images locally for offline access
- Manage their profile with logout support

---

## 🚀 Features

- **Google Authentication**  
  Users can securely log in using Google Sign-In SDK. Sessions are restored automatically on app relaunch.

- **Gallery**  
  - Displays images in a `UICollectionView` grid.
  - Supports **infinite scrolling** with a footer loader.
  - Optimized with prefetching for smooth scrolling.
  - Images are cached locally to reduce bandwidth usage.

- **Image Detail Viewer**  
  - Tap an image to open it in full screen.
  - Supports zooming and centering.
  - Swipe down to dismiss (like Apple Photos).
  - Hides the bottom tab bar for distraction-free viewing.

- **Profile**  
  - Displays the signed-in user’s name, email, and profile picture.
  - Provides a logout button to return to the login screen.

- **Main Tab Bar**  
  - Two main tabs: **Gallery** and **Profile**.
  - Profile tab dynamically shows the user’s profile picture as the tab icon.

---

## 🛠️ Setup Instructions

1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/GalleryApp.git
   cd GalleryApp
   ```

2. Install dependencies via **Swift Package Manager**:
   - GoogleSignIn

3. Configure **Google Sign-In**:
   - Go to the [Google Cloud Console](https://console.cloud.google.com/).
   - Create an iOS OAuth client ID.
   - Add your `GIDClientID` and reversed client ID into `Info.plist`:
     ```xml
     <key>GIDClientID</key>
     <string>YOUR_IOS_CLIENT_ID</string>
     <key>CFBundleURLTypes</key>
     <array>
       <dict>
         <key>CFBundleTypeRole</key>
         <string>Editor</string>
         <key>CFBundleURLSchemes</key>
         <array>
           <string>YOUR_REVERSED_CLIENT_ID</string>
         </array>
       </dict>
     </array>
     ```

4. Run the app on an iOS Simulator or real device:
   ```bash
   ⌘ + R
   ```

---

## ✅ Requirements

- iOS 15.0+
- Xcode 15+
- Swift 5.9+

---

## 👨‍💻 Author

Developed by **Jay Odedara** 🚀
