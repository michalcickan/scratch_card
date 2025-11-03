import Foundation
import SwiftData

enum PersistentStatus: String, Codable, Equatable {
    case scratched
    case active
    case unscratched
}

@Model
final class PersistentCard {
    var status: PersistentStatus
    var code: String?
    
    init(status: PersistentStatus, code: String?) {
        self.status = status
        self.code = code
    }
}
