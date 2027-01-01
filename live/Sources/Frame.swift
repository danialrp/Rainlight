import CoreGraphics
import Foundation

enum Scene: Int { case overlay, city, akatsuki }
struct Frame {
    var scene: SIMD4<Float>
    var cast: SIMD4<Float>
    var viewport: SIMD4<Float>
    var look = SIMD4<Float>(0, 0, 0, -1)
    var motion = SIMD4<Float>(1, 0, 0, 0)
    var story = SIMD4<Float>(0, 0, -1, -10)
    var actor = SIMD4<Float>(1, 1, -1, 1)
    var cue6 = SIMD4<Float>(0, 0, 0, 0)
    var system = SIMD4<Float>(0, 0, 0, 0)
    var custom = SIMD4<Float>(7, 1, 1, 1)
    // The pointer only drives eyes. Camera displacement stays disabled
    // on the desktop, regardless of preferences from older installations.
    mutating func setGaze(_ x: Float, _ y: Float, animated: Bool) {
        motion = SIMD4(animated ? 1 : 0, x, y, 0)
    }
    init(
        _ size: CGSize, seconds: Float, mode: Scene,
        effects: Bool = true, castTime: Float? = nil, detail: Int? = nil,
        environment: Int = 63
    ) {
        scene = SIMD4(seconds, Float(size.width / size.height), 1 / Float(size.height), Float(mode.rawValue))
        // Cast timing, enabled flag, environment mask and flock time.
        cast = SIMD4(castTime ?? seconds, effects ? 1 : 0, Float(environment), seconds)
        viewport = SIMD4(0, 0, 1, 1)
        if let detail {
            // Square detail view for offline previews of the very same fragment and mesh passes.
            let views: [SIMD3<Float>] = [
                [438, 463, 148], [424, 154, 240], [744, 210, 151], [127, 701, 208],
                [791, 394, 187], [1429, 221, 242], [1221, 224, 181], [1286, 704, 278],
                [1024, 219, 140], [1553, 503, 238], [244, 281, 266], [999, 480, 287],
            ]
            let v = views[detail]
            viewport = SIMD4((v.x - v.z / 2) / 1672, (v.y - v.z / 2) / 941, v.z / 1672, v.z / 941)
            scene.y = 16.0 / 9.0
            scene.z = viewport.w / Float(size.height)
        }
    }
}
