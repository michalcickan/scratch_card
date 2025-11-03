import Foundation
import SwiftUI
import Navigation
import FactoryKit

struct ScratchConfigurator: Configurable {
    // let code: String
    func makeView(coordinator: any NavigationCoordinator) -> AnyView {
        Container.shared.navigationCoordinator.register { coordinator }
        let viewModel = ScratchViewModel()
        return AnyView(ScratchView(viewModel: viewModel))
    }
}

extension Container {
    var scratchRouter: Factory<ScratchRouterType> {
        self { @MainActor in ScratchRouter() }
    }
    
    var scratchService: Factory<ScratchServiceType> {
        self { @MainActor in ScratchService() }
    }
}
