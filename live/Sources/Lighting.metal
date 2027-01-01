int ownerAt(texture2d<uint,access::read> parts,float2 p) {
    if(any(p<0.) || any(p>=float2(1672.,941.))) return -1;
    return int(parts.read(uint2(p*2.)).x)-1;
}
float3 gradeScene(float3 c,float2 p,int who,constant Params &u,float cloud) {
    float sky=who<0?1.-smoothstep(183.,484.,p.y):0.;
    float moon=halo(p,float2(838,135),float2(155,145))*sky;
    float3 graded=c;
    // Broad occlusion from the same moving cloud bank for every actor.
    if(who>=0) {
        float2 v=p-heads[who];
        float face=exp2(-dot(v/float2(65.,77.),v/float2(65.,77.)));
        float side=clamp(v.x/55.,-1.,1.);
        graded*=1.-(.15+.15*face)*cloud;
        graded+=float3(.118,.014,.019)*(1.-cloud)*face*(.45+.45*side*sign(838.-p.x));
        if(who==0 && u.cast.y>.5 && u.cast.x<4. && u.story.z<=0.) {
            float2 pp=p-float2(438.,455.);
            float glow=halo(pp,float2(-25,5),float2(28,23))+halo(pp,float2(26,-5),float2(29,26));
            graded+=float3(.335,.025,.023)*glow*u.actor.x*envelope(u.cast.x)*(.81+.23*sin(5.*u.cast.x));
        }
    }
    if(u.look.w>=0.) graded*=1.-.41*smoothstep(.6,3.,u.look.w)*(1.-smoothstep(7.3,10.9,u.look.w))*(1.-moon);
    return graded;
}
