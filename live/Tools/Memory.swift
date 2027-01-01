import MetalKit

// Inspect the same textures and pipelines used on the desktop. Never install a
// wallpaper, change preferences or sample system-wide processes in this probe.
extension Engine {
    func inspectMemory() throws {
        let textures = [
            ("Plate", plate), ("Behind", behind), ("Reveal", reveal), ("Props", propFill),
            ("Corvid", corvid), ("Serpent", serpent), ("Art", art), ("Masks", parts), ("Noise", noise)
        ]
        print("texture width height mipLevels bytes")
        for (name, image) in textures {
            print(name, image.width, image.height, image.mipmapLevelCount, image.allocatedSize)
        }
        print("initial_bytes", gpu.currentAllocatedSize)
        let desc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .bgra8Unorm, width: 3840, height: 2160, mipmapped: false)
        desc.storageMode = .private
        desc.usage = .renderTarget
        guard let target = gpu.makeTexture(descriptor: desc) else { throw Failure.texture }
        let pass = MTLRenderPassDescriptor()
        pass.colorAttachments[0].texture = target
        pass.colorAttachments[0].loadAction = .dontCare
        pass.colorAttachments[0].storeAction = .store
        print("target_bytes", target.allocatedSize)
        print("cue allocated_bytes")
        for id in [0] + Director.catalog + [0, 93, 0, 30, 0] {
            try autoreleasepool {
                var f = Frame(CGSize(width: 3840, height: 2160), seconds: 2.84, mode: .akatsuki)
                f.story = SIMD4(Float(id), 2.84, -1, -10)
                f.stage(id, 2.84)
                let command = try render(f, pass: pass)
                command.waitUntilCompleted()
                guard command.status == .completed else { throw command.error ?? Failure.render }
            }
            print(id, gpu.currentAllocatedSize)
        }
    }
}
