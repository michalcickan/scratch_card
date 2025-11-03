import Foundation
import Combine
import FactoryKit
import API

protocol CurrentCardType {
    var card: PersistentCard? { get }
    
    func activate() async throws
    func setScratched(with code: String) throws
    func reset()
}


final class CurrentCard: ObservableObject {
    @Injected(\.remoteConfig)
    private var remoteConfig: RemoteConfigType
    @Injected(\.persistentStorage)
    private var persistentStorage: PersistentStorageType
    @Injected(\.currentCardService)
    private var service: CurrentCardServiceType
    
    @Published
    private var cardPublisher: PersistentCard?
    
    init() {
        self.cardPublisher = try? persistentStorage.fetch(PersistentCard.self).last
    }
}

extension CurrentCard: CurrentCardType {
    func reset() {
        updateCardWith(status: .unscratched, and: "")
    }
    
    var card: PersistentCard? {
        cardPublisher
    }
    
    func activate() async throws {
        guard let code = card?.code else {
            throw CardActivationError.missingCardCode
        }
        let version = try await service.activateCard(code: code)
        if (!version.isBigger(than: remoteConfig.minIOSVersion)) {
            throw CardActivationError.unusupportedVersion
        }
        updateCardWith(status: .active, and: code)
    }
    
    func setScratched(with code: String) throws {
        updateCardWith(status: .scratched, and: code)
    }
}

private extension CurrentCard {
    func updateCardWith(status: PersistentStatus?, and code: String?) {
        let newCard = self.cardPublisher!
        newCard.status = status ?? newCard.status
        newCard.code = code ?? newCard.code
        
        try? persistentStorage.save(newCard)
        self.cardPublisher = newCard
    }
}
