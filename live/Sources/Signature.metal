// Bespoke 5 x 7 display lettering. Row bit 4 is the leftmost pixel.
constant ushort signage[22][7]={
 {14,17,19,21,25,17,14},{4,12,4,4,4,4,14},{14,17,1,2,4,8,31},{30,1,1,14,1,1,30},
 {2,6,10,18,31,2,2},{31,16,16,30,1,1,30},{14,16,16,30,17,17,14},{31,1,2,4,8,8,8},
 {14,17,17,14,17,17,14},{14,17,17,15,1,1,14},{30,17,17,17,17,17,30},{14,17,17,31,17,17,17},
 {17,25,21,19,17,17,17},{14,4,4,4,4,4,14},{16,16,16,16,16,16,31},{17,17,17,31,17,17,17},
 {30,17,17,30,16,16,16},{17,17,10,4,4,4,4},{30,17,17,30,17,17,30},{30,17,17,30,20,18,17},
 {31,4,4,4,4,4,4},{0,0,0,0,0,0,0}};
constant int towerSign[4]={19,11,13,12};
constant int greeting[14]={15,11,16,16,17,21,18,13,19,20,15,10,11,17};
float character(float2 q,int id) {
    int2 k=int2(floor(q));
    if(any(k<int2(0)) || k.x>=5 || k.y>=7) return 0.;
    return float((signage[id][k.y]>>(4-k.x))&1);
}
float inscription(float2 v,bool birthday) {
    if(v.x<0. || v.y<0. || v.y>=7.) return 0.;
    int k=int(v.x/6.);
    if(k>=(birthday?14:4)) return 0.;
    int code=birthday?greeting[k]:towerSign[k];
    return character(float2(v.x-float(k)*6.,v.y),code);
}
float clockDigits(float2 v,int minutes) {
    float gap=step(12.,v.x);
    int d[4]={minutes/600,(minutes/60)%10,(minutes%60)/10,minutes%10};
    if(v.x>=11. && v.x<14.) return band(v.x-12.5,.51)*band(abs(v.y-3.5)-1.7,.56);
    v.x-=gap*2.;
    int slot=int(floor(v.x/6.));
    if(slot<0 || slot>3) return 0.;
    return character(float2(v.x-6.*float(slot),v.y),d[slot]);
}
float3 seal(float3 c,float2 v,float strength) {
    float r=length(v);
    float etched=band(r-15.,.66)+.62*band(r-12.9,.51);
    float letter=character(v/2.5+float2(2.5,3.5),19);
    float marks=band(r-16.7,.64)*pow(abs(cos(atan2(v.y,v.x+.0001)*6.)),55.);
    float ink=saturate(etched+letter+marks);
    return mix(c,float3(.78,.284,.16)*(.64+.24*cos(v.x*.5)),ink*strength);
}
float3 signedCity(float3 c,float2 p,constant Params &u) {
    int flags=int(u.custom.x);
    float k=u.custom.y;
    if((flags&1)!=0 && all(abs(p-float2(139,213))<float2(39,16))) {
        float2 v=turn(p-float2(139.,213.),-.065);
        float plate=insideBox(v,float2(-30,-9),float2(30,9),1.4);
        float2 q=v/1.45+float2(11.5,3.5);
        float carve=inscription(q,false);
        float rim=inscription(q-float2(0,.56),false);
        float3 iron=c*.55+float3(.016,.028,.044)+.08*band(abs(v.y)-7.,.52);
        iron+=rim*float3(.29,.12,.063)+carve*float3(.52,.24,.098);
        c=mix(c,iron,plate*k);
    }
    if((flags&2)!=0 && all(abs(p-float2(1618,255))<float2(42,19))) {
        float2 v=turn(p-float2(1618.,255.),-.05);
        float2 q=v/2.19+float2(12.5,3.5);
        float bezel=insideBox(v,float2(-34,-13),float2(34,13),1.3);
        float digits=clockDigits(q,int(u.system.z));
        float3 lamp=float3(.011,.021,.039)+float3(.17,.057,.02)*halo(v,float2(0),float2(29,8));
        lamp+=float3(1.,.64,.29)*digits+float3(.21,.24,.28)*band(abs(v.y)-11.5,.55);
        c=mix(c,lamp,bezel*k*(1.-.65*u.system.y));
    }
    if((flags&4)!=0 && (int(u.look.x)&(1<<4))==0 && distance(p,float2(915,767))<23.)
        c=seal(c,turn(p-float2(915.,767.),.185),k);
    if(u.cue6.x==89.) {
        float t=u.cue6.y;
        float a=eventStrength(t);
        if(p.y<360.) {
            c*=1.-.47*a*halo(p,float2(836,90),float2(555,116));
            float letters=inscription((p-float2(670.,66.))/4.,true);
            float on=smoothstep(.37,1.02,t-saturate((p.x-665.)/492.)*.83);
            c+=float3(1.,.798,.44)*a*letters*on;
            for(int i=0;i<5;i++){
                float x=float(i);
                float age=t-.35-x*.69;
                if(age<=0. || age>2.2) continue;
                float2 origin=float2(320.+251.*x,86.+47.*cos(3.3*x));
                float2 ray=p-origin-float2(0,43.*age*age);
                float rad=length(ray);
                float angle=atan2(ray.y,ray.x+.0001);
                float seed=hash21(float2(floor((angle+3.14159)*3.66),x));
                float target=(109.+seed*94.)*(1.-exp(-2.45*age));
                float streak=pow(abs(cos(angle*11.5)),19.)*softLine(rad-target,11.);
                float3 gold=mix(float3(.99,.121,.055),float3(1.,.78,.28),seed);
                c+=gold*a*(streak+softLine(rad,28.)*exp(-age*5.))*exp(-age*.8)*smoothstep(0.,.16,age);
            }
        }
        if(p.y>857.) c+=float3(.27,.13,.024)*a*pow(abs(sin(.017*p.x+t)),4.)*(.66+.33*cos(.59*p.y+t*3.));
    }
    return c;
}
