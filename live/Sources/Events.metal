// Event codes: 1 ravens, 2 repulsion, 3 vortex, 4 paper, 5 moon, 6 charger.
float eventStrength(float t) { return smoothstep(.32,2.46,t)*(1.-smoothstep(3.56,5.76,t)); }
float insideBox(float2 p,float2 lo,float2 hi,float feather) {
    float2 d=min(p-lo,hi-p);
    return smoothstep(0.,feather,min(d.x,d.y));
}
float3 reveal(int owner,float3 src,float2 px,float2 uv,constant Params &u,texture2d<float> behind,texture2d<float> noise,texture2d<float> plate) {
    int kind=int(u.story.x);
    if(kind!=1 && kind!=3 && kind!=4) return src;
    if(kind==3 && px.x<1136. && px.y>411.) return src;
    if(kind==3 && (owner==11 || owner==7 || owner==9)) return src;
    // The hair rim overlaps Tobi's matte. Preserve his cloak and the
    // loose paper, except for the narrow overlap above the parapet.
    bool overlap=kind==4 && px.x>1084. && px.x<1148. && px.y>399. && px.y<499.;
    if(kind==4 && !overlap && (owner==6 || (px.x>=1148. && px.y<491.))) return src;
    float t=u.story.y;
    float k=eventStrength(t);
    if(k<=0.) return src;
    float mask=0., threshold=0.;
    float3 edge=float3(0.);

    if(kind==1) {
        mask=insideBox(px,float2(191,337),float2(620,883),29.);
        if(mask<=0.) return src;
        float n=clouds(noise,px*.018+float2(.17*t,0.));
        float wisp=noise2(noise,float2(.104*px.x+.028*px.y,.047*px.y+t*.35));
        threshold=.18+.51*saturate((px.y-371.)/490.)+.39*(n-.5)+.21*(wisp-.34);
        edge=float3(.19,.014,.021)*softLine(threshold-k,.022);
    }
    if(kind==3) {
        mask=insideBox(px,float2(1060,98),float2(1401,516),31.);
        // Clip to the row behind Konan, Sasori and Deidara.
        mask*=smoothstep(-9.,5.,length((px-float2(1068.,472.))*float2(.92,1.))-89.);
        mask*=1.-smoothstep(374.,394.,px.y)*(1.-smoothstep(1110.,1146.,px.x));
        mask*=1.-smoothstep(423.,450.,px.y)*smoothstep(1211.,1272.,px.x);
        mask*=1.-smoothstep(1324.,1360.,px.x)*smoothstep(310.,388.,px.y);
        if(mask<=0.) return src;
        float2 d=px-float2(1215.,224.);
        float r=length(d);
        float angle=atan2(d.y,d.x+.0001);
        float spin=angle*4.+sqrt(r)*1.69+6.1*t;
        threshold=.10+.71*saturate(r/291.)+.071*sin(spin)+.033*cos(3.*spin);
        edge=float3(.99,.285,.043)*(.8*softLine(threshold-k,.012)+.21*softLine(threshold-k,.051));
        float swirl=pow(saturate(.5+.5*sin(spin)),6.);
        src*=1.-.73*swirl*softLine(threshold-k,.19)*mask;
    }
    if(kind==4) {
        // Only the dedicated paper scene may uncover the backplate.
        // Use a continuous front instead of punching out rectangular tiles.
        mask=insideBox(px,float2(871.,349.),float2(1268.,881.),24.);
        if(mask<=0.) return src;
        float2 v=px-float2(1034.,424.);
        float d=length(v*float2(.84,1.));
        float curl=clouds(noise,px*.017+float2(.09*t,0.));
        threshold=.16+.61*saturate(d/456.)+.12*(curl-.5);
        edge=float3(.36,.58,.94)*softLine(threshold-k,.068);
    }
    constexpr sampler fill(coord::normalized,address::clamp_to_edge,filter::linear);
    bool centre=(kind==1 && owner==0)||(kind==3 && owner==6)||(kind==4 && owner==11);
    if(centre && kind!=3) mask=1.;
    if(kind==3) {
        // Keep the front-row fringe fully opaque through the vortex, including
        // subpixel coverage where two actor mattes meet.
        mask*=1.-smoothstep(388.,411.,px.y)*(1.-smoothstep(1136.,1150.,px.x));
    }
    else edge*=.13;
    threshold=clamp(threshold,.05,.90);
    float width=kind==4?.15:.069;
    float gone=smoothstep(threshold-width,threshold+width,k)*smoothstep(0.,.08,k);
    float3 background=behind.sample(fill,uv).rgb;
    if(overlap) {
        // The reveal plate has sky instead of Tobi. Extend a neighboring
        // fold of his coat just to the edge of Orochimaru's shoulder.
        float x=px.x-1128.-.28*(px.y-470.);
        float2 fold=float2((1147.+.13*(1148.-px.x))/1672.,uv.y);
        float curtain=1.-smoothstep(487.,490.,px.y);
        background=mix(background,plate.sample(fill,fold).rgb,curtain*smoothstep(-3.,1.,x));
        if(owner==6) mask*=smoothstep(399.,412.,px.y)*(1.-smoothstep(1143.,1148.,px.x));
    }
    return mix(src,background,gone*mask)+edge*mask*smoothstep(.0,.12,k);
}
float3 irisMoon(float3 c,float2 px,float t) {
    float2 d=(px-float2(838.,140.))/143.;
    float r=length(d);
    if(r>1.) return c;
    float k=eventStrength(t);
    float angle=atan2(d.y,d.x+.00001)-t*.72-2.07*smoothstep(.43,2.48,t);
    float phase=smoothstep(1.72,2.71,t)*(1.-smoothstep(4.28,5.22,t));
    float blade=smoothstep(-.08,.08,cos(3.*(angle-1.46*r))-mix(-.33,1.04,smoothstep(.07,.94,r)));
    float symbol=.78*softLine(r-.59,.009);
    for(int i=0;i<3;i++){
        float2 z=turn(d,-t*.72-2.07*smoothstep(.43,2.48,t)+2.0944*float(i));
        float dotShape=1.-smoothstep(.095,.109,length(z-float2(.59,0.)));
        float tail=1.-smoothstep(.02,.041,abs(z.x-.653-.48*z.y)+.17*max(z.y,0.));
        symbol=max(symbol,max(dotShape,tail*smoothstep(-.03,.035,z.y)*(1.-smoothstep(.15,.26,z.y))));
    }
    float pupil=1.-smoothstep(.166,.181,r);
    float ink=max(pupil,mix(symbol,blade,phase));
    ink*=1.-phase*(1.-smoothstep(.105,.129,r));
    ink=max(ink,.80*softLine(r-.938,.011));
    float3 lit=c+float3(.21,.019,.0)*k*(1.-r);
    float3 moon=mix(lit,float3(.017,.005,.013)+c*.16,ink);
    return mix(c,moon,k*(1.-smoothstep(.91,.999,r)));
}
float burstWave(float2 p,constant Params &u) {
    int kind=int(u.story.x);
    if(kind!=2 && kind!=6) return 0.;
    float s=saturate((u.story.y-(kind==2?1.04:.05))/(kind==2?1.85:1.26));
    float r=length((p-float2(791,423))*float2(1,1.34));
    return softLine(r-1170.*s*(1.57-.57*s),kind==2?48.:21.)*smoothstep(0.,.07,s)*(1.-smoothstep(.72,1.,s));
}
float3 accents(float3 c,float2 p,constant Params &u) {
    int kind=int(u.story.x);
    float age=u.story.y;

    if(kind==6 || kind==2) {
        float wave=burstWave(p,u);
        float3 tint=kind==2?float3(.61,.48,.92):float3(.78,.21,.11);
        c+=tint*wave*(.20+.21*c);
        if(kind==2) {
            float charge=softLine(age-1.,.56);
            c+=charge*float3(.24,.14,.37)*halo(p,float2(790,390),float2(58,13));
        }
    }
    if(kind==3) {
        float2 v=p-float2(1215.,224.);
        float r=length(v);
        float k=eventStrength(age);
        float a=atan2(v.y,v.x+.00001)+sqrt(r)*.51+age*2.8;
        float radial=softLine(r-51.*k,44.);
        c*=1.-.88*k*softLine(r,36.);
        c+=float3(.93,.26,.034)*k*radial*pow(.5+.5*sin(4.*a),13.)*.75;
    }
    return c;
}
// A flock of independently banked birds with articulated shoulders, elbows
// and primaries, and individually folding paper tiles on curved 3D paths.
struct Flying { float4 pos [[position]]; float4 tint; };
vertex Flying flyingVertex(uint k [[vertex_id]],uint i [[instance_id]],constant Params &u [[buffer(0)]]) {
    bool crow=int(u.story.x)==1;
    float time=u.story.y;
    float f=float(i);
    float a=hash21(float2(f,4.2)),b=hash21(float2(f,8.1)),c=hash21(float2(f,11.));
    float start=.36+1.52*b+.23*c;
    float s=smoothstep(start,2.97+.22*c,time)*(1.-smoothstep(3.15,4.01+start,time));
    float alpha=smoothstep(.002,.098,s)*(1.-smoothstep(.85,1.,s));
    float2 origin=crow?float2(437.+(a-.5)*(108.+139.*b),406.+366.*b):
                        float2(1056.+(a-.5)*(78.+101.*b),434.+348.*b);
    float2 travel=crow?float2((a-.37)*1180.,-326.-487.*c):float2(770.*(a-.5),-255.-680.*c);
    float2 centre=origin+travel*s+float2(78.*sin(time*2.+a*21.),43.*cos(time*2.+b*31.))*sin(s*3.14159);
    float depth=mix(1.,.47+1.22*c,s);
    float3 local;
    float3 color;

    if(crow) {
        // Five cross sections per wing and a separate tail/body pair.
        float side=k<12?-1.:1.;
        int segment=int((k%12)/2);
        float v=float(k%2)*2.-1.;
        float span=float(segment)/5.;
        float beat=time*(14.+6.*a)+21.*b;
        float elbow=.82*sin(beat);
        float wrist=1.06*sin(beat-1.11);
        float root=min(.48,span),tip=max(0.,span-.48);
        float x=side*(root*cos(elbow)+tip*cos(wrist));
        float y=root*sin(elbow)+tip*sin(wrist);
        float chord=mix(.26,.024,pow(span,1.52));
        float z=.30*span*span+v*chord;
        local=float3(x,y,z);
        if(k>=24) {
            int j=int((k-24)/2);
            float wide=j==0?.12:(j==1?.14:.046);
            local=float3(v*wide,0.,j==0?.64:(j==1?.06:-.36));
        }
        float bank=.38*sin(2.*time+a*8.)+(a-.5)*.82;
        local.xy=turn(local.xy,bank);
        local.yz=turn(local.yz,-.86);
        local.xy=turn(local.xy,(a-.42)*1.4);
        color=mix(float3(.012,.017,.027),float3(.19,.084,.088),.58*span*span*(.6+.4*sin(beat)));
        local*=16.+20.*c;
    } else {
        float u0=float(k/2)/7.-.5;
        float v=float(k%2)-.5;
        float folding=sin(time*5.+f*9.);
        local=float3(u0,v*.67,(u0*u0-.11)*folding*.84);
        local.yz=turn(local.yz,time*(2.+c*3.)+a*21.);
        local.xy=turn(local.xy,time*b*4.+c*6.28);
        color=float3(.86,.87,.98)*(.6+.33*abs(folding)+.10*u0)+float3(.10,.02,.01);
        local*=15.+24.*c;
    }
    float2 p=centre+local.xy/(depth+local.z*.002);
    if(u.look.z>.5) {
        p.y=854.+(854.-p.y)*.107;
        p.x+=sin(p.y*.81+time*4.)*4.;
        alpha*=.44*smoothstep(854.,862.,p.y)*(1.-smoothstep(935.,941.,p.y));
    }
    float2 uv=(p/float2(1672,941)-float2(.5,0))*fitScene(u.scene.y)+float2(.5,0);
    uv=(uv-u.viewport.xy)/u.viewport.zw;
    return {float4(uv.x*2.-1.,1.-uv.y*2.,0.,1.),float4(color*alpha,alpha)};
}
fragment float4 flyingFragment(Flying p [[stage_in]]) {return p.tint;}
