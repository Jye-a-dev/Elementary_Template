import Foundation

struct ApiResponse<T: Decodable & Sendable>: Decodable, Sendable {
    let data: T
    let message: String?
}

enum ApiError: Error, Sendable, Equatable {
    case invalidConfiguration
    case invalidURL(String)
    case networkFailure(String)
    case httpStatus(Int, String)
    case decodingFailure(String)

    var userMessage: String {
        switch self {
        case .invalidConfiguration:
            return "Invalid API configuration in environment."
        case .invalidURL(let path):
            return "Invalid request URL: \(path)"
        case .networkFailure(let reason):
            return "Network request failed: \(reason)"
        case .httpStatus(let code, let body):
            return "HTTP \(code): \(body)"
        case .decodingFailure(let reason):
            return "Failed to decode response: \(reason)"
        }
    }
}
