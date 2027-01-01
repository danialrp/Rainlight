// Joint and prop coordinates are relative to the unprojected 1672 x 941 plate.
float2 wingPath(float t) {
    float s=smoothstep(.16,1.96,t)*(1.-smoothstep(2.04,3.87,t));
    return float2(1610.,590.)+float2(-45.*s+32.*sin(3.14159*s)*cos(1.57*t),-241.*s);
}
float3 props(float3 c,float2 p,constant Params &u,texture2d<float> plate,texture2d<float> clean) {
    constexpr sampler sm(coord::normalized,address::clamp_to_edge,filter::linear);
    float2 size=float2(1672,941);
    if(u.cast.y<.5 && !(p.x<190. && p.y>638. && p.y<752.)) return c;
    if(p.x>1551. && p.y>555. && p.y<619.) {
        float cover=insideBox(p,float2(1553,558),float2(1666,619),5.);
        bool launch=u.story.x==33. || (u.cue6.x==109. && u.actor.w>.5);
        float k=launch ? launchCover(u.story.y) : beatFor(9,u);
        c=mix(c,clean.sample(sm,p/size).rgb,cover*saturate(k));
    }
    if(p.x<190. && p.y>638. && p.y<752.) {
        float t=localTime(3,u);
        float gain=saturate(cueGain(3,u));
        float2 d=pendantOffset(t)*gain;
        float2 knot=float2(125.5,714.);
        float cap=insideBox(p,float2(81,650),float2(168,748),7.);
        float3 bg=clean.sample(sm,p/size).rgb;
        // Only the narrow connector pivots. Never drag the painted cloak
        // or the two stationary upper arms of the chain with the medal.
        float3 metal=mix(c,bg,smoothstep(679.,683.,p.y));
        float theta=.27*sin((t-.2)*4.7)*exp(-.41*t)*envelope(t)*gain;
        float2 v=turn(p-knot-d,.13-theta)*float2(1.055,1.);
        float2 l=float2(-15.58,-9.),r=float2(15.58,-9.),tip=float2(0,18.);
        float tri=min(segmentDist(v,l,r),min(segmentDist(v,l,tip),segmentDist(v,r,tip)));
        float ring=abs(length(v)-19.);
        float bevel=min(ring-2.9,tri-1.88);
        float2 pin=knot+d+turn(float2(0,-22.),theta-.13);
        float2 hook=p-pin;
        bevel=min(bevel,segmentDist(p,float2(127.8,678.),pin-float2(0.,2.5))-1.28);
        bevel=min(bevel,abs(length(hook*float2(1.3,.83))-3.1)-1.36);
        float sheen=.38+.24*softLine(bevel+1.46,.83)+.15*cos(v.y*.31+theta)+.086*sin(v.x*.41);
        float3 silver=float3(.81,.88,1.)*sheen+float3(.22,.065,.05)*softLine(v.x+10.,4.);
        metal=mix(metal,float3(.021,.016,.038),1.-smoothstep(.16,1.3,bevel));
        metal=mix(metal,silver,1.-smoothstep(-.81,.17,bevel));
        c=mix(c,metal,cap);
    }
    if(all(abs(p-float2(1310,722))<float2(42,30))) {
        float t=localTime(7,u),k=saturate(beatFor(7,u));
        if(u.story.x==34.) { t=u.story.y*.664; k=eventStrength(u.story.y); }
        if(k>.0) {
            float3 bg=clean.sample(sm,p/size).rgb;
            for(int f=2;f>=0;f--){
                float j=float(f);
                float2 root=f==0 ? float2(1316.,717.) : (f==1 ? float2(1326.,726.) : float2(1331.,734.));
                float2 tip=fingerTip(j,t);
                float2 mid=mix(tip,root,.56)+float2(0.,f==1 ? -4.1 : -2.3);
                float along=saturate((p.x-tip.x)/(root.x-tip.x));
                float radius=(f==1 ? 3.89:3.21)*(1.-.92*smoothstep(.58,1.,along));
                float dist=min(segmentDist(p,mid,tip),segmentDist(p,mid,root))-radius;
                float3 skin=float3(.88,.644,.584)*(.99-.065*j+.074*softLine(dist+2.4,1.6));
                if(f<2) {
                    float nail=length(turn(p-tip-float2(1.21,-.3),-.22)/float2(1.82,.86));
                    skin=mix(skin,float3(.24,.021,.049),1.-smoothstep(.69,1.28,nail));
                }
                skin=mix(skin,float3(.061,.031,.051),smoothstep(-.72,.4,dist));
                bg=mix(bg,skin,1.-smoothstep(.36,1.14,dist));
            }
            c=mix(c,bg,k*insideBox(p,float2(1279,697),float2(1345,745),7.));
        }
    }
    return c;
}
float3 persona(float3 c,float2 p,int who,constant Params &u,texture2d<float> viper,texture2d<float> art) {
    int slot=int(fmod(u.cast.x,24.)/4.)*2;
    float t=localTime(slot,u),a=beatFor(slot,u),b=beatFor(slot+1,u),s=localTime(slot+1,u);
    if(slot==0) {
        if(a>.001 && p.x<640. && p.y<622.) {
            float drop=39.*smoothstep(1.69,3.36,t);
            float2 v=p-float2(413.4,463.);
            float path=1.4*sin(.115*v.y)+v.y*.099;
            float tear=band(v.x-path,.86)*smoothstep(-.8,2.,v.y)*(1.-smoothstep(drop-1.,drop+.2,v.y));
            float bead=halo(v,float2(1.4*sin(.115*drop)+.099*drop,drop),float2(1.76,2.38));
            c=mix(c,float3(.39,.004,.026),saturate((tear+bead)*a*smoothstep(1.69,2.12,t)));
        }
        if(b>.001 && p.x<444. && p.y<274.) {
            float2 v=turn(p-float2(368,146),.418);
            float spread=14.+3.2*sin(4.8*s-v.y*.04);
            float w=abs(v.x);
            float tooth=fract((v.y-.76*w+2.*sin(s*4.+.1*v.y))/13.);
            float scale=softLine(tooth-.48,.13)*smoothstep(6.,14.,w)*(1.-smoothstep(spread,spread+4.,w));
            c+=float3(.19,.53,.62)*b*scale*(1.-smoothstep(55.,81.,abs(v.y)));
        }
    }
    if(slot==6 && a>.0 && length(p-float2(1215,224))<121.) {
        float2 q=p-float2(1215.3,223.45);
        float r=length(q);
        // Whole turns across atan2's branch cut. Taper inward into the mask aperture.
        float angle=atan2(q.y,q.x+.001);
        float flow=angle+2.49*log(1.+r*.067)+t*2.17;
        float boundary=smoothstep(7.,37.,r)*(1.-smoothstep(69.,120.,r));
        float dark=pow(.5+.5*cos(4.*flow+.24*sin(angle+t)),5.);
        float streak=pow(.5+.5*cos(4.*flow+.84+.24*sin(angle+t)),94.);
        float glint=pow(.5+.5*cos(3.*angle-3.2*t+.047*r),2.);
        c*=1.-.47*a*boundary*dark;
        c+=a*float3(.62,.48,.35)*boundary*streak*(.18+.73*glint);
    }
    if(slot==8) {
        if(a>.0 && u.cue6.x!=108. && u.story.x!=35. && who!=11) {
            c=serpent(c,p,t*1.5,saturate(cueGain(8,u)),viper);
        }
        if(b>.0 && (u.cue6.x!=109. || u.actor.w<.5) && p.x>1480.) c=creature(c,p,wingPath(s),s,b,44.-9.*sin(.785*s),art);
    }
    return c;
}
