// Artwork space is 1672 x 941, independent of the display or detail camera.
// Each four second cue is shared by two distant characters.
float cue(float t,float slot) { return fmod(t+24.-4.*slot,24.); }
float envelope(float age) {
    return smoothstep(.05,.62,age)*(1.-smoothstep(3.22,3.99,age));
}
float localTime(int id,constant Params &u) {
    return ((id&1)!=0 && u.actor.z>=0.)?u.actor.z:fmod(u.cast.x,4.);
}
float cueGain(int id,constant Params &u) {
    if(u.cast.y<.5 || (int(u.look.x)&(1<<id))!=0 || int(fmod(u.cast.x,24.)/4.)!=id/2 ||
       (u.story.z>=0. && int(u.story.z)!=id)) return 0.;
    return u.actor[id&1];
}
float beatFor(int id,constant Params &u) { return cueGain(id,u)*envelope(localTime(id,u)); }
float2 pendantOffset(float t) {
    float a=.27*sin((t-.2)*4.7)*exp(-.41*t)*envelope(t);
    return float2(62.*sin(a),62.*(cos(a)-1.));
}
float2 joint(float j,float t) {
    return float2(2.8*sin(4.6*t+j),-2.65*sin(t*5.6+.84*j))*envelope(t);
}

float2 fingerTip(float j,float t) {
    float2 tip=j<.5 ? float2(1295.,713.) : (j<1.5 ? float2(1294.,723.) : float2(1304.,728.));
    return tip+joint(j,t);
}
float launchCover(float t) {
    return smoothstep(.15,.48,t)*(1.-smoothstep(4.52,5.72,t));
}
float2 turn(float2 q,float a) {
    float s=sin(a),c=cos(a);
    return float2(c*q.x-s*q.y,s*q.x+c*q.y);
}
float softLine(float d,float width) { return exp2(-d*d/(width*width)); }
float segmentDist(float2 p,float2 a,float2 b) {
    float2 v=b-a;
    return length(p-a-v*saturate(dot(p-a,v)/max(.0001,dot(v,v))));
}
float irisMask(float2 p,float2 axes) {
    return 1.-smoothstep(.80,1.04,length(p/axes));
}
float3 sharingan(float3 base,float2 d,float t,float a) {
    // Shorter spin-up and a longer readable Mangekyo hold within the original cue.
    float r=length(d);
    if(r>31.) return base;
    float phase=smoothstep(.66,1.20,t)*(1.-smoothstep(3.46,3.88,t));
    float ignition=softLine(t-1.18,.22)+.56*softLine(t-2.92,.26);
    float2 v=d/float2(5.35,4.04);
    float rad=length(v);
    float rot=1.04*t+4.18*smoothstep(.39,1.31,t)+2.15*smoothstep(3.11,3.84,t);
    float3 iris=float3(1.,.083,.041)+float3(0.,.17,.047)*softLine(rad-.67,.23);
    float tomoe=0.;
    for(int k=0;k<3;k++) {
        float2 z=turn(v,-rot+2.0943951*float(k));
        float dotShape=1.-smoothstep(.102,.194,length(z-float2(.593,0.)));
        float tail=1.-smoothstep(.01,.105,length(z-float2(.60+.51*z.y,max(0.,z.y)))-.04);
        tail*=smoothstep(-.04,.08,z.y)*(1.-smoothstep(.16,.34,z.y));
        tomoe=max(tomoe,max(dotShape,tail));
    }
    tomoe=max(tomoe,.66*softLine(rad-.595,.05));
    float theta=atan2(v.y,v.x+.00001)-rot;
    // Three curved blades, broad at the pupil, ending in fine tips.
    float blade=cos(3.*(theta-1.12*rad));
    float width=mix(-.48,.97,smoothstep(.24,.97,rad));
    float ink=mix(tomoe,smoothstep(width-.15,width+.15,blade),phase);
    ink=max(ink,1.-smoothstep(.213,.305,rad));
    ink=max(ink,smoothstep(.914,1.03,rad));
    ink*=1.-phase*(1.-smoothstep(.12,.24,rad));
    iris=mix(iris,float3(.024,.005,.012),ink);
    iris+=float3(.98,.91,.82)*halo(v,float2(-.39,-.35),float2(.127,.091));
    // Spill and the short glint stay behind the iris so its blades remain black.
    float power=(.69+.27*phase+.31*ignition)*a;
    float spill=halo(d,float2(0),float2(11.4,5.25));
    float penumbra=halo(d,float2(0),float2(17.0,9.3));
    float glint=halo(d,float2(0),float2(19.5,.76));
    float3 aura=float3(.69,.019,.009)*(spill+.29*penumbra)
              +float3(1.,.115,.045)*glint*(.24+.68*ignition);
    float3 lit=base+power*aura*(1.-smoothstep(23.,31.,r));
    return mix(lit,iris,a*irisMask(d,float2(5.61,3.78)));
}
float3 rinnegan(float3 base,float2 d,float t,float a,float scale) {
    d/=scale;
    if(length(d)>38.) return base;
    float r=length(d);
    float sweep=fract(t*.81);
    float ring=.5+.5*cos(r*3.16-.26*sin(t*4.));
    float light=softLine(r-10.*sweep,1.6)*sin(sweep*3.14159);
    float3 iris=mix(float3(.34,.21,.53),float3(.8,.68,1.),smoothstep(.05,.91,ring));
    iris+=float3(.23,.24,.45)*light;
    iris=mix(float3(.05,.013,.093),iris,smoothstep(.94,1.47,r));
    float3 haloLight=float3(.34,.16,.72)*halo(d,float2(0),float2(11,5))*(.53+.22*sin(t*5.)+.24*light);
    return mix(base+haloLight*a,iris,a*irisMask(d,float2(9.3,3.52)));
}
float3 itachi(float3 c,float2 p,float t,float a) {
    a=smoothstep(.045,.35,t)*(1.-smoothstep(3.56,3.985,t));
    c=sharingan(c,turn(p-float2(412.9,460.4),.22),t,a);
    return sharingan(c,turn(p-float2(464.3,449.6),.034),t,a);
}
float3 kisame(float3 c,float2 p,float t,float a) {
    // Water moves up the wrapped sword in a helix. Far turns disappear behind it.
    float2 v=turn(p-float2(369,146),.418);
    float h=v.y;
    float level=smoothstep(-103.,-39.,h)*(1.-smoothstep(76.,137.,h));
    level*=1.-smoothstep(48.,74.,abs(v.x));
    level*=1.-smoothstep(.06,.65,halo(p,float2(493.,143.),float2(63.,69.)));
    for(int i=0;i<3;i++) {
        float f=float(i);
        float angle=h*.068+5.3*t+f*2.0944;
        float depth=cos(angle);
        float x=(24.+6.*sin(.08*h+2.*t)+f*3.)*sin(angle)+2.*sin(.36*h+t*6.1);
        float w=v.x-x;
        float front=smoothstep(-.37,.29,depth);
        float wave=(softLine(w,1.1)+.42*softLine(w,5.3)+.16*softLine(w,10.))*(.65+.19*cos(h*.62+4.*t));
        c+=float3(.13,.56,.79)*a*level*wave*front;
    }
    float2 coord=float2(v.x,h+t*65.)/14.;
    float2 id=floor(coord);
    float radius=hash21(id)*.111;
    float2 offset=float2(hash21(id+5.),hash21(id-43.))*.61+.195;
    float rr=length(fract(coord)-offset);
    c+=float3(.26,.49,.57)*a*level*softLine(rr-radius,.044)*step(.085,radius)*smoothstep(17.,36.,abs(v.x));
    return c;
}
float3 hidan(float3 c,float2 p,float t,float a) {
    float theta=.27*sin((t-.2)*4.7)*exp(-.41*t)*envelope(t);
    float2 v=turn(p-float2(125.5,714.)-pendantOffset(t),.13-theta);
    v.x*=1.055;
    float radius=length(v);
    float progress=smoothstep(.24,1.43,t);
    float ring=abs(radius-19.);
    float angle=fract(atan2(v.y,v.x+.00001)*.159155+.25);
    float edge=softLine(ring,.95)+.38*softLine(ring,4.);
    float2 topL=float2(-15.58,-9.),topR=float2(15.58,-9.),bottom=float2(0,18.);
    float tri=min(segmentDist(v,topL,topR),min(segmentDist(v,topR,bottom),segmentDist(v,bottom,topL)));
    float glyph=edge*(1.-smoothstep(progress,progress+.05,angle))+
                (softLine(tri,1.13)+.37*softLine(tri,3.7))*smoothstep(.83,1.62,t);
    float power=.7+.3*pow(.5+.5*sin(t*7.),3.);
    c+=float3(1.,.088,.032)*a*power*(glyph+.26*exp(-radius*.034));
    float reflected=softLine(p.y-(661.-t*51.),11.)*(1.-smoothstep(60.,98.,p.x));
    return c+a*reflected*float3(.66,.08,.043)*smoothstep(421.,447.,p.y);
}
float3 zetsu(float3 c,float2 p,float t,float a) {
    // Keep the existing flytrap silhouette. The two eyes catch light in sequence.
    bool white=p.x>1438.;
    float2 d=p-(white?float2(1454.,251.):float2(1423.,247.));
    float shine=.32+.68*softLine(t-(white?2.07:1.58),.43);
    float iris=irisMask(d,white?float2(3.48,2.64):float2(4.03,2.76));
    float3 ochre=mix(float3(.70,.36,.064),float3(1.,.85,.33),shine);
    if(white) ochre*=.28+.72*smoothstep(.62,1.58,length(d));
    c=mix(c,ochre,a*iris*.85);
    c+=float3(.17,.113,.035)*a*shine*halo(d,float2(0),float2(7,3));
    float2 v=p-float2(1438.,220.);
    float rim=smoothstep(.019,.09,c.g-c.r)*smoothstep(.01,.072,c.g-c.b+.023);
    float edge=softLine(length(v)-86.,24.);
    c+=float3(.072,.104,.044)*a*rim*edge*(.5+.5*sin(.035*p.x+1.7*t));
    return c;
}
float3 kamui(float3 c,float2 p,float t,float a) {
    float2 v=p-float2(1215.3,223.45);
    float r=length(v);
    float phase=atan2(v.y,v.x+.0001)+1.63*log(1.+.083*r)+2.74*t;
    float spiral=pow(.5+.5*cos(phase*3.),11.);
    float strength=(1.-smoothstep(14.,73.,r))*smoothstep(3.,12.,r)*a;
    c*=1.-.66*spiral*strength;
    c+=strength*float3(.73,.172,.042)*pow(.5+.5*cos(phase*3.+.91),23.)*.62;
    c+=a*float3(.9,.035,.012)*(.51*softLine(r,3.6)+.22*softLine(r,10.));
    return c;
}
float3 sasori(float3 c,float2 p,float t,float a) {
    for(int i=0;i<5;i++){
        float f=float(i);
        // The painted hand has three exposed fingers and five filaments.
        float2 start=fingerTip(floor(f*.5),t)+float2(.6,fract(.5*f)*2.-.5);
        float2 d=p-start;
        float l=-d.x;
        float s=saturate(l/158.);
        float shift=sin(5.6*t+f*1.4+s*3.3);
        float path=l*(-.66+.33*f)+s*(shift*12.+22.*sin(f*2.+t*2.))+s*(1.-s)*59.;
        float r=abs(path-d.y);
        float bloom=.48+.52*softLine(l-fract(t*.83+.19*f)*160.,17.);
        float strand=(softLine(r,.67)+.29*softLine(r,2.83))*smoothstep(-.5,2.5,l)*(1.-smoothstep(103.,159.,l));
        c+=float3(.17,.79,1.)*a*(strand*bloom+.64*softLine(length(d),2.8));
    }
    return c;
}
float3 snakeEyes(float3 c,float2 p,float t,float a) {
    float2 d=p.x<1026.?p-float2(1007.5,210.9):p-float2(1042.1,210.1);
    float pupil=.46+1.63*pow(.5+.5*cos(t*3.22),2.);
    float3 gold=float3(1.,.64,.048)*(.88+.12*sin(t*5.));
    gold*=.06+.94*smoothstep(.65,1.17,length(d/float2(pupil,3.45)));
    c+=a*float3(.56,.24,.015)*halo(d,float2(0),float2(8,3.6));
    return mix(c,gold,irisMask(d,float2(4.45,2.16))*a);
}
float3 kakuzu(float3 c,float2 p,float t,float a) {
    bool left=p.x<261.;
    float2 d=p-(left?float2(242.7,206.):float2(281.6,205.));
    d=turn(d,left?.06:-.056);
    float mask=irisMask(d,float2(7.3,2.66));
    float pulse=.54+.46*softLine(t-1.86,.58);
    float3 ink=mix(float3(.084,.29,.208),float3(.38,.80,.58),pulse);
    ink*=.71+.29*smoothstep(-1.75,.13,d.y);
    ink=mix(ink,float3(.31,.039,.052),1.-smoothstep(1.26,1.82,length(d)));
    ink+=float3(.63,.65,.61)*softLine(length(d+float2(.88,.86)),.56);
    return mix(c,ink,a*mask*.94);
}
float ringFront(float2 p,float age) {
    float r=length((p-float2(790.,414.))*float2(1.,1.13));
    float s=saturate((age-.94)/1.65);
    float radius=845.*s*(1.45-.45*s);
    return softLine(r-radius,21.)*smoothstep(.94,1.09,age)*(1.-smoothstep(1.85,2.60,age));
}
float3 castLight(float3 c,float2 p,float clock,int solo) {
    float t=fmod(clock,4.);
    float a=envelope(t);
    if(a<.0001) return c;
    int slot=int(fmod(floor(clock/4.),6.));
    if(slot==0) {
        if((solo<0 || solo==0) && p.x>380. && p.x<500. && p.y>414. && p.y<493.) c=itachi(c,p,t,a);
        if((solo<0 || solo==1) && p.x>264. && p.x<495. && p.y<319.) c=kisame(c,p,t,a);
    } else if(slot==1) {
        float2 v=p-float2(751.5,205.6);
        if((solo<0 || solo==2) && length(v)<64.) {
            c=rinnegan(c,v,t,a,1.);
            float k=fract(.79*t);
            c+=float3(.21,.081,.36)*a*sin(3.14159*k)*softLine(length(v)-8.-44.*k,.82)*(1.-k);
        }
        if((solo<0 || solo==3) && p.x<200. && p.y>421.) c=hidan(c,p,t,a);
    } else if(slot==2) {
        if((solo<0 || solo==4) && p.x>719. && p.x<856. && p.y>353. && p.y<435.) {
            c=rinnegan(c,turn(p-float2(764.1,388.9),-.012),t,a,1.07);
            c=rinnegan(c,turn(p-float2(817.7,391.6),-.107),t,a,1.04);
        }
        float front=solo<0 || solo==4 ? ringFront(p,t) : 0.;
        c+=float3(.094,.074,.15)*front*(.36+.64*c.b);
        if((solo<0 || solo==5) && p.x>1240. && p.y<380.) c=zetsu(c,p,t,a);
    } else if(slot==3) {
        if((solo<0 || solo==6) && p.x>1137. && p.x<1291. && p.y>145. && p.y<304.) c=kamui(c,p,t,a);
        if((solo<0 || solo==7) && p.x>1123. && p.x<1320. && p.y>536. && p.y<898.) c=sasori(c,p,t,a);
    } else if(slot==4) {
        if((solo<0 || solo==8) && p.x>973. && p.x<1073. && p.y>188. && p.y<234.) c=snakeEyes(c,p,t,a);
        if((solo<0 || solo==9) && p.x>1490. && p.y>328. && p.y<649.) c+=a*float3(.18,.16,.11)*halo(p,float2(1611,613),float2(23,16));
    } else {
        if((solo<0 || solo==10) && p.x>113. && p.x<350. && p.y>178. && p.y<424.) c=kakuzu(c,p,t,a);
        if((solo<0 || solo==11) && p.x>970. && p.x<1095. && p.y>358. && p.y<488.) {
            float2 delta=p-float2(1034.,424.);
            float angle=atan2(delta.y,delta.x+.0001);
            float fold=pow(.5+.5*cos(5.*angle-6.*t+length(delta)*.17),3.);
            c+=a*float3(.19,.28,.38)*fold*softLine(length(delta),24.);
        }
    }
    return c;
}
