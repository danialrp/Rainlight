// Cels are authored in the space of the plate. Only the armour moves.
// A single transform per joint is shared by the dry and reflected passes.
float4 plateCell(texture2d<float> sheet,float2 p,int n,float lod) {
    if(any(p<2.) || any(p>=float2(718,558))) return 0.;
    constexpr sampler s(coord::normalized,address::clamp_to_edge,filter::linear,mip_filter::linear);
    return sheet.sample(s,(float2(n%2,n/2)+p/float2(720,560))/float2(2.,3.),level(lod));
}
float4 underPlate(float4 a,float4 b) {return a+b*(1.-a.a);}
// Full-body apparition. The last atlas row holds one unscaled ink drawing.
// Ignite from the breastplate outwards. Only the light travels along the sword.
float3 completeMantle(float3 c,float2 q,float t,float k,texture2d<float> tex,
                      texture2d<float> armor,constant Params &u) {
    constexpr sampler s(coord::normalized,address::clamp_to_edge,filter::linear,mip_filter::linear);
    float2 p=(q-float2(506.,88.))/float2(.676,.805);
    float2 uv=(p+float2(960.,3000.))/float2(3600.,4200.);
    float lod=clamp(log2(u.scene.z*941./.71)-.35,0.,3.);
    float4 ink=armor.sample(s,uv,level(lod));
    float4 aura=armor.sample(s,uv,level(4.6+lod*.35));
    float2 flow=p*float2(.013,.006)+float2(.0,1.37*t);
    float curl=noise2(tex,flow*.69+float2(.0,t*.28));
    float smoke=clouds(tex,flow+float2(.84*curl,.17*t));
    float fine=clouds(tex,float2(.036*p.x+.75*smoke,.021*p.y+3.4*t));
    float fire=.66*smoke+.34*fine;
    float2 palm=float2(434.,338.);
    float2 ray=normalize(float2(-402.,-322.));
    float along=dot(p-palm,ray);
    float across=dot(p-palm,float2(-ray.y,ray.x));
    // At the tip the painted bloom meets the boundary of the cel.
    // Continue the tapered blade and its falloff in scene coordinates.
    float corner=(1.-smoothstep(139.,155.,p.x))*(1.-smoothstep(71.,91.,p.y));
    float cap=max(corner,smoothstep(399.,467.,along)*(1.-smoothstep(26.,56.,abs(across))));
    ink*=1.-cap;
    // Suppress isolated flecks of baked bloom outside the inked outline.
    float coverage=armor.sample(s,uv,level(2.4)).a;
    ink*=smoothstep(.21,.60,coverage);
    float extent=smoothstep(-4.,10.,along)*(1.-smoothstep(512.,518.,along));
    float blade=softLine(across,23.)*smoothstep(-5.,16.,along)*(1.-smoothstep(500.,551.,along));
    float bevel=1.-smoothstep(4.,6.,abs(across)+.37*max(0.,along-503.));
    float sweep=smoothstep(.71,2.37,t)*(1.-smoothstep(3.95,5.28,t));
    float front=1.42*sweep-.16;
    float reach=length((p-float2(805,406))*float2(.00102,.00127))+.29*(fire-.51);
    float form=smoothstep(-.1,.13,front-reach);
    float edge=softLine(front-reach,.085)*ink.a;
    float core=halo(p,float2(818,478),float2(555,541));
    float contact=halo(p,float2(366,915),float2(243,31))+halo(p,float2(1224,904),float2(228,25));
    float plume=max(core*.72,max(aura.a,contact))+.76*(fire-.52);
    float heat=smoothstep(.39,.91,plume)*(.24+.76*form);
    float3 ember=float3(1.,.109,.017);
    float3 lit=c+ember*(.22*core+.57*heat+.17*contact);
    lit+=float3(.31,.022,.009)*aura.r;
    float shine=smoothstep(.42,.86,fire);
    float3 surface=ink.rgb*float3(.91,.83,.90)*(.91+.16*fine);
    surface+=ember*(.018+.145*shine)*ink.a;
    lit=mix(lit,lit*(1.-ink.a)+surface,form*.945);
    float flare=softLine(along-600.*(t-1.56),62.);
    lit+=float3(1.,.36,.038)*blade*form*(.39+.85*flare+.17*fire+.35*cap);
    lit+=float3(.98,.53,.047)*form*cap*softLine(across,9.)*(1.-smoothstep(508.,527.,along));
    lit=mix(lit,float3(1.4,1.13,.58),bevel*extent*form*cap);
    lit+=float3(.59,.19,.009)*form*halo(p,float2(35,16),float2(36,32));
    lit+=float3(1.,.53,.09)*form*halo(p,float2(807.,220.),float2(38,10))*(.65+.17*cos(5.*t));
    lit+=float3(1.,.27,.056)*edge;
    float2 mirror=p-float2(1138,484);
    float glint=softLine(dot(mirror,float2(1.,.58))-490.*(t-3.02),35.);
    lit+=float3(.55,.21,.09)*form*glint*ink.r*halo(mirror,float2(0.),float2(172,159));
    // Wind carries cinders up through the column of fire.
    float2 trail=p/float2(73.,122.)+float2(.18*sin(4.*t+.007*p.y),1.69*t);
    float2 cell=floor(trail);
    float2 spark=fract(trail)-.22-.56*float2(hash21(cell),hash21(cell+19.));
    float mote=softLine(spark.x+.29*spark.y,.018)*softLine(spark.y,.074);
    lit+=float3(1.,.44,.08)*mote*smoothstep(.19,.51,fire)*smoothstep(.01,.31,core+aura.a);
    return mix(c,lit,k*smoothstep(0.,27.,q.y)*(1.-smoothstep(841.,854.,q.y)));
}
float3 mantle(float3 c,float2 q,float t,int who,bool wet,float k,texture2d<float> tex,texture2d<float> armor,constant Params &u) {
    if(u.story.x==93.) {
        if(q.y<0. || q.y>875. || k<.0001) return c;
        if(!wet && who==0) {
            float3 light=itachi(c,q,clamp(t*.67,.0,3.99),k);
            return mix(c,light,k)+k*float3(.22,.048,.02)*smoothstep(.04,.45,c.r)*halo(q,float2(476,461),float2(107,188));
        }
        return completeMantle(c,q,t,k,tex,armor,u);
    }
    if(q.x>775. || q.y>539. || q.y<0.) return c;
    // Keep the original front row, including the caster, above the apparition.
    if(!wet && (who==0 || who==3 || who==4 || who==2)) {
        if(who==0 && q.y<510.) {
            c=mix(c,itachi(c,q,clamp(t*.67,.0,3.99),k),k*.84);
            c+=k*float3(.18,.026,.008)*halo(q,float2(432,402),float2(76,50))*smoothstep(.11,.58,c.r);
        }
        return c;
    }
    float cover=wet?1.:1.-smoothstep(371.,465.,q.y);
    // Hard coverage for the rear heads, then carry red bounce down their existing
    // collars. The shoulder contours never cut across the faceplate or sword.
    float shoulder=0.;
    if(!wet && who==10) {
        float dy=q.y-249.+.215*(q.x-260.);
        shoulder=smoothstep(-3.,46.,dy)*(1.-smoothstep(69.,157.,dy));
        cover*=smoothstep(7.,119.,dy);
    }
    if(!wet && who==1) {
        float dy=q.y-186.-.237*(q.x-484.);
        float ear=smoothstep(414.,442.,q.x);
        shoulder=ear*smoothstep(-3.,38.,dy)*(1.-smoothstep(62.,147.,dy));
        cover*=1.-ear*(1.-smoothstep(8.,105.,dy));
    }
    c+=float3(.29,.06,.017)*k*shoulder*(.37+smoothstep(.01,.39,c.r));
    if(cover<=.0001) return c;
    float lift=smoothstep(.25,2.27,t)*(1.-smoothstep(4.04,5.82,t));
    float rush=smoothstep(1.31,2.75,t)*(1.-smoothstep(3.84,5.38,t));
    float2 p=q-float2(5.*sin(t*1.54),75.*(1.-lift)+3.*cos(t*2.01));
    float lod=clamp(log2(u.scene.z*941.*2.5)-.42,0.,3.);
    float2 neck=float2(380.,198.);
    float2 h=turn(p-neck,.093-.128*rush+.024*sin(2.91*t))+neck;
    h.y-=6.*(1.-rush);
    float2 wrist=float2(202.,331.);
    float2 a=turn(p-wrist,-.36*(1.-rush)+.04*sin(2.63*t))+wrist;
    float2 center=float2(561,341);
    float2 m=turn(p-center-float2(49.-24.*rush,12.*sin(t*1.4)-23.*rush),-.185*(1.-rush)-.023*sin(t*2.))+center;
    float4 body=plateCell(armor,p,0,lod);
    float4 visor=plateCell(armor,h,1,lod);
    float4 arm=a.x<320. ? plateCell(armor,a,2,lod):float4(0.);
    float4 shield=plateCell(armor,m,3,lod);
    float4 figure=underPlate(shield,underPlate(arm,underPlate(visor,body)));
    float2 g=p-float2(384.,294.);
    float2 flow=float2(.029*p.x,.011*p.y+1.53*t);
    float twist=noise2(tex,flow*.78+float2(.0,t*.36));
    float f=clouds(tex,flow+float2(.81*twist,.1*t));
    float grain=clouds(tex,float2(.039*p.x+.36*f,.033*p.y+3.6*t));
    float fire=.66*f+.34*grain;
    // Turbulent front, with pointed tongues drawn out of the core.
    float mass=max(halo(g,float2(0,-38),float2(164,237)),
                   halo(g,float2(0,47),float2(295,147)));
    float flicker=mass+.86*(fire-.42)+.087*sin(5.2*t+.055*p.x+6.*twist);
    float taper=smoothstep(.14,.48,mass);
    float boundary=smoothstep(.52,.65,flicker)*taper;
    float ember=smoothstep(.51,.78,fire);
    float edges=softLine(flicker-.565,.018)*taper*mass;
    float3 glow=float3(.58,.026,.012)*mass+float3(.72,.145,.008)*ember;
    float3 hot=float3(1.,.275,.036)*pow(saturate((grain-.27)*1.73),2.);
    float3 flames=mix(float3(.38,.025,.039),float3(.72,.119,.067),smoothstep(.33,.62,fire))+hot*.39;
    float3 lit=c*(1.-.43*mass)+glow*mass*.49;
    lit=mix(lit,flames,boundary*.77);
    lit+=float3(.92,.28,.092)*edges*.31;
    // A moving veil of fire, never sampled as a distortion of the faces.
    float voidMask=visor.a*(1.-smoothstep(.08,.35,visor.r));
    float nucleus=visor.a*smoothstep(.48,.91,visor.g);
    float3 shell=figure.rgb*(.85+.18*grain+.25*ember)
               +figure.a*(.12*glow+.47*hot)*(1.-voidMask);
    float solid=.83+.17*max(voidMask,nucleus);
    float soot=smoothstep(.26,.68,grain);
    shell*=.80+.19*soot;
    shell+=figure.a*float3(.17,.048,.024)*smoothstep(.47,.79,fire)*(1.-voidMask);
    lit=lit*(1.-figure.a*solid)+shell*solid;
    float eye=halo(h,float2(354,155),float2(11,6))+halo(h,float2(398,158),float2(13,6));
    lit+=float3(1.,.54,.065)*(eye*(.65+.14*cos(6.*t))+.12*halo(h,float2(375.,157.),float2(60.,12.)));
    float3 flameEdge=plateCell(armor,h+float2(1.1,1.6),1,lod+1.).rgb;
    lit+=float3(.25,.056,.019)*max(0.,flameEdge.r-visor.r);
    // The blade grows directly from the neck of the vessel. Keep the fire tip
    // inside the desktop even at the extreme of the forearm sweep.
    float2 dir=normalize(float2(-.367,-1.));
    float2 rel=a-float2(115.,252.);
    float z=dot(rel,dir);
    float lengthwise=smoothstep(.68,2.37,t)*(1.-smoothstep(4.16,5.55,t));
    float reach=222.*lengthwise;
    float across=dot(rel,float2(-dir.y,dir.x))+3.*sin(z*.026+.25*t);
    float blade=smoothstep(-3.,12.,z)*(1.-smoothstep(reach-27.,reach+6.,z));
    float radius=(10.+5.*fire)*(1.-.59*saturate(z/223.));
    float dist=abs(across+5.*(twist-.5))-radius;
    float burn=clouds(tex,float2(across*.067,z*.018-3.6*t));
    float fringe=softLine(across+17.*sin(.052*z-t*3.),14.)*saturate(burn*2.-.4);
    float jet=(1.-smoothstep(-1.,3.,dist+25.*(burn-.49)))*blade;
    lit+=blade*float3(.87,.16,.008)*fringe;
    lit+=float3(.39,.098,.018)*blade*smoothstep(.61,.73,grain+.39*fringe)*softLine(across,27.);
    lit+=blade*float3(.73,.197,.006)*softLine(across,22.);
    lit=mix(lit,float3(1.12,.39+.61*burn,.066)+float3(.4,.26,.31)*softLine(across,radius*.46),jet);
    float3 bounced=float3(.33,.045,.012)*max(.0,fire-.28)*mass;
    lit+=bounced*(1.-figure.a);
    float vignette=smoothstep(0.,12.,q.x)*smoothstep(0.,16.,q.y)*(1.-smoothstep(720.,774.,q.x));
    return mix(c,lit,k*cover*vignette);
}
