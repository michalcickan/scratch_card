import Foundation

protocol ScratchServiceType {
    func fetchCode() async throws -> String
    func scratch(code: String) async throws -> Bool
}

struct ScratchService: ScratchServiceType {
    func scratch(code: String) async throws -> Bool {
        try await Task.sleep(for: Duration.seconds(2))
        return true
    }
    
    func fetchCode() async throws -> String {
        return UUID().uuidString
    }
}
