import Foundation

protocol RemoteConfigType {
    var minIOSVersion: String { get }
}

struct RemoteConfig: RemoteConfigType {
    var minIOSVersion: String = "6.1"
}
