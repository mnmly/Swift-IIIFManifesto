import Testing
import Foundation
@testable import IIIFManifesto

@Suite("Logo")
struct LogoTests {
    var manifest: Manifest?

    init() async throws {
        let data = try await loadFixture(Fixtures.fileName(for: "logo"))
        guard let parsedManifest = try parseManifest(data) as? Manifest else {
            throw TestError.parseError("Failed to parse as Manifest")
        }
        manifest = parsedManifest
    }

    @Test("loads successfully")
    func testLoadsSuccessfully() throws {
        #expect(manifest != nil)
    }

    @Test("has a logo")
    func testHasLogo() throws {
        let m = try #require(manifest)
        let logo = m.getLogo()
        #expect(logo == "https://www.bl.uk/images/bl_logo_100.gif")
    }
}
