import Foundation

struct ValidationError: Error, Equatable, Sendable {
    let field: String
    let message: String
}

enum ExampleSchema {
    static let minTitleLength = 3
    static let maxTitleLength = 80

    static func validateCreateInput(title: String, category: String) -> Result<
        CreateExampleRequest, ValidationError
    > {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmedTitle.count >= minTitleLength else {
            return .failure(
                ValidationError(
                    field: "title",
                    message: "Title must be at least \(minTitleLength) characters."
                )
            )
        }
        guard trimmedTitle.count <= maxTitleLength else {
            return .failure(
                ValidationError(
                    field: "title",
                    message: "Title must not exceed \(maxTitleLength) characters."
                )
            )
        }

        let trimmedCategory = category.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedCategory = trimmedCategory.isEmpty ? "General" : trimmedCategory

        return .success(CreateExampleRequest(title: trimmedTitle, category: normalizedCategory))
    }
}
