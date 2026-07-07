import SwiftUI

@main
struct OthersideApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var userProfile = UserProfile()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .environmentObject(userProfile)
                .preferredColorScheme(userProfile.theme == .dark ? .dark : .light)
        }
    }
}
