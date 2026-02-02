import Foundation

/// Base class for all JSON-LD resources
/// Equivalent to manifesto.js JSONLDResource
public class JSONLDResource {
    public var context: String?
    public var id: String? {
        return getProperty("id") as? String
    }
    internal var __jsonld: [String: Any]

    public init(_ jsonld: [String: Any]) {
        self.__jsonld = jsonld
        self.context = getProperty("context") as? String
    }

    /// Get a property from the JSON-LD, checking both "name" and "@name"
    public func getProperty(_ name: String) -> Any? {
        var prop: Any? = nil

        prop = __jsonld[name]

        if prop == nil {
            // property may have a prepended '@'
            prop = __jsonld["@" + name]
        }

        return prop
    }
}
