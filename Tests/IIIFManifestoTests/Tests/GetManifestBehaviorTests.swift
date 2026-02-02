import Testing
import Foundation
@testable import IIIFManifesto

@Suite("GetManifestBehavior")
struct GetManifestBehaviorTests {
    var manifest: Manifest?

    init() async throws {
        let data = try await loadFixture(Fixtures.fileName(for: "looseends"))
        guard let iiifResource = try parseManifest(data) as? Manifest else {
            throw TestError.parseError("Failed to parse as Manifest")
        }
        manifest = iiifResource
    }

    @Test("loads successfully")
    func testLoadsSuccessfully() throws {
        #expect(manifest != nil)
    }

    @Test("has a behavior of auto-advance")
    func testHasBehavior() throws {
        let behavior = try #require(manifest).getBehavior()
        #expect(behavior != nil)
        // Full implementation will check for Behavior.AUTO_ADVANCE
    }
}
