import Testing
import Foundation
@testable import IIIFManifesto

@Suite("Utils")
struct UtilsTests {
    
    @Test("Normalize Type")
    func testNormalizeType() {
        #expect(Utils.normalizeType("sc:Manifest") == "Manifest")
        #expect(Utils.normalizeType("Manifest") == "Manifest")
        #expect(Utils.normalizeType(nil) == nil)
    }
    
    @Test("Normalize URL")
    func testNormalizeUrl() {
        #expect(Utils.normalizeUrl("http://example.com/manifest") == "://example.com/manifest")
        #expect(Utils.normalizeUrl("https://example.com/manifest#section") == "://example.com/manifest")
    }
    
    @Test("Normalized URLs Match")
    func testNormalizedUrlsMatch() {
        #expect(Utils.normalizedUrlsMatch("http://example.com/manifest", "https://example.com/manifest#section") == true)
        #expect(Utils.normalizedUrlsMatch("http://example.com/manifest1", "https://example.com/manifest2") == false)
    }
    
    @Test("Get Media Type")
    func testGetMediaType() {
        #expect(Utils.getMediaType("image/jpeg; q=0.5") == "image/jpeg")
        #expect(Utils.getMediaType("APPLICATION/JSON") == "application/json")
    }
    
    @Test("Get Image Quality")
    func testGetImageQuality() {
        #expect(Utils.getImageQuality(ServiceProfile.IMAGE_1_LEVEL_1) == "native")
        #expect(Utils.getImageQuality(ServiceProfile.IMAGE_2_LEVEL_1) == "default")
    }
    
    @Test("Is Image Profile")
    func testIsImageProfile() {
        #expect(Utils.isImageProfile(ServiceProfile.IMAGE_2_LEVEL_2) == true)
        #expect(Utils.isImageProfile("http://example.com/not-an-image-profile") == false)
    }
    
    @Test("Is Image Service Type")
    func testIsImageServiceType() {
        #expect(Utils.isImageServiceType("ImageService2") == true)
        #expect(Utils.isImageServiceType("imageservice3") == true)
        #expect(Utils.isImageServiceType("OtherService") == false)
        #expect(Utils.isImageServiceType(nil) == false)
    }
    
    @Test("Is Level 0 Image Profile")
    func testIsLevel0ImageProfile() {
        #expect(Utils.isLevel0ImageProfile(ServiceProfile.IMAGE_2_LEVEL_0) == true)
        #expect(Utils.isLevel0ImageProfile(ServiceProfile.IMAGE_2_LEVEL_1) == false)
    }

    @Test("Get Temporal Component")
    func testGetTemporalComponent() {
        #expect(Utils.getTemporalComponent("http://example.org/canvas#t=1,100") == [1.0, 100.0])
        #expect(Utils.getTemporalComponent("http://example.org/canvas#t=1.5,100.5") == [1.5, 100.5])
        #expect(Utils.getTemporalComponent("http://example.org/canvas#t=1") == [1.0])
        #expect(Utils.getTemporalComponent("http://example.org/canvas") == nil)
    }
}
