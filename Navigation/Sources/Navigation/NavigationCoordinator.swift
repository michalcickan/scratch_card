import Foundation

@MainActor
public protocol NavigationCoordinator: Sendable {
    func push(_ path: any Configurable)
    func popLast()
    func popToRoot()
    func presentModal(_ routable: any Configurable)
    func dismissModal()
    func presentAlert(_ alertData: AlertData)
}
