import Foundation
import Combine
import FactoryKit

final class ActivateViewModel: ObservableObject, LoadingPublishable {
    @Injected(\.activateRouter)
    private var router: ActivateRouterType
    @Injected(\.currentCard)
    private var currentCard: CurrentCardType
    @Injected(\.taskManager)
    private var taskManager: TaskManagerType
    
    @Published
    private var codePublished: String = ""
    @Published
    var isLoadingPublisher: Bool = true
}

extension ActivateViewModel {
    private struct TaskName {
        static let activate = "activate"
    }
}

extension ActivateViewModel: ActivateViewModelInput {
    func didLoadView() {
        // do nothing
    }
    
    func didTapActivate()  {
        taskManager.run(
            named: TaskName.activate,
            priority: .userInitiated
        ) { [weak self] in
//            guard let self else { return }
            defer {
                self?.showLoader(false)
            }
            self?.showLoader(true)
            do {
                _ = try await self?.currentCard.activate()
                self?.router.goBack()
            } catch {
                self?.router.showError(error: error)
            }
        }
    }
}

extension ActivateViewModel: ActivateViewModelOutput {    
    var bottomButtons: [ButtonViewModel] {
        [
            ButtonViewModel.activateButton { [weak self] in self?.didTapActivate() }
        ]
    }
    
    var serviceCard: ServiceCardViewModel {
        currentCard.serviceCardViewModel
    }
    
    var isLoading: Bool {
        isLoadingPublisher
    }
    
    var title: String {
        String(localizable: .activateTitle)
    }
}

extension ActivateViewModel: ActivateViewModelType {
    var output: any ActivateViewModelOutput { self }
    var input: ActivateViewModelInput { self }
}
