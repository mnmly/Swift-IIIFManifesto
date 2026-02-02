import Testing
import Foundation
@testable import IIIFManifesto

@Suite("Metadata Tests")
struct MetadataTests {
    
    let v3Manifest: [String: Any] = [
        "type": "Manifest",
        "id": "http://example.org/v3",
        "label": ["en": ["V3 Manifest"]],
        "provider": [
            [
                "id": "http://example.org/provider",
                "type": "Agent",
                "label": ["en": ["Example Provider"]],
                "logo": [
                    [
                        "id": "http://example.org/logo.jpg",
                        "type": "Image",
                        "format": "image/jpeg"
                    ]
                ]
            ]
        ],
        "homepage": [
            [
                "id": "http://example.org/",
                "type": "Text",
                "label": ["en": ["Homepage"]]
            ]
        ],
        "related": [
            ["id": "http://example.org/related", "type": "Text"]
        ],
        "seeAlso": [
            ["id": "http://example.org/seeAlso", "type": "Dataset"]
        ]
    ]

    @Test("Test Provider Logo Resolution")
    func testProviderLogo() throws {
        let jsonData = try JSONSerialization.data(withJSONObject: v3Manifest)
        let manifest = Manifest(jsonData)
        
        #expect(manifest.getLogo() == "http://example.org/logo.jpg")
    }

    @Test("Test V3 Homepage")
    func testHomepage() throws {
        let jsonData = try JSONSerialization.data(withJSONObject: v3Manifest)
        let manifest = Manifest(jsonData)
        
        #expect(manifest.getHomepage() == "http://example.org/")
    }

    @Test("Test Related and SeeAlso")
    func testRelatedSeeAlso() throws {
        let jsonData = try JSONSerialization.data(withJSONObject: v3Manifest)
        let manifest = Manifest(jsonData)
        
        let related = manifest.getRelated() as? [[String: Any]]
        #expect(related?.first?["id"] as? String == "http://example.org/related")
        
        let seeAlso = manifest.getSeeAlso() as? [[String: Any]]
        #expect(seeAlso?.first?["id"] as? String == "http://example.org/seeAlso")
    }
}
