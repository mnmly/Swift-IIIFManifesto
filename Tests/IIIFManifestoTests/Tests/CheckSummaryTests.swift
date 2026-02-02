import Testing
import Foundation
@testable import IIIFManifesto

@Suite("CheckSummary - pres3")
struct CheckSummaryPres3Tests {
    var manifest: IIIFResource?

    init() async throws {
        let data = try await loadFixture(Fixtures.fileName(for: "pres3"))
        manifest = try parseManifest(data)
    }

    @Test("has summary")
    func testHasSummary() throws {
        let summary = try #require(manifest).getSummary()
        // Test will fail with "not implemented" until getSummary is implemented
    }
}

@Suite("CheckSummary - anzacbulletin")
struct CheckSummaryAnzacBulletinTests {
    var manifest: IIIFResource?

    init() async throws {
        let data = try await loadFixture(Fixtures.fileName(for: "anzacbulletin"))
        manifest = try parseManifest(data)
    }

    @Test("has description fallback")
    func testHasDescription() throws {
        let summary = try #require(manifest).getSummary()
        // Test will fail with "not implemented" until getSummary is implemented
    }
}
