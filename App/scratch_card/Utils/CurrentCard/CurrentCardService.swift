import Foundation
import API
import FactoryKit

protocol CurrentCardServiceType {
    func activateCard(code: String) async throws -> Version
}

struct CurrentCardService: CurrentCardServiceType {
    @Injected(\.apiClient)
    var apiClient: APIClientType
    
    func activateCard(code: String) async throws -> Version {
        try await apiClient.activateCard(
            parameters: ActivateCardParameters(code: code)
        )
    }
}
