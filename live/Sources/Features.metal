// Artwork-space emitters. The same geometry is evaluated on the roof using
// the grazing angle of reflection, then broken up by the capillary waves.
float band(float d,float thickness) {return 1.-smoothstep(thickness-.7,thickness+.7,abs(d));}
float3 gravityWell(float2 p,float t,texture2d<float> tex) {
    float2 d=p-float2(838.,121.);
    float r=length(d);
    if(r>228.) return 0.;
    float radius=13.+69.*smoothstep(.8,4.4,t);
    // The initially smooth gravity seed acquires a rotating crust of rock.
    float growth=smoothstep(1.58,3.49,t);
    float n=clouds(tex,d*.033+float2(.17*t,.06*t));
    float rim=r-radius-(n-.5)*radius*(.06+.27*growth);
    float3 glow=float3(.88,.37,.13)*softLine(rim,11.)+float3(1.,.91,.67)*softLine(rim,1.58);
    if(rim>2.) return glow;
    float2 xy=d/max(radius,r);
    float z=sqrt(max(.0,1.-dot(xy,xy)));
    float3 pt=float3(xy,z);
    float3 light=normalize(float3(-.62,-.72,.22));
    float sun=saturate(dot(pt,light));
    pt.xz=turn(pt.xz,t*.25);
    float2 uv=pt.xy*6.7+pt.z*float2(.94,.68);
    float2 id=floor(uv),f=fract(uv);
    float closest=9.,second=9.,seed=0.;
    float2 dv=float2(0.);
    for(int i=-1;i<2;i++) for(int j=-1;j<2;j++) {
        float2 cell=float2(i,j);
        float2 v=cell+.09+.82*float2(hash21(id+cell),hash21(id+cell+8.35))-f;
        float dist=max(abs(v.x),abs(v.y))*.57+.43*length(v);
        if(dist<closest){second=closest;closest=dist;seed=hash21(id+cell+31.12);dv=v;}
        else second=min(second,dist);
    }
    float crack=second-closest;
    float facet=step(0.,dv.x-.37*dv.y)*.043+step(.16,dv.y)*.062;
    float3 rock=mix(float3(.057,.042,.061),float3(.42,.291,.245),sun)*(.74+.47*seed)+facet*(sun+.14);
    rock+=float3(.86,.50,.34)*softLine(crack-.074,.044)*sun*step(0.,dv.y)*.58;
    rock*=.33+.67*smoothstep(.001,.055,crack);
    rock+=float3(.89,.23,.045)*softLine(crack,.031)*smoothstep(.50,.67,n)*.54;
    float3 core=mix(float3(.017,.010,.032),rock,growth);
    return mix(core,glow,smoothstep(-2.,.4,rim));
}
float3 detonation(float2 p,float t,texture2d<float> tex) {
    float2 impact=float2(1334.,86.);
    float age=t-3.26;
    float2 d=p-impact;
    if(age<=0. || length(d)>313.) return float3(0.);
    float n=clouds(tex,d*.029+float2(0,age*.72));
    float radius=119.*(1.-exp(-3.7*age));
    float r=length(d)+radius*(n-.51)*1.1;
    float explosion=exp(-abs(age-.13)*3.);
    float3 fire=mix(float3(.99,.083,.014),float3(1.,.92,.64),1.-smoothstep(.12,.89,r/max(1.,radius)));
    float3 burst=fire*(1.-smoothstep(radius*.78,radius+1.,r))*exp(-age*1.56)*2.1;
    return smoothstep(.0,.075,age)*(1.-smoothstep(277.,312.,length(d)))*(burst+float3(.98,.42,.14)*(explosion*softLine(length(d),146.)+softLine(length(d)-age*321.,4.)*exp(-age*2.8)));
}
float3 puppets(float3 base,float2 p,float t,texture2d<float> tex,float k,texture2d<float> art) {
    if(p.x<1000. || p.y>477.) return base;
    float fog=clouds(tex,p*float2(.011,.027)+float2(t*.29,0));
    float3 mist=float3(.39,.58,.69)*smoothstep(.28,.86,fog);
    float3 col=mix(base,mist,.56*k);
    for(int i=0;i<3;i++){
        float a=float(i)*2.44+t*1.65;
        float2 v=(p-float2(1134.+198.*float(i)+14.*sin(a),104.+32.*sin(a*.8)+32.*(1.-k)))*(1.43+.27*cos(a*.37));
        col=puppet(col,v,a,k,i,art);
    }
    return mix(base,col,smoothstep(1000.,1087.,p.x)*(1.-smoothstep(381.,477.,p.y)));
}
float ritual(float2 p,float t) {
    float2 v=(p-float2(217,902))*float2(1.,4.51);
    float r=length(v);
    float a=atan2(v.y,v.x+.001)+3.14159;
    float sweep=smoothstep(0.,2.33,t)*6.5;
    float stroke=softLine(r-164.,4.)+.42*softLine(r-164.,15.);
    float tri=1e5;
    for(int i=0;i<3;i++) {
        float2 z=turn(v,float(i)*2.094395);
        tri=min(tri,segmentDist(z,float2(-140.,-81.),float2(140.,-81.)));
    }
    return stroke*(1.-smoothstep(sweep-.2,sweep,a))+smoothstep(1.7,2.65,t)*(softLine(tri,4.)+.43*softLine(tri,13.));
}
float3 features(float3 c,float2 p,int who,constant Params &u,texture2d<float> tex,device const float *profile,texture2d<float> viper,texture2d<float> art,texture2d<float> armor) {
    int id=int(u.story.x);
    float t=u.story.y;
    bool wet=p.y>854. && p.y<999.;
    if(wet && (id==2 || id==6)) {
        float2 m=float2(p.x+9.*sin(p.y+t*2.),854.-(p.y-854.)*9.);
        c+=(id==2?float3(.32,.24,.51):float3(.51,.12,.06))*burstWave(m,u)*(.58+.41*sin(p.y*2.3+t));
    }
    if(wet && cueGain(0,u)>0.)
        c+=float3(.29,.017,.003)*beatFor(0,u)*halo(p,float2(438,911),float2(43,65))*(.51+.49*sin(.85*p.y+u.scene.x*3.));
    if((!cinematicFrame && !armorFrame) || id<30 || id>36) return c;
    float k=eventStrength(t);
    if(k<.001) return c;
    if(id==32) {
        if(!wet || p.y>941.) return c;
        return shark(c+float3(.031,.13,.21)*k,p,t,smoothstep(856.,863.,p.y)*k,art,tex,true);
    }
    if(id==36) {
        if(!wet || p.x>440.) return c;
        return c+float3(1.,.015,.018)*k*ritual(p,t)*(.65+.27*sin(.6*p.y+t*3.));
    }
    float2 q=p;
    float power=k;
    if(wet) {
        float n=noise2(tex,p*float2(.042,.59)+float2(0,t*2.));
        q=float2(p.x+(n-.5)*44.,849.-(p.y-854.)*9.+(n-.5)*69.);
        power*=.17+.53*n;
    }
    if(armorFrame && id==30) return mantle(c,q,t,who,wet,power,tex,armor,u);
    if(!cinematicFrame) return c;
    if(id==31) {
        float r=length(q-float2(838,121));
        float radius=13.+69.*smoothstep(.8,4.4,t);
        float occ=wet?1.:skylineVisibility(p,profile);
        float n=clouds(tex,(q-float2(838.,121.))*.033+float2(.17*t,.06*t));
        float rim=r-radius-(n-.5)*radius*(.06+.27*smoothstep(1.58,3.49,t));
        c*=1.-power*.99*occ*(1.-smoothstep(-2.,1.,rim));
        c+=gravityWell(q,t,tex)*power*occ;
    }
    if(id==33) {
        float flare=softLine(t-3.51,.27);
        c+=power*(detonation(q,t,tex)+float3(.53,.21,.041)*flare*halo(q,float2(1334,86),float2(522,412)));
    }
    if(id==34) {
        float vis=wet ? 1. : skylineVisibility(p,profile);
        if(vis>0.) c=mix(c,puppets(c,q,t,tex,power,art),vis);
        if(!wet && p.x>1123. && p.x<1320. && p.y>536. && p.y<898.) c=sasori(c,p,t*.664,k);
    }
    if(id==35 && (wet || who!=11)) {
        float fade=1.-smoothstep(439.,493.,q.y);
        c=serpent(c,q,t,wet?power*fade:1.,viper);
    }
    return c;
}
// Spinning fragments accelerate along a spiral towards the gravity core.
// Each instance has eight uneven facets with flat shading and its own depth.
vertex Flying rockVertex(uint k [[vertex_id]],uint i [[instance_id]],constant Params &u [[buffer(0)]]) {
    float f=float(i);
    float a=hash21(float2(f,4.)),b=hash21(float2(f,9.)),c=hash21(float2(f,27.));
    float t=u.story.y;
    float progress=fract((t-.24)*(.24+.27*b)+a);
    float angle=c*6.283185+progress*2.83;
    float radius=(1.-progress*progress)*(321.+b*406.)+41.;
    float elevation=sin(angle)*.46*radius+278.*pow(1.-progress,2.);
    float z=1.+.45*cos(angle)*sin(3.14*progress);
    float2 centre=float2(838.,121.)+float2(cos(angle)*radius,elevation)/z;
    uint face=k/3,corner=k%3;
    float h=face<4?1.:-1.;
    float rot=1.570796*float(face%4);
    float3 v0=float3(.17,h*(1.+.26*a),-.24);
    float3 v1=float3(cos(rot)*(1.13+.36*b),.19*sin(rot),sin(rot));
    float3 v2=float3(-sin(rot)*(1.13+.36*b),.19*cos(rot),cos(rot));
    float3 v=corner==0?v0:(corner==1?v1:v2);
    float3 norm=normalize(cross(v1-v0,v2-v0))*h;
    float spin=t*(1.+a*3.)+c*31.;
    v.xz=turn(v.xz,spin); norm.xz=turn(norm.xz,spin);
    v.xy=turn(v.xy,spin*.76); norm.xy=turn(norm.xy,spin*.76);
    float2 p=centre+v.xy*(3.+12.*c)/(z+.035*v.z);
    float2 uv=(p/float2(1672.,941.)-float2(.5,0))*fitScene(u.scene.y)+float2(.5,0);
    float light=saturate(dot(norm,normalize(float3(-cos(angle),-.66,-.35))));
    float rim=pow(1.-abs(norm.z),3.);
    float3 color=float3(.098,.069,.084)+light*float3(.29,.24,.23)+rim*float3(.18,.09,.088);
    color*=.73+.25*b+.12*float(corner==1);
    float opacity=eventStrength(t)*smoothstep(0.,.19,progress)*(1.-smoothstep(.86,.99,progress));
    int id=headNear(centre);
    opacity*=smoothstep(65.,96.,length(centre-heads[id]));
    if(u.look.z>.5) {
        p.y=854.+(854.-p.y)*.107;
        p.x+=sin(p.y*.72+t*5.)*3.;
        opacity*=.36*smoothstep(854.,862.,p.y)*(1.-smoothstep(937.,941.,p.y));
        uv=(p/float2(1672.,941.)-float2(.5,0))*fitScene(u.scene.y)+float2(.5,0);
    }
    return {float4(2.*uv.x-1.,1.-2.*uv.y,0.,1.),float4(color*opacity,opacity)};
}
