import Foundation
import API

extension Version {
    func isBigger(than requiredVersion: String) -> Bool {
        return ios.isBigger(than: requiredVersion) != .orderedAscending
    }
}

fileprivate extension String {
    func isBigger(than comparedTo: String) -> ComparisonResult {
        let v1Components = parseIntArray
        let v2Components = comparedTo.parseIntArray
        let maxCount = max(v1Components.count, v2Components.count)

        for i in 0..<maxCount {
            let c1 = i < v1Components.count ? v1Components[i] : 0
            let c2 = i < v2Components.count ? v2Components[i] : 0
            if c1 != c2 {
                return c1 < c2 ? .orderedAscending : .orderedDescending
            }
        }
        return .orderedSame
    }
    
    var parseIntArray: [Int] {
        split(separator: ".").compactMap { Int($0) }
    }
}
