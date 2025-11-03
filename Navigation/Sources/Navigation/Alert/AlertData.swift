import Foundation

public struct AlertAction: Identifiable {
    public enum Role { case none, cancel, destructive }
    public let id = UUID()
    public let title: String
    public let role: Role
    public let handler: (() -> Void)?
    
    public init(title: String, role: Role = .none, handler: (() -> Void)? = nil) {
        self.title = title
        self.role = role
        self.handler = handler
    }
}

public struct AlertData: Identifiable {
    public let id = UUID()
    public let title: String
    public let message: String?
    public let actions: [AlertAction]
    
    public init(title: String, message: String, actions: [AlertAction]) {
        self.title = title
        self.message = message
        self.actions = actions
    }
}
