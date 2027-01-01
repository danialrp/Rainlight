// Camera-space depth in the reference view. Feather silhouettes over a few
// mesh cells so adjacent relief surfaces meet even at extreme cursor positions.
float sceneDepth(float2 p,device const float *profile) {
    float x=clamp(p.x-.5,0.,1670.);
    uint i=uint(x);
    float horizon=mix(profile[i],profile[i+1],fract(x));
    float moon=1.-smoothstep(139.,181.,length(p-float2(838.,139.)));
    float city=smoothstep(42.,285.,p.y);
    city=max(city,1.-smoothstep(113.,260.,min(p.x,1672.-p.x)));
    float sky=mix(2520.,1920.,city);
    sky=mix(sky,3380.,moon);
    float back=smoothstep(-21.,16.,p.y-horizon);
    float d=mix(sky,1530.,back);
    float front=smoothstep(532.,667.,p.y);
    const float4 row[6]={{151,465,92,82},{441,448,96,79},{789,394,104,99},
                         {1059,471,105,87},{1299,528,88,79},{1495,469,121,98}};
    for (int j=0;j<6;j++) {
        float2 v=p-row[j].xy;
        float width=row[j].z+max(v.y-59.,0.)*.29;
        float2 r=float2(v.x/width,min(0.,v.y)/row[j].w);
        front=max(front,1.-smoothstep(.81,1.14,length(r)));
    }
    d=mix(d,1135.+.045*abs(p.x-790.),front);
    d=mix(d,954.,smoothstep(838.,960.,p.y));
    return d;
}
