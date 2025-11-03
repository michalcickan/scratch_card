import Testing
import FactoryTesting
import FactoryKit

@testable import scratch_card
import Foundation

final class MockRouter: ScratchRouterType {
    var goBackCalled = false
    var showedError: Error?
    func showError(error: any Error) { showedError = error }
    func goBack() { goBackCalled = true }
}

@Suite(.container)
struct ScratchViewModelTests {
    @Test()
    func testDidLoadViewFetchesCode() async throws {
        let (vm, _, _, service) = makeSUT()
        await vm.input.didLoadView()
        try? await Task.sleep(nanoseconds: 50_000_000)
        #expect(service.fetchCodeCalled)
    }
    
    @Test()
    func testDidTapScratchFlow() async throws {
        let (vm, card, router, service) = makeSUT()
        let task = await vm.didTapScratch()
        try await task.value
        #expect(service.scratchCalled)
        #expect(card.setScratchedCalled)
        #expect(router.goBackCalled)
    }
    
    @Test()
    func testBottomButtons() {
        let (vm, _, _, _) = makeSUT()
        let buttons = vm.output.bottomButtons
        #expect(buttons.count == 1)
        #expect(buttons.first?.title == String(localized: .commonScratchButton))
    }
    
    @Test()
    func testServiceCard() {
        let (vm, card, _, _) = makeSUT()
        let expected = card.serviceCardViewModel
        let actual = vm.output.serviceCard
        #expect(actual.title == expected.title)
        #expect(actual.status == expected.status)
    }
    
    @Test()
    func testCancelTasksIsCalledOnDeinit() {
        var (_, _, _, _) = makeSUT()
        let mockTaskManager = MockTaskManager()
        Container.shared.taskManager.register { mockTaskManager }
        var vm: ScratchViewModel? = ScratchViewModel()
        _ = vm!.didTapScratch()
        vm = nil
        #expect(mockTaskManager.tasks.isEmpty)
    }
}

extension ScratchViewModelTests {
    private func makeSUT(service: MockScratchService = .init(),
                 router: MockScratchRouter = .init(),
                 currentCard: MockCurrentCard = .init(),
    ) -> (ScratchViewModel, MockCurrentCard, MockScratchRouter, MockScratchService) {
        let container = Container.shared
        container.currentCard.register { currentCard }
        container.scratchRouter.register { router  }
        container.scratchService.register { service }
        
        let vm = ScratchViewModel()
        return (vm, currentCard, router, service)
    }
}

fileprivate final class MockTaskManager: TaskManagerType {
    typealias NamedTask = Task<Void, Error>
    
    var tasks: [String: NamedTask] = [:]
    private let lock = NSLock()
    
    @discardableResult
    func run(named name: String,
             priority: TaskPriority? = nil,
             operation: @escaping AsyncOperation) -> Task<Void, any Error> {
        // Start the task
        let task = Task(priority: priority) {
            try await operation()
        }
        tasks[name] = task
        return task
    }
    
    func runOnMain(operation: @escaping SyncOperation) {
         Task { try operation() }
    }
    
    func cancel(named name: String) {
        lock.lock()
        let task = tasks[name]
        lock.unlock()
        task?.cancel()
    }
    
    func cancelAll() {
        lock.lock()
        let all = tasks.values
        tasks.removeAll()
        lock.unlock()
        all.forEach { $0.cancel() }
    }
    
    func isRunning(named name: String) async -> Bool {
        let running = tasks[name] != nil
        return running
    }
}

fileprivate final class MockScratchService: ScratchServiceType {
    var fetchCodeCalled = false
    var scratchCalled = false
    var fetchCodeStub: String = "MOCK-CODE"
    var scratchStub: Bool = true
    
    func fetchCode() async throws -> String {
        fetchCodeCalled = true
        return fetchCodeStub
    }
    func scratch(code: String) async throws -> Bool {
        scratchCalled = true
        return scratchStub
    }
}

fileprivate final class MockScratchRouter: ScratchRouterType {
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
