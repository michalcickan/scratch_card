import Foundation
import Testing
@testable import YourAppModuleName // Replace with your actual module name

final class MockRouter: ActivateRouterType {
    var didGoBack = false
    var didShowError: Error?
    func showError(error: any Error) {
        didShowError = error
    }
    func goBack() {
        didGoBack = true
    }
}

final class MockCurrentCard: CurrentCardType {
    var card: PersistentCard?
    var activateCalled = false
    var activateShouldThrow: Error?
    var serviceCardViewModelReturn: ServiceCardViewModel = .init(status: .unscratched, title: "Test Card")

    func activate() async throws {
        activateCalled = true
        if let error = activateShouldThrow {
            throw error
        }
    }
    func setScratched(with code: String) throws {}
    func reset() {}

    var serviceCardViewModel: ServiceCardViewModel {
        serviceCardViewModelReturn
    }
}

final class MockTaskManager: TaskManagerType {
    var runCalled = false
    var runOperation: AsyncOperation?
    @discardableResult
    func run(
        named name: String,
        priority: TaskPriority?,
        operation: @escaping AsyncOperation
    ) -> Task<Void, any Error> {
        runCalled = true
        runOperation = operation
        // Immediately launch for tests
        return Task {
            try await operation()
        }
    }
    func runOnMain(operation: @escaping SyncOperation) { try? operation() }
    func cancel(named name: String) {}
    func cancelAll() {}
    func isRunning(named name: String) async -> Bool { false }
}

enum DummyError: Error, Equatable {
    case test
}

@Suite("ActivateViewModel")
struct ActivateViewModelTests {
    @Test("Activating calls activate, hides loader, and goes back on success")
    func testActivateSuccess() async throws {
        let router = MockRouter()
        let currentCard = MockCurrentCard()
        let taskManager = MockTaskManager()

        let sut = ActivateViewModel(
            router: router,
            currentCard: currentCard,
            taskManager: taskManager
        )
        sut.isLoadingPublisher = false

        // Simulate didTapActivate
        sut.didTapActivate()
        // Wait for operation to complete
        try await Task.sleep(nanoseconds: 50_000_000)

        #expect(currentCard.activateCalled, "Should call activate on current card")
        #expect(router.didGoBack, "Should navigate back on success")
        #expect(!sut.isLoading, "Should hide loading after activation")
    }

    @Test("Activate shows error and hides loader if activation fails")
    func testActivateFailure() async throws {
        let router = MockRouter()
        let currentCard = MockCurrentCard()
        currentCard.activateShouldThrow = DummyError.test
        let taskManager = MockTaskManager()

        let sut = ActivateViewModel(
            router: router,
            currentCard: currentCard,
            taskManager: taskManager
        )
        sut.isLoadingPublisher = false

        sut.didTapActivate()
        try await Task.sleep(nanoseconds: 50_000_000)

        #expect(currentCard.activateCalled, "Should try to call activate")
        #expect(router.didShowError as? DummyError == .test, "Should show the thrown error")
        #expect(!sut.isLoading, "Should hide loader after failed activation")
    }

    @Test("Output properties return expected values")
    func testOutputProperties() async throws {
        let router = MockRouter()
        let currentCard = MockCurrentCard()
        let expectedVM = ServiceCardViewModel(status: .active, title: "My Card")
        currentCard.serviceCardViewModelReturn = expectedVM
        let taskManager = MockTaskManager()

        let sut = ActivateViewModel(
            router: router,
            currentCard: currentCard,
            taskManager: taskManager
        )
        sut.isLoadingPublisher = false

        let output = sut.output

        #expect(output.title == String(localizable: .activateTitle), "Title should match localized")
        #expect(output.bottomButtons.count == 1, "Should have one activate button")
        #expect(output.serviceCard.title == "My Card", "Should return service card view model")
        #expect(!output.isLoading, "Loading should match published property")
    }
}

// MARK: - Testable ActivateViewModel initializer for test injection
extension ActivateViewModel {
    convenience init(
        router: ActivateRouterType,
        currentCard: CurrentCardType,
        taskManager: TaskManagerType
    ) {
        self.init()
        self.router = router
        self.currentCard = currentCard
        self.taskManager = taskManager
    }
}
