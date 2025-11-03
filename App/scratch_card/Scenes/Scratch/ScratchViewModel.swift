import Foundation
import Combine
import FactoryKit

final class ScratchViewModel: ObservableObject, LoadingPublishable {
    @Injected(\.scratchRouter)
    private var router: ScratchRouterType
    @Injected(\.scratchService)
    private var service: ScratchServiceType
    @Injected(\.currentCard)
    private var currentCard: CurrentCardType
    @Injected(\.taskManager)
    private var taskManager: TaskManagerType
    
    @Published
    private var codePublisher: String = ""
    @Published
    var isLoadingPublisher: Bool = true
    
    deinit {
        taskManager.cancelAll()
    }
}

extension ScratchViewModel {
    private struct TaskName {
        static let scratch = "scratch"
        static let codeFetch = "codeFetch"
        static let loader = "loader"
    }
}

extension ScratchViewModel {
    func didTapScratch() -> Task<Void, any Error> {
        taskManager.run(
            named: TaskName.scratch,
            priority: .userInitiated
        ) { [weak self] in
            defer {
                self?.showLoader(false)
            }
            self?.showLoader(true)
            do {
                let code = ""
                let result = try await self?.service.scratch(code: code)
                guard let result, result && !Task.isCancelled else { return }
                try self?.currentCard.setScratched(with: code)
                self?.router.goBack()
            } catch {
                self?.router.showError(error: error)
            }
        }
    }
}

extension ScratchViewModel: ScratchViewModelInput {
    func didLoadView() {
        taskManager.run(
            named: TaskName.codeFetch,
            priority: .userInitiated
        ) { [weak self] in
            self?.showLoader(true)
            defer { self?.showLoader(false) }
            do {
                let result = try await self?.service.fetchCode()
                guard let result else { return }
                self?.taskManager.runOnMain {
                    self?.codePublisher = result
                }
            } catch {
                self?.router.showError(error: error)
            }
        }
    }
}

extension ScratchViewModel: ScratchViewModelOutput {
    var bottomButtons: [ButtonViewModel] {
        [
            ButtonViewModel.scratchButton { [weak self] in _ = self?.didTapScratch() }
        ]
    }
    
    var serviceCard: ServiceCardViewModel {
        currentCard.serviceCardViewModel
    }
    
    var isLoading: Bool {
        isLoadingPublisher
    }
    
    var code: String {
        codePublisher
    }
    
    var title: String {
        String(localized: .commonActive)
    }
}

extension ScratchViewModel: ScratchViewModelType {
    var output: any ScratchViewModelOutput { self }
    var input: ScratchViewModelInput { self }
}
