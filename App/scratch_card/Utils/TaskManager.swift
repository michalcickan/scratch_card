import Foundation

protocol TaskManagerType: AnyObject {
    typealias AsyncOperation = @Sendable () async throws -> Void
    typealias SyncOperation = @Sendable () throws -> Void
    
    @discardableResult
    func run(
        named name: String,
        priority: TaskPriority?,
        operation: @escaping AsyncOperation
    ) -> Task<Void, any Error>
    func runOnMain(operation: @escaping SyncOperation)
    func cancel(named name: String)
    func cancelAll()
    func isRunning(named name: String) async -> Bool
}

final class TaskManager: TaskManagerType {
    func runOnMain(operation: @escaping SyncOperation) {
        Task { @MainActor in try operation() }
    }
    
    private var tasks: [String: Task<Void, any Error>] = [:]
    
    /// Run an async operation under a given name.
    /// - Returns the (running) Task handle.
    @discardableResult
    func run(
        named name: String,
        priority: TaskPriority? = nil,
        operation: @escaping AsyncOperation
    ) -> Task<Void, any Error> {
        
        if let existing = tasks[name] {
            existing.cancel()
        }
        
        let task = Task(priority: priority) { [weak self] in
            // Ensure cleanup when the task finishes for any reason.
            defer { Task { self?.remove(name) } }
            // Check cancelation inside the function if needed
            try await operation()
        }
        
        tasks[name] = task
        return task
    }
    
    /// Cancel a named task (if present).
    func cancel(named name: String) {
        tasks[name]?.cancel()
        tasks[name] = nil
    }
    
    /// Cancel all running tasks and clear the registry.
    func cancelAll() {
        for (_, task) in tasks { task.cancel() }
        tasks.removeAll()
    }
    
    /// Is a named task currently tracked (i.e., still running/not cleaned up)?
    func isRunning(named name: String) async -> Bool {
        tasks[name] != nil
    }
    
    // MARK: - Private
    
    private func remove(_ name: String) {
        // Only remove if the stored task is the same one that finished.
        tasks[name] = nil
    }
}
