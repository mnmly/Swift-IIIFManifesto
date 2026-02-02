import Foundation

/// Represents a label-value pair from IIIF metadata
public class LabelValuePair {
    public var label: PropertyValue?
    public var value: PropertyValue?
    public let defaultLocale: String
    private var resource: [String: Any]?

    public init(defaultLocale: String = "en-GB") {
        self.defaultLocale = defaultLocale
    }

    public func parse(_ resource: Any) {
        guard let dict = resource as? [String: Any] else {
            return
        }

        self.resource = dict
        self.label = PropertyValue.parse(dict["label"], defaultLocale)
        self.value = PropertyValue.parse(dict["value"], defaultLocale)
    }

    public func getLabel(_ locale: String? = nil) -> String? {
        return label?.getValue(locale)
    }

    public func getValue(_ locale: String? = nil, joinWith: String = "<br/>") -> String? {
        return value?.getValue(locale, joinWith)
    }

    public func getValues(_ locale: String? = nil) -> [String?] {
        guard let value = value else {
            return []
        }
        return value.getValues(locale).map { $0 as String? }
    }

    public func setLabel(_ value: String) {
        if label == nil {
            label = PropertyValue([])
        }
        label?.setValue(value, defaultLocale)
    }

    public func setValue(_ value: String) {
        if self.value == nil {
            self.value = PropertyValue([])
        }
        self.value?.setValue(value, defaultLocale)
    }
}
