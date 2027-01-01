import MetalKit

extension Engine {
    func export(
        _ width: Int, _ height: Int, _ frames: Int, _ mode: Scene, start: Float = 0,
        effects: Bool = true, detail: Int? = nil, environment: Int = 63, event: Int = 0
    ) throws {
        let spec = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .bgra8Unorm, width: width, height: height, mipmapped: false)
        spec.storageMode = .shared
        spec.usage = [.renderTarget]
        guard let tex = gpu.makeTexture(descriptor: spec) else { throw Failure.texture }
        let pass = MTLRenderPassDescriptor()
        pass.colorAttachments[0].texture = tex
        pass.colorAttachments[0].loadAction = .dontCare
        pass.colorAttachments[0].storeAction = .store
        var pixels = Data(count: width * height * 4)
        // Exercise the desktop's actual picking, timing and composition code.
        let hover = (160...171).contains(event) ? Director() : nil
        var step = 0
        hover?.play(0)
        hover?.muted = [true, true]
        for i in 0..<frames {
            try autoreleasepool {
                var f = Frame(
                    CGSize(width: width, height: height), seconds: start + Float(i) / 30, mode: mode,
                    effects: effects, detail: detail,
                    environment: environment)
                if event > 0 {
                    let sec = start + Float(i) / 30
                    let kind = event == 9 ? 1 + Int(sec / 6) % 5 : event
                    let age = event == 9 ? sec.truncatingRemainder(dividingBy: 6) : sec
                    f.story = SIMD4(Float(kind), age, kind == 2 ? 4 : -1, kind == 7 ? age : -10)
                    f.cast.x = kind == 2 ? 8 + min(age, 3.999) : 0
                    if kind == 24 || kind == 25 {
                        f.cast.y = 0
                        if kind == 25 {
                            f.motion = SIMD4(1, 0.5, -0.5, 1)
                        }
                    }
                    if kind == 8 { f.motion = SIMD4(1, 0.49, 0.47, 1) }
                    if (10...21).contains(kind) {
                        f.story = SIMD4(0, age, Float(kind - 10), -10)
                        f.cast.x = Float(((kind - 10) / 2) * 4) + min(age, 3.999)
                    }
                }
                if (60...72).contains(event) {
                    f.motion = .zero
                    f.cast.y = 0
                }
                if event == 38 || event == 39 {
                    let time = f.scene.x
                    let code = event == 39 ? 37 : 30 + min(6, Int(time / 6))
                    let local = event == 39 ? time : time.truncatingRemainder(dividingBy: 6)
                    f.story = SIMD4(Float(code), local, -1, -10)
                }
                if (152...155).contains(event) {
                    // Fixed pose, opposite pointer positions.
                    f.setGaze(event.isMultiple(of: 2) ? -0.5 : 0.5, 0, animated: event < 154)
                }
                if event == 92 { f.custom.x = 0 }
                f.system.z = 1328
                if event == 140 || event == 141 {
                    f.story = SIMD4(event == 140 ? 2 : 104, f.scene.x, 4, -10)
                    f.motion = SIMD4(1, -0.5, 0.5, 1)
                    f.custom.w = -1
                }
                if event == 120 {
                    let time = f.scene.x
                    let i = min(11, Int(time / 6))
                    f.story = SIMD4(Float(100 + i), time.truncatingRemainder(dividingBy: 6), -1, -10)
                }
                if event == 91 { f.system.y = 1 }
                f.stage(Int(f.story.x), f.story.y)
                // Offscreen camera for checking the feet and shoulder at full detail.
                if event == 150 || event == 151 {
                    let side: Float = 128
                    f.viewport = SIMD4((554 - side / 2) / 1672, (559 - side / 2) / 941, side / 1672, side / 941)
                    f.scene.y = 16.0 / 9.0
                    f.scene.z = f.viewport.w / Float(height)
                    let solo = event == 150
                    f.cast.x = solo ? min(f.scene.x, 3.999) : 0
                    f.story = SIMD4(solo ? 0 : 100, f.scene.x, 0, -10)
                    f.stage(solo ? 0 : 100, f.scene.x)
                }
                if let d = hover {
                    let h = Director.heads[event - 160]
                    let aspect = f.scene.y
                    let scale = min(aspect * 0.5625 / 0.990, 1)
                    let x = (h.x - 836) / 1672 * scale / (aspect * 0.5625)
                    let y = h.y / 941 * scale - 0.5
                    let stop = Int((f.scene.x * 30).rounded())
                    while step <= stop {
                        let target = step < 300 ? d.point(x, y, aspect) : -1
                        d.advance(1 / 30, target: target, automatic: false, enabled: true)
                        d.compose(&f)
                        step += 1
                        if step <= stop {
                            f.cue6 = .zero
                            f.actor = SIMD4(1, 1, -1, 1)
                        }
                    }
                    f.setGaze(x, y, animated: true)
                    f.cast.w = 0
                }
                f.look.y = Lighting.occlusion(f.scene.x)
                let cmd = try render(f, pass: pass)
                cmd.waitUntilCompleted()
                guard cmd.status == .completed else { throw cmd.error ?? Failure.render }
                pixels.withUnsafeMutableBytes {
                    tex.getBytes(
                        $0.baseAddress!, bytesPerRow: width * 4, from: MTLRegionMake2D(0, 0, width, height),
                        mipmapLevel: 0)
                }
                try FileHandle.standardOutput.write(contentsOf: pixels)
            }
        }
    }
}
