import Foundation
import Navigation
import FactoryKit

protocol ScratchRouterType: ErrorHandler, Routable {
    
}

struct ScratchRouter: ScratchRouterType {
    @Injected(\.navigationCoordinator)
    private var navigationCoordinator: NavigationCoordinator
    
    func showError(error: any Error) {
        navigationCoordinator.showError(error)
    }
    
    func goBack() {
        navigationCoordinator.popLast()
    }
}
