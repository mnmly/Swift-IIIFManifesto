import Foundation

/// Represents a value with an optional locale
public class LocalizedValue {
    var value: StringOrArray
    var locale: String?
    let defaultLocale: String

    enum StringOrArray {
        case single(String)
        case multiple([String])

        var asArray: [String] {
            switch self {
            case .single(let s): return [s]
            case .multiple(let arr): return arr
            }
        }

        var joined: String {
            return asArray.join(separator: "<br/>")
        }
    }

    static func parseV2Value(_ rawVal: Any, defaultLocale: String = "none") -> LocalizedValue? {
        if let stringVal = rawVal as? String {
            return LocalizedValue(stringVal, locale: nil, defaultLocale: defaultLocale)
        } else if let dict = rawVal as? [String: Any] {
            if let value = dict["@value"] as? String {
                let language = dict["@language"] as? String
                return LocalizedValue(value, locale: language, defaultLocale: defaultLocale)
            }
        }
        return nil
    }

    init(_ value: String, locale: String?, defaultLocale: String = "none") {
        self.value = .single(value)
        self.locale = (locale == "none" || locale == "@none") ? nil : locale
        self.defaultLocale = defaultLocale
    }

    init(_ values: [String], locale: String?, defaultLocale: String = "none") {
        if values.count == 1 {
            self.value = .single(values[0])
        } else {
            self.value = .multiple(values)
        }
        self.locale = (locale == "none" || locale == "@none") ? nil : locale
        self.defaultLocale = defaultLocale
    }

    func addValue(_ newValue: String) {
        switch value {
        case .single(let existing):
            value = .multiple([existing, newValue])
        case .multiple(var existing):
            existing.append(newValue)
            value = .multiple(existing)
        }
    }

    func addValues(_ newValues: [String]) {
        for val in newValues {
            addValue(val)
        }
    }
}

/// Holds a collection of values and their (optional) languages
/// Implements the IIIF language selection algorithm from
/// https://iiif.io/api/presentation/2.1/#language-of-property-values
public class PropertyValue {
    private var values: [LocalizedValue]
    private let defaultLocale: String?

    public static func parse(_ rawVal: Any?, _ defaultLocale: String = "en-GB") -> PropertyValue {
        guard let rawVal = rawVal else {
            return PropertyValue([], defaultLocale: defaultLocale)
        }

        // IIIF v2: Array of strings or localized values
        if let array = rawVal as? [Any] {
            let parsed = array.compactMap { LocalizedValue.parseV2Value($0, defaultLocale: defaultLocale) }

            // Group by locale and merge values
            var byLocale: [String: LocalizedValue] = [:]
            for lv in parsed {
                let key = lv.locale ?? "none"
                if let existing = byLocale[key] {
                    existing.addValues(lv.value.asArray)
                } else {
                    byLocale[key] = lv
                }
            }

            return PropertyValue(Array(byLocale.values), defaultLocale: defaultLocale)
        }

        // IIIF v2: Single string
        if let string = rawVal as? String {
            return PropertyValue([LocalizedValue(string, locale: nil, defaultLocale: defaultLocale)], defaultLocale: defaultLocale)
        }

        // IIIF v2: Single localized value
        if let dict = rawVal as? [String: Any] {
            // Check if it's a v2 localized value
            if dict["@value"] != nil || dict["@language"] != nil {
                if let parsed = LocalizedValue.parseV2Value(dict, defaultLocale: defaultLocale) {
                    return PropertyValue([parsed], defaultLocale: defaultLocale)
                }
                return PropertyValue([], defaultLocale: defaultLocale)
            }

            // IIIF v3: Language map format { "en": ["value"], "fr": ["value"] }
            var localizedValues: [LocalizedValue] = []
            for (locale, val) in dict {
                guard let valArray = val as? [String] else {
                    continue
                }
                localizedValues.append(LocalizedValue(valArray, locale: locale, defaultLocale: defaultLocale))
            }
            return PropertyValue(localizedValues, defaultLocale: defaultLocale)
        }

        return PropertyValue([], defaultLocale: defaultLocale)
    }

    public init(_ values: [LocalizedValue] = [], defaultLocale: String? = nil) {
        self.values = values
        self.defaultLocale = defaultLocale
    }

    public var length: Int {
        return values.count
    }

    /// Get a value in the most suitable locale
    public func getValue(_ locales: String? = nil, _ joinWith: String = "<br/>") -> String? {
        let vals = getValues(locales)
        if vals.isEmpty {
            return nil
        }
        if joinWith.isEmpty {
            return vals.first
        }
        return vals.joined(separator: joinWith)
    }

    /// Get all values available in the most suitable locale
    public func getValues(_ userLocales: String? = nil) -> [String] {
        if values.isEmpty {
            return []
        }

        let locales: [String]
        if let userLocales = userLocales {
            locales = [userLocales]
        } else {
            locales = []
        }

        // If none of the values have a language associated with them, return all values
        if values.count == 1 && values[0].locale == nil {
            return values[0].value.asArray
        }

        // If all values have no locale, return all
        let hasAnyLocale = values.contains { $0.locale != nil }
        if !hasAnyLocale {
            return values.flatMap { $0.value.asArray }
        }

        // Find suitable locale
        if let suitableLocale = getSuitableLocale(locales) {
            let matchingValues = values.filter { $0.locale == suitableLocale }
            return matchingValues.flatMap { $0.value.asArray }
        }

        // Return first value with no locale
        if let noLocaleValue = values.first(where: { $0.locale == nil }) {
            return noLocaleValue.value.asArray
        }

        // Return first value
        return values.first?.value.asArray ?? []
    }

    /// Set the value(s) for a given locale
    public func setValue(_ value: String, _ locale: String) {
        var existing: LocalizedValue?

        if locale.isEmpty {
            existing = values.first { $0.locale == nil }
        } else {
            if let bestLocale = getSuitableLocale([locale]) {
                existing = values.first { $0.locale == bestLocale }
            }
        }

        if let existing = existing {
            existing.value = .single(value)
        } else {
            values.append(LocalizedValue(value, locale: locale.isEmpty ? nil : locale, defaultLocale: defaultLocale ?? "none"))
        }
    }

    /// Try to find the available locale that best fits the user's preferences
    private func getSuitableLocale(_ locales: [String]) -> String? {
        let allLocales = values.compactMap { $0.locale }

        // First, look for a precise match
        for userLocale in locales {
            if let matchingLocale = allLocales.first(where: { $0 == userLocale }) {
                return matchingLocale
            }
        }

        // Look for an inexact match (e.g., "en" matches "en-US")
        for userLocale in locales {
            if let matchingLocale = allLocales.first(where: {
                getInexactLocale($0) == getInexactLocale(userLocale)
            }) {
                return matchingLocale
            }
        }

        return nil
    }

    /// Get the base locale without region (e.g., "en-US" -> "en")
    private func getInexactLocale(_ locale: String) -> String {
        return locale.components(separatedBy: "-").first ?? locale
    }
}

extension Array where Element == String {
    func join(separator: String) -> String {
        return self.joined(separator: separator)
    }
}
