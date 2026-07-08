# GeoCard Battle 🃏🌍

A location-based iOS card game developed as an interactive assignment.

## 📱 About The App
GeoCard Battle is an automated iOS card game that assigns players to the "East Side" or "West Side" based on their real-world GPS coordinates. Once the game starts, it automatically plays 10 rounds, flipping cards every 5 seconds. The player with the highest-value card wins the round, and the final score determines the ultimate winner.

## ✨ Key Features
* **Location-Based Setup:** Uses the device's GPS (CoreLocation) to determine the player's side based on a specific longitude line.
* **Automated Gameplay:** Timer-based rounds using Swift's `Timer`. Cards flip automatically with synchronized pauses.
* **Immersive Audio:** Background music and custom sound effects for card flips and winning screens using `AVFoundation`.
* **Dark Mode Support:** A fully responsive UI that adapts smoothly to system-wide Light and Dark mode settings using dynamic system colors.
* **App Lifecycle Management:** Listens to `NotificationCenter` to pause the game timer and background music when the app enters the background, and resumes them seamlessly upon return.
* **Responsive UI:** Built with Auto Layout and Stack Views to support both Portrait and Landscape orientations across different device sizes.

## 🛠 Tech Stack
* **Language:** Swift
* **UI Framework:** UIKit (Storyboard)
* **Core Frameworks:** CoreLocation, AVFoundation

video - https://drive.google.com/file/d/1TqU1C_8lbWfQpU8St7U3hvtIyVWiT45f/view?usp=sharing
