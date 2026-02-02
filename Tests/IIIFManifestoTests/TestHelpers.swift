import Foundation
import Testing
@testable import IIIFManifesto

/// Load a fixture JSON file by name
func loadFixture(_ name: String) async throws -> Data {
    let bundle = Bundle.module
    guard let url = bundle.url(forResource: name, withExtension: "json", subdirectory: "Fixtures") else {
        throw TestError.fixtureNotFound(name)
    }
    return try Data(contentsOf: url)
}

/// Parse manifest data into an IIIFResource
func parseManifest(_ data: Data) throws -> IIIFResource {
    return try IIIFResource.parse(data)
}

/// Test-specific errors
enum TestError: Error {
    case fixtureNotFound(String)
    case parseError(String)
}
