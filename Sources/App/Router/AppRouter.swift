enum AppRoute: Equatable, Sendable {
    case home
    case notFound(String)

    init(path: String) {
        switch path {
        case "", "/", "/index.html":
            self = .home
        default:
            self = .notFound(path)
        }
    }

    var path: String {
        switch self {
        case .home:
            return "/"
        case .notFound(let raw):
            return raw
        }
    }
}
