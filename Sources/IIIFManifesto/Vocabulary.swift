import Foundation

/// IIIF Vocabulary constants
public struct ServiceProfile {
    public static let IMAGE_0_COMPLIANCE_LEVEL_0 = "http://library.stanford.edu/iiif/image-api/1.1/conformance.html#level0"
    public static let IMAGE_0_COMPLIANCE_LEVEL_1 = "http://library.stanford.edu/iiif/image-api/1.1/conformance.html#level1"
    public static let IMAGE_0_COMPLIANCE_LEVEL_2 = "http://library.stanford.edu/iiif/image-api/1.1/conformance.html#level2"
    
    public static let IMAGE_1_COMPLIANCE_LEVEL_0 = "http://iiif.io/api/image/1/conformance.html#level0"
    public static let IMAGE_1_COMPLIANCE_LEVEL_1 = "http://iiif.io/api/image/1/conformance.html#level1"
    public static let IMAGE_1_COMPLIANCE_LEVEL_2 = "http://iiif.io/api/image/1/conformance.html#level2"
    
    public static let IMAGE_0_CONFORMANCE_LEVEL_0 = "http://library.stanford.edu/iiif/image-api/1.1/conformance.html#level0"
    public static let IMAGE_0_CONFORMANCE_LEVEL_1 = "http://library.stanford.edu/iiif/image-api/1.1/conformance.html#level1"
    public static let IMAGE_0_CONFORMANCE_LEVEL_2 = "http://library.stanford.edu/iiif/image-api/1.1/conformance.html#level2"
    
    public static let IMAGE_1_CONFORMANCE_LEVEL_0 = "http://iiif.io/api/image/1/conformance.html#level0"
    public static let IMAGE_1_CONFORMANCE_LEVEL_1 = "http://iiif.io/api/image/1/conformance.html#level1"
    public static let IMAGE_1_CONFORMANCE_LEVEL_2 = "http://iiif.io/api/image/1/conformance.html#level2"
    
    public static let IMAGE_1_LEVEL_0 = "http://iiif.io/api/image/1/level0.json"
    public static let IMAGE_1_LEVEL_1 = "http://iiif.io/api/image/1/level1.json"
    public static let IMAGE_1_LEVEL_2 = "http://iiif.io/api/image/1/level2.json"
    
    public static let IMAGE_1_PROFILE_LEVEL_0 = "http://iiif.io/api/image/1/profiles/level0.json"
    public static let IMAGE_1_PROFILE_LEVEL_1 = "http://iiif.io/api/image/1/profiles/level1.json"
    public static let IMAGE_1_PROFILE_LEVEL_2 = "http://iiif.io/api/image/1/profiles/level2.json"
    
    public static let IMAGE_2_LEVEL_0 = "http://iiif.io/api/image/2/level0.json"
    public static let IMAGE_2_LEVEL_1 = "http://iiif.io/api/image/2/level1.json"
    public static let IMAGE_2_LEVEL_2 = "http://iiif.io/api/image/2/level2.json"
    
    public static let IMAGE_2_PROFILE_LEVEL_0 = "http://iiif.io/api/image/2/profiles/level0.json"
    public static let IMAGE_2_PROFILE_LEVEL_1 = "http://iiif.io/api/image/2/profiles/level1.json"
    public static let IMAGE_2_PROFILE_LEVEL_2 = "http://iiif.io/api/image/2/profiles/level2.json"

    public static let IMAGE_3_LEVEL_0 = "level0"
    public static let IMAGE_3_LEVEL_1 = "level1"
    public static let IMAGE_3_LEVEL_2 = "level2"
    
    public static let AUTH_1_TOKEN = "http://iiif.io/api/auth/1/token"
    public static let AUTH_0_LOGIN = "http://iiif.io/api/auth/0/login"
    public static let UI_EXTENSIONS = "http://universalviewer.io/ui-extensions-profile"
    public static let TRACKING_EXTENSIONS = "http://universalviewer.io/tracking-extensions-profile"
}

public struct ServiceType {
    public static let IMAGE_SERVICE_2 = "ImageService2"
    public static let IMAGE_SERVICE_3 = "ImageService3"
}

public enum ViewingDirection: String {
    case leftToRight = "left-to-right"
    case rightToLeft = "right-to-left"
    case topToBottom = "top-to-bottom"
    case bottomToTop = "bottom-to-top"
}

public enum ViewingHint: String {
    case individuals = "individuals"
    case paged = "paged"
    case continuous = "continuous"
    case multiPart = "multi-part"
    case nonPaged = "non-paged"
    case top = "top"
    case facingPages = "facing-pages"
}

public enum Behavior: String {
    case autoAdvance = "auto-advance"
    case noAutoAdvance = "no-auto-advance"
    case repeatBehavior = "repeat"
    case noRepeat = "no-repeat"
    case unordered = "unordered"
    case individuals = "individuals"
    case continuous = "continuous"
    case paged = "paged"
}
