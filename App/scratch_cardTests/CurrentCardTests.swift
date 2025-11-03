import Testing
import Foundation
@testable import scratch_card
import API
import SwiftData
import FactoryTesting
import FactoryKit

// MARK: - Test Suite

@Suite(.container)
struct CurrentCardTests {

    @Test()
    func testActivateWithSupportedVersion() async throws {
        let mockStorage = MockPersistentStorage()
        let initialCard = PersistentCard(status: .unscratched, code: "1234")
        mockStorage.fetchedCards = [initialCard]
        
        let mockService = MockCurrentCardService()
        mockService.versionToReturn = Version(ios: "6.2.0") // Supported

        // Inject mocks
        let container = Container.shared
        container.persistentStorage.register { mockStorage }
        container.currentCardService.register { mockService }
        container.remoteConfig.register { MockRemoteConfig() }
        
        let currentCard = await CurrentCard()
        try await currentCard.activate()
        
        #expect(currentCard.card?.status == .active)
        #expect(currentCard.card?.code == "1234")
        #expect(mockService.activateCardCalledWith == "1234")
        #expect(mockStorage.savedCard?.status == .active)
        #expect(mockStorage.savedCard?.code == "1234")
    }

    @Test()
    func testActivateWithUnsupportedVersion() async throws {
        let mockStorage = MockPersistentStorage()
        let initialCard = PersistentCard(status: .unscratched, code: "1234")
        mockStorage.fetchedCards = [initialCard]
        
        let mockService = MockCurrentCardService()
        mockService.versionToReturn = Version(ios: "6.0.0") // Not supported

        let container = Container.shared
        container.persistentStorage.register { mockStorage }
        container.currentCardService.register { mockService }
        
        let currentCard = await CurrentCard()
        
        do {
            try await currentCard.activate()
            #expect(Bool(false), "Should throw unusupportedVersion")
        } catch let error as CardActivationError {
            #expect(error == .unusupportedVersion)
            #expect(currentCard.card?.status == .unscratched)
            #expect(mockStorage.savedCard?.status == nil)
        }
    }

    @Test()
    func testActivateWithMissingCardCode() async throws {
        let mockStorage = MockPersistentStorage()
        let initialCard = PersistentCard(status: .unscratched, code: nil)
        mockStorage.fetchedCards = [initialCard]
        
        let mockService = MockCurrentCardService()
        let container = Container.shared
        container.persistentStorage.register { mockStorage }
        container.currentCardService.register { mockService }
        
        let currentCard = await CurrentCard()
        
        do {
            try await currentCard.activate()
            #expect(Bool(false), "Should throw missingCardCode")
        } catch let error as CardActivationError {
            #expect(error == .missingCardCode)
            #expect(currentCard.card?.status == .unscratched)
            #expect(mockStorage.savedCard == nil)
        }
    }

    @Test()
    func testSetScratched() async throws {
        let mockStorage = MockPersistentStorage()
        let initialCard = PersistentCard(status: .unscratched, code: nil)
        mockStorage.fetchedCards = [initialCard]

        let container = Container.shared
        container.persistentStorage.register { mockStorage }
        let currentCard = await CurrentCard()
        
        try await currentCard.setScratched(with: "abcd")
        
        #expect(currentCard.card?.status == .scratched)
        #expect(currentCard.card?.code == "abcd")
        #expect(mockStorage.savedCard?.status == .scratched)
        #expect(mockStorage.savedCard?.code == "abcd")
    }

    @Test()
    func testReset() async throws {
        let mockStorage = MockPersistentStorage()
        let initialCard = PersistentCard(status: .active, code: "orig")
        mockStorage.fetchedCards = [initialCard]
        
        let container = Container.shared
        container.persistentStorage.register { mockStorage }
        let currentCard = await CurrentCard()
        
        await currentCard.reset()
        
        #expect(currentCard.card?.status == .unscratched)
        #expect(currentCard.card?.code == "")
        #expect(mockStorage.savedCard?.status == .unscratched)
        #expect(mockStorage.savedCard?.code == "")
    }
}

// MARK: - MOCKS

final class MockPersistentStorage: PersistentStorageType {
    var savedCard: PersistentCard?
    var fetchedCards: [PersistentCard] = []
    
    func save<T>(_ object: T) throws where T : PersistentModel {
        savedCard = object as? PersistentCard
    }
    
    func fetch<T>(_ type: T.Type) throws -> [T] where T : PersistentModel {
        return fetchedCards as! [T]
    }
}

final class MockCurrentCardService: CurrentCardServiceType {
    var versionToReturn: Version = Version(ios: "6.2.0")
    var activateCardCalledWith: String?
    
    func activateCard(code: String) async throws -> Version {
        activateCardCalledWith = code
        return versionToReturn
    }
}

final class MockRemoteConfig: RemoteConfigType {
    var minIOSVersion: String = "6.2.0"
}
