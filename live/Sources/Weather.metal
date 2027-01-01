#include <metal_stdlib>
using namespace metal;
// Matched to ScenePass in Pipelines.swift. The generic fragment also handles
// offscreen masks and the fixed camera when the relief mesh is disabled.
constant int scenePass [[function_constant(0)]];
constant bool ordinaryFrame = scenePass == 1;
constant bool cinematicFrame = scenePass == 0 || scenePass == 2;
constant bool secretFrame = scenePass == 0 || scenePass == 3;
constant bool armorFrame = scenePass == 0 || scenePass == 4;
struct V { float4 pos [[position]]; float2 uv; };
struct Params { float4 scene; float4 cast; float4 viewport; float4 look; float4 motion; float4 story; float4 actor; float4 cue6; float4 system; float4 custom; };
vertex V screenVertex(uint i [[vertex_id]]) {
    float2 p=float2((i<<1)&2,i&2);
    return {float4(p.x*2-1,1-2*p.y,0,1),p};
}
float hash21(float2 p) {
    float3 q=fract(float3(p.xyx)*float3(.1031,.1030,.0973));
    q+=dot(q,q.yzx+33.33);
    return fract((q.x+q.y)*q.z);
}
float noise2(texture2d<float> tex,float2 p) {
    constexpr sampler smp(coord::normalized,address::repeat,filter::linear);
    float2 f=fract(p);
    return tex.sample(smp,(floor(p)+.5+f*f*(3.-2.*f))/512.).r;
}
float clouds(texture2d<float> tex,float2 p) {
    float n=0, w=.53;
    for(int k=0;k<5;k++) {
        n+=noise2(tex,p)*w;
        p=float2(p.x*1.72-p.y*1.14,p.y*1.72+p.x*1.14)+13.;
        w*=.49;
    }
    return n;
}
// Millimetre-scale streaks, in projected cells at three independent depths.
float streak(float2 p,float t,float layer,float wind,float density,float pix) {
    float scale=1.-layer*.29;
    float2 grid=float2(175.,8.5)*scale;
    float2 q=float2(p.x+p.y*wind,p.y)*grid;
    float lane=floor(q.x);
    float h=hash21(float2(lane,layer+7.7));
    q.y-=t*(7.+h*4.5+layer*1.3);
    q.y+=h*27.;
    float2 id=floor(q);
    float rnd=hash21(id+43.1*layer);
    float2 z=fract(q);
    float dx=abs(z.x-(.12+.76*hash21(id+19.3)));
    float width=max(.038,pix*grid.x*.94);
    float l=.06+.30*rnd;
    float profile=smoothstep(.5-l,.5+l,z.y)*(1.-smoothstep(.5+l*.66,.5+l,z.y));
    return float(rnd<density)*profile*(1.-smoothstep(.0,width,dx))*(.15+.85*h)*min(1.,.06/width);
}
float3 skyline(float2 p, float layer, float3 sky, float t) {
    float rate=37.-layer*8.;
    float u=p.x*rate+layer*17.38;
    float id=floor(u), local=fract(u);
    float seed=hash21(float2(id,layer+49.));
    float h=.036+pow(seed,3.)*(.18+.045*layer)+.036*layer;
    float dx=abs(local-.5);
    float y=.703-p.y;
    float outline=h+.012*step(dx,.32)+.014*step(dx,.15);
    float mast=step(dx,.017)*step(y,outline+seed*.061);
    float wall=step(dx,.485)*step(y,outline);
    float3 color=mix(float3(.028,.045,.083),sky,.50-.21*layer);
    color+=.048*float3(.42,.58,.90)*float(local<.15);
    float2 w=float2(local*7.,y*105.);
    float bulbs=hash21(floor(w)+float2(id*33.,layer*18.));
    float glow=step(.765,bulbs)*step(.57,fract(w.x))*step(.62,fract(w.y))*step(y,h);
    float3 tint=mix(float3(.39,.63,.84),float3(1.,.54,.23),seed);
    color+=glow*tint*(.35+.55*seed);
    float2 tip=float2((local-.5)/rate,y-h-.026-seed*.061);
    float beacon=exp(-length(tip)*530.)*(.55+.45*sin(2.1*t+id));
    return mix(sky,color,max(wall,mast)) + beacon*float3(1.,.14,.035);
}
float3 harbour(float2 p,float t,texture2d<float> tex) {
    float water=max(0.,p.y-.702);
    float2 q=p;
    if(water>0.) {
        float rip=noise2(tex,float2(27.*p.x,470.*water-t*1.25))-.5;
        q.y=.702-water*.84+rip*water*.24;
        q.x+=rip*(.018+water*.37);
    }
    float dist=length(q-float2(.02,.30));
    float n=clouds(tex,q*float2(3.6,8.2)+float2(-t*.029,1.2));
    float3 horizon=float3(.405,.485,.606);
    float3 zenith=float3(.024,.048,.111);
    float3 sky=mix(zenith,horizon,smoothstep(-.08,.77,q.y));
    float3 scarlet=float3(1.,.182,.101);
    sky+=scarlet*.63*exp(-dist*5.);
    float disk=1.-smoothstep(.104,.105,dist);
    float crater=clouds(tex,q*45.);
    sky=mix(sky,scarlet*(.72+.58*crater)+.12,disk);
    sky=mix(sky,zenith*.76+.113*n,smoothstep(.38,.81,n)*.94);
    for(int i=0;i<3;i++) sky=skyline(q,float(i),sky,t);
    if(water>0.) {
        sky*=float3(.60,.71,.78)*(.9-water*1.6);
        float glitter=noise2(tex,float2(p.x*34.,water*700.-t*1.5));
        sky+=scarlet*pow(glitter,3.)*exp(-abs(q.x-.02)*11.)*.65;
    }
    return sky*(1.-.29*length(p-float2(0,.5)));
}
// AKATSUKI_SCENE
fragment float4 weatherFragment(V in [[stage_in]], constant Params &u [[buffer(0)]],texture2d<float> tex [[texture(0)]],texture2d<float> plate [[texture(1)]],device const float *profile [[buffer(1)]],texture2d<float> behind [[texture(2)]],texture2d<uint,access::read> parts [[texture(3)]],texture2d<float> fillPlate [[texture(4)]],texture2d<float> clean [[texture(5)]],texture2d<float> crow [[texture(6)]],texture2d<float> viper [[texture(7)]],texture2d<float> art [[texture(8)]],texture2d<float> armor [[texture(9)]]) {
    float t=u.scene.x, aspect=u.scene.y, pix=u.scene.z;
    float2 uv=u.viewport.xy+in.uv*u.viewport.zw;
    float2 p=float2((uv.x-.5)*aspect,uv.y);
    // Diagnostic pass. Compare interpolated artwork UV to the actual pixel centre.
    if(u.story.x==24. || u.story.x==25. || u.custom.w<0.) {
        float2 d=in.uv*float2(aspect,1.)/pix-in.pos.xy;
        return float4(length(d)*16./255.,0.,0.,1.);
    }
    if(u.story.x>=60. && u.story.x<=72.) {
        float2 st=in.uv;
        int id=ownerAt(parts,st*float2(1672,941));
        constexpr sampler linearPlate(coord::normalized,address::clamp_to_edge,filter::linear);
        if(id!=(int(u.story.x)==72?-1:int(u.story.x)-60)) return float4(0.);
        return float4(plate.sample(linearPlate,st).rgb,1.);
    }
    float2 rainUV=p;
    float pressure=0.;
    if(u.scene.w>1.5 && u.cast.y>.5 && (u.story.z<0. || u.story.z==4.)) {
        float age=cue(u.cast.x,2.);
        if(age>.94 && age<2.65) {
            float2 src=imageUV(uv,aspect)*float2(1672.,941.);
            pressure=ringFront(src,age)*cueGain(4,u);
            float2 direction=src-float2(790,414);
            rainUV-=pressure*.054*direction/max(length(direction),1.);
        }
    }
    if(u.scene.w>1.5 && cueGain(6,u)>.001 && abs(uv.y-.24)<.21) {
        float2 target=(float2(1215,224)/float2(1672,941)-float2(.5,0))*fitScene(aspect)+float2(.5,0);
        float2 d=(uv-target)*float2(aspect,1.);
        float k=beatFor(6,u)*(1.-smoothstep(.024,.145,length(d)));
        if(k>.00001) rainUV+=turn(d,k*2.34)-d;
    }
    float blast=0.;
    if(u.scene.w>1.5 && u.story.x==2.) {
        float2 pos=imageUV(uv,aspect)*float2(1672.,941.);
        float2 radial=pos-float2(791.,423.);
        blast=burstWave(pos,u);
        rainUV-=blast*.153*radial/max(length(radial),1.);
        pressure=max(pressure,blast);
    }
    // Steady rainfall. Only the local animation clock drives drift and gusts.
    float wind=.156+.032*sin(t*.48)+.014*sin(t*.93);
    float density=.50+.075*sin(.38*t);
    float rain=streak(rainUV,t,0.,wind,density,pix)*.32+
               streak(rainUV,t,1.,wind*1.12,density*.78,pix)*.53+
               streak(rainUV,t,2.,wind*.86,density*.43,pix)*.79;
    if(u.scene.w>1.5 && (int(u.cast.z)&8)!=0) {
        float2 s=imageUV(uv,aspect)*float2(1672.,941.);
        float gust=.5+.5*sin(.68*t+2.6*p.x+1.41*sin(.29*t));
        float rainfall=rain*(.35+.48*gust)+closeRain(rainUV,t,pix);
        // Keep the approved eye animation clear, especially at the peak glint.
        float faceBand=smoothstep(136.,184.,s.y)*(1.-smoothstep(524.,600.,s.y));
        float back=skylineVisibility(s,profile);
        float strength=mix(1.,.41,faceBand*(1.-back));
        strength*=smoothstep(23.,60.,length((s-float2(439,454))*float2(.68,1.64)));
        rain+=rainfall*strength;
    }
    float2 drift=p*float2(3.4,7.1)+float2(-t*.057,t*.023);
    float veil=clouds(tex,drift-1.4*blast*float2(p.x,p.y-.45));
    if(u.scene.w>1.5) return float4(akatsuki(uv,u,plate,tex,rain*(1.+1.75*pressure),veil,profile,behind,parts,fillPlate,clean,crow,viper,art,armor),1.);
    float mist=smoothstep(.30,.81,veil)*(.036+.20*smoothstep(.57,1.,p.y));
    float3 tint=float3(.46,.61,.77);
    float a=clamp(mist+rain,0.,.94);
    float3 rgb=mix(tint,float3(.85,.92,1.),saturate(rain*3.))*a;
    if(u.scene.w>.5) return float4(rgb+(1.-a)*harbour(p,t,tex),1.);
    return float4(rgb,a);
}
