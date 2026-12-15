import SwiftUI
import UIKit
import UserNotifications

final class BlinkMoveAppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        NotificationManager.shared.configure()
        return true
    }
}

@main
struct BlinkMoveApp: App {
    @UIApplicationDelegateAdaptor(BlinkMoveAppDelegate.self) private var appDelegate
    @StateObject private var viewModel = BlinkMoveViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
        }
    }
}
