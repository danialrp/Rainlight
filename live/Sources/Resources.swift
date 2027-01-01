import MetalKit

// Decode once per use, with common colour/origin rules for every artwork layer.
struct Artwork {
    let gpu: MTLDevice
    private let loader: MTKTextureLoader
    init(_ device: MTLDevice) {
        gpu = device
        loader = MTKTextureLoader(device: device)
    }

    func url(_ name: String) throws -> URL {
        guard let url = Bundle.main.url(forResource: name, withExtension: "png") else {
            throw Failure.texture
        }
        return url
    }

    func texture(_ name: String, mipmaps: Bool = false) throws -> MTLTexture {
        let texture = try loader.newTexture(
            URL: url(name),
            options: [
                .SRGB: false, .origin: MTKTextureLoader.Origin.topLeft, .generateMipmaps: mipmaps,
            ])
        texture.label = name
        return texture
    }

    func noise() throws -> MTLTexture {
        let spec = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .r8Unorm, width: 512, height: 512, mipmapped: false)
        spec.storageMode = .shared
        spec.usage = .shaderRead
        guard let texture = gpu.makeTexture(descriptor: spec) else { throw Failure.texture }
        var state: UInt32 = 524603
        let bytes = (0..<(512 * 512)).map { _ -> UInt8 in
            state = state &* 1_664_525 &+ 1_013_904_223
            return UInt8(state >> 24)
        }
        bytes.withUnsafeBytes { raw in
            texture.replace(
                region: MTLRegionMake2D(0, 0, 512, 512), mipmapLevel: 0,
                withBytes: raw.baseAddress!, bytesPerRow: 512)
        }
        return texture
    }
}

// The large armour atlas has only two consumers. A serial worker starts decoding
// during the transparent lead-in. A seek directly into a shot must wait for its
// actual texture. Submitted Metal commands retain it even after the shot ends.
final class MantleCache {
    private let device: MTLDevice
    private let worker = DispatchQueue(label: "Rainlight.Mantle", qos: .userInitiated)
    private var result: Result<MTLTexture, Error>?  // accessed on worker only
    private var pending = false  // render thread only
    private var active: MTLTexture?
    init(_ device: MTLDevice) { self.device = device }

    func resolve(_ frame: Frame) throws -> MTLTexture? {
        let code = frame.story.x
        guard frame.scene.w == Float(Scene.akatsuki.rawValue), code == 30 || code == 93 else {
            active = nil
            if pending {
                pending = false
                worker.async { self.result = nil }
            }
            return nil
        }
        if let active { return active }
        if !pending {
            pending = true
            worker.async {
                self.result = Result {
                    try autoreleasepool { try Artwork(self.device).texture("Mantle", mipmaps: true) }
                }
            }
        }
        // Must match the first nonzero contribution of either the coat or armour.
        guard frame.story.y > (code == 93 ? 0.24 : 0.32) else { return nil }
        active = try worker.sync {
            defer { result = nil }
            guard let result else { throw Failure.texture }
            return try result.get()
        }
        pending = false
        return active
    }
}

enum ShaderSource {
    static func makeLibrary(on device: MTLDevice) throws -> MTLLibrary {
        func source(_ name: String) throws -> String {
            guard let url = Bundle.main.url(forResource: name, withExtension: "metal") else {
                throw Failure.metal
            }
            return try String(contentsOf: url, encoding: .utf8)
        }
        let stages = [
            "Characters", "Atmosphere", "Depth", "Life", "Events", "Lighting",
            "Serpent", "Art", "Mantle", "Features", "Details", "Corvid", "Duet",
            "Signals", "Signature", "Secrets",
        ]
        let effects = try stages.map(source).joined(separator: "\n")
        let scene = try source("Akatsuki").replacingOccurrences(of: "// CHARACTERS", with: effects)
        let shader = try source("Weather").replacingOccurrences(of: "// AKATSUKI_SCENE", with: scene)
        return try device.makeLibrary(source: shader, options: nil)
    }
}
