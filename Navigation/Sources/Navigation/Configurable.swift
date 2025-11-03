import Foundation
import SwiftUI

public protocol Configurable: Hashable {
    func makeView(coordinator: NavigationCoordinator) -> AnyView
}

// For navigationDestination, otherwise it will complain
struct AnyConfigurable: Configurable, Identifiable {
    private let wrapped: any Configurable
    
    var id: Int {
        wrapped.hashValue
    }
    
    init(_ wrapped: any Configurable) {
        self.wrapped = wrapped
    }
    
    func makeView(coordinator: any NavigationCoordinator) -> AnyView {
        wrapped.makeView(coordinator: coordinator)
    }
    
    static func == (lhs: AnyConfigurable, rhs: AnyConfigurable) -> Bool {
        lhs.hashValue == rhs.hashValue
    }
    
    func hash(into hasher: inout Hasher) {
        wrapped.hash(into: &hasher)
    }
}
