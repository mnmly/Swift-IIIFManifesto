import Foundation

/// Represents a Range (structure) in IIIF Presentation API
public class Range: ManifestResource {
    public var canvases: [String] = []
    public var items: [ManifestResource] = []
    public var parentRange: Range?
    public var path: String?
    public var treeNode: TreeNode?

    public override init(_ jsonDict: [String: Any], options: ManifestoOptions = ManifestoOptions()) {
        super.init(jsonDict, options: options)
    }

    public convenience init(_ data: Any) {
        if let dict = data as? [String: Any] {
            self.init(dict, options: ManifestoOptions())
        } else {
            self.init([:], options: ManifestoOptions())
        }
    }

    public override func getId() -> String? {
        return __jsonld["id"] as? String ?? __jsonld["@id"] as? String
    }

    public override func getLabel() -> PropertyValue? {
        guard let labelData = __jsonld["label"] else {
            return nil
        }
        return PropertyValue.parse(labelData, options.locale)
    }

    public func getRanges() -> [Range] {
        return items.compactMap { $0 as? Range }
    }

    public func getCanvasIds() -> [String] {
        if let jsonCanvases = __jsonld["canvases"] as? [String] {
            return jsonCanvases
        }
        return canvases
    }

    public func getDuration() -> Duration? {
        let canvasIds = getCanvasIds()
        if !canvasIds.isEmpty {
            var startTimes: [Double] = []
            var endTimes: [Double] = []

            for canvasId in canvasIds {
                if let temporal = Utils.getTemporalComponent(canvasId), temporal.count >= 2 {
                    startTimes.append(temporal[0])
                    endTimes.append(temporal[1])
                }
            }

            if !startTimes.isEmpty && !endTimes.isEmpty {
                return Duration(start: startTimes.min() ?? 0, end: endTimes.max() ?? 0)
            }
        } else {
            let childRanges = getRanges()
            var startTimes: [Double] = []
            var endTimes: [Double] = []

            for childRange in childRanges {
                if let duration = childRange.getDuration() {
                    startTimes.append(duration.start)
                    endTimes.append(duration.end)
                }
            }

            if !startTimes.isEmpty && !endTimes.isEmpty {
                return Duration(start: startTimes.min() ?? 0, end: endTimes.max() ?? 0)
            }
        }
        return nil
    }

    public func getTree(treeRoot: TreeNode) -> TreeNode {
        treeRoot.data = self
        self.treeNode = treeRoot

        let ranges = getRanges()
        for range in ranges {
            let node = TreeNode()
            treeRoot.addNode(node)
            parseTreeNode(node, range: range)
        }

        Utils.generateTreeNodeIds(treeRoot)
        return treeRoot
    }

    private func parseTreeNode(_ node: TreeNode, range: Range) {
        node.label = range.getLabel()?.getValue(options.locale) ?? ""
        node.data = range
        range.treeNode = node

        let ranges = range.getRanges()
        for childRange in ranges {
            // Check for NO_NAV behavior in a real implementation
            let childNode = TreeNode()
            node.addNode(childNode)
            parseTreeNode(childNode, range: childRange)
        }
    }
}
