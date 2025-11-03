import Foundation
import SwiftData
import Combine

final class PersistentStorage {
    var mainContext: ModelContext {
        AppModelContainer.shared.mainContext
    }
}

extension PersistentStorage: PersistentStorageType {
    func fetch<T>(_ type: T.Type) throws -> [T] where T : PersistentModel {
        try mainContext.fetch(FetchDescriptor<T>())
    }
    
    func save<T: PersistentModel>(_ object: T) throws {
        if object.modelContext == nil {
            mainContext.insert(object)
        }
        try mainContext.save()
    }
}

protocol PersistentStorageType {
    func save<T: PersistentModel>(_ object: T) throws
    func fetch<T: PersistentModel>(_ type: T.Type) throws -> [T]
}

struct AppModelContainer {
    static var shared: ModelContainer = {
        // Locate the app's Documents directory
        let urls = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        let documentsURL = urls[0]
        // Set the storage file name for SwiftData
        let storeURL = documentsURL.appendingPathComponent("scratch_card.sqlite")
        
        // Create the configuration with your custom URL
        let configuration = ModelConfiguration(url: storeURL)
        
        // Register the PersistentCard model with this configuration
        do {
            return try ModelContainer(
                for: PersistentCard.self,
                configurations: configuration
            )
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }()
}
