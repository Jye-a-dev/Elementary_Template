import Foundation
import JavaScriptKit

struct HttpClient: Sendable {
    let baseURL: URL?

    init(baseURL: URL? = nil) {
        if let baseURL {
            self.baseURL = baseURL
        } else if case .success(let env) = AppEnv.current {
            self.baseURL = env.apiBaseUrl
        } else {
            self.baseURL = nil
        }
    }

    func get<T: Decodable & Sendable>(_ path: String, as type: T.Type = T.self)
        async throws(ApiError) -> T
    {
        try await request(path: path, method: "GET", body: Optional<EmptyBody>.none, as: type)
    }

    func post<Body: Encodable & Sendable, T: Decodable & Sendable>(
        _ path: String,
        body: Body,
        as type: T.Type = T.self
    ) async throws(ApiError) -> T {
        try await request(path: path, method: "POST", body: body, as: type)
    }

    private func request<Body: Encodable & Sendable, T: Decodable & Sendable>(
        path: String,
        method: String,
        body: Body?,
        as type: T.Type
    ) async throws(ApiError) -> T {
        guard let baseURL else {
            throw .invalidConfiguration
        }

        let trimmed = path.hasPrefix("/") ? String(path.dropFirst()) : path
        guard let url = URL(string: trimmed, relativeTo: baseURL)?.absoluteURL else {
            throw .invalidURL(path)
        }

        let fetchFn = JSObject.global.fetch
        guard let fetch = fetchFn.function else {
            throw .networkFailure("Global fetch API is unavailable in this runtime.")
        }

        let options = JSObject.global.Object.function?.new() ?? JSObject()
        options.method = .string(method)

        let headers = JSObject.global.Object.function?.new() ?? JSObject()
        headers["Content-Type"] = .string("application/json")
        options.headers = .object(headers)

        if let body {
            do {
                let encoded = try JSONEncoder().encode(body)
                if let jsonText = String(data: encoded, encoding: .utf8) {
                    options.body = .string(jsonText)
                }
            } catch {
                throw .networkFailure("Failed to encode request payload.")
            }
        }

        let responseValue: JSValue
        do {
            let promiseValue = fetch(url.absoluteString, options)
            guard let promise = promiseValue.object.flatMap(JSPromise.init) else {
                throw ApiError.networkFailure("fetch did not return a Promise.")
            }
            responseValue = try await promise.value
        } catch let apiError as ApiError {
            throw apiError
        } catch {
            throw .networkFailure(String(describing: error))
        }

        guard let response = responseValue.object else {
            throw .networkFailure("Invalid fetch response object.")
        }

        let ok = response.ok.boolean ?? false
        let status = Int(response.status.number ?? 0)

        guard let textPromiseValue = response.text?(),
            let textPromise = textPromiseValue.object.flatMap(JSPromise.init)
        else {
            throw .networkFailure("Response.text() is unavailable.")
        }

        let responseText: String
        do {
            let textValue = try await textPromise.value
            responseText = textValue.string ?? ""
        } catch {
            throw .networkFailure("Failed to read response body.")
        }

        guard ok else {
            throw .httpStatus(status, responseText)
        }

        guard let data = responseText.data(using: .utf8) else {
            throw .decodingFailure("Response body is not valid UTF-8.")
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw .decodingFailure(String(describing: error))
        }
    }
}

private struct EmptyBody: Encodable, Sendable {}
