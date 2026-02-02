import Foundation

/// Represents a Rendering in IIIF Presentation API
public class Rendering: ManifestResource {
    public override init(_ jsonDict: [String: Any], options: ManifestoOptions = ManifestoOptions()) {
        super.init(jsonDict, options: options)
    }

    public func getFormat() -> String? {
        return __jsonld["format"] as? String
    }
}
