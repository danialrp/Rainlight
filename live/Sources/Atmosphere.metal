// Coordinates are in pixels of the approved 1672 x 941 plate. The upper silhouette
// comes from a small read-only profile interpolated once at app launch.
float skylineVisibility(float2 p,device const float *profile) {
    float x=clamp(p.x-.5,0.,1670.);
    uint i=uint(x);
    return smoothstep(1.,9.,mix(profile[i],profile[i+1],fract(x))-p.y);
}
float3 moonVapour(float3 col,float2 p,float t,texture2d<float> tex) {
    float2 m=p-float2(838.,139.);
    float radius=length(m);
    float fade=(1.-smoothstep(214.,371.,abs(m.x)))*(1.-smoothstep(205.,291.,p.y));
    float disc=1.-smoothstep(139.,145.,radius);
    // Slowly moving, long illuminated underbellies and a second, more distant layer.
    float2 q=float2(m.x*.011+t*.181,m.y*.021-.032*t);
    float braid=noise2(tex,q*1.69+7.2);
    q.y+=q.x*.19-.034*t+.74*braid+.38*sin(.78*q.x);
    float billow=noise2(tex,q*.76+12.);
    float cloud=clouds(tex,q+float2(.12*billow,.52*billow));
    float stream=clouds(tex,float2(m.x*.008+t*.089,m.y*.031+t*.019-.002*m.x+.87*billow)+6.);
    float bank=cloud*.72+stream*.28;
    float mass=smoothstep(.438,.716,bank);
    float translucency=mass*(.36+.30*disc);
    float edge=softLine(bank-.477,.053);
    float corona=softLine(radius-144.,24.);
    float light=.55+.45*sin(.52*t+.5);
    float3 smoke=float3(.024,.035,.065)+float3(.26,.021,.017)*disc*(1.-.65*mass);
    float3 outColor=mix(col,smoke,translucency);
    outColor+=float3(.225,.038,.012)*(edge*(.19+.7*disc+.5*corona)+corona*light)*(1.-.81*mass);
    outColor+=float3(.116,.033,.018)*disc*light*(1.-mass);
    return mix(col,outColor,fade);
}
// Work on the ungraded plate. The painted bloom is redder than the panes,
// and some white-hot pane centres carry almost no chroma. Use the green
// channel for the transmitted light and neutralize the entire warm footprint.
float3 rowLight(float3 c,float2 delta,float2 halfSize,float3 light,float seed) {
    float dist=max(abs(delta.x)-halfSize.x,abs(delta.y)-halfSize.y);
    if(dist>=12.) return c;
    float footprint=(1.-smoothstep(4.,12.,dist))*smoothstep(-.105,.015,c.r-c.b);
    float pane=smoothstep(.21,1.,c.g)*(.72+.28*c.b);
    float t=light.x;
    float ph=t*(.30+.16*fract(seed*.313))+seed;
    float on=smoothstep(-.60,-.38,sin(ph)+.23*sin(2.14*ph+.7));
    float room=on*(.88+.10*sin(1.21*ph)+.02*sin(t*7.+seed));
    float power=mix(1.,room,light.y)*(1.-.83*light.z);
    // Recover the blue masonry where the original light bled into it.
    float stone=clamp(.64*c.b+.36*c.g,.11,.235);
    float3 wall=stone*float3(.34,.73,1.08);
    float3 glass=mix(wall,float3(.051,.113,.17),smoothstep(.14,.36,c.g));
    float spill=smoothstep(-.10,.46,c.r-c.b);
    glass+=power*spill*float3(.085,.079,.065);
    float3 transmitted=float3(.96,.81,.601)*pane*power;
    return mix(c,glass+transmitted,footprint);
}
float3 village(float3 c,float2 p,float3 light) {
    if(p.x<235.) {
        c=rowLight(c,p-float2(50,212),float2(6,10),light,1.4);
        c=rowLight(c,p-float2(129,248),float2(17,9),light,3.3);
        c=rowLight(c,p-float2(67,375),float2(20,8),light,6.);
        c=rowLight(c,p-float2(62,429),float2(20,7),light,4.2);
        c=rowLight(c,p-float2(185,171),float2(6,10),light,7.2);
    } else if(p.x>1470.) {
        c=rowLight(c,p-float2(1523,72),float2(6,11),light,2.7);
        c=rowLight(c,p-float2(1502,87),float2(9,5),light,5.7);
        c=rowLight(c,p-float2(1618,129),float2(15,8),light,6.8);
        c=rowLight(c,p-float2(1564,297),float2(6,11),light,4.1);
        c=rowLight(c,p-float2(1637,293),float2(18,9),light,1.);
        c=rowLight(c,p-float2(1613,404),float2(6,10),light,4.9);
    } else if(p.x>558. && p.x<695.) {
        c=rowLight(c,p-float2(633,226),float2(7,5),light,6.5);
        c=rowLight(c,p-float2(638,263),float2(16,8),light,4.2);
        c=rowLight(c,p-float2(596,267),float2(6,8),light,2.8);
    } else if(p.x>847. && p.x<926.) {
        c=rowLight(c,p-float2(900,260),float2(14,5),light,5.3);
    }
    return c;
}
float3 aerials(float3 c,float2 p,float t) {
    // Small, staggered aviation lights on four aerials.
    float2 tip=p.x<376.?float2(177,27):(p.x<1024.?float2(642,78):
                          (p.x<1380.?float2(1140,162):float2(1486,57)));
    float pulse=pow(saturate(.5+.5*cos(2.71*t+tip.x)),18.);
    float dist=length(p-tip);
    return c+float3(1.,.102,.051)*pulse*(softLine(dist,1.47)+.36*softLine(dist,6.));
}
float3 riverMist(float3 c,float2 p,float t,texture2d<float> tex) {
    float horizon=331.+48.*sin(p.x*.009+1.)+24.*cos(.34*t+p.x*.007);
    float band=(softLine(p.y-horizon,69.)+.39*softLine(p.y-205.,56.))*smoothstep(79.,167.,p.y);
    float2 q=float2(p.x*.0079+t*.232,p.y*.028-.034*t);
    float curl=noise2(tex,.62*q+8.2);
    float mist=smoothstep(.29,.77,clouds(tex,q+float2(.31*curl,curl)));
    float centre=softLine(p.x-837.,289.);
    float3 tint=mix(float3(.265,.51,.68),float3(.67,.24,.22),centre*.76);
    return mix(c,tint,.59*band*mist*(1.-smoothstep(.44,.87,c.r)));
}
// A distant flock in front of the lit cloud bank. The projected wrist lags
// the shoulder, the tips trail and the wings fold on the recovery stroke.
float flock(float2 p,float t) {
    float time=fmod(t,35.);
    if(time>10. || p.y>157. || p.x<484. || p.x>1215.) return 0.;
    float dark=0.;
    for(int i=0;i<7;i++) {
        float id=float(i);
        float scale=.61+.52*hash21(float2(5.,id));
        float x=474.+time*103.-id*36.;
        if(abs(p.x-x)>28.) continue;
        float y=76.+(hash21(float2(id,5.))-.5)*84.+13.*sin(time*.91+.73*id)-.046*(x-829.);
        float beat=17.2*time+id*1.57+sin(id*13.+time);
        float2 v=turn((p-float2(x,y+1.31*sin(beat)))/scale,.12*sin(time+id)+.13);
        float wing=sin(beat);
        float span=abs(v.x+.13*v.y);
        float shoulder=.88+wing*5.1;
        float elbow=saturate((span-5.)/8.);
        float line=mix(0.,shoulder,saturate(span*.2))+elbow*(6.*sin(beat-1.14)-1.8);
        float chord=(1.-smoothstep(4.,13.,span))*(1.45+.24*cos(beat));
        float edge=max(abs(v.y-line)-chord,span-12.9);
        float body=length(v/float2(1.44,3.7))-1.;
        float tail=segmentDist(v,float2(-.6,1.6),float2(-1.44,4.05))-.88;
        float mask=1.-smoothstep(-.33,.59,min(edge,min(body,tail)));
        dark=max(dark,mask*smoothstep(505.,620.,x)*(1.-smoothstep(1070.,1190.,x)));
    }
    return dark;
}
// Separate near-lens drops with wind gusts. The random lateral offset of each
// drop stays fixed until it leaves its lane, preventing frame-to-frame jitter.
float closeRain(float2 p,float t,float pxWidth) {
    float gust=.5+.5*sin(.83*t+1.5*p.x+.8*sin(.48*t));
    float2 q=float2((p.x+p.y*(.168+.046*sin(.8*t)))*52.,p.y*4.6);
    float lane=floor(q.x);
    q.y-=t*(7.9+2.35*hash21(float2(17,lane)))+27.*hash21(float2(lane,41));
    float2 id=floor(q);
    float tag=hash21(id+29.18);
    float2 v=fract(q);
    float centre=.14+.72*hash21(id+18.7);
    float w=max(.031,pxWidth*50.);
    float trail=smoothstep(.13,.59,v.y)*(1.-smoothstep(.60,.67,v.y));
    float visibility=smoothstep(tag,tag+.065,(.12+.28*gust));
    return visibility*trail*(softLine(v.x-centre,w)*.19+softLine(v.x-centre,2.8*w)*.044);
}
// Ballistic spray: each impact throws bright droplets along two shallow arcs.
// The ring grows and fades on the wet tiles from the same origin and instant.
float roofSpray(float2 p,float t,float nearField) {
    float width=mix(28.,55.,nearField);
    float lane=floor(p.x/width);
    float speed=1.02+.64*hash21(float2(lane,nearField));
    float phase=t*speed+hash21(float2(lane,31.3))*62.;
    float2 id=float2(lane,floor(phase));
    float seed=hash21(id+3.1);
    if(seed>.76) return 0.;
    float height=mix(853.5+seed*5.,874.+seed*48.,nearField);
    float2 v=p-float2(width*(lane+.31+.38*hash21(id+71.)),height);
    float age=fract(phase);
    float u=age*2.95;
    float h=(6.+10.*hash21(id+19.))*(1.+nearField*.47);
    float span=(5.+7.*seed)*(1.+nearField*.23);
    float ring=length(v*float2(1.,3.8));
    float ripple=softLine(ring-span*1.7*sqrt(age),1.06)*(1.-age)*(1.-age);
    float spray=0.;
    if(u<1.) {
        float2 tip=float2(span*u,-4.*h*u*(1.-u));
        float2 tip2=float2(-span*.77*u,.61*tip.y);
        spray=softLine(length(v-tip),1.01)+softLine(length(v-tip2),.86);
        spray+=.51*softLine(length(v-float2(tip.x*.56,tip.y*.41)),.83);
        spray*=1.-smoothstep(.56,1.,u);
    }
    return smoothstep(.0,.035,age)*(.83*spray+.47*ripple);
}
