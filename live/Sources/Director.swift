import Foundation

struct Bag {
    let pool:[Int]
    var remaining=[Int]()
    var last = -1
    mutating func draw() -> Int {
        if remaining.isEmpty {
            remaining=pool.shuffled()
            if remaining.last==last { remaining.swapAt(0,remaining.count-1) }
        }
        last=remaining.removeLast()
        return last
    }
}

final class Director {
    static let heads:[SIMD2<Float>] = [[438,455],[506,145],[745,205],[144,455],[790,391],[1439,249],
        [1222,222],[1321,525],[1024,210],[1514,475],[261,205],[1092,472]]
    var tuning=[Tuning](repeating:Tuning(),count:12)
    var muted=[false,false]
    var rest:Float=1.6
    var pairs=Bag(pool:Array(0..<6))
    static let catalog=Array(1...5)+Array(30...37)+[80,81,83]
    var stories=Bag(pool:Director.catalog)
    var pair=0, solo = -1, event=0
    var age:Float=0, wake:Float = -10, next:Float=0, rare:Float=0
    var flock:Float=0
    var candidate = -1, latched = -1
    var dwell:Float=0
    var pendingCharge=false
    var secretLatch = -1, secretsOn=true
    var held:Float=0
    var auditioning=false
    // One interaction owns the local timeline until the shot has fully resolved.
    var following = -1
    var entry:Float = 0, departure:Float = 0
    var fade:Float = 0, outside:Float = 0
    var settled=false
    var ownsPointer:Bool { following>=0 || settled || fade>0 || (candidate>=0 && dwell>0) }
    var canQueue:Bool { event==0 && !auditioning && !ownsPointer }
    func clearFollow() {
        following = -1; fade=0; settled=false; entry=0; departure=0
    }
    func gain(_ id:Int) -> Float {
        // Already-running cues keep their phase when the user selects them.
        if adopting && candidate==id { return 1 }
        let x=min(1,fade/0.32)
        return 1-x*x*(3-2*x)
    }
    var adopting:Bool {
        guard candidate>=0, candidate/2==pair, (solo<0 || solo==candidate),
            !muted[candidate%2], event==0, !settled else { return false }
        return age*4/tuning[candidate].seconds<3.16
    }
    func follow(_ id:Int) {
        let start:Float=adopting ? 4*age/tuning[id].seconds:0
        play(id/2,focus:id)
        following=id; latched=id; secretLatch = -1
        age=start*tuning[id].seconds/4
    }
    func promote(_ id:Int) {
        let phase=min(3.16,4*age/tuning[id].seconds)
        trigger(100+id)
        following=id; entry=phase
        departure=min(2.45*(3.999-phase),6*4/tuning[id].seconds*max(0,1-phase/3.16))
    }
    var continuedPhase:Float {
        let x=min(1,max(0,age/6))
        // Monotone cubic. Match velocity at the hand-off, then coast to rest.
        return entry+(3.999-entry)*x*x*(3-2*x)+departure*x*(1-x)*(1-x)
    }
    func audition(pair:Int,solo:Int = -1) {
        play(pair,focus:solo)
        auditioning=true
        held=0
    }
    init() {
        playAutomatic()
        rare=Float.random(in:120...270)
    }
    func play(_ id:Int, focus:Int = -1) {
        clearFollow(); auditioning=false
        pair=id; solo=focus; event=0; age=0
        muted=[false,false]; rest=Float.random(in:0.8...3.8);updateTiming()
    }
    func trigger(_ id:Int) {
        if (100...111).contains(id) {secretLatch=id-100;held=0}
        if id==7 { wake=0; return }
        if id==6 && (event != 0 || ownsPointer) { pendingCharge=true; return }
        clearFollow(); auditioning=false
        event=id; solo = -1; age=0
        if id != 6 { rare=Float.random(in:120...270) }
    }
    func power(wasBattery:Bool, isBattery:Bool, enabled:Bool) {
        if enabled && wasBattery && !isBattery { trigger(6) }
    }
    func point(_ x:Float,_ y:Float,_ aspect:Float) -> Int {
        let scale=min(aspect/(16/9 as Float)/0.990,1)
        let pos=SIMD2<Float>(836+x*1672*aspect*0.5625/scale,(y+0.5)*941/scale)
        if candidate>=0 {
            let d=(pos-Self.heads[candidate])/SIMD2<Float>(75,84)
            if d.x*d.x+d.y*d.y<1 {return candidate}
        }
        for (i,h) in Self.heads.enumerated() {
            let d=(pos-h)/SIMD2<Float>(67,76)
            if d.x*d.x+d.y*d.y < 1 { return i }
        }
        return -1
    }
    func advance(_ dt:Float, target:Int, automatic:Bool, enabled:Bool, real:Float?=nil) {
        if wake>=0 { wake+=dt; if wake>3.1 { wake = -10 } }
        flock+=dt
        if flock>10.5 { flock = -Float.random(in:25...78) }
        guard enabled else { return }
        let elapsed=real ?? dt
        if automatic { rare-=dt }
        if event != 0 || auditioning {
            age+=dt
            // A pointer that arrived during a film starts its own dwell afterwards.
            if target<0 { outside+=elapsed } else { outside=0 }
            if outside>=0.24 { latched = -1; secretLatch = -1 }
            if auditioning {
                if age < next-rest { return }
                auditioning=false; candidate = -1; dwell=0; held=0
                return
            }
            let duration:Float=event==6 ? 1.6:(event==37 ? 11:(event==87 ? 18:(event==85 ? 2.3:6)))
            if age>=duration {
                let finish=following>=0 && latched==following && (target==following || (target<0 && outside<0.24))
                candidate = -1; dwell=0; held=0
                if finish {
                    let id=following
                    play(id/2,focus:id)
                    age=tuning[id].seconds; settled=true; candidate=id
                } else {
                    latched = -1; secretLatch = -1
                    if target>=0 {
                        // Wait at neutral through the new dwell. Never flash a random pair.
                        play(target/2,focus:target); age=tuning[target].seconds; candidate=target
                    } else {
                        playAutomatic()
                        if pendingCharge { pendingCharge=false; trigger(6) }
                    }
                }
            }
            return
        }
        if target<0 { outside+=elapsed } else { outside=0 }
        let gap=target<0 && outside<0.24 && candidate>=0
        if !gap && target != candidate {
            if settled && target>=0 { latched = -1; secretLatch = -1 }
            candidate=target; dwell=0; held=0
            if target<0 { latched = -1; secretLatch = -1 }
        }
        if !gap { dwell+=elapsed }
        held=secretsOn && candidate>=0 ? dwell:0
        if settled {
            if candidate==solo {return}
            settled=false; age=next-rest
        }
        if fade>0 && adopting && candidate != latched {
            age=min(3.15*tuning[candidate].seconds/4, age+dt)
        } else if following>=0 && candidate==following && secretsOn {
            // Integrate a decelerating local clock exactly at any display rate.
            let limit:Float=3.16*tuning[following].seconds/4
            age=limit-(limit-age)*exp(-elapsed/limit)
        } else {
            age+=dt
            if following>=0 && (candidate<0 || !secretsOn) { following = -1 }
            if following>=0 && candidate != following {
                age=min(age,3.16*tuning[following].seconds/4)
            }
        }
        let switching=candidate>=0 && candidate != latched && dwell>=0.26 && !gap
        if switching {
            fade=min(0.32,fade+elapsed)
            if fade>=0.32 || age<0.05 || age>=next-rest {
                follow(candidate)
            }
        } else { fade=max(0,fade-elapsed) }
        if following>=0 && following==candidate && !gap && held>=3 && secretLatch != candidate {
            promote(candidate); return
        }
        if switching || gap || following>=0 || (candidate>=0 && dwell<0.26) {return}
        if pendingCharge && canQueue { pendingCharge=false; trigger(6); return }
        if age>=next {
            if candidate==latched && candidate>=0 {return}
            if automatic && rare<=0 { trigger(stories.draw()) }
            else { playAutomatic() }
        }
    }
    var castClock:Float {
        if event==2 { return 8+min(age,3.999) }
        return event==0 ? Float(pair*4)+min(age,3.999) : 0
    }
    var story:SIMD4<Float> { SIMD4(Float(event),age,event==2 ? 4:Float(solo),wake) }
}
