import Foundation

extension URLRequest {
    static func json(_ baseURL: URL, endpoint: Endpoint) -> URLRequest {
        var request = URLRequest(
            url: baseURL.appendingPathComponent(endpoint.rawValue)
        )
        request.setHeaderField(.accept(.json))
        request.setHeaderField(.contentType(.json))
        return request
    }
}

// MARK: - URLRequest Helpers

fileprivate extension URLRequest {
    mutating func setHeaderField(_ field: HeaderField) {
        switch field {
        case let .accept(content):
            setValue(content.rawValue, forHTTPHeaderField: "Accept")
        case let .contentType(content):
            setValue(content.rawValue, forHTTPHeaderField: "Content-Type")
        }
    }

    mutating func setMethod(_ method: Method) {
        self.httpMethod = method.rawValue
    }
}
