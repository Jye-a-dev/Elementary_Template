import ElementaryUI

@View
struct RootView {
    @State private var store = AppStore()

    var body: some View {
        MainLayout(title: store.appTitle) {
            switch store.activeRoute {
            case .home:
                HomePage()
            case .notFound(let path):
                NotFoundPage(path: path) {
                    store.navigate(to: .home)
                }
            }
        }
    }
}
