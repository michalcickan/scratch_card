import SwiftUI
import Combine

public final class AppRouter: ObservableObject, NavigationCoordinator {
    @Published var paths = NavigationPath()
    @Published var presentedModal: AnyConfigurable?
    @Published var presentedAlert: AlertData?
    
    public init() { }
    
    public func push(_ routable: any Configurable) {
        Task { self.paths.append(AnyConfigurable(routable)) }
    }
    
    public func popLast() {
        guard !self.paths.isEmpty else {
            dismissModal()
            return
        }
        Task { self.paths.removeLast() }
    }
    
    public func popToRoot() {
        Task { self.paths.removeLast(self.paths.count) }
    }
    
    public func presentModal(_ routable: any Configurable) {
        Task { presentedModal = AnyConfigurable(routable) }
    }
    
    public func dismissModal() {
        guard presentedModal != nil else { return }
        Task { presentedModal = nil }
    }
    
    public func presentAlert(_ alertData: AlertData) {
        Task { presentedAlert = alertData }
    }
}
