import Metal

// The same shader is specialized at startup, never in the middle of a cue.
// A match requires both IDs. Unusual combinations use the full program.
private enum ScenePass: Int32 {
    case generic = 0
    case ordinary, cinematic, secret, armor

    static func choose(_ f: Frame) -> ScenePass {
        let id = Int(f.story.x)
        let secondary = Int(f.cue6.x)
        if (100...111).contains(secondary) {
            return secondary == id && f.look.w < 0 ? .secret : .generic
        }
        if id == 30 || id == 93 {
            return secondary == id && f.look.w < 0 ? .armor : .generic
        }
        if id == 0 && secondary == 0 && f.look.w < 0 { return .ordinary }
        return .cinematic
    }
}

struct Pipelines {
    private let flat, general, ordinary, cinematic, secret, armor: MTLRenderPipelineState
    let paper, flying, flock, rocks: MTLRenderPipelineState

    func scene(_ f: Frame, mesh: Bool) -> MTLRenderPipelineState {
        guard mesh else { return flat }
        switch ScenePass.choose(f) {
        case .generic: return general
        case .ordinary: return ordinary
        case .cinematic: return cinematic
        case .secret: return secret
        case .armor: return armor
        }
    }

    init(_ device: MTLDevice, _ library: MTLLibrary) throws {
        func pipeline(_ vertex: String, _ fragment: String, _ pass: ScenePass? = nil) throws
            -> MTLRenderPipelineState
        {
            let spec = MTLRenderPipelineDescriptor()
            spec.vertexFunction = library.makeFunction(name: vertex)
            let target = spec.colorAttachments[0]!
            target.pixelFormat = .bgra8Unorm
            if let pass {
                let values = MTLFunctionConstantValues()
                var id = pass.rawValue
                values.setConstantValue(&id, type: .int, index: 0)
                spec.fragmentFunction = try library.makeFunction(name: fragment, constantValues: values)
            } else {
                spec.fragmentFunction = library.makeFunction(name: fragment)
                target.isBlendingEnabled = true
                target.sourceRGBBlendFactor = .one
                target.destinationRGBBlendFactor = .oneMinusSourceAlpha
                target.sourceAlphaBlendFactor = .one
                target.destinationAlphaBlendFactor = .oneMinusSourceAlpha
            }
            return try device.makeRenderPipelineState(descriptor: spec)
        }
        flat = try pipeline("screenVertex", "weatherFragment", .generic)
        general = try pipeline("reliefVertex", "weatherFragment", .generic)
        ordinary = try pipeline("reliefVertex", "weatherFragment", .ordinary)
        cinematic = try pipeline("reliefVertex", "weatherFragment", .cinematic)
        secret = try pipeline("reliefVertex", "weatherFragment", .secret)
        armor = try pipeline("reliefVertex", "weatherFragment", .armor)
        paper = try pipeline("paperVertex", "paperFragment")
        flying = try pipeline("flyingVertex", "flyingFragment")
        flock = try pipeline("flockVertex", "flockFragment")
        rocks = try pipeline("rockVertex", "flyingFragment")
    }
}
