import Foundation
import SwiftUI
import Navigation
import FactoryKit

struct ActivateConfigurator: Configurable {
    // let code: String
    func makeView(coordinator: any NavigationCoordinator) -> AnyView {
        Container.shared.navigationCoordinator.register { coordinator }
        let viewModel = ActivateViewModel()
        return AnyView(ActivateView(viewModel: viewModel))
    }
}

extension Container {
    var activateRouter: Factory<ActivateRouterType> {
        self { @MainActor in ActivateRouter() }
    }
}
