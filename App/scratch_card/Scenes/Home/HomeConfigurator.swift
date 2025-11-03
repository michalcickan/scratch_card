import Foundation
import FactoryKit
import SwiftUI
import Navigation

struct HomeConfigurator: Configurable {
    func makeView(coordinator: any NavigationCoordinator) -> AnyView {
        Container.shared.navigationCoordinator.register { coordinator }
        return AnyView(HomeView(viewModel: HomeViewModel()))
    }
}

extension Container {    
    var homeRouter: Factory<HomeRouterType> {
        self { @MainActor in HomeRouter() }
    }
}
