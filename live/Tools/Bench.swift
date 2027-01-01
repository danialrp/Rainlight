import MetalKit

// This driver compiles against either snapshot. No desktop, net, power or settings access.
extension Engine {
    func benchmark() throws {
        let width = 3456, height = 2234
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .bgra8Unorm, width: width, height: height, mipmapped: false)
        descriptor.storageMode = .private
        descriptor.usage = .renderTarget
        let pass = MTLRenderPassDescriptor()
        guard let target = gpu.makeTexture(descriptor: descriptor) else { throw Failure.texture }
        pass.colorAttachments[0].texture = target
        pass.colorAttachments[0].storeAction = .store
        pass.colorAttachments[0].loadAction = .clear
        print("GPU", gpu.name, width, height, "target_bytes", target.allocatedSize)
        for (name, event) in [("rain",0), ("crow",83), ("paper",111),
                              ("full",93), ("armored",30), ("return",0)] {
            var times = [Double](), submissions = [Double]()
            for i in -6..<36 {
                try autoreleasepool {
                    let t = 1.8 + Float(i)/30
                    var f = Frame(CGSize(width: width, height: height), seconds: t,
                                  mode: .akatsuki,
                                  castTime: event==0 ? Float((i+6)%6)*4+t : 0)
                    f.story=SIMD4(Float(event),t,-1,-10)
                    f.stage(event,t)
                    let start = CACurrentMediaTime()
                    let cmd = try render(f,pass:pass)
                    let submit = CACurrentMediaTime()-start
                    cmd.waitUntilCompleted()
                    guard cmd.status == .completed else { throw cmd.error ?? Failure.render }
                    if i>=0 {
                        times.append(1000*(cmd.gpuEndTime-cmd.gpuStartTime))
                        submissions.append(1000000*submit)
                    }
                }
            }
            times.sort(); submissions.sort()
            print(name,"gpu_ms",times[18],"p95",times[34],"submit_us",submissions[18],"allocated_bytes",gpu.currentAllocatedSize)
        }
    }
}
