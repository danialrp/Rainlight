float3 together(float3 c,float2 p,int who,constant Params &u,texture2d<float> art){
    float e=u.cue6.x,t=u.cue6.y;
    if(e==80. && (int(u.look.x)&(1<<6))==0) {
        float a=clamp(t-1.22,0.,3.999);
        if(length(p-float2(1215,224))<81.) c=kamui(c,p,a,envelope(a));
        float delay=1.74+length(p-float2(438,455))*.0017;
        float glow=softLine(t-delay,.24);
        c+=float3(.38,.022,.017)*glow*halo(p,float2(1215,224),float2(128,95));
    }
    if(e==81. || e==2. || e==84.) {
        float a=min(t,3.999);
        if(who==2 && e!=81.) c=rinnegan(c,p-float2(751.5,205.6),a,envelope(a),1.);
        if(who==4 && e==81.) {
            c=rinnegan(c,p-float2(764.1,388.9),a,envelope(a),1.);
            c=rinnegan(c,p-float2(817.7,391.6),a,envelope(a),1.);
        }
        if(who==4 || who==2) c+=float3(.13,.055,.27)*halo(p,heads[who],float2(49,19))*envelope(a)*(.6+.4*cos(7.*a));
    }
    if((e==33. || (e==109. && u.actor.w>.5)) && t<3.47 && p.x>1250.) {
        // One bird leaves the clean hand after the painted bird has faded.
        float s=smoothstep(.48,3.34,t);
        float2 pos=mix(float2(1611.,589.),float2(1334.,86.),s)
                  +float2(86.*sin(3.14159*s),-113.*sin(3.14159*s));
        float k=launchCover(t)*(1.-smoothstep(3.26,3.47,t));
        float2 samplePoint=p;
        if(p.y>854.) {
            pos.y=854.+(854.-pos.y)*.107;
            pos.x+=sin(p.y*.82+t*3.)*6.;
            samplePoint.y=pos.y+(p.y-pos.y)*5.;
            k*=.27;
        }
        c=creature(c,samplePoint,pos,t,k,45./(1.+2.16*s),art);
    }
    if(e==33. && who>=0) {
        float2 v=p-heads[who];
        float roll=softLine(t-3.53-length(p-float2(1334,86))*.00029,.24);
        float edge=clamp(.6+v.x*sign(1334.-p.x)*.009-v.y*.005,.11,1.);
        c+=float3(.63,.27,.082)*roll*edge*(1.-.62*c);
    }
    return c;
}
