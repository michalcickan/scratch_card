import Foundation

public struct ActivateCardParameters: Encodable, Hashable {
    public let code: String
    
    public init(code: String) {
        self.code = code
    }
}
