import Foundation
func checkDirector() {
    let r=Responses()
    r.power(19,plugged:false);precondition(r.below)
    r.power(99,plugged:true);r.power(100,plugged:true);r.power(100,plugged:true)
    precondition(!r.below && r.pending==[86])
    r.input(idle:301);r.input(idle:302)
    r.activity(bundle:"com.microsoft.VSCode",name:"",now:12,opened:true)
    r.activity(bundle:"com.openai.codex",name:"",now:14,opened:false)
    r.activity(bundle:"com.apple.finder",name:"",now:17,opened:false)
    precondition(r.pending==[86,87,84,85])
    r.quiet=true;r.approach(3);precondition(r.slowdown>0.97)
    let db=UserDefaults(suiteName:"local.desktop.rainlight.test."+UUID().uuidString)!
    let cal=Calendar(identifier:.gregorian)
    let day=cal.date(from:DateComponents(year:2027,month:1,day:1,hour:0))!
    r.calendar(day,db:db);r.calendar(day,db:db)
    precondition(r.pending==[86,87,84,85,89] && r.minutes==0)
    db.removeObject(forKey:"celebrated")
    print("Thresholds, full charge, idle, code, desktop, focus pacing, no midnight eclipse and birthday OK")
    for id in 0..<12 {
        let probe=Director()
        probe.play(id/2)
        for _ in 0..<29 {probe.advance(0.1,target:id,automatic:false,enabled:true)}
        precondition(probe.event==0)
        probe.advance(0.15,target:id,automatic:false,enabled:true)
        precondition(probe.event==100+id)
        probe.advance(6.01,target:id,automatic:false,enabled:true)
        probe.advance(3.4,target:id,automatic:false,enabled:true)
        precondition(probe.event==0)
        probe.advance(0.4,target:-1,automatic:false,enabled:true)
        probe.advance(3.1,target:id,automatic:false,enabled:true)
        precondition(probe.event==100+id)
        probe.play(id/2);probe.secretsOn=false
        probe.advance(0.4,target:-1,automatic:false,enabled:true)
        probe.advance(3.1,target:id,automatic:false,enabled:true)
        precondition(probe.event==0)
    }
    for hz in [10,15,30,60] {
        let dt=1/Float(hz)
        for id in 0..<12 {
            for seconds:Float in [2,4,10] {
                let d=Director(), messages=Responses()
                d.tuning[id]=Tuning(level:0.74,chance:1,seconds:seconds)
                d.play((id/2+1)%6); d.age=1.25; d.rare=0
                var previous:Float=0, entries=0
                for tick in 0..<(12*hz) {
                    let before=d.event
                    d.advance(dt,target:tick==2*hz ? -1:id,automatic:true,enabled:true)
                    if tick==hz { messages.add(84) }
                    messages.flush(d)
                    var shot=Frame(CGSize(width:960,height:540),seconds:Float(tick)*dt,mode:.akatsuki)
                    d.compose(&shot)
                    precondition(shot.scene.x == Float(tick)*dt)
                    if before==0 && d.event != 0 {
                        precondition(d.event==100+id && previous>0.65 && previous<3.22)
                        entries+=1
                    }
                    if d.following==id || d.settled {
                        let phase=id%2==0 ? shot.cast.x-Float(id/2*4):shot.actor.z
                        precondition(abs(shot.actor[id%2]-0.74)<0.0001 && shot.story.z==Float(id))
                        precondition(phase+0.0001>=previous && phase-previous < 2.05*dt)
                        previous=phase
                    }
                }
                precondition(entries==1 && d.settled && previous>3.98 && d.event==0)
                d.advance(0.35,target:-1,automatic:false,enabled:true)
                messages.flush(d);precondition(d.event==84)
            }
            let adopt=Director()
            adopt.play(id/2); adopt.age=0.9
            for _ in 0..<hz {adopt.advance(dt,target:id,automatic:true,enabled:true)}
            precondition(adopt.following==id && adopt.age>1.45)
            for _ in 0..<hz {adopt.advance(dt,target:-1,automatic:true,enabled:true)}
            precondition(adopt.event==0 && adopt.following == -1)
        }
    }
    print("144 continuous holds including edge dropouts, timing, intensity, rearm and 48 live takeovers passed")
    for hz in [10,15,30,60] {
        let dt=1/Float(hz)
        for id in 0..<12 {
            let d=Director(), other=(id+5)%12
            d.play(id/2);d.age=1
            for _ in 0..<(hz*2) {d.advance(dt,target:id,automatic:true,enabled:true)}
            for _ in 0..<max(1,hz/6) {d.advance(dt,target:other,automatic:true,enabled:true)}
            precondition(d.following==id)
            for _ in 0..<(hz*4) {d.advance(dt,target:id,automatic:true,enabled:true)}
            precondition(d.event==100+id)
            while d.event != 0 { d.advance(dt,target:other,automatic:true,enabled:true) }
            precondition(d.solo==other && d.age>=d.tuning[other].seconds)
            for _ in 0..<(hz*4) {d.advance(dt,target:other,automatic:true,enabled:true)}
            precondition(d.event==100+other)
        }
    }
    print("48 short crossings and direct character changes during a secret passed")
    let config=Director()
    config.tuning=Array(repeating:Tuning(level:0.44,chance:0,seconds:7),count:12)
    config.playAutomatic();precondition(config.muted==[true,true])
    config.play(2,focus:5); config.age=3.5
    var f=Frame(CGSize(width:960,height:540),seconds:3.5,mode:.akatsuki)
    config.apply(to:&f)
    precondition(f.actor.y==0.44 && f.actor.z==2 && config.next>7)
    print("12 dwell and rearm tests, mute and timing passed")
    // Asymmetric durations and independent intensity, including manual playback.
    for id in 0..<12 {
        let d=Director(), queue=Responses()
        d.tuning[id].seconds=10
        d.tuning[id^1].seconds=2
        d.audition(pair:id/2,solo:id)
        queue.add(84)
        d.advance(5,target:(id+1)%12,automatic:true,enabled:true)
        queue.flush(d)
        precondition(d.event==0 && d.solo==id && d.auditioning)
        d.apply(to:&f)
        precondition(f.cast.x==Float(id/2*4)+2 && (id%2==0 || f.actor.z==2))
        d.advance(5.01,target:-1,automatic:true,enabled:true)
        queue.flush(d)
        precondition(d.event==84)
    }
    let idle=Responses()
    idle.input(idle:306); idle.input(idle:0)
    precondition(!idle.pending.contains(87))
    precondition(MemoryLayout<Frame>.stride == 10 * MemoryLayout<SIMD4<Float>>.stride)
    print("12 long previews, queued reactions, idle cancellation and uniform layout passed")
    let d=Director()
    for aspect:Float in [16/9,3456/2234,21/9] {
        let scale=min(aspect*0.5625/0.990,1)
        for (i,h) in Director.heads.enumerated() {
            let x=(h.x-836)/1672*scale/(aspect*0.5625)
            let y=h.y/941*scale-0.5
            precondition(d.point(x,y,aspect)==i)
            d.play(0); d.latched = -1; d.candidate = -1
            d.advance(0.1,target:i,automatic:true,enabled:true)
            precondition(d.solo == -1)
            d.advance(0.17,target:i,automatic:true,enabled:true)
            for _ in 0..<4 { d.advance(0.1,target:i,automatic:true,enabled:true) }
            precondition(d.solo==i && d.pair==i/2)
            for _ in 0..<15 { d.advance(0.1,target:i,automatic:true,enabled:true) }
            precondition(d.age>1.1)
        }
    }
    d.advance(0.35,target:-1,automatic:false,enabled:true)
    d.play(1)
    d.power(wasBattery:false,isBattery:false,enabled:true)
    precondition(d.event==0)
    d.power(wasBattery:true,isBattery:false,enabled:true)
    precondition(d.event==6)
    d.trigger(7)
    precondition(d.wake==0)
    d.advance(1.7,target:-1,automatic:false,enabled:true)
    precondition(d.event==0)
    d.trigger(3); d.trigger(6); precondition(d.pendingCharge && d.event==3)
    d.advance(6.1,target:-1,automatic:false,enabled:true)
    precondition(d.event==6)
    var previous = -1
    for _ in 1...50 {
        var seen=Set<Int>()
        for _ in Director.catalog {
            let id=d.stories.draw()
            precondition(id != previous); previous=id; seen.insert(id)
        }
        precondition(seen==Set(Director.catalog))
    }
    d.play(0); d.rare=0
    d.advance(8,target:-1,automatic:false,enabled:true)
    precondition(d.event==0)
    d.advance(8,target:-1,automatic:true,enabled:true)
    precondition(Director.catalog.contains(d.event) && (120...270).contains(d.rare))
    print("36 hover targets, dwell, charge, unlock, queue and 800 story choices OK")
}
