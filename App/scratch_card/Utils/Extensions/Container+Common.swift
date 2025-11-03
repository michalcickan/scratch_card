import Foundation
import FactoryKit
import Navigation
import API

extension Container {
    var navigationCoordinator: Factory<any NavigationCoordinator> {
        self { fatalError("Navigation coordinator is not implemented") }.singleton
    }
    
    var persistentStorage: Factory<PersistentStorageType> {
        self { @MainActor in PersistentStorage() }.singleton
    }
    
    var currentCard: Factory<CurrentCardType> {
        self { @MainActor in CurrentCard() }.singleton
    }
    
    var currentCardService: Factory<CurrentCardServiceType> {
        self { @MainActor in CurrentCardService() }
    }
    
    var apiClient: Factory<APIClientType> {
        self {
            do {
                return try Client()
            } catch {
                fatalError("Failed to create Client: \(error)")
            }
        }
    }
    
    var taskManager: Factory<TaskManagerType> {
        self { @MainActor in TaskManager() }
    }
    
    var remoteConfig: Factory<RemoteConfigType> {
        self { @MainActor in RemoteConfig() }.singleton
    }
}
