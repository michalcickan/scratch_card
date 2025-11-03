import Foundation

public actor Client {
    private let baseURL: URL
    private let dataProvider: DataProvider

    public init(baseURL: String = "https://api.o2.sk",
                dataProvider: DataProvider = URLSession.shared) throws {
        guard let baseURL = URL(string: baseURL) else {
            throw NSError(domain: "Invalid url", code: 0)
        }
        self.baseURL = baseURL
        self.dataProvider = dataProvider
    }
}

extension Client {
    func get<P: Encodable, M: Decodable>(endpoint: Endpoint, query: P) async throws -> M {
        // Build base URL
        var components = URLComponents(url: baseURL.appendingPathComponent(endpoint.rawValue), resolvingAgainstBaseURL: false)

        // Encode query as dictionary
        let data = try JSONEncoder().encode(query)
        let dict = try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]

        // Convert dictionary into query items
        components?.queryItems = dict.map { key, value in
            URLQueryItem(name: key, value: "\(value)")
        }

        guard let url = components?.url else { throw URLError(.badURL) }

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "GET"

        // Execute the request
        let (responseData, _) = try await dataProvider.data(for: urlRequest)
        return try JSONDecoder().decode(M.self, from: responseData)
    }
}


