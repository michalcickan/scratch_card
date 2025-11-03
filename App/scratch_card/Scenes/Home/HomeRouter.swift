import Foundation
import Navigation
import FactoryKit

protocol HomeRouterType {
    func showScratch()
    func showActivate()
}

struct HomeRouter {
    @Injected(\.navigationCoordinator)
    private var coordinator: NavigationCoordinator
}

extension HomeRouter: HomeRouterType {
    func showScratch() {
        coordinator.push(ScratchConfigurator())
    }
    
    func showActivate() {
        coordinator.presentModal(ActivateConfigurator())
    }
}
