import ElementaryUI

@Reactive
final class ExampleService {
    var items: [ExampleItem] = [
        ExampleItem(
            id: "1", title: "Configure .env and Tailwind v4", category: "Setup", completed: true),
        ExampleItem(
            id: "2", title: "Build declarative ElementaryUI views", category: "UI", completed: false
        ),
    ]
    var isSyncing: Bool = false
    var apiErrorMessage: String?

    private let api: ExampleApi

    init(api: ExampleApi = ExampleApi()) {
        self.api = api
    }

    func addItem(from request: CreateExampleRequest) {
        let nextId = String(items.count + 1)
        let newItem = ExampleItem(
            id: nextId,
            title: request.title,
            category: request.category,
            completed: false
        )
        items.insert(newItem, at: 0)
    }

    func toggleCompleted(id: String) {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        items[index].completed.toggle()
    }

    func syncFromApi() async {
        isSyncing = true
        apiErrorMessage = nil
        defer { isSyncing = false }

        do {
            let remoteItems = try await api.fetchItems()
            items = remoteItems
        } catch {
            apiErrorMessage = error.userMessage
        }
    }
}
