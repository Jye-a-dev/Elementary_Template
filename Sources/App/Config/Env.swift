import Foundation

enum EnvValidationError: Error, Sendable {
    case invalidAppUrl(String)
    case invalidApiBaseUrl(String)
    case invalidPort(Int)
}

enum EnvironmentKind: String, Sendable {
    case development
    case staging
    case production

    init(raw: String) {
        self = EnvironmentKind(rawValue: raw.lowercased()) ?? .development
    }
}

struct AppEnv: Sendable {
    let port: Int
    let appEnv: EnvironmentKind
    let appUrl: URL
    let apiBaseUrl: URL

    static let current: Result<AppEnv, EnvValidationError> = validate()

    static func validate() -> Result<AppEnv, EnvValidationError> {
        guard (1...65535).contains(GeneratedEnv.port) else {
            return .failure(.invalidPort(GeneratedEnv.port))
        }
        guard let appUrl = URL(string: GeneratedEnv.appUrl), appUrl.scheme != nil else {
            return .failure(.invalidAppUrl(GeneratedEnv.appUrl))
        }
        guard let apiBaseUrl = URL(string: GeneratedEnv.apiBaseUrl), apiBaseUrl.scheme != nil else {
            return .failure(.invalidApiBaseUrl(GeneratedEnv.apiBaseUrl))
        }

        return .success(
            AppEnv(
                port: GeneratedEnv.port,
                appEnv: EnvironmentKind(raw: GeneratedEnv.appEnv),
                appUrl: appUrl,
                apiBaseUrl: apiBaseUrl
            )
        )
    }
}
