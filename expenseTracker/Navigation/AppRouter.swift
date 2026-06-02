import SwiftUI
import Observation

@Observable
@MainActor
final class AppRouter {
    var path: NavigationPath = NavigationPath()

    func navigate(to expense: Expense) {
        path.append(expense)
    }

    func popToRoot() {
        path = NavigationPath()
    }
}
