import Foundation

/// Represents an Annotation Body in IIIF Presentation API
public class AnnotationBody: ManifestResource {
    public override var id: String? {
        // Direct id/@id
        if let directId = getId() {
            return directId
        }

        // Choice pattern: return first item's id
        if let type = __jsonld["type"] as? String, type == "Choice",
           let items = __jsonld["items"] as? [[String: Any]],
           let firstItem = items.first {
            return firstItem["id"] as? String ?? firstItem["@id"] as? String
        }

        return nil
    }

    public override init(_ jsonDict: [String: Any], options: ManifestoOptions = ManifestoOptions()) {
        super.init(jsonDict, options: options)
    }

    // Convenience initializer for backward compatibility
    public convenience init(_ data: [String: Any]) {
        self.init(data, options: ManifestoOptions())
    }

    // getLabel() is inherited from ManifestResource

    public override func getDefaultLabel() -> String? {
        return getLabel()?.getValue()
    }

    public func getFormat() -> String? {
        return __jsonld["format"] as? String
    }

    public func getType() -> String? {
        if let type = __jsonld["type"] as? String ?? __jsonld["@type"] as? String {
            return Utils.normalizeType(type)
        }
        return nil
    }

    public func getWidth() -> Int? {
        return __jsonld["width"] as? Int
    }

    public func getHeight() -> Int? {
        return __jsonld["height"] as? Int
    }

    // getId() is inherited from IIIFResource

    public func getValue() -> String? {
        return __jsonld["value"] as? String
    }

    public func getLanguage() -> String? {
        return __jsonld["language"] as? String
    }

    // MARK: - Choice Pattern Support

    /// Check if this body represents a Choice (IIIF v2 oa:Choice or v3 Choice)
    public func isChoice() -> Bool {
        guard let type = __jsonld["type"] as? String ?? __jsonld["@type"] as? String else {
            return false
        }
        return type == "Choice" || type == "oa:Choice"
    }

    /// Get all choice items if this is a Choice body
    /// Returns empty array if not a Choice
    /// For Choice bodies, the first item is marked as preferred
    public func getChoiceItems() -> [AnnotationBody] {
        // v3 Choice pattern: { type: "Choice", items: [...] }
        if let items = __jsonld["items"] as? [[String: Any]] {
            return items.enumerated().map { index, item in
                var mutableItem = item
                // Mark first item as preferred (IIIF spec convention)
                mutableItem["_preferred"] = (index == 0)
                return AnnotationBody(mutableItem, options: options)
            }
        }

        // v2 oa:Choice pattern: { @type: "oa:Choice", default: {...}, item: [...] }
        if let defaultItem = __jsonld["default"] as? [String: Any] {
            var preferred = defaultItem
            preferred["_preferred"] = true
            var choices = [AnnotationBody(preferred, options: options)]

            // "item" can be a single object or array
            if let item = __jsonld["item"] as? [String: Any] {
                choices.append(AnnotationBody(item, options: options))
            } else if let itemArray = __jsonld["item"] as? [[String: Any]] {
                choices.append(contentsOf: itemArray.map { AnnotationBody($0, options: options) })
            }

            return choices
        }

        return []
    }

    /// Get the preferred/default choice item
    /// For v2 oa:Choice, returns the "default" item
    /// For v3 Choice, returns the first item in "items" array
    /// Returns nil if this is not a Choice body
    public func getPreferredChoice() -> AnnotationBody? {
        return getChoiceItems().first
    }

    /// Check if this body is marked as preferred in a Choice context
    /// This is set internally by getChoiceItems()
    public func isPreferred() -> Bool {
        return __jsonld["_preferred"] as? Bool ?? false
    }
}
