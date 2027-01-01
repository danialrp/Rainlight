// Projection is shared by the 4K plate and the paper mesh. Keep both end faces on
// narrower displays. Reserve the extra vertical field for water below the ledge.
float2 fitScene(float aspect) {
    float scale=min(aspect/(16./9.)/.990,1.);
    return float2(scale*16./9./aspect,scale);
}
float2 imageUV(float2 uv,float aspect) {
    return (uv-float2(.5,0.))/fitScene(aspect)+float2(.5,0.);
}
float halo(float2 px,float2 centre,float2 radii) {
    float2 d=(px-centre)/radii;
    return exp2(-dot(d,d));
}
float ringRain(float2 uv,float t,float seed) {
    float2 p=uv*float2(14.,44.)+seed;
    float2 id=floor(p);
    float rnd=hash21(id+seed);
    float age=fract(t*(.67+rnd*.54)+rnd*57.);
    float2 centre=.5+.22*(float2(rnd,hash21(id+71.))-.5);
    float2 offset=(fract(p)-centre)*float2(1.,1.63);
    float radius=length(offset);
    float ripple=1.-smoothstep(.0,.026,abs(radius-.39*sqrt(age)));
    return (ripple+.95*exp(-radius*26.))*(1.-age)*(1.-age)*smoothstep(.0,.04,age);
}
// CHARACTERS
float3 akatsuki(float2 screen,constant Params &u,texture2d<float> plate,
                texture2d<float> tex,float rain,float veil,device const float *profile,texture2d<float> behind,texture2d<uint,access::read> parts,texture2d<float> fillPlate,texture2d<float> clean,texture2d<float> viper,texture2d<float> art,texture2d<float> armor) {
    constexpr sampler photo(coord::normalized,address::clamp_to_edge,filter::linear);
    float t=u.scene.x;
    float2 q=imageUV(screen,u.scene.y);
    float2 px=q*float2(1672.,941.);
    float2 uv=q;
    // Fade into the border on extra-wide screens.
    float border=abs(uv.x-.5);
    uv.x=.5+sign(uv.x-.5)*(.5-abs(.5-border));
    float water=smoothstep(.910,.943,q.y);
    float ripples=0.;
    if(q.y>.91) {
        // Capillary waves on the wet roof, with short-lived impact rings.
        float2 pool=q*float2(72.,560.);
        float wave=noise2(tex,pool+float2(t*.61,-t*3.1))-.5;
        float crest=noise2(tex,pool*.38+float2(-t,1.3*t))-.5;
        float2 sampleUV=uv;
        if(uv.y>.968) {
            float d=uv.y-.968;
            sampleUV.y=.968+.0305*sin(d*26.);
            sampleUV.x+=.011*smoothstep(0.,.12,d)*wave;
        }
        sampleUV+=water*float2(.005*wave+.003*crest,.0023*crest+.0013*wave);
        uv=sampleUV;
        ripples=water*(ringRain(q,t,8.23)+ringRain(q,t,19.71));
    }
    // Colour-managed sRGB plate. Apply localized lights in approximately linear
    // light, keeping the artist's black point and using the available headroom.
    float3 src=plate.sample(photo,uv).rgb;
    int who=ownerAt(parts,px);
    bool hidden=who>=0 && ((int(u.look.x) & (1<<max(0,who)))!=0);
    if(hidden) {
        bool complete=(who==0 && (int(u.look.x)&2)==0) || (who==11 && (int(u.look.x)&256)==0) || who==6;
        src=complete ? fillPlate.sample(photo,uv).rgb : behind.sample(photo,uv).rgb;
        who = -1;
    }
    else if(cinematicFrame) src=reveal(who,src,px,uv,u,fillPlate,tex,plate);
    if(!hidden) src=props(src,px,u,plate,clean);
    int layers=int(u.cast.z);
    if(who<0 && px.y<445. && px.y>44.) {
        float3 lamps=float3(t,float((layers&2)!=0),u.system.y);
        src=village(src,px,lamps);
    }
    float3 c=src*src;
    if((u.story.x==1. && who==0) || (u.story.x==3. && who==6 && !(px.x<1136. && px.y>411.)) || (u.story.x==4. && who==11)) {
        if(eventStrength(u.story.y)>.96) who = -1;
    }
    float y=dot(src,float3(.2126,.7152,.0722));
    float red=smoothstep(.05,.45,src.r-src.b);
    float moon=halo(px,float2(836,111),float2(169,144));
    float glow=halo(px,float2(836,125),float2(317,186));
    float pulse=.50+.29*sin(.79*t)+.21*sin(1.27*t+.73);
    float sky=1.-smoothstep(.06,.39,q.y);
    float steel=smoothstep(.015,.19,src.b-src.r);
    float glint=smoothstep(.29,.92,max(src.r,src.b));
    float3 bounce=float3(0.);
    pulse*=1.-.59*u.look.y;
    if(q.y<.40) {
        float2 axis=q*float2(6.8,16.5)+float2(.105*t,-.056*t);
        float scud=clouds(tex,axis);
        float shadow=smoothstep(.45,.79,scud)*sky;
        c*=1.-shadow*(.29+.41*moon);
        c*=1.-u.look.y*moon*.42;
        bounce+=float3(.14,.005,.0015)*pulse*glow*red;
        float windows=smoothstep(.16,.39,src.r-src.b)*smoothstep(.3,.75,src.g);
        c*=1.+windows*(1.-moon)*.16*sin(1.8*t+floor(px.x*.16));
    }
    // Reflected light changes with the moon, concentrated on wet edges.
    bounce+=float3(.24,.025,.011)*pulse*red*glint*(.6+water);
    bounce+=ripples*mix(float3(.13,.25,.39),float3(.47,.083,.047),red);
    float fog=smoothstep(.39,.82,veil);
    float depth=.065+.56*water+.54*sky+.3*steel;
    bounce+=fog*float3(.0025,.0062,.012)*depth*(.22+smoothstep(.035,.3,y));
    c+=max(float3(0.),1.-c)*(1.-exp(-bounce));
    c=sqrt(max(float3(0.),c));
    c=gradeScene(c,px,who,u,u.look.y);
    if(cinematicFrame && water>.01 && (u.look.w>=0. || u.story.x==5.)) {
        float2 reflected=float2(uv.x*1672.,849.-(uv.y*941.-854.)*9.);
        float3 ink=irisMoon(c,reflected,u.story.x==5. ? u.story.y : u.look.w-1.32);
        c=mix(c,ink,water*.63);
    }
    if(cinematicFrame && (u.story.x==5. || u.look.w>=0.) && px.y<295.) c=mix(c,irisMoon(c,px,u.look.w>=0. ? u.look.w-1.32 : u.story.y),skylineVisibility(px,profile)*smoothstep(.02,.24,src.r-src.b));
    if(px.y<495. && (layers & 39)!=0) {
        float clearSky=skylineVisibility(px,profile);
        if(clearSky>.001) {
            float3 bg=c;
            if((layers&1)!=0 && px.y<291. && abs(px.x-838.)<372.)
                bg=moonVapour(bg,px,t,tex);
            if((layers&2)!=0) bg=aerials(bg,px,t);
            if((layers&4)!=0 && px.y>75.) bg=mix(bg,riverMist(bg,px,t,tex),(1.-burstWave(px,u)));
            if((layers&32)!=0 && u.cast.w>0.) bg=mix(bg,float3(.012,.017,.029),.95*flock(px,u.cast.w));
            c=mix(c,bg,clearSky);
        }
    }
    if((layers&16)!=0 && px.y>827. && px.y<941.) {
        float ledge=1.-smoothstep(340.,366.,px.x)+smoothstep(869.,914.,px.x);
        float spray=roofSpray(px,t,0.)*ledge+roofSpray(px,t,1.)*smoothstep(839.,878.,px.y+13.);
        spray*=1.-smoothstep(924.,940.,px.y);
        float3 specular=mix(float3(.63,.85,1.),float3(1.,.27,.19),softLine(px.x-965.,153.));
        c+=specular*spray*.88;
    }
    float edge=length((screen-.5)*float2(1.2,1.08));
    c*=1.-.14*smoothstep(.44,.86,edge);
    c*=1.-.56*smoothstep(.50,.64,border);
    c*=1.-.69*smoothstep(.99,1.15,q.y);
    if(!hidden && u.cast.y>.5) {
        int first=int(fmod(u.cast.x,24.)/4.)*2;
        for(int j=first;j<=first+1;j++){
            float gain=cueGain(j,u);
            if(gain>.001) c=mix(c,castLight(c,px,float(first)*2.+localTime(j,u),j),gain);
        }
        c=persona(c,px,who,u,viper,art);
    }
    if(cinematicFrame) c=accents(c,px,u);
    if(!hidden) c=livingEyes(c,px,u,plate);
    c=features(c,px,who,u,tex,profile,viper,art,armor);
    if(!ordinaryFrame) c=together(c,px,who,u,art);
    if(secretFrame) c=secretScene(c,px,who,u,tex,profile,viper,art,parts);
    if(u.story.x==1. && px.x<762. && px.y>246. && px.y<854.) {
        float age=u.story.y;
        float flight=smoothstep(.85,2.6,age)*(1.-smoothstep(3.52,5.2,age));
        float2 w=px-float2(433.,571.);
        float density=clouds(tex,w*float2(.013,.008)+float2(.0,age*1.35));
        float smoke=halo(w,float2(0.),float2(163.,215.))*insideBox(px,float2(123,246),float2(762,854),91.);
        float clearFace=smoothstep(54.,108.,length(px-heads[0]))+smoothstep(2.07,2.64,age)*(1.-smoothstep(3.54,4.22,age));
        c+=float3(.68,.062,.041)*flight*smoke*smoothstep(.21,.78,density)*saturate(clearFace);
    }
    c=signedCity(c,px,u);
    if(armorFrame && u.story.x==93.) {
        float age=u.story.y;
        float shade=smoothstep(.24,1.82,age)*(1.-smoothstep(4.19,5.83,age));
        float k=smoothstep(.65,2.24,age)*(1.-smoothstep(3.94,5.38,age));
        bool wet=px.y>854.;
        float2 pos=px;
        // A voluntary, isolated shot. Crossfade to the empty city plate as a
        // whole to avoid holes along the animated outlines of the other coats.
        if(!wet && who!=0) {
            float3 city=behind.sample(photo,uv).rgb;
            float3 glow=float3(.155,.015,.013)*halo(px,float2(882,544),float2(584,424));
            c=mix(c,city*float3(.79,.57,.58)+glow,shade);
        }
        if(wet) {
            float ripple=noise2(tex,px*float2(.039,.58)+float2(.0,t*2.));
            pos=float2(px.x+(ripple-.5)*42.,850.-(px.y-854.)*8.6+(ripple-.5)*77.);
            k*=.17+.62*ripple;
        }
        c=mantle(c,pos,age,who,wet,k,tex,armor,u);
        if(!wet && px.x>341. && px.x<685. && px.y>564. && (int(u.look.x)&1)==0) {
            float4 coat=plateCell(armor,px-float2(.0,544.),2,clamp(log2(u.scene.z*941.*2.5),0.,3.));
            c=lay(c,coat,shade*(1.-smoothstep(845.,853.,px.y)));
        }
    }
    float3 silver=mix(float3(.57,.81,.97),float3(1.,.48,.38),glow*red);
    return signals(mix(c,silver,saturate(rain*.71)),px,who,u);
}

// Subdivided, two-sided folded sheets. Position and normal come from a
// bent surface rotating around a local axis in perspective, independent of the plate.
struct PaperVertex { float4 position [[position]]; float3 shade; float opacity; float2 local; };
vertex PaperVertex paperVertex(uint vertexID [[vertex_id]],uint piece [[instance_id]],constant Params &u [[buffer(0)]]) {
    float t=u.scene.x;
    bool burst=piece>=6;
    float act=cueGain(11,u)>0.?localTime(11,u):5.;
    float seed=hash21(float2(float(piece),13.7));
    float cycle=t/(6.2+seed*3.4)+float(piece)*.173;
    float age=burst?saturate((act-.72*seed)/3.17):fract(cycle);
    float phase=age*6.283185+seed*31.;
    // Ambient paper respawns between cycles. Burst paths must stay fixed
    // throughout a cue, even if the unrelated ambient cycle wraps.
    float spread=hash21(float2(float(piece)+3.,burst ? 19. : floor(cycle)));
    if(burst) phase+=float(piece)*2.1;
    float z=1.3-.63*age+.32*seed;
    float2 centre=float2(1161.,641.)+float2(65.*age+age*age*(461.+spread*223.),-553.*age);
    centre+=float2(27.*sin(phase*1.3),42.*cos(phase*1.6)+spread*94.);
    if(burst) {
        centre=float2(1033,424)+float2(-197.-159.*seed,-140.+spread*412.)*age+
            float2(29.*sin(phase*1.8),37.*cos(phase))*sin(age*3.14159);
        // Separate folded geometry leaves the shoulder and rose. The
        // underlying character stays intact in both ordinary and wing cues.
        if(piece==7 || piece==10) {
            centre=float2(995,635)+float2(-158.-95.*seed,-51.-182.*spread)*age+
                float2(19.*sin(phase),28.*cos(phase))*sin(age*3.14159);
        }
        z*=1.44;
    }
    // One gust comes off the left edge of the cloak.
    if(piece==5) centre=float2(626.-815.*age,802.-159.*age+41.*sin(phase*1.85));
    if(u.cue6.x==2.) {
        float age=u.cue6.y-1.05-length(centre-float2(791,423))*.00135;
        float2 ray=centre-float2(791,423);
        centre+=ray/max(65.,length(ray))*172.*smoothstep(.0,.58,age)*(1.-smoothstep(.67,2.43,age));
    }
    float2 st=float2(float(vertexID/2)/12.-.5,float(vertexID%2)-.5);
    float twist=sin(phase*2.15);
    float a=phase*2.23+st.x*twist*.6;
    float b=-.61+.52*sin(phase*1.17);
    float3 side=float3(cos(b),sin(b),0);
    float3 up=float3(-sin(b)*cos(a),cos(b)*cos(a),sin(a));
    float3 norm=cross(side,up);
    float3 pt=st.x*side+st.y*.56*up+norm*(st.x*st.x-.25)*twist*.52;
    float2 pixel=centre+pt.xy*(24.+19.*seed)/(z+pt.z*.097);
    float2 uv=(pixel/float2(1672.,941.)-float2(.5,0.))*fitScene(u.scene.y)+float2(.5,0.);
    uv=(uv-u.viewport.xy)/u.viewport.zw;
    float brightness=.49+.47*abs(dot(normalize(norm-side*(1.04*twist*st.x)),normalize(float3(-.25,-.69,.68))));
    float3 shade=brightness*float3(.85,.90,.98)+float3(.09,.025,.019)*abs(twist);
    float alpha=smoothstep(.03,.17,age)*(1.-smoothstep(.78,.99,age));
    if(u.story.x==93.) alpha*=1.-smoothstep(.24,1.82,u.story.y)*(1.-smoothstep(4.19,5.83,u.story.y));
    if(int(u.story.x)==4) alpha*=1.-eventStrength(u.story.y);
    if(burst) {
        alpha*=cueGain(11,u)*(u.story.z<0. || u.story.z==11. ? 1.:0.)*envelope(act)*(1.-smoothstep(.08,.49,halo(centre,float2(791,395),float2(91,70))));
    }
    // Keep the pendant, eyes and hand readable even at the closest camera.
    if(piece==5) alpha*=smoothstep(48.,94.,length(centre-float2(125.5,714.)));
    else alpha*=smoothstep(46.,79.,length(centre-float2(1299.,718.)));
    if((int(u.look.x)&(1<<11))!=0 && piece!=5) alpha=0.;
    // Let sheets disappear behind the group as they pass the upper roof line.
    if(piece!=5) alpha*=1.-smoothstep(1185.,1250.,centre.x)*smoothstep(341.,440.,centre.y);
    float2 path=centre;
    alpha*=1.-smoothstep(.13,.61,halo(path,float2(1216,220),float2(83,83))+
                         halo(path,float2(1437,245),float2(76,79))+
                         halo(path,float2(1304,524),float2(81,84))+
                         halo(path,float2(1093,473),float2(76,83)));
    return {float4(uv.x*2.-1.,1.-uv.y*2.,0.,1.),shade,saturate(alpha),st};
}
fragment float4 paperFragment(PaperVertex v [[stage_in]]) {
    float2 edge=.5-abs(v.local);
    float opacity=v.opacity*saturate(min(edge.x/max(fwidth(v.local.x),.0001),edge.y/max(fwidth(v.local.y),.0001)));
    return float4(v.shade*opacity,opacity);
}
