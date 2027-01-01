// Landmarks in the approved plate; paired rows match the character menu.
constant float2 heads[12]={{438,455},{506,145},{745,205},{144,455},{790,391},{1439,249},
                           {1222,222},{1321,525},{1024,210},{1514,475},{261,205},{1092,472}};
constant float4 sockets[12]={{413,460,464,450},{488,138,525,150},{751,206,0,0},{120,465,163,448},
    {764,389,818,392},{1423,247,1454,251},{0,0,0,0},{1301,519,1343,532},{1007,211,1042,210},
    {1509,474,0,0},{243,206,282,205},{1072,468,1117,479}};
constant float2 socketWidth[12]={{10,9},{8,6},{9,0},{7,9},{11,11},{7,6},{0,0},{9,6},{6,6},{10,0},{7,7},{9,7}};
constant float2 slant[12]={{.22,.034},{-.2,-.32},{0,0},{.23,.18},{0,-.11},{0,-.12},{0,0},{-.12,-.32},{.09,-.10},{-.13,0},{0,0},{-.13,-.39}};
int headNear(float2 p) {
    if(p.y<301.) {
        if(p.x<381.) return 10;
        if(p.x<622.) return 1;
        if(p.x<883.) return 2;
        if(p.x<1120.) return 8;
        return p.x<1332.?6:5;
    }
    if(p.x<289.) return 3;
    if(p.x<618.) return 0;
    if(p.x<945.) return 4;
    if(p.x<1204.) return 11;
    return p.x<1415.?7:9;
}
float breathing(float t,float seed) {
    float k=t*(1.19+.045*seed)+seed*4.72;
    return sin(k-.24*cos(k)+.12*sin(.57*t+seed));
}
float eyelidPhase(float t,int id) {
    float period=4.48+2.9*hash21(float2(id,2.2));
    float epoch=t/period+.83*hash21(float2(id,66.));
    float now=fract(epoch)*period-.37-1.3*hash21(float2(id,floor(epoch)));
    return smoothstep(0.,.082,now)*(1.-smoothstep(.107,.228,now));
}
float2 leadBird(float t);
float eventStrength(float t);
float3 livingEyes(float3 c,float2 px,constant Params &u,texture2d<float> plate) {
    int id=headNear(px);
    if(id==6) return c+float3(.9,.07,.025)*softLine(u.story.w-1.15,.25)*halo(px,float2(1215.,224.),float2(9.,7.));
    if(any(abs(px-heads[id])>float2(53.,23.))) return c;
    // Each member of a pair has an independent clock and may be muted.
    float performing=smoothstep(.0,.4,beatFor(id,u));
    float t=u.scene.x;
    int side=(sockets[id].z>0. && px.x>heads[id].x)?1:0;
    float2 origin=side==0?sockets[id].xy:sockets[id].zw;
    float2 v=turn(px-origin,slant[id][side]);
    float rx=socketWidth[id][side];
    float ry=rx*.406;
    float bend=1.-v.x*v.x/(rx*rx);
    if(bend<0. || abs(v.y)>ry+1.) return c;
    float cover=smoothstep(.0,.37,bend);
    float arc=ry*sqrt(bend);
    float eye=cover*(1.-smoothstep(arc-.55,arc+.33,abs(v.y)));
    float wake=softLine(u.story.w-.13*float(id)-.37,.28);
    if(wake>.005) c+=eye*wake*float3(.72,.26,.12);
    if(u.motion.x<.5 || performing>=1. || wake>.05) return c;
    if(u.story.y>.32 && u.story.y<5.76 && ((id==0 && u.story.x==1.) || (id==11 && u.story.x==4.))) return c;
    float3 resting=c;
    float2 gaze=float2(.61*sin(1.17*t+id)+.38*sin(.28*t),.29*cos(.65*t+id))+.41*u.motion.yz;
    if(id==0 || id==4) {
        float2 cursor=imageUV(u.motion.yz+.5,u.scene.y)*float2(1672,941);
        float2 direction=cursor-heads[id];
        gaze+=direction/max(length(direction),114.)*float2(1.18,.61);
    }
    if(u.cue6.x==83.) {
        float2 d=leadBird(u.cue6.y)-heads[id];
        float k=smoothstep(.0,.5,u.cue6.y)*(1.-smoothstep(5.,6.,u.cue6.y));
        gaze=mix(gaze,d/max(85.,length(d))*float2(1.84,.92),k);
    }
    if(u.cue6.x==85.) gaze*=1.-smoothstep(0.,.72,u.cue6.y)*(1.-smoothstep(1.34,2.28,u.cue6.y));
    constexpr sampler sampleEye(coord::normalized,address::clamp_to_edge,filter::linear);
    float3 original=plate.sample(sampleEye,px/float2(1672,941)).rgb;
    float3 moved=plate.sample(sampleEye,(px-gaze)/float2(1672,941)).rgb;
    c+=eye*(moved-original);
    float blink=eyelidPhase(t,id);
    if(blink>.001) {
        float edge=mix(-arc,arc*.69,blink);
        float3 lid=plate.sample(sampleEye,(origin+float2(0,ry+3.1))/float2(1672,941)).rgb;
        float3 skin=lid*(.77+.14*(v.y/ry));
        c=mix(c,skin,eye*smoothstep(-.27,.29,edge-v.y));
        c=mix(c,float3(.027,.018,.033),cover*blink*softLine(v.y-edge,.81));
    }
    return mix(c,resting,performing);
}
// A continuous perspective relief mesh. Anchors at the base of the figures
// and collar bones fix the shoulders, ribs expand along the surface normals.
// Hair and the free cloth edge have separate root weights and travelling waves.
float3 posePoint(float2 p,float t,int owner) {
    float3 delta=float3(0.);
    if(owner>=0) {
        int i=owner;
        float2 d=p-heads[i];
        float seed=float(i);
        float b=breathing(t,seed);
        float anchor=(1.-smoothstep(132.,192.,abs(d.x)))*(1.-smoothstep(329.,424.,d.y))*smoothstep(-140.,-92.,d.y);
        float rib=halo(d,float2(0,206),float2(96,107));
        float collar=halo(d,float2(0,103),float2(111,48));
        float head=halo(d,float2(0,-9),float2(58,72));
        float gust=sin(1.89*t+seed-.029*d.y)+.43*sin(3.71*t-.052*d.y+.31*seed);
        float hair=0.;
        if(i!=5 && i!=6 && i!=10) {
            float sides=halo(abs(d),float2(58,31),float2(17,53));
            hair=sides+halo(d,float2(0,-70),float2(60,19));
            hair*=1.-halo(d,float2(0),float2(44,31));
            if(i==9) hair+=halo(d,float2(-87,-37),float2(26,49));
        }
        delta+=anchor*float3(.0078*d.x*rib*b+hair*gust*1.62+collar*gust*.45,
            -b*(.36*head+1.7*collar+1.52*rib)+.49*hair*gust,
            3.25*rib*b+1.2*collar*gust+.8*hair*gust);
    }
    float fold=float(owner==4)*halo(p,float2(535,789),float2(155,68));
    delta.y+=fold*(3.55*sin(.021*p.x+2.35*t)+1.47*sin(.039*p.x+3.81*t));
    delta.z+=fold*4.5*sin(.021*p.x+2.35*t);
    return delta*(1.-smoothstep(822.,856.,p.y));
}
// Lock the final screen-space projection, including motion inherited from
// neighbouring meshes. The padding covers a complete triangle at the jaw.
float motionWeight(float2 p) {
    float weight=1.;
    for(int id=0;id<12;id++){
    float2 v=abs(p-heads[id]-float2(0,9));
    float2 box=float2(66,70);
    if(id==3 || id==9 || id==6) box.x=75.;
    if(id==4) box.y=67.;
    weight=min(weight,smoothstep(0.,34.,max(v.x-box.x,v.y-box.y)));
    }
    return weight;
}
vertex V reliefVertex(uint vid [[vertex_id]],uint row [[instance_id]],constant Params &u [[buffer(0)]],
                       device const float *profile [[buffer(1)]],texture2d<uint,access::read> parts [[texture(0)]]) {
    float2 st=float2(vid/2,row+vid%2)/float2(288,162);
    float2 uv=u.viewport.xy+st*u.viewport.zw;
    float2 p=imageUV(uv,u.scene.y)*float2(1672.,941.);
    int owner=any(p<0.) || any(p>=float2(1672,941)) ? -1 : int(parts.read(uint2(p*2.)).x)-1;
    float weight=motionWeight(p);
    if(weight<.0001) return {float4(st.x*2.-1.,1.-st.y*2.,0.,1.),st};
    float3 delta=u.motion.x>.5?posePoint(p,u.scene.x,owner):float3(0.);
    if(owner==1 && cueGain(1,u)>0.) {
        float2 blade=turn(p-float2(367.,146.),.418);
        delta.x+=1.85*beatFor(1,u)*sin(localTime(1,u)*4.8-.04*blade.y)*clamp(blade.x/12.,-1.,1.)*halo(blade,float2(0),float2(23,97));
    }
    if(u.cue6.x==2. && owner>=0) {
        float2 ray=p-float2(791,423);
        float dist=length(ray);
        float age=u.cue6.y-1.05-dist*.00135;
        float force=smoothstep(.0,.11,age)*exp(-3.5*max(0.,age))*sin(11.*age);
        delta.xy+=ray/max(dist,55.)*force*9.5*(1.-smoothstep(785.,868.,p.y));
    }
    float depth=sceneDepth(p,profile);
    float focal=1450.;
    float2 ray=(p-float2(836.,470.5))/focal;
    float3 world=float3(ray*depth,depth)+float3(delta.xy*depth/focal,-delta.z);
    float2 dolly=u.motion.yz*float2(16.,10.)*u.motion.w;
    float2 projected=(world.xy-dolly)*focal/world.z+float2(836.,470.5)+dolly;
    float2 xy=st+(projected-p)/float2(1672.,941.)*fitScene(u.scene.y)/u.viewport.zw;
    float pin=smoothstep(.0,.036,min(min(st.x,1.-st.x),min(st.y,1.-st.y)));
    xy=mix(st,xy,pin*weight);
    return {float4(xy.x*2.-1.,1.-xy.y*2.,0.,1.),st};
}
