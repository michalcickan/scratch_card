import Foundation
import Navigation
import FactoryKit

protocol ActivateRouterType: ErrorHandler, Routable {
    
}

struct ActivateRouter: ActivateRouterType {
    @Injected(\.navigationCoordinator)
    private var navigationCoordinator: NavigationCoordinator
    
    func showError(error: any Error) {
        navigationCoordinator.showError(error)
    }
    
    func goBack() {
        navigationCoordinator.popLast()
    }
}
