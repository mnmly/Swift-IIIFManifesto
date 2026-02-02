import Testing
import Foundation
@testable import IIIFManifesto

@Suite("Canvas")
struct CanvasTests {
    
    @Test("Canonical Image URI - v2")
    func testGetCanonicalImageUriV2() {
        let json: [String: Any] = [
            "images": [[
                "resource": [
                    "@id": "http://example.org/image.jpg",
                    "width": 1000,
                    "height": 2000,
                    "service": [
                        "@id": "http://example.org/image",
                        "profile": "http://iiif.io/api/image/2/level2.json"
                    ]
                ]
            ]]
        ]
        let canvas = Canvas(json)
        #expect(canvas.getCanonicalImageUri() == "http://example.org/image/full/1000,/0/default.jpg")
        #expect(canvas.getCanonicalImageUri(w: 200) == "http://example.org/image/full/200,/0/default.jpg")
    }
    
    @Test("Canonical Image URI - v3")
    func testGetCanonicalImageUriV3() {
        let json: [String: Any] = [
            "items": [[
                "type": "AnnotationPage",
                "items": [[
                    "type": "Annotation",
                    "body": [
                        "id": "http://example.org/image.jpg",
                        "type": "Image",
                        "width": 1000,
                        "height": 2000,
                        "service": [[
                            "id": "http://example.org/image",
                            "type": "ImageService3",
                            "profile": "level2"
                        ]]
                    ]
                ]]
            ]]
        ]
        let canvas = Canvas(json)
        #expect(canvas.getCanonicalImageUri() == "http://example.org/image/full/1000,/0/default.jpg")
    }

    @Test("Aspect Ratio")
    func testAspectRatio() {
        let json: [String: Any] = [
            "width": 1000,
            "height": 500
        ]
        let canvas = Canvas(json)
        #expect(canvas.aspectRatio == 2.0)
    }
}
