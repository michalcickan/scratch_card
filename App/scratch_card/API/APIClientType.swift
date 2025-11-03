import Foundation
import API

protocol APIClientType {
    func activateCard(parameters: ActivateCardParameters) async throws -> Version
}

extension Client: APIClientType { }
