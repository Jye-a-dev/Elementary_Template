import ElementaryUI

@Reactive
final class AppStore {
    var appTitle: String = "Elementary + SwiftWasm"
    var activeRoute: AppRoute = .home
    var statusBanner: String?

    func navigate(to route: AppRoute) {
        activeRoute = route
    }

    func setStatus(_ message: String?) {
        statusBanner = message
    }
}
