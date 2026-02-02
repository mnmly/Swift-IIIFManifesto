import Testing
import Foundation
@testable import IIIFManifesto

@Suite("LabelValuePair")
struct LabelValuePairTests {

    var manifest: IIIFResource?

    init() async throws {
        let data = try await loadFixture(Fixtures.fileName(for: "4"))
        manifest = try parseManifest(data)
    }

    @Test("returns an array of language values")
    func testGetValues() throws {
        let metadata = try #require(manifest?.getMetadata())
        let values = metadata[0].getValues()
        #expect(values == ["some date", "some other date"])
    }
}
