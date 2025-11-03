import Foundation
import Testing

@testable import scratch_card

@MainActor
@Suite
struct TaskManagerTests {
    @Test("runs and tracks named async tasks")
    func testRunTracksAndCleansUp() async throws {
        let manager = TaskManager()
        let taskName = "testTask"
        let started = TestAtomic(false)
        let finished = TestAtomic(false)
        
        let task = manager.run(named: taskName, priority: .userInitiated) {
            started.store(true)
            try await Task.sleep(nanoseconds: 30_000_000)
            finished.store(true)
        }
        
        // Immediately after launch, isRunning should be true
        #expect(await manager.isRunning(named: taskName))
        
        // Wait for task to finish
        try await task.value
        
        // After completion, isRunning should be false
        #expect(!(await manager.isRunning(named: taskName)))
        #expect(started.load())
        #expect(finished.load())
    }
    
    @Test("cancel named task cancels and removes the task")
    func testCancelNamedTask() async throws {
        let manager = TaskManager()
        let taskName = "cancelTask"
        let wasCancelled = TestAtomic(false)
        
        let task = manager.run(named: taskName) {
            do {
                try await Task.sleep(nanoseconds: 100_000_000)
            } catch {
                if Task.isCancelled { wasCancelled.store(true) }
                throw error
            }
        }
        
        // Cancel shortly after starting
        try await Task.sleep(nanoseconds: 10_000_000)
        manager.cancel(named: taskName)
        
        // Wait for task to acknowledge cancel
        try? await task.value
        #expect(!(await manager.isRunning(named: taskName)))
        #expect(wasCancelled.load())
    }
    
    @Test("cancelAll cancels all running tasks")
    func testCancelAllTasks() async throws {
        let manager = TaskManager()
        let names = ["a", "b", "c"]
        var cancelled = [String: TestAtomic<Bool>]()
        
        for name in names {
            let flag = TestAtomic(false)
            cancelled[name] = flag
            manager.run(named: name) {
                do {
                    try await Task.sleep(nanoseconds: 100_000_000)
                } catch {
                    if Task.isCancelled { flag.store(true) }
                    throw error
                }
            }
        }
        
        // Cancel all after a short delay
        try await Task.sleep(nanoseconds: 10_000_000)
        manager.cancelAll()
        
        // Wait for all tasks to react
        try await Task.sleep(nanoseconds: 30_000_000)
        
        for name in names {
            #expect(!(await manager.isRunning(named: name)))
            #expect(cancelled[name]?.load() == true)
        }
    }
    
    @Test("runOnMain executes sync operation on MainActor")
    func testRunOnMainExecutesOnMainActor() async throws {
        let manager = TaskManager()
        let promise = TestAtomic(false)
        
        manager.runOnMain {
            // MainActor ≈ main thread for UI work; this is a safe observable check
            #expect(Thread.isMainThread)
            promise.store(true)
        }
        
        // Wait a bit for the main actor block to run
        try await Task.sleep(nanoseconds: 10_000_000)
        #expect(promise.load())
    }
}

// Helper for simple atomic-ish mutation in async contexts (test-only)
final class TestAtomic<T>: Sendable {
    private let queue = DispatchQueue(label: "TestAtomic.\(UUID().uuidString)", attributes: .concurrent)
    private var _value: T
    init(_ value: T) { self._value = value }
    
    func store(_ newValue: T) {
        queue.sync(flags: .barrier) { _value = newValue }
    }
    
    func load() -> T {
        queue.sync { _value }
    }
}

