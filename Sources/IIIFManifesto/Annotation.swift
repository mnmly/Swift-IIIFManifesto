import Foundation

/// Represents an Annotation in IIIF Presentation API
public class Annotation: ManifestResource {
    public override init(_ jsonDict: [String: Any], options: ManifestoOptions = ManifestoOptions()) {
        super.init(jsonDict, options: options)
    }

    // Convenience initializer for backward compatibility
    public convenience init(_ data: [String: Any]) {
        self.init(data, options: ManifestoOptions())
    }

    public func getBody() -> [AnnotationBody] {
        var bodies: [AnnotationBody] = []
        let body: Any? = __jsonld["body"]

        if let body = body {
            if let bodyArray = body as? [[String: Any]] {
                // body is an array
                for b in bodyArray {
                    if let items = b["items"] as? [[String: Any]] {
                        // Choice pattern: body has items array
                        for c in items {
                            bodies.append(AnnotationBody(c))
                        }
                    } else {
                        bodies.append(AnnotationBody(b))
                    }
                }
            } else if let bodyDict = body as? [String: Any] {
                // body is a single object
                if let items = bodyDict["items"] as? [[String: Any]] {
                    // Choice pattern: body has items array
                    for b in items {
                        bodies.append(AnnotationBody(b, options: options))
                    }
                } else {
                    bodies.append(AnnotationBody(bodyDict, options: options))
                }
            }
        }

        // v2: resource property (fallback)
        if bodies.isEmpty {
            if let resource = __jsonld["resource"] as? [String: Any] {
                bodies.append(AnnotationBody(resource, options: options))
            } else if let resourceArray = __jsonld["resource"] as? [[String: Any]] {
                bodies = resourceArray.map { AnnotationBody($0, options: options) }
            }
        }

        return bodies
    }

    public func getTarget() -> String? {
        // Target can be a string or an object
        if let targetString = __jsonld["target"] as? String {
            return targetString
        }
        if let targetDict = __jsonld["target"] as? [String: Any] {
            return targetDict["id"] as? String ?? targetDict["@id"] as? String
        }

        // v2: on property
        if let on = __jsonld["on"] as? String {
            return on
        }

        return nil
    }

    public func getMotivation() -> String? {
        // v3 & v2: motivation (same property name in both versions)
        if let motivation = __jsonld["motivation"] as? String {
            return motivation
        }

        return nil
    }

    // v2 Open Annotation: getOn() for backward compatibility
    public func getOn() -> String? {
        return __jsonld["on"] as? String
    }

    // v2: getResource() returns Resource-like object
    public func getResource() -> Resource {
        if let resource = __jsonld["resource"] as? [String: Any] {
            return Resource(resource, options: options)
        }
        return Resource([:], options: options)
    }

    // MARK: - Choice Pattern Support

    /// Get the raw annotation body without expanding Choice patterns
    /// Returns the body as-is, which may be a Choice-type body
    /// Use this to check for Choice patterns before expanding them
    public func getRawBody() -> AnnotationBody? {
        if let bodyDict = __jsonld["body"] as? [String: Any] {
            return AnnotationBody(bodyDict, options: options)
        }
        // v2 fallback
        if let resource = __jsonld["resource"] as? [String: Any] {
            return AnnotationBody(resource, options: options)
        }
        return nil
    }

    /// Check if this annotation has a Choice-type body
    /// Useful for detecting when multiple alternatives are available
    public func hasChoiceBody() -> Bool {
        return getRawBody()?.isChoice() ?? false
    }
}
