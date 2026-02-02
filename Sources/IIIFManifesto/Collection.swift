import Foundation

/// Represents an IIIF Collection
public class Collection: IIIFResource {
    public override init(_ jsonData: Data, options: ManifestoOptions = ManifestoOptions()) {
        super.init(jsonData, options: options)
    }

    public func getCollections() -> [Collection] {
        // v3: items or members property contains collections and manifests
        let items = jsonDict["items"] as? [[String: Any]] ?? jsonDict["members"] as? [[String: Any]] ?? []

        return items.compactMap { item in
            let type = item["type"] as? String ?? item["@type"] as? String
            if type == "Collection" || type == "sc:Collection" {
                let data = (try? JSONSerialization.data(withJSONObject: item)) ?? Data()
                return Collection(data, options: options)
            }
            return nil
        }
    }

    public func getManifests() -> [Manifest] {
        // v3: items or members property contains collections and manifests
        let items = jsonDict["items"] as? [[String: Any]] ?? jsonDict["members"] as? [[String: Any]] ?? []

        return items.compactMap { item in
            let type = item["type"] as? String ?? item["@type"] as? String
            if type == "Manifest" || type == "sc:Manifest" {
                let data = (try? JSONSerialization.data(withJSONObject: item)) ?? Data()
                return Manifest(data, options: options)
            }
            return nil
        }
    }

    public func getMembers() -> [IIIFResource] {
        let items = jsonDict["items"] as? [[String: Any]] ?? jsonDict["members"] as? [[String: Any]] ?? []

        return items.compactMap { item in
            let type = item["type"] as? String ?? item["@type"] as? String
            let data = (try? JSONSerialization.data(withJSONObject: item)) ?? Data()

            switch type {
            case "Collection", "sc:Collection":
                return Collection(data, options: options)
            case "Manifest", "sc:Manifest":
                return Manifest(data, options: options)
            default:
                return nil
            }
        }
    }



    public func getTotalItems() -> Int {
        return getMembers().count
    }

    public func getCollectionByIndex(_ index: Int) -> Collection? {
        let collections = getCollections()
        return collections.first { $0.index == index }
    }

    public func getManifestByIndex(_ index: Int) -> Manifest? {
        let manifests = getManifests()
        return manifests.first { $0.index == index }
    }

    public func getDefaultTree() -> TreeNode {
        let tree = TreeNode("root", data: self)
        
        parseManifests(self, tree: tree)
        parseCollections(self, tree: tree)
        
        Utils.generateTreeNodeIds(tree)
        return tree
    }

    private func parseManifests(_ parent: Collection, tree: TreeNode) {
        let manifests = parent.getManifests()
        for (i, manifest) in manifests.enumerated() {
            let manifestTree = manifest.getDefaultTree()
            manifestTree.label = manifest.getLabel()?.getValue(options.locale) ?? "manifest \(i + 1)"
            manifestTree.navDate = manifest.getNavDate()
            manifestTree.data = manifest
            tree.addNode(manifestTree)
        }
    }

    private func parseCollections(_ parent: Collection, tree: TreeNode) {
        let collections = parent.getCollections()
        for (i, collection) in collections.enumerated() {
            let collectionTree = collection.getDefaultTree()
            collectionTree.label = collection.getLabel()?.getValue(options.locale) ?? "collection \(i + 1)"
            collectionTree.navDate = collection.getNavDate()
            collectionTree.data = collection
            tree.addNode(collectionTree)
        }
    }
}
