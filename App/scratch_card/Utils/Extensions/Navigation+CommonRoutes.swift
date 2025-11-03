import Foundation
import Navigation

extension NavigationCoordinator {
    func showError(_ error: Error) {
        presentAlert(
            AlertData(
                title: String(localizable: .commoneErrorTitle),
                message: error.localizedDescription,
                actions: [
                    AlertAction(
                        title: String(localized: .commonOkButton),
                        role: .cancel,
                    )
                ]
            )
        )
    }
}
