import Foundation

struct Tuning:Codable {
    var level:Float=1
    var chance:Float=1
    var seconds:Float=4
    static func load(_ db:UserDefaults) -> [Tuning] {
        if let data=db.data(forKey:"tuning.v6"),let a=try? JSONDecoder().decode([Tuning].self,from:data),a.count==12,
           a.allSatisfy({(0...1.5).contains($0.level) && (0...1).contains($0.chance) && (2...10).contains($0.seconds)}) {return a}
        return Array(repeating:Tuning(),count:12)
    }
}
extension Director {
    func compose(_ f:inout Frame) {
        f.cast.x=castClock
        apply(to:&f)
        f.story=story
        f.stage(event,age)
        if following>=0 && event==100+following {
            let phase=continuedPhase
            f.cast.x=Float(following/2*4)+phase
            f.actor=SIMD4(tuning[following].level,tuning[following].level,phase,0)
        }
    }
    func apply(to f:inout Frame) {
        guard event==0 else {return}
        let even=pair*2,odd=even+1
        f.actor.x=muted[0] ? 0:tuning[even].level*gain(even)
        f.actor.y=muted[1] ? 0:tuning[odd].level*gain(odd)
        f.cast.x=Float(pair*4)+min(3.999,4*age/tuning[even].seconds)
        f.actor.z=min(3.999,4*age/tuning[odd].seconds)
        if solo>=0 {
            f.cast.x=Float(pair*4)+min(3.999,4*age/tuning[solo].seconds)
        }
    }
    func updateTiming() {
        let maxDuration=solo>=0 ? tuning[solo].seconds : max(tuning[2*pair].seconds,tuning[2*pair+1].seconds)
        next=maxDuration+rest
    }
    func playAutomatic() {
        let id=pairs.draw()
        play(id)
        for j in 0...1 { muted[j]=Float.random(in:0..<1)>=tuning[id*2+j].chance }
    }
}
