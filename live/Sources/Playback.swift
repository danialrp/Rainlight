import MetalKit

// Read settings at launch, on local edits and on the periodic policy refresh.
// Keep the render loop free of UserDefaults conversions and notifications.
struct PlaybackOptions {
    let hover, reactions, secrets, automatic, life: Bool
    let custom: SIMD4<Float>

    init(_ db: UserDefaults) {
        hover = !db.bool(forKey: "disableHover")
        reactions = !db.bool(forKey: "disableReactions")
        secrets = !db.bool(forKey: "disableSecrets")
        automatic = !db.bool(forKey: "disableEvents")
        life = !db.bool(forKey: "disableLife")
        custom = SIMD4(
            Float(7 & ~db.integer(forKey: "unmarked")),
            db.object(forKey: "signatureLevel") as? Float ?? 1,
            1, 1)
    }

    func fps(quiet: Bool, battery: Bool, lowPower: Bool) -> Int {
        if quiet || lowPower { return 10 }
        return battery ? 15 : 30
    }
}

extension Controller {
    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}
    func draw(in view: MTKView) {
        guard let pass = view.currentRenderPassDescriptor, let d = view.currentDrawable,
            view.drawableSize.height > 0
        else { return }
        let frame = nextFrame(view, now: CACurrentMediaTime())
        do {
            _ = try engine.render(frame, pass: pass, drawable: d)
            ticks += 1
        } catch {
            view.isPaused = true
            NSLog("Rainlight: %@", String(describing: error))
        }
    }

    private func nextFrame(_ view: MTKView, now: CFTimeInterval) -> Frame {
        let dt = paused || sleep ? 0 : Float(min(now - previous, 0.1))
        previous = now
        reactions.approach(dt)
        let pace = 1 - reactions.slowdown * 0.66
        clock += dt
        let pos = panel?.mouseLocationOutsideOfEventStream ?? .zero
        let x = Float(pos.x / max(1, view.bounds.width)) - 0.5
        let y = 0.5 - Float(pos.y / max(1, view.bounds.height))
        let factor = 1 - exp(-dt * 4.8)
        cursorX += factor * (max(-0.5, min(0.5, x)) - cursorX)
        cursorY += factor * (max(-0.5, min(0.5, y)) - cursorY)
        let aspect = Float(view.drawableSize.width / view.drawableSize.height)
        let overPanel = studio?.window.map { $0.isVisible && $0.frame.contains(NSEvent.mouseLocation) } ?? false
        let focus = !activeCast || overPanel || !options.hover ? -1 : director.point(x, y, aspect)
        let target = focus >= 0 && hiddenParts & (1 << focus) != 0 ? -1 : focus
        if activeCast && dt > 0 && options.reactions { reactions.flush(director) }
        director.secretsOn = options.secrets
        if dt > 0 {
            director.advance(
                dt * (director.event == 0 ? pace : 1), target: target,
                automatic: !reactions.quiet && options.automatic, enabled: activeCast, real: dt)
        }
        var frame = Frame(
            view.drawableSize, seconds: clock, mode: mode,
            effects: effects, castTime: director.castClock, environment: environment)
        frame.setGaze(cursorX, cursorY, animated: options.life)
        if activeCast { director.compose(&frame) }
        frame.system = SIMD4(0, reactions.low, Float(reactions.minutes), 0)
        frame.custom = options.custom
        frame.look.x = Float(hiddenParts)
        frame.look.y = Lighting.occlusion(clock)
        frame.cast.w = max(0, director.flock)
        return frame
    }
}
