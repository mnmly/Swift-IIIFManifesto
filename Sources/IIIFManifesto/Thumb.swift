import Foundation

/// Utility class for UI thumbnails
/// Calculates dimensions and URI based on a target width
public class Thumb {
    public let data: Canvas
    public let index: Int
    public let uri: String?
    public let label: String?
    public let width: Int
    public let height: Int
    public var visible: Bool = true

    public init(width: Int, canvas: Canvas) {
        self.data = canvas
        self.index = canvas.getIndex()
        self.width = width
        
        let canvasWidth = canvas.getWidth() ?? 1
        let canvasHeight = canvas.getHeight() ?? 1
        let heightRatio = Double(canvasHeight) / Double(canvasWidth)
        
        if heightRatio > 0 {
            self.height = Int(floor(Double(width) * heightRatio))
        } else {
            self.height = width
        }
        
        self.uri = canvas.getCanonicalImageUri(w: width)
        self.label = canvas.getLabel()?.getValue()
    }
}
