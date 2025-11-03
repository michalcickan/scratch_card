import Foundation
import Combine
import FactoryKit

final class HomeViewModel: ObservableObject {
    @Injected(\.homeRouter)
    private var router: HomeRouterType
    @Injected(\.currentCard)
    private var currentCard: CurrentCardType
}

extension HomeViewModel: HomeViewModelInput {
    func didLoadView() {
        // Do nothing
    }
    
    func didTapReset() {
        currentCard.reset()
    }
}

private extension HomeViewModel {
    func didTapActivate() {
        router.showActivate()
    }
    
    func didTapScratch() {
        router.showScratch()
    }
}

extension HomeViewModel: HomeViewModelOutput {
    var bottomButtons: [ButtonViewModel] {
        let scratchButton = ButtonViewModel.scratchButton(didTapScratch, type: .secondary)
        guard currentCard.card?.status == .scratched else {
            return [ scratchButton ]
        }
        
        return [
            scratchButton,
            ButtonViewModel.activateButton(didTapActivate),
        ]
    }
    
    var serviceCard: ServiceCardViewModel {
        currentCard.serviceCardViewModel
    }
    
    var title: String {
        String(localized: .homeNavigationTitle)
    }
}

extension HomeViewModel: HomeViewModelType {
    var input: HomeViewModelInput { self }
    var output: any HomeViewModelOutput { self }
}
