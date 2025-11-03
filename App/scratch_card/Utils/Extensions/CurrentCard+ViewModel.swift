import Foundation

extension CurrentCardType {
    var serviceCardViewModel: ServiceCardViewModel {
        ServiceCardViewModel(
            status: card?.status ?? .unscratched,
            title: card?.status.title ?? String(localized: .commonUnscratched)
        )
    }
}

fileprivate extension PersistentStatus {
    var title: String {
        switch self {
            case .active:
            return .localizable(.commonActive)
        case .scratched:
            return .localizable(.commonScratched)
        case .unscratched:
            return .localizable(.commonUnscratched)
        }
    }
}
