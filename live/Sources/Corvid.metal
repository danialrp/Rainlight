// The six cels use a common 400-unit drawing space. Composite in the
// character pass so the feet follow the same moving surface as the coat.
float4 crowPart(texture2d<float> atlas,float2 v,int part,float lod) {
    if(any(v<3.) || any(v>397.)) return float4(0.);
    constexpr sampler sm(coord::normalized,address::clamp_to_edge,filter::linear,mip_filter::linear);
    float2 uv=(float2(part%3,part/3)+v/400.)/float2(3,2);
    return atlas.sample(sm,uv,level(lod));
}
float3 overCrow(float3 bg,float4 fg,float weight) {
    return bg*(1.-fg.a*weight)+fg.rgb*weight;
}
float2 leadBird(float t) {
    float a=smoothstep(.55,5.62,t);
    // Climb in the gap before crossing Pain and Nagato, then bank above the skyline.
    float rise=smoothstep(.45,2.27,t);
    float high=96.+21.*sin(8.*a-.7)+12.*sin(14.*a);
    float x=560.+1230.*a-125.*smoothstep(.61,1.94,t)*(1.-smoothstep(2.,3.31,t));
    return float2(x,mix(561.45,high,rise));
}
float4 flightWing(texture2d<float> atlas,float2 p,float phase,float folded,bool farSide,float lod) {
    // Project the shoulder stroke and its lagging wrist separately. The
    // distal feathers trail the coverts through each reversal of direction.
    float2 v=p-float2(197,165);
    float tip=smoothstep(40.,210.,-v.x);
    float beat=.12+.97*cos(phase+(farSide?.25:0.));
    float sweep=(farSide?-.46:.30)+.18*sin(phase-.5)+.82*folded;
    float rise=mix(beat,-.45,folded);
    float reach=1.-.74*folded;
    float y=(v.y+.16*v.x+tip*16.*sin(phase))/((rise<0.?-1.:1.)*max(.025,abs(rise))*reach);
    float x=(v.x/reach-y*sweep)/(farSide?.72:.94);
    float4 f=crowPart(atlas,float2(x,y)+float2(276,304),5,min(3.,lod+.18-.48*log2(max(.08,abs(rise)*reach))));
    f.rgb*=farSide?float3(.42,.46,.57):float3(.89,.96,1.04);
    return f*(1.-smoothstep(.46,.99,folded))*smoothstep(.0,.072,abs(rise));
}
float3 itachiCrow(float3 c,float2 p,constant Params &u,texture2d<float> atlas) {
    bool tracking=u.cue6.x==83.;
    float t=tracking?u.cue6.y:localTime(0,u);
    float opacity=tracking?smoothstep(0.,.36,t)*(1.-smoothstep(5.18,5.95,t)):saturate(beatFor(0,u));
    if(opacity<=.0001) return c;
    float arrive=smoothstep(.12,1.83,t);
    float leave=smoothstep(3.14,4.01,t);
    float perch=tracking?1.-smoothstep(.44,.93,t):smoothstep(1.46,1.96,t)*(1.-smoothstep(3.04,3.43,t));
    float2 pos=leadBird(t);
    if(!tracking) {
        float2 start=float2(316.,274.);
        float2 rest=float2(560.,561.45);
        pos=mix(start,rest,arrive)+float2(109.,-53.)*sin(arrive*3.141593);
        pos+=float2(132.*leave*leave,-227.*leave);
    }
    float scale=.226*(tracking?1.+.87*smoothstep(.62,2.7,t)-.62*smoothstep(3.2,5.6,t):.75+.25*arrive);
    // Wingbeats are driven by wall time across a long hover, even while
    // the local pose is easing through the landing.
    float phase=u.scene.x*14.7-.64*sin(3.2*u.scene.x);
    pos.y+=(1.-perch)*2.46*sin(phase-.5);
    float2 q=(p-pos)/scale;
    if(any(abs(q)>float2(490.,480.))) return c;
    float lod=clamp(log2(u.scene.z*941.*2.56/scale)-.42,0.,3.);
    float2 pivot=float2(200,180);
    float pitch=(1.-perch)*(.39+.052*sin(phase)-(tracking?.63*softLine(t-1.48,.63):.0));
    float settle=tracking?0.:6.*softLine(t-1.86,.095)+5.*softLine(t-3.14,.082);
    float2 v=turn(q,-pitch)+pivot-float2(0,settle+perch*1.72*sin(6.*t));
    float3 outColor=c;
    float2 feet=q+pivot;
    float shadow=halo(feet,float2(201,304),float2(47,9));
    outColor*=1.-.72*perch*shadow;
    if(tracking) outColor*=1.-.34*halo(q,float2(67,84),float2(240,115));
    if(perch<.999) outColor=overCrow(outColor,flightWing(atlas,v,phase,perch,true,lod),1.);
    float2 tail=turn(v-float2(157,224),.11*sin(phase-.64)*(1.-perch)+.028*sin(t*4.1))+float2(157,224);
    outColor=overCrow(outColor,crowPart(atlas,tail,1,lod),1.);
    float feetOpen=tracking?1.-smoothstep(.54,.94,t):smoothstep(1.23,1.62,t)*(1.-smoothstep(3.23,3.52,t));
    feet.y=229.+(feet.y-229.)/max(.12,feetOpen);
    outColor=overCrow(outColor,crowPart(atlas,feet,0,lod),feetOpen);
    outColor=overCrow(outColor,crowPart(atlas,v,2,lod),1.);
    float nod=.053*sin(t*5.1)+perch*(.16*softLine(t-2.15,.149)-.17*softLine(t-2.76,.22));
    float2 h=turn(v-float2(236,135),-nod+.33*(1.-perch))+float2(236,135);
    outColor=overCrow(outColor,crowPart(atlas,h,3,lod),1.);
    float eye=length(h-float2(271,102.5));
    outColor+=float3(.87,.034,.013)*(.052+.23*softLine(t-2.69,.28))*softLine(eye,12.);
    outColor=overCrow(outColor,crowPart(atlas,v,4,lod),smoothstep(.06,.73,perch));
    if(perch<.999) outColor=overCrow(outColor,flightWing(atlas,v,phase,perch,false,lod),1.);
    if(u.cue6.x==100.) {
        float3 delta=outColor-c;
        float3 crimson=outColor*float3(1.27,.44,.60)+float3(.033,.001,.005);
        outColor=mix(outColor,crimson,eventStrength(u.cue6.y)*smoothstep(.0,.067,length(delta)));
    }
    return mix(c,outColor,opacity);
}
