import Foundation

/// Simple tree node structure for hierarchical navigation
public class TreeNode {
    public var label: String
    public var id: String?
    public var data: Any?
    public var children: [TreeNode] = []
    public var parent: TreeNode?
    public var selected: Bool = false
    public var expanded: Bool = false
    public var navDate: Date?

    public init(_ label: String = "", data: Any? = nil) {
        self.label = label
        self.data = data
    }

    public func addNode(_ node: TreeNode) {
        children.append(node)
        node.parent = self
    }

    public func isCollection() -> Bool {
        guard let manifestResource = data as? ManifestResource else { return false }
        return manifestResource.isCollection()
    }

    public func isManifest() -> Bool {
        guard let manifestResource = data as? ManifestResource else { return false }
        return manifestResource.isManifest()
    }

    public func isRange() -> Bool {
        guard let manifestResource = data as? ManifestResource else { return false }
        return manifestResource.isRange()
    }
}
