struct ExampleApi: Sendable {
    private let client: HttpClient

    init(client: HttpClient = HttpClient()) {
        self.client = client
    }

    func fetchItems() async throws(ApiError) -> [ExampleItem] {
        let response: ApiResponse<[ExampleItem]> = try await client.get("/examples")
        return response.data
    }

    func createItem(_ payload: CreateExampleRequest) async throws(ApiError) -> ExampleItem {
        let response: ApiResponse<ExampleItem> = try await client.post("/examples", body: payload)
        return response.data
    }
}
