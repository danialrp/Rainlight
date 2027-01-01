// Positions are in plate pixels. Both the flock and the single crow use the
// same shoulder, elbow and wrist chain and the same pair of painted cels.
float2 leadBird(float t) {
    float a=smoothstep(.79,5.62,t);
    float rise=smoothstep(.78,2.29,t);
    float high=135.+8.*sin(8.*a-.7)+5.*sin(14.*a);
    float x=560.+1230.*a-125.*smoothstep(.61,1.94,t)*(1.-smoothstep(2.,3.31,t));
    return float2(x,mix(561.45,high,rise));
}
struct FlockVertex {
    float4 pos [[position]];
    float2 sampleUV;
    float3 tint;
    float opacity;
    float2 eye;
};

struct Flight {
    float2 center;
    float scale, alpha, heading, facing, perch;
};

Flight soloFlight(constant Params &u) {
    bool tracking=u.cue6.x==83.;
    float t=tracking?u.cue6.y:localTime(0,u);
    float alpha=tracking?smoothstep(.0,.36,t)*(1.-smoothstep(5.18,5.95,t)):saturate(beatFor(0,u));
    float arrive=smoothstep(.12,1.83,t);
    float leave=smoothstep(3.14,4.01,t);
    float perch=tracking?1.-smoothstep(.44,.93,t):smoothstep(1.46,1.96,t)*(1.-smoothstep(3.04,3.43,t));
    float2 pos=leadBird(t);
    if(!tracking) {
        pos=mix(float2(316.,274.),float2(560.,561.45),arrive);
        pos+=float2(109.,-53.)*sin(arrive*3.141593)+float2(132.*leave*leave,-227.*leave);
    }
    float size=tracking?96.+43.*smoothstep(.7,2.7,t)-32.*smoothstep(3.2,5.6,t):mix(78.,96.,arrive);
    float heading=tracking?-.65*softLine(t-1.48,.63):.26*sin(arrive*3.14)-.75*leave;
    // Anchor the toes to the sloping rim, not the center of the bird.
    pos=mix(pos,float2(554.,588.3),smoothstep(.0,.80,perch));
    return {pos,size,alpha,heading,1.,perch};
}
Flight flockFlight(float t,uint i) {
    float seed=float(i);
    float a=hash21(float2(seed,4.2)),b=hash21(float2(seed,8.1)),c=hash21(float2(seed,11.));
    bool near=i>=12;
    float clear=smoothstep(1.98,2.56,t)*(1.-smoothstep(3.50,4.12,t));
    float scale,alpha,heading;
    float facing=i%2==0?-1.:1.;
    float2 center;
    if(near) {
        // Three pairs at different depths. Each passes through the cloak
        // on a continuous arc, so none have to fly backwards to return.
        float row=floor((seed-12.)*.5);
        float delay=.15*facing+.08*b;
        float age=t-delay;
        float path=age-(1.31+.64*row);
        float x=(147.+34.*row)*path;
        float y=552.+92.*row-(178.-32.*row)*path+24.*sin(3.*age+seed);
        center=float2(438.+facing*x,y);
        float displace=128.*(1.-clear)*softLine(y-451.,118.)*softLine(x,145.);
        center.x+=facing*displace;
        scale=(.297+.045*row+.042*b)*(.84+.19*softLine(path-1.,1.32));
        alpha=smoothstep(-.39,.18,path)*(1.-smoothstep(1.81,2.79,path));
        heading=-.39+.15*row+.13*cos(3.*age+seed);
    } else {
        // Distant birds cross the skyline, then bank down behind the
        // returning foreground birds. Keep the leading edge of the flock loose.
        float row=floor(seed*.5);
        float launch=.49+.215*row+.18*c;
        float travel=saturate((t-launch)/(2.85+.63*b));
        float lift=sin(3.14159*travel);
        float x=(420.+475.*a)*travel;
        float y=607.+78.*b-lift*(570.-91.*c)+38.*cos(7.*travel+seed);
        center=float2(420.+facing*(x+63.*b),y);
        center.x+=facing*101.*softLine(y-455.,114.)*softLine(x,156.);
        float depth=smoothstep(.0,.43,travel);
        scale=mix(.184+.03*c,.091+.063*b,depth);
        alpha=smoothstep(.0,.108,travel)*(1.-smoothstep(.72,.98,travel));
        heading=-.67*cos(3.14159*travel);
    }
    alpha*=smoothstep(.35,.99,t)*(1.-smoothstep(4.74,5.59,t));
    for(int id=0;id<12;id++) {
        float proximity=length((center-heads[id])*float2(.8,1.));
        alpha*=mix(smoothstep(47.,92.,proximity),1.,id==0 ? clear:0.);
    }
    return {center,scale*354.,alpha,heading,facing,0.};
}

// Local axes: bill forward, span away from the camera, height above the back.
// On recovery the wrist folds in and sweeps back. On the power stroke the
// outer primaries trail the elbow, then fan out at the bottom of the stroke.
float3 featherPoint(float span,float chord,float phase,float side,float glide,float perch) {
    float drive=1.-glide;
    float fold=drive*smoothstep(-.22,.85,-sin(phase));
    float shoulder=.13+drive*.91*cos(phase);
    float elbow=.09+drive*1.04*cos(phase-.33)+.24*fold;
    float wrist=.04+drive*1.11*cos(phase-.72)-.29*fold;
    // Scale the three bone lengths together, keeping the chord and feather UVs intact.
    constexpr float spanScale=.865;
    float inner=spanScale*min(.23,span);
    float mid=spanScale*clamp(span-.23,0.,.28);
    float outer=spanScale*max(0.,span-.51);
    float sweep=.09+.58*fold+.86*perch;
    float2 extension=inner*float2(cos(shoulder),sin(shoulder))+
        mid*float2(cos(elbow),sin(elbow))+
        outer*float2(cos(wrist)*cos(sweep),sin(wrist));
    float bend=sin(phase-.64)*drive;
    float twist=(chord-.14)*(.12+.39*bend)*smoothstep(.04,.83,span);
    float camber=.03*sin(saturate(chord/.33)*3.14159);
    float forward=.084-chord+.076*sin(3.14159*span)-outer*sin(sweep)-.075*fold*span;
    float3 wing=float3(forward,side*(.039+extension.x),extension.y+twist+camber+.016);
    float3 tucked=float3(-span*.58-.27*chord,side*.036,.027-.24*chord);
    return mix(wing,tucked,perch);
}
vertex FlockVertex flockVertex(uint k [[vertex_id]],uint i [[instance_id]],constant Params &u [[buffer(0)]]) {
    bool single=u.story.x!=1.;
    Flight bird=single?soloFlight(u):flockFlight(u.story.y,i);
    uint tile=k/6;
    bool resting=tile==144;
    bool wing=tile<64 || (tile>=80 && tile<144);
    // Only one body owns the silhouette. The wings finish folding independently.
    constexpr float contact=.72;
    bool planted=bird.perch>=contact;
    float alpha=bird.alpha*(wing?1.-smoothstep(.50,contact,bird.perch):
                           resting?smoothstep(.16,.30,bird.perch):float(!planted));
    if(alpha<.0001) return {float4(-3.,-3.,0.,1.),float2(0.),float3(0.),0.,float2(0.)};
    float2 corner=float2(k%6==1 || k%6==4 || k%6==5,k%6==2 || k%6==3 || k%6==5);
    float t=single?(u.cue6.x==83.?u.cue6.y:localTime(0,u)):u.story.y;
    float seed=float(i);
    float speed=single?19.15:17.8+4.9*hash21(float2(seed,4.2));
    float phase=t*speed+seed*3.83+.39*sin(4.3*t+seed);
    float glide=.49*smoothstep(.76,.998,sin(3.2*t+seed*1.7))*(1.-bird.perch);
    float bank=.19*sin(2.13*t+seed*5.21)+.056*cos(seed*3.);
    float settle=smoothstep(0.,contact,bird.perch);
    float yaw=mix(.425+.125*sin(1.77*t+seed*2.2),.30,settle);
    float stance=.125+.018*sin(t*3.3);
    constexpr float2 perchEye=float2(1334.,191.);
    constexpr float2 toes=float2(847.,842.);
    constexpr float2 flightEye=float2(1128.,229.);
    constexpr float2 shoulder=float2(818.,247.);
    float pitch=mix(bird.heading+.044*cos(phase-.58)*(1.-glide),-.38,settle);
    float2 bodyScale=float2(cos(yaw)+.09*settle,1.12+.32*settle);
    float2 shift=float2(0.,.021*cos(phase-.79)*(1.-glide)*(1.-settle));
    if(settle>0. && !planted) {
        // Register both cels at the iris. The wings follow the same anchor.
        float2 iris=(flightEye-shoulder)/1254.*bodyScale;
        iris.y+=.17*sin(yaw)*iris.x;
        shift+=settle*(turn((perchEye-toes)/1450.,stance)-turn(iris,pitch));
    }
    float2 atlas,offset,eye=float2(200.);
    float3 tint=float3(1.);
    if(resting) {
        float2 v=corner*float2(1536.,1024.);
        if(!planted) {
            // Reuse the feet from the perched cel. Extend them from under
            // the belly before contact, reversing the motion at lift-off.
            v=float2(680.,668.)+corner*float2(368.,260.);
            float extend=smoothstep(.18,contact,bird.perch);
            float2 leg=v-float2(770.,668.);
            leg.x-=leg.y*.84*(1.-extend);
            leg.y*=mix(.15,1.,extend);
            float2 hip=float2(-.16,.125)*(1.-settle);
            offset=turn((float2(770.,668.)+leg-toes)/1450.,stance)+hip;
        } else {
            offset=turn((v-toes)/1450.,stance);
        }
        atlas=v+float2(1288.,128.);
        eye=(v-perchEye)/12.;
    } else {
        if(wing) {
            bool farWing=tile<64;
            uint strip=farWing?tile:tile-80;
            float s=(float(strip/4)+corner.x)/16.;
            float h=(float(strip%4)+corner.y)/4.;
            float2 v=float2(1266.-1278.*s,648.+494.*h);
            atlas=v+float2(16.,13.);
            float span=(1246.-v.x)/1246.;
            float chord=(v.y-706.)/1125.;
            float3 point=featherPoint(span,chord,phase,farWing?1.:-1.,glide,bird.perch);
            point.yz=turn(point.yz,bank);
            point.xy=turn(point.xy,-yaw);
            float depth=1.+.19*point.y;
            offset=float2(point.x,-point.z-.33*point.y)/depth;
            tint=(farWing?float3(.66,.70,.79):float3(1.,1.03,1.06))*(.95+.16*sin(phase-.5));
        } else {
            float2 v=float2(-12.+1278.*(float(tile-64)+corner.x)/16.,118.+291.*corner.y);
            atlas=v+float2(16.,13.);
            eye=(v-flightEye)/8.;
            offset=(v-shoulder)/1254.;
            offset*=bodyScale;
            float tail=smoothstep(.19,.55,-offset.x);
            offset.x+=tail*.04*(1.-settle);
            offset.y*=1.-.48*tail*settle;
            offset.y+=tail*.038*sin(phase-.93)*(1.-settle)+.17*sin(yaw)*offset.x;
            // Level the bill as the torso tilts up and the tail fans close.
            offset.y+=settle*.31*max(0.,(v.x-flightEye.x)/1254.);
        }
        offset=turn(offset,pitch)+shift;
    }
    float2 p=bird.center+bird.scale*float2(offset.x*bird.facing,offset.y);
    if(u.look.z>.5) {
        p.y=854.+(854.-p.y)*.107;
        p.x+=sin(p.y*.81+t*4.)*4.;
        alpha*=.44*smoothstep(854.,862.,p.y)*(1.-smoothstep(935.,941.,p.y));
    }
    float2 uv=(p/float2(1672,941)-float2(.5,0))*fitScene(u.scene.y)+float2(.5,0);
    uv=(uv-u.viewport.xy)/u.viewport.zw;
    if(u.cue6.x==100.) tint*=mix(float3(1.),float3(1.47,.44,.60),eventStrength(u.cue6.y));
    return {float4(uv.x*2.-1.,1.-uv.y*2.,0.,1.),atlas/float2(2840.,1280.),tint,alpha,eye};
}
fragment float4 flockFragment(FlockVertex p [[stage_in]],texture2d<float> atlas [[texture(6)]]) {
    constexpr sampler sm(coord::normalized,address::clamp_to_edge,filter::linear,mip_filter::linear);
    float4 cell=atlas.sample(sm,p.sampleUV,bias(-.43));
    cell.rgb*=p.tint;
    // Catch the moon on the leading edge. Keep the black underside intact.
    float above=atlas.sample(sm,p.sampleUV-float2(0.,.0038),bias(-.43)).a;
    cell.rgb+=float3(.48,.087,.086)*max(0.,cell.a-above);
    float r=length(p.eye);
    float aa=clamp(fwidth(r)*.48,.15,.93);
    float iris=smoothstep(.24-aa,.24+aa,r)*(1.-smoothstep(1.06-aa,1.06+aa,r));
    cell.rgb+=float3(.96,.039,.021)*cell.a*(iris+.41*softLine(r,2.05));
    return cell*p.opacity;
}
