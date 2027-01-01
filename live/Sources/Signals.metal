float3 signals(float3 c,float2 p,int who,constant Params &u) {
    float code=u.cue6.x, t=u.cue6.y;
    if(code==85. || code==86.) {
        float power=code==85. ? softLine(t-1.,.53):eventStrength(t);
        if(code==86.) {
            float r=length(p-float2(838,135));
            c+=power*float3(.54,.135,.032)*softLine(r-141.,43.);
            c+=float3(1.,.32,.12)*softLine(r-276.*t,47.)*power*.58;
        }
        if(who>=0 && power>.0) {
            float4 v=sockets[who];
            if(who==6) v=float4(1215,224,0,0);
            float eye=halo(p,v.xy,float2(9,3.9));
            if(v.z>0.) eye+=halo(p,v.zw,float2(9,3.9));
            c+=float3(.94,.29,.085)*eye*power*(code==85.?.28:1.);
        }
    }
    return c;
}
