import Foundation
@testable import scratch_card

/// Allows configuring whether activate() succeeds or throws.
final class MockCurrentCard: CurrentCardType {
    var card: scratch_card.PersistentCard?
    var activateDelay: UInt64 = 0
    var shouldSucceed = true
    
    private(set) var activateCalled = false
    private(set) var setScratchedCalled = false
    private(set) var resetCalled = false
    
    func activate() async throws -> Void {
        activateCalled = true
        if activateDelay > 0 {
            try? await Task.sleep(nanoseconds: activateDelay)
        }
        if shouldSucceed {
            return
        } else {
            throw CardActivationError.missingCardCode
        }
    }
    
    func setScratched(with code: String) throws {
        setScratchedCalled = true
    }
    
    func reset() {
        resetCalled = true
    }
}
