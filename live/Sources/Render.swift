import MetalKit

enum Failure: Error { case metal, texture, encoder, render, arguments }
final class Engine {
    let gpu: MTLDevice
    let queue: MTLCommandQueue
    private let passes: Pipelines
    let noise: MTLTexture
    let parts: MTLTexture
    let corvid: MTLTexture
    let serpent: MTLTexture
    let art: MTLTexture
    private let mantle: MantleCache
    let propFill: MTLTexture
    let reveal: MTLTexture
    let behind: MTLTexture
    let plate: MTLTexture
    let skyline: MTLBuffer

    init() throws {
        guard let device = MTLCreateSystemDefaultDevice(), let q = device.makeCommandQueue() else {
            throw Failure.metal
        }
        parts = try Parts.make(device)
        gpu = device
        queue = q
        let profile = Horizon.make()
        guard
            let heights = profile.withUnsafeBytes({ raw in
                device.makeBuffer(bytes: raw.baseAddress!, length: raw.count, options: .storageModeShared)
            })
        else { throw Failure.texture }
        skyline = heights
        let library = try ShaderSource.makeLibrary(on: device)
        let textures = Artwork(device)
        noise = try textures.noise()
        plate = try textures.texture("Plate")
        behind = try textures.texture("Behind")
        reveal = try textures.texture("Reveal")
        propFill = try textures.texture("Props")
        corvid = try textures.texture("Corvid", mipmaps: true)
        serpent = try textures.texture("Serpent", mipmaps: true)
        art = try textures.texture("Art", mipmaps: true)
        _ = try textures.url("Mantle")
        mantle = MantleCache(device)

        passes = try Pipelines(device, library)
    }
    func render(_ frame: Frame, pass: MTLRenderPassDescriptor, drawable: CAMetalDrawable? = nil) throws
        -> MTLCommandBuffer
    {
        let isCast = frame.scene.w == Float(Scene.akatsuki.rawValue)
        let mesh = isCast && (frame.motion.x > 0 || frame.motion.w > 0)
        // An already-bound sheet is a valid placeholder while the atlas is unused.
        let armor = try mantle.resolve(frame) ?? art
        guard let cmd = queue.makeCommandBuffer(), let enc = cmd.makeRenderCommandEncoder(descriptor: pass) else {
            throw Failure.encoder
        }
        var uniform = frame
        enc.setRenderPipelineState(passes.scene(frame, mesh: mesh))
        enc.setFragmentTexture(noise, index: 0)
        enc.setFragmentTexture(plate, index: 1)
        enc.setFragmentTexture(behind, index: 2)
        enc.setFragmentTexture(parts, index: 3)
        enc.setFragmentTexture(reveal, index: 4)
        enc.setFragmentTexture(propFill, index: 5)
        enc.setFragmentTexture(corvid, index: 6)
        enc.setFragmentTexture(serpent, index: 7)
        enc.setFragmentTexture(art, index: 8)
        enc.setFragmentTexture(armor, index: 9)
        enc.setFragmentBuffer(skyline, offset: 0, index: 1)
        enc.setFragmentBytes(&uniform, length: MemoryLayout<Frame>.stride, index: 0)
        if isCast {
            enc.setVertexBytes(&uniform, length: MemoryLayout<Frame>.stride, index: 0)
        }
        if mesh {
            enc.setVertexBuffer(skyline, offset: 0, index: 1)
            enc.setVertexTexture(parts, index: 0)
            enc.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 578, instanceCount: 162)
        } else {
            enc.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        }
        if isCast && frame.cast.y > 0 && frame.custom.w >= 0 {
            enc.setRenderPipelineState(passes.paper)
            enc.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 26, instanceCount: 13)
        }
        if isCast && (frame.story.x == 1 || frame.story.x == 4 || frame.story.x == 31) {
            enc.setRenderPipelineState(frame.story.x == 31 ? passes.rocks : passes.flying)
            for pass in 0...1 {
                uniform.look.z = Float(pass)
                enc.setVertexBytes(&uniform, length: MemoryLayout<Frame>.stride, index: 0)
                if frame.story.x == 31 {
                    enc.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 24, instanceCount: 109)
                    continue
                }
                if frame.story.x == 1 {
                    for start in [0, 12, 24] {
                        enc.drawPrimitives(
                            type: .triangleStrip, vertexStart: start, vertexCount: start == 24 ? 6 : 12,
                            instanceCount: 72)
                    }
                } else {
                    enc.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 16, instanceCount: 155)
                }
            }
        }
        enc.endEncoding()
        if let drawable { cmd.present(drawable) }
        cmd.commit()
        return cmd
    }
}
