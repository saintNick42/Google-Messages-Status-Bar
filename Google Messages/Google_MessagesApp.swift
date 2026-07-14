import SwiftUI

@main
struct GoogleMessagesBarApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // No visible windows of our own — everything happens via the status item + panel
        Settings {
            EmptyView()
        }
    }
}
