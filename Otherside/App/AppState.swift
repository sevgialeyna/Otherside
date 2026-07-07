import SwiftUI

enum AppRoute {
    case splash
    case onboarding
    case main
}

class AppState: ObservableObject {
    @Published var route: AppRoute = .splash
    @Published var hasCompletedOnboarding: Bool {
        didSet { UserDefaults.standard.set(hasCompletedOnboarding, forKey: "onboarding_done") }
    }

    init() {
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "onboarding_done")
        self.route = hasCompletedOnboarding ? .main : .splash
    }

    func completeOnboarding() {
        hasCompletedOnboarding = true
        withAnimation(.easeInOut(duration: 0.5)) {
            route = .main
        }
    }
}
