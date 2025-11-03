import Foundation

public protocol DataProvider : Sendable {
    func data(for request: URLRequest) async throws -> (Data, URLResponse)
}

extension URLSession: DataProvider { }
