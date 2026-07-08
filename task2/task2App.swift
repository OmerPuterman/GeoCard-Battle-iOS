import SwiftUI

@main
struct task2App: App {
    var body: some Scene {
        WindowGroup {
            StoryboardController()
                .ignoresSafeArea()
        }
    }
}

struct StoryboardController: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        return storyboard.instantiateInitialViewController()!
    }
    
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}
