import Foundation

enum CardActivationError: LocalizedError {
    case missingCardCode
    case unusupportedVersion

    var errorDescription: String? {
        switch self {
        case .missingCardCode:
            return String(localizable: .errorMissingCardCode)
        case .unusupportedVersion:
            return String(localizable: .errorUnsupportedVersion)
        }
    }
}
