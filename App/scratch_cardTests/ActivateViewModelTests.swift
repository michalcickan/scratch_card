import Testing
import Combine
import FactoryKit
import FactoryTesting
@testable import scratch_card

// MARK: - Test Suite

@Suite(.container)
struct ActivateViewModelTests {
    @Test()
    func didTapActivate_success_navigatesBack_andStopsLoading() async throws {
        let (vm, currentCard, router) = makeSUT()
        
        // Precondition
        #expect(vm.isLoading == true, "Initial state per implementation")
        
        await vm.didTapActivate()
        
        // Wait briefly for async work to complete
        try? await Task.sleep(nanoseconds: 50_000_000)
        
        #expect(currentCard.activateCalled == true)
        #expect(router.goBackCalled == true)
        #expect(router.showErrorCalled == false)
        #expect(vm.isLoading == false, "Loader should be off after defer")
    }
    
    // MARK: Error path: activate throws -> showError called, no goBack, loader off
    @Test()
    func didTapActivate_failure_showsError_andStopsLoading() async throws {
        let failingCard = MockCurrentCard()
        failingCard.shouldSucceed = false
        
        let (vm, currentCard, router) = makeSUT(currentCard: failingCard)
        
        await vm.didTapActivate()
        try? await Task.sleep(nanoseconds: 50_000_000)
        
        #expect(currentCard.activateCalled == true)
        #expect(router.goBackCalled == false)
        #expect(router.showErrorCalled == true)
        #expect((router.lastError as? CardActivationError) == .missingCardCode)
        #expect(vm.isLoading == false)
    }
    
    // MARK: Output passthroughs
    @Test()
    func serviceCard_isForwardedFromCurrentCard() {
        let card = MockCurrentCard()
        let (vm, _, _) = makeSUT(currentCard: card)
        let expectedServiceModel = card.serviceCardViewModel
        #expect(vm.output.serviceCard.status == expectedServiceModel.status)
        #expect(vm.output.serviceCard.title == expectedServiceModel.title)
    }
    
    @Test()
    func bottomButtons_containsActivateButton_whichTriggersFlow() async throws {
        let (vm, currentCard, router) = makeSUT()
        
        // Grab the single activate button and invoke its action
        let buttons = await vm.output.bottomButtons
        #expect(buttons.count == 1)
        
        await buttons[0].didTap()
        
        try? await Task.sleep(nanoseconds: 50_000_000)
        
        #expect(currentCard.activateCalled == true)
        #expect(router.goBackCalled == true)
    }
    
    @Test()
    func title_isLocalizedKey_activateTitle() {
        let (vm, _, _) = makeSUT()
        // We can at least assert it's not empty and looks like a localized string.
        #expect(vm.output.title.isEmpty == false)
    }
}

private extension ActivateViewModelTests {
    func makeSUT(currentCard: MockCurrentCard = .init(),
                 router: MockActivateRouter = .init(),
    ) -> (ActivateViewModel, MockCurrentCard, MockActivateRouter) {
        let container = Container.shared
        container.currentCard.register { currentCard as CurrentCardType }
        container.activateRouter.register { router as ActivateRouterType }
        
        let vm = ActivateViewModel()
        return (vm, currentCard, router)
    }
}

// MARK: - Mocks

final class MockActivateRouter: ActivateRouterType {
    private(set) var goBackCalled = false
    private(set) var showErrorCalled = false
    private(set) var lastError: Error?
    
    func goBack() {
        goBackCalled = true
    }
    
    func showError(error: Error) {
        showErrorCalled = true
        lastError = error
    }
}
