import Elementary
import ElementaryUI

@View
struct NotFoundPage {
    let path: String
    var onNavigateHome: () -> Void

    var body: some View {
        AppCard(title: "404 - Page Not Found", subtitle: "No route matches \(path).") {
            AppButton(label: "Back to Home", variant: .primary) {
                onNavigateHome()
            }
        }
    }
}
