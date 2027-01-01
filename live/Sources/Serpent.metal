// Centreline in plate units. The first value is height, the second its
// derivative. A travelling wave lags the head while the root stays put.
float2 spine(float x,float t) {
    if(x<0.) return float2(296.-.88*x,-.88);
    float a=.030*x, b=.041*x-2.85*t;
    float sa=sin(a),ca=cos(a),sb=sin(b),cb=cos(b);
    return float2(296.+.23*x-37.*sa+.055*x*sb,
                  .23-1.11*ca+.055*sb+.002255*x*cb);
}
// Approximate arc length from head to skin sample so scale spacing
// stays consistent across both the steep neck and the shallower bends.
float skinDistance(float x,float tip,float t) {
    float sum=0.;
    for(int i=0;i<6;++i) {
        float slope=spine(mix(x,tip,(float(i)+.5)/6.),t).y;
        sum+=sqrt(1.+slope*slope);
    }
    return (x-tip)*sum/6.;
}
float3 porcelain(float lengthwise,float h,float radius) {
    // Stagger overlapping scales around the cylinder, in skin coordinates.
    float theta=asin(clamp(h,-.999,.999));
    float u=lengthwise*.106, v=theta*2.5+.5;
    float row=floor(v),y=fract(v)-.5;
    float phase=fract(u+.5*row-.65*y*y);
    float line=min(phase,1.-phase);
    float joint=min(line,.5-abs(y));
    float3 shade=mix(float3(.84,.83,.89),float3(.39,.39,.55),smoothstep(-.12,.7,h));
    shade+=float3(.12,.105,.08)*softLine(h+.49,.24);
    shade-=float3(.16,.14,.14)*smoothstep(.0,.085,.085-joint);
    shade+=.068*softLine(phase-.14,.09)*(1.-abs(y));
    if(h>.55) {
        float belly=fract(lengthwise*.087-.55*h);
        shade=float3(.61,.60,.73)-.15*smoothstep(.6,1.,h)
            -.21*softLine(belly-.5,.066)-.27*softLine(h-.55,.05);
    }
    shade=mix(shade,float3(1.,.42,.34),.87*softLine(h+.81,.11));
    shade+=float3(.25,.28,.24)*softLine(h+.74,.06);
    return mix(shade,float3(.038,.032,.081),smoothstep(radius-1.5,radius-.48,abs(h)*radius));
}
float3 serpent(float3 base,float2 p,float t,float k,texture2d<float> viper) {
    if(p.x<984. || p.x>1340. || p.y<186. || p.y>484. || k<.001) return base;
    float reach=smoothstep(.27,2.97,t)*(1.-smoothstep(3.61,5.68,t));
    float tip=-47.+reach*(223.+6.*sin(3.31*t));
    float2 q=p-float2(1018,0);
    float2 end=spine(tip,t);
    float2 socket=float2(tip,end.x);
    float angle=.58*atan(end.y)+.085*sin(3.21*t);
    float2 head=turn(q-socket,-angle);
    if(q.x < -23. || q.x>tip+109.) return base;
    float3 c=base;
    // Orthogonal projection onto the spine, no joins between rigid segments.
    float x=clamp(q.x,-47.,tip);
    for(int j=0;j<4;j++) {
        float2 b=spine(x,t);
        x=clamp(x+((q.x-x)+(q.y-b.x)*b.y)/(1.+b.y*b.y),-47.,tip);
    }
    float2 b=spine(x,t);
    float2 d=q-float2(x,b.x);
    float radius=13.8-5.5*smoothstep(9.,155.,x)+1.3*softLine(x-tip,15.);
    float dist=length(d)-radius;
    float h=dot(d,normalize(float2(-b.y,1.)))/radius;
    float shadow=softLine(max(0.,dist-3.*h),5.5);
    shadow=max(shadow,softLine(max(0.,length((head-float2(32,5))*float2(.49,1.))-15.),6.));
    c*=1.-shadow*.55;
    if(dist<.56) {
        float3 body=porcelain(skinDistance(x,tip,t),h,radius);
        body*=.57+.43*smoothstep(3.,39.,x);
        c=mix(c,body,1.-smoothstep(-.53,.53,dist));
    }
    // Short tongue flicks. Taper the two tips independently.
    float flick=smoothstep(.02,.83,sin(t*8.7-1.3))*smoothstep(.9,1.5,t)*(1.-smoothstep(4.6,5.1,t));
    if(head.x>58. && flick>.01) {
        float2 a=float2(62.,3.7), root=float2(64.+16.*flick,4.+flick*(4.+2.*sin(t*19.)));
        float2 tip1=root+float2(10.,-2.8+1.4*sin(t*23.))*flick;
        float2 tip2=root+float2(8.,4.5+1.4*sin(t*23.))*flick;
        float fork=min(segmentDist(head,root,tip1),segmentDist(head,root,tip2));
        float2 mid=mix(a,root,.48)+float2(0.,1.7*flick*sin(t*17.));
        float shaft=min(segmentDist(head,a,mid)-.78,segmentDist(head,mid,root)-.64);
        float sd=min(shaft,fork-.58+.053*max(0.,head.x-root.x));
        c=mix(c,float3(.19,.013,.058),flick*(1.-smoothstep(.05,.99,sd)));
        c=mix(c,float3(.86,.16,.27),flick*(1.-smoothstep(-.39,.34,sd)));
    }
    // Rotate at the neck without distorting the illustrated profile.
    float2 uv=(head/.19+float2(42,102))/float2(400,200);
    if(all(uv>0.) && all(uv<1.)) {
        constexpr sampler sm(coord::normalized,address::clamp_to_edge,filter::linear,mip_filter::linear);
        float4 art=viper.sample(sm,uv,level(1.9));
        float join=smoothstep(.034,.129,uv.x);
        c=c*(1.-art.a*join)+art.rgb*join;
    }
    // Slide out from behind the upper edge of the collar.
    float lip=283.3+.026*q.x+.0021*q.x*q.x;
    float cover=1.-smoothstep(lip-1.3,lip+.1,p.y);
    cover=mix(cover,1.,smoothstep(47.,74.,q.x)*smoothstep(12.,30.,tip));
    return mix(base,c,cover*k);
}
