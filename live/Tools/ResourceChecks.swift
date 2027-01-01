import MetalKit

extension Engine {
    func checkResources() throws {
        let domain = "local.desktop.rainlight.check." + UUID().uuidString
        let db = UserDefaults(suiteName: domain)!
        defer { db.removePersistentDomain(forName: domain) }
        let options = PlaybackOptions(db)
        precondition(options.hover && options.reactions && options.life && options.secrets && options.automatic)
        precondition(options.custom == SIMD4(7,1,1,1))
        for q in [false,true] {
            for b in [false,true] {
                for low in [false,true] {
                    let expected = q ? 10 : b || low ? (low ? 10:15) : 30
                    precondition(options.fps(quiet:q,battery:b,lowPower:low) == expected)
                }
            }
        }
        for key in ["disableLife","disableReactions","disableSecrets","disableEvents","disableHover"] {
            db.set(true,forKey:key)
        }
        db.set(3,forKey:"unmarked")
        db.set(Float(0.71),forKey:"signatureLevel")
        db.set(Float(1.17),forKey:"exposure")
        let updated = PlaybackOptions(db)
        precondition(!updated.life && !updated.reactions && !updated.secrets && !updated.automatic && !updated.hover)
        precondition(updated.custom == SIMD4(4,0.71,1,1))
        precondition(Controller.cinematicEvents.map{$0.0} == [1,2,3,4,5,6,7,93,30,31,32,33,34,35,36,37,80,81,83])
        print("PASS 8 rate combinations, settings refresh, menu wiring")

        let cache = MantleCache(gpu)
        var f = Frame(CGSize(width:3456,height:2234),seconds:0,mode:.akatsuki)
        for code:Float in [93,30,93,30] {
            f.story.x = code
            f.story.y = 0
            let t = CACurrentMediaTime()
            let blank = try cache.resolve(f)
            precondition(blank == nil)
            f.story.y = 0.34
            let loaded = try cache.resolve(f)
            let ms = (CACurrentMediaTime()-t)*1000
            precondition(loaded?.width == 3600 && loaded?.height == 4200)
            f.story.y = 3
            let reused = try cache.resolve(f)
            precondition(reused === loaded)
            f.story.x = 0
            let off = try cache.resolve(f)
            precondition(off == nil)
            print("first load ms", code, ms)
        }
        // Interrupt during prefetch, re-enter at a nonzero time and seek backward.
        f.story.x = 93
        f.story.y = 0
        _ = try cache.resolve(f)
        f.story.x = 0
        _ = try cache.resolve(f)
        f.story.x = 30
        f.story.y = 2.5
        let seek = try cache.resolve(f)
        precondition(seek?.label == "Mantle")
        print("PASS warmup, reuse, exit, interruption and direct seek")
    }
}
