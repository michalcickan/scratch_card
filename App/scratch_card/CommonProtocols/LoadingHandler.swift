import Foundation

protocol LoadingPublishable: AnyObject {
    var isLoadingPublisher: Bool { get set }
}

extension LoadingPublishable where Self: ObservableObject {
    func showLoader(_ show: Bool) {
        Task { @MainActor [weak self] in
            self?.isLoadingPublisher = show
        }
    }
}


