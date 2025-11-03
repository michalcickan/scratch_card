import Foundation

public extension Client {
    func activateCard(parameters: ActivateCardParameters) async throws -> Version {
        try await get(endpoint: Endpoint.version, query: parameters)
    }
}
