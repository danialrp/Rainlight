import Foundation

enum Lighting {
    static func occlusion(_ t:Float) -> Float {
        let a=0.52+0.29*sin(t*0.37)+0.17*sin(1.19*t+0.4)
        return a*a
    }
}

extension Frame {
    mutating func stage(_ code:Int, _ time:Float) {
        cue6.x=Float(code); cue6.y=time
        if code==80 || code==81 || code==84 {
            let id=code==80 ? 0 : (code==81 ? 2:4)
            cast.x=Float(id/2*4)+min(3.999,time)
            story.z=Float(id)
        }
        if (100...111).contains(code) {
            let id=code-100
            let time4=min(3.999,time*2/3)
            cast.x=Float(id/2*4)+time4; story.z=Float(id)
        }
        if code==87 {
            let step=min(2,Int(time/6))
            let seq=[2,83,33]
            let e=seq[step], a=time-Float(step*6)
            story=SIMD4(Float(e),a,e==2 ? 4:-1,-10)
            cue6.x=Float(e); cue6.y=a
            cast.x=e==2 ? 8+min(3.999,a):0
        }
        if code==37 {
            // One continuous eleven-second shot. Eye ignition, eclipse,
            // disappearance, flock return and final recovery overlap.
            look.w=time
            story.x=time>=4 && time<10 ? 1:0
            story.y=max(0,time-4)
            story.z=0
            cast.x=min(time,3.999)
        }
    }
}
