import Foundation

/// Represents an IIIF Presentation API Manifest
public class Manifest: IIIFResource {
    public var items: [Sequence] = []
    private var _topRanges: [Range] = []
    private var _allRanges: [Range]?

    public override init(_ jsonData: Data, options: ManifestoOptions = ManifestoOptions()) {
        super.init(jsonData, options: options)
        parseStructures()
    }

    internal override init(_ jsonDict: [String: Any], options: ManifestoOptions = ManifestoOptions()) {
        super.init(jsonDict, options: options)
        parseStructures()
    }

    private func parseStructures() {
        guard let structures = jsonDict["structures"] as? [[String: Any]], !structures.isEmpty else {
            return
        }

        let topRangesData = getTopRangesData(structures)
        for (i, rangeData) in topRangesData.enumerated() {
            parseRanges(rangeData, path: "\(i)")
        }
    }

    private func getTopRangesData(_ structures: [[String: Any]]) -> [[String: Any]] {
        var topRanges: [[String: Any]] = []
        for r in structures {
            if let viewingHint = r["viewingHint"] as? String, viewingHint == "top" {
                topRanges.append(r)
            }
        }

        if topRanges.isEmpty {
            return structures
        }
        return topRanges
    }

    private func parseRanges(_ r: [String: Any], path: String, parentRange: Range? = nil) {
        let range = Range(r, options: options)
        range.parentRange = parentRange
        range.path = path

        if let parent = parentRange {
            parent.items.append(range)
        } else {
            _topRanges.append(range)
        }

        let items = r["items"] as? [[String: Any]] ?? r["members"] as? [[String: Any]]
        if let items = items {
            for (i, item) in items.enumerated() {
                let type = item["type"] as? String ?? item["@type"] as? String ?? ""
                let normalizedType = Utils.normalizeType(type)?.lowercased() ?? type.lowercased()
                
                if normalizedType == "range" || item["items"] != nil || item["ranges"] != nil || item["members"] != nil {
                    parseRanges(item, path: "\(path)/\(i)", parentRange: range)
                } else if normalizedType == "canvas" {
                    let id = item["id"] as? String ?? item["@id"] as? String ?? ""
                    range.canvases.append(id)
                }
            }
        } else if let ranges = r["ranges"] as? [[String: Any]] {
            for (i, childRange) in ranges.enumerated() {
                parseRanges(childRange, path: "\(path)/\(i)", parentRange: range)
            }
        }
    }

    public func getTopRanges() -> [Range] {
        return _topRanges
    }

    public func getAllRanges() -> [Range] {
        if let all = _allRanges { return all }
        
        var all: [Range] = []
        func collect(_ range: Range) {
            all.append(range)
            for child in range.getRanges() {
                collect(child)
            }
        }
        
        for top in _topRanges {
            collect(top)
        }
        
        _allRanges = all
        return all
    }

    public func getRangeById(_ id: String) -> Range? {
        return getAllRanges().first { $0.getId() == id }
    }

    public func getRangeByPath(_ path: String) -> Range? {
        return getAllRanges().first { $0.path == path }
    }

    public func getDefaultTree() -> TreeNode {
        let tree = TreeNode("root", data: self)
        
        let topRanges = getTopRanges()
        if let first = topRanges.first {
            _ = first.getTree(treeRoot: tree)
        }
        
        Utils.generateTreeNodeIds(tree)
        return tree
    }

    public func getSequences() -> [Sequence] {
        if !items.isEmpty {
            return items
        }

        // IxIF mediaSequences overrode sequences, so need to be checked first.
        let sequencesData = jsonDict["mediaSequences"] as? [[String: Any]] ?? jsonDict["sequences"] as? [[String: Any]]

        if let data = sequencesData {
            for s in data {
                items.append(Sequence(s, options: options))
            }
        } else if let itemsData = jsonDict["items"] as? [[String: Any]] {
            // v3 directly has items
            items.append(Sequence(["items": itemsData], options: options))
        }

        return items
    }

    public func getSequenceByIndex(_ index: Int) -> Sequence? {
        let sequences = getSequences()
        guard index >= 0 && index < sequences.count else {
            return nil
        }
        return sequences[index]
    }

    public func getTotalSequences() -> Int {
        return getSequences().count
    }

    public func isMultiSequence() -> Bool {
        return getTotalSequences() > 1
    }

    public func getPosterCanvas() -> Canvas? {
        if let posterCanvas = jsonDict["posterCanvas"] as? [String: Any] {
            return Canvas(posterCanvas, options: options)
        }
        return nil
    }

    public func getAccompanyingCanvas() -> Canvas? {
        if let accompanyingCanvas = jsonDict["accompanyingCanvas"] as? [String: Any] {
            return Canvas(accompanyingCanvas, options: options)
        }
        return nil
    }

    public static func getManifestType() -> String {
        // This is complex in JS, usually looking at UI extensions
        return ""
    }
}
