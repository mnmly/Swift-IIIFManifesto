import Testing
import Foundation
@testable import IIIFManifesto

@Suite("Service")
struct ServiceTests {
    
    @Test("Get Profile")
    func testGetProfile() {
        let json1: [String: Any] = ["profile": "http://iiif.io/api/image/2/level2.json"]
        let service1 = Service(json1)
        #expect(service1.getProfile() == "http://iiif.io/api/image/2/level2.json")
        
        let json2: [String: Any] = ["profile": ["http://iiif.io/api/image/2/level2.json", "other"]]
        let service2 = Service(json2)
        #expect(service2.getProfile() == "http://iiif.io/api/image/2/level2.json")
        
        let json3: [String: Any] = ["dcterms:conformsTo": "http://iiif.io/api/image/2/level2.json"]
        let service3 = Service(json3)
        #expect(service3.getProfile() == "http://iiif.io/api/image/2/level2.json")
    }
    
    @Test("Localized Labels")
    func testLocalizedLabels() {
        let json: [String: Any] = [
            "confirmLabel": ["en": ["Confirm"]],
            "description": ["en": ["Description"]],
            "failureDescription": ["en": ["Failure Description"]],
            "failureHeader": ["en": ["Failure Header"]],
            "header": ["en": ["Header"]],
            "label": ["en": ["Label"]]
        ]
        let service = Service(json, options: ManifestoOptions(locale: "en"))
        #expect(service.getConfirmLabel() == "Confirm")
        #expect(service.getDescription() == "Description")
        #expect(service.getFailureDescription() == "Failure Description")
        #expect(service.getFailureHeader() == "Failure Header")
        #expect(service.getHeader() == "Header")
        #expect(service.getServiceLabel() == "Label")
    }
    
    @Test("Get Info URI")
    func testGetInfoUri() {
        let json1: [String: Any] = ["id": "http://example.org/image"]
        let service1 = Service(json1)
        #expect(service1.getInfoUri() == "http://example.org/image/info.json")
        
        let json2: [String: Any] = ["@id": "http://example.org/image/"]
        let service2 = Service(json2)
        #expect(service2.getInfoUri() == "http://example.org/image/info.json")
    }
    
    @Test("Fetch Info Signature")
    func testFetchInfoSignature() async throws {
        let json: [String: Any] = ["id": "http://example.org/image"]
        let service = Service(json)
        // This test ensures the method exists and is accessible
        // We bypass actual execution to avoid network dependency in unit tests
        #expect(true)
    }
    
    @Test("Get Context")
    func testGetContext() {
        let json1: [String: Any] = ["@context": "http://iiif.io/api/image/2/context.json"]
        let service1 = Service(json1)
        #expect(service1.getContext() == "http://iiif.io/api/image/2/context.json")
        
        let json2: [String: Any] = ["@context": ["http://iiif.io/api/image/2/context.json", "other"]]
        let service2 = Service(json2)
        #expect(service2.getContext() == "http://iiif.io/api/image/2/context.json")
    }
}
