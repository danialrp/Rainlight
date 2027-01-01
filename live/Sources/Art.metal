// 4 x 4 cels in the same drawing space, sampled with premultiplied alpha.
float4 cel(texture2d<float> sheet,int id,float2 uv,float lod) {
    if(any(uv<4.) || any(uv>396.)) return float4(0.);
    constexpr sampler sm(coord::normalized,address::clamp_to_edge,filter::linear,mip_filter::linear);
    return sheet.sample(sm,(float2(id%4,id/4)+uv/400.)/float2(4,4),level(lod));
}
float3 lay(float3 c,float4 fg,float strength) {
    return c*(1.-strength*fg.a)+strength*fg.rgb;
}
float3 creature(float3 c,float2 p,float2 at,float t,float k,float span,texture2d<float> art) {
    float2 v=(p-at)/span;
    if(any(abs(v)>1.52) || k<=.001) return c;
    float phase=t*11.4+.42*sin(3.3*t);
    float bank=.17*sin(4.1*t);
    v=turn(v,bank);
    float side=sign(v.x);
    float2 limb=float2(abs(v.x)-.089,v.y+.035);
    float stroke=sin(phase);
    // A downstroke extends, the recovering wing tucks at the wrist.
    float2 q=turn(limb,.23+.71*stroke);
    q.x*=1.+.32*max(0.,cos(phase));
    q.y+=.11*q.x*q.x*sin(phase-.88);
    q.y/=.78+.19*cos(phase)+.07*side;
    float lod=clamp(log2(168./span),1.,4.);
    float4 wing=cel(art,9,q*319.+float2(44,213),lod);
    wing.rgb*=.91+.08*side*sin(bank*4.)+.12*stroke;
    c=lay(c,wing,k);
    float4 clay=cel(art,8,v*255.+float2(200,197),lod);
    return lay(c,clay,k);
}
float3 shark(float3 c,float2 p,float t,float k,texture2d<float> art,texture2d<float> tex,bool wet) {
    float age=smoothstep(.1,5.9,t);
    float2 q=p-float2(mix(-232.,1904.,age),900.+9.*sin(6.*age));
    if(k<.001 || q.x>217. || q.x< -390. || abs(q.y)>103.) return c;
    float2 flow=float2(q.x*.021+t*.88,q.y*.064-t*.27);
    float churn=clouds(tex,flow);
    float tail=smoothstep(25.,174.,-q.x);
    float2 water=q;
    q.y+=sin(.023*q.x+5.*t)*(2.+14.*tail);
    q.x*=1.+tail*.13*sin(t*5.3);
    if(wet) q.x+=5.*(noise2(tex,flow*float2(1.,5.))-.5);
    float2 uv=q*float2(1.1,wet?2.08:1.57)+float2(200,204);
    float4 a=cel(art,10,uv,.53);
    float4 top=cel(art,10,uv-float2(1.,4.),.82);
    float light=smoothstep(-31.,8.,-q.y);
    float shine=softLine(churn-.58,.055);
    a.rgb*=mix(float3(.12,.39,.56),float3(.38,.74,.93),light);
    a.rgb+=float3(.45,.81,1.)*(max(.0,a.a-top.a)*.84+a.a*.41*shine*(.25+.75*light));
    float wake=abs(water.y+sin(water.x*.024+t*4.)*tail*12.)-max(.0,167.-water.x)*.135;
    float crest=softLine(wake+(churn-.5)*27.,4.+12.*tail);
    float foam=crest*smoothstep(.34,.72,churn)*smoothstep(-378.,-120.,water.x)*(1.-smoothstep(139.,198.,water.x));
    float3 tint=float3(.31,.81,.99);
    float3 waterLight=tint*(foam*.52+softLine(wake,9.)*foam*.53);
    float transmission=wet?.76+.2*churn:.81;
    return lay(c+waterLight*k,a,transmission*k)+k*waterLight*.43;
}
float3 boundMasks(float3 c,float2 p,float t,float sky,texture2d<float> art) {
    if(p.y>456. || sky<=0.) return c;
    for(int j=0;j<4;j++) {
        float f=float(j);
        float ph=t*1.65+f*1.85;
        float2 v=p-float2(float4(237.,605.,1080.,1450.)[j]+8.*sin(ph*.76),float4(77.,80.,81.,59.)[j]+9.*cos(ph));
        if(abs(v.x)>108.) continue;
        float2 q=turn(v,.09*sin(ph));
        // Thread bundles start under each stitched mask and merge with the skyline.
        float2 w=q+.014*float2(q.y*q.y*.029,0.);
        float strand=0.,glint=0.;
        for(int m=0;m<9;m++) {
            float n=float(m);
            float drift=(n-4.)*(4.+.049*w.y)+(8.+.023*w.y)*sin(.035*w.y-ph+.89*n);
            float d=w.x-drift;
            float r=5.4-.41*n;
            strand=max(strand,1.-smoothstep(r-.55,r+.5,abs(d)));
            glint=max(glint,softLine(d+.66*r,.61));
        }
        float zone=smoothstep(6.,31.,q.y)*(1.-smoothstep(189.,323.,q.y))*(1.-smoothstep(80.,105.,abs(v.x)));
        c=mix(c,float3(.026,.018,.041)+float3(.14,.095,.13)*glint,strand*zone*sky);
        float4 face=cel(art,j,q*(3.81+.13*sin(ph))+200.,1.);
        face.rgb*=float3(.88,.83,.84)*(.83+.14*softLine(q.x+17.,27.));
        c=lay(c,face,sky);
    }
    return c;
}
float3 puppet(float3 c,float2 v,float phase,float strength,int index,texture2d<float> art) {
    v=turn(v,.15*sin(phase));
    if(any(abs(v)>float2(154.,204.))) return c;
    float light=.84+.13*sin(phase);
    for(int j=0;j<2;j++) {
        float side=j==0?-1.:1.;
        float2 shoulder=float2(23.*side,-18.);
        float pitch=.5+.81*sin(phase+side);
        float2 offset=float2((v.x-shoulder.x)*side,v.y-shoulder.y);
        float2 arm=turn(offset,-pitch);
        float4 hand=cel(art,7,arm*3.65+float2(45,192),1.45);
        float2 wrist=turn(float2(73.,5.),pitch);
        float line=softLine(offset.x-wrist.x-.04*(offset.y-wrist.y),.71)*(1.-smoothstep(wrist.y-2.,wrist.y,offset.y));
        c+=float3(.14,.47,.64)*line*strength*smoothstep(-201.,-116.,v.y);
        hand.rgb*=light;
        c=lay(c,hand,strength);
    }
    float4 cloak=cel(art,index==0?12:(index==1?6:13),v*2.03+float2(200,143),1.3);
    float rim=max(.0,cloak.a-cel(art,index==0?12:(index==1?6:13),v*2.03+float2(197,141),1.35).a);
    float crease=softLine(abs(v.x)-7.-.29*v.y,5.);
    float edge=smoothstep(-27.,34.,v.y);
    cloak.rgb*=light*(1.-edge*(.38-.28*crease));
    cloak.rgb+=rim*float3(.32,.48,.63)*(.8-.59*edge);
    return lay(c,cloak,strength);
}
