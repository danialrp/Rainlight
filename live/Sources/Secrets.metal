// Independent paper occlusion contours traced on the source plate. These
// preserve jewellery and individual spikes without changing picking or relief.
float wingCoverage(float2 q,constant float2 *path,int count,float aa) {
    bool inside=false;
    float nearest=4.;
    float2 a=path[count-1];
    for(int i=0;i<count;i++) {
        float2 b=path[i], v=b-a, d=q-a;
        float2 delta=d-v*saturate(dot(d,v)/dot(v,v));
        nearest=min(nearest,dot(delta,delta));
        if((a.y>q.y)!=(b.y>q.y) && d.x<v.x*d.y/v.y) inside=!inside;
        a=b;
    }
    return smoothstep(-aa,aa,(inside?-1.:1.)*sqrt(nearest));
}
constant float2 painWing[] = {
    {670.00,537.50},{670.00,484.50},{693.00,473.00},{715.50,464.50},{720.25,447.00},
    {712.75,439.25},{709.25,432.25},{713.00,422.00},{714.50,413.00},{697.00,424.75},
    {708.50,396.50},{685.75,404.50},{704.25,382.00},{693.50,384.50},{709.75,371.25},
    {687.25,367.50},{719.50,346.75},{697.75,332.00},{740.00,327.00},{726.50,301.50},
    {760.00,314.75},{753.75,290.50},{777.00,309.75},{789.25,286.25},{799.25,310.25},
    {836.00,294.25},{822.25,318.75},{859.00,315.25},{843.50,333.00},{876.00,343.75},
    {856.75,353.75},{883.00,380.50},{862.50,379.25},{878.75,413.25},{859.25,402.25},
    {866.50,429.50},{868.50,435.75},{864.50,435.75},{861.75,428.50},{857.50,424.25},
    {856.00,439.25},{852.50,448.00},{846.75,454.25},{848.0,471.75},{860.5,477.0},{873.5,485.0},
    {886.0,499.5},{870.0,566.0}
};
constant float2 sasoriWing[] = {
    {1185.00,651.00},{1183.75,588.25},{1189.00,586.25},{1204.75,579.50},{1231.50,572.25},
    {1233.50,560.00},{1222.50,569.75},{1226.75,548.00},{1214.50,554.75},{1225.00,536.25},
    {1230.75,519.75},{1214.25,528.75},{1230.75,504.75},{1219.25,508.00},{1234.50,490.25},
    {1242.00,481.50},{1229.25,481.25},{1246.00,473.25},{1257.50,468.25},{1274.75,446.75},
    {1273.75,461.25},{1300.00,447.75},{1341.75,452.00},{1336.50,637.50}
};
// All hidden shots use a separate light pass; only rain and free particles
// are displaced. Facial texture coordinates remain those of the locked plate.
float3 secretScene(float3 c,float2 p,int who,constant Params &u,texture2d<float> noise,device const float *profile,texture2d<float> viper,texture2d<float> art,texture2d<uint,access::read> parts) {
    int id=int(u.cue6.x)-100;
    if(id<0 || id>11) return c;
    float t=u.cue6.y;
    float k=eventStrength(t);
    if(k<=.00001 && id!=8) return c;
    float2 d=p-float2(838.,138.);
    float r=length(d);
    float sky=p.y<482. ? skylineVisibility(p,profile):0.;
    float moon=sky*(1.-smoothstep(135.,144.,r));
    float l=dot(c,float3(.2126,.7152,.0722));
    float3 scene=c;
    if(id==0){
        float red=smoothstep(.01,.37,c.r-c.b);
        scene=float3(.071,.002,.014)+float3(1.,.088,.131)*(l*.86+red*.41);
        float texture=clouds(noise,p*.01+float2(.06*t,0));
        scene+=float3(.55,.012,.023)*sky*(.23+.34*texture);
        float3 disc=float3(.49,.047,.067)+float3(.52,.21,.18)*saturate(l*1.2+.23*texture);
        scene=mix(scene,irisMoon(disc,p,t),moon);
        scene*=1.-.49*smoothstep(431.,984.,length(d*float2(.85,1.)));
        if(who==0) {
            float eye=halo(p,float2(438,455),float2(53,12));
            scene+=float3(.21,.017,.023)*eye;
            float socketsMask=halo(p,float2(413,460),float2(14,6))+halo(p,float2(464,450),float2(14,6));
            scene=mix(scene,c,smoothstep(.02,.58,socketsMask));
        }
    }
    if(id==1){
        float n=clouds(noise,p*.014+float2(.23*t,.31*t));
        float caustic=softLine(n-.57,.048);
        scene=mix(c,float3(.025,.23,.31)+l*float3(.31,.71,.96),.75);
        scene+=float3(.035,.265,.3)*caustic*(who<0?.88:.29);
        if(p.y<440.) {
            for(int j=0;j<3;j++) {
                float f=float(j);
                float2 q=float2(p.x+(f-1.)*430.,900.+(p.y-88.-57.*f)*(1.03+f*.27));
                scene=shark(scene,q,t,sky*.89,art,noise,false);
            }
        }
    }
    if(id==2){
        float rings=0.;
        float phase=t*.73;
        for(int j=0;j<6;j++){
            float a=float(j);
            rings+=softLine(r-18.-23.*a-3.*sin(phase+a*.74),2.);
        }
        float3 iris=float3(.66,.5,.9)*(.70+.18*cos(.05*r-phase))*(1.-.88*rings);
        iris*=.74+.27*saturate(l*1.5)+.11*softLine(r-119.,18.);
        iris+=float3(.32,.29,.48)*halo(d,float2(-34,-48),float2(32,16));
        scene=mix(scene*float3(.81,.7,1.1),iris*smoothstep(11.,15.,r),moon);
        float pulse=fract(.0043*length(p-float2(751,206))-t*.58);
        scene+=float3(.23,.13,.36)*softLine(pulse-.51,.043);
        if(who==4) {
            float a=t*2./3.;
            scene=rinnegan(scene,turn(p-float2(764.1,388.9),-.012),a,.87*envelope(a),1.07);
            scene=rinnegan(scene,turn(p-float2(817.7,391.6),-.107),a,.87*envelope(a),1.04);
        }
    }
    if(id==3){
        scene=c*float3(1.,.46,.52);
        float2 q=turn(d,.06*sin(t*1.6));
        float tri=1e4;
        for (int j=0;j<3;j++) {
            float2 v=turn(q,2.094395*float(j));
            tri=min(tri,segmentDist(v,float2(-95,-55),float2(95,-55)));
        }
        float mark=softLine(r-112.,5.)+softLine(tri,4.);
        scene=mix(scene,float3(.13,.006,.013)+float3(1.,.34,.22)*mark,moon);
        if(p.y>854.) scene+=float3(.96,.018,.017)*ritual(p,t);
        // End the chain at the moving pendant and at the moon, with slack
        // perpendicular to the chain. Alternate links rotate out of plane.
        float2 end=float2(125.5,714.)+pendantOffset(localTime(3,u));
        float2 axis=float2(838.,138.)-end;
        float dist=length(axis);
        float2 dir=axis/dist;
        float2 rel=p-end;
        float along=dot(rel,dir);
        float f=saturate(along/dist);
        float w=dot(rel,float2(-dir.y,dir.x))-sin(3.14159*f)*(36.+11.*sin(4.*t-8.*f));
        if(abs(w)<12. && along>17. && along<dist-106.) {
            float index=floor(along/13.);
            float width=mix(2.35,5.6,fract(index*.5)*2.)+.63*sin(.34*index+4.*t);
            float2 link=float2(w/width,(along-index*13.-6.5)/8.2);
            float rim=softLine(length(link)-1.,.29);
            float glint=.54+.39*cos(.63*index+t*4.)+.29*link.x;
            float show=smoothstep(17.,27.,along)*(1.-smoothstep(dist-130.,dist-106.,along));
            if(who>=0) show*=smoothstep(53.,98.,length(p-heads[who]));
            scene+=show*float3(.91,.21,.14)*(rim*glint+.14*softLine(w,7.));
        }
    }
    if(id==4) {
        float2 q=p-float2(790,404);
        float z=length(q);
        float ring=softLine(fract(z*.0028-t*.89)-.5,.017);
        scene=c*float3(.92,.86,1.14)+float3(.42,.31,.65)*ring;
        float ocular=halo(p,float2(764,389),float2(13,7))+halo(p,float2(818,392),float2(13,7));
        scene=mix(scene,c,saturate(ocular*2.));
        scene+=float3(.46,.26,.62)*halo(q,float2(0,-13),float2(84,8))*(1.-saturate(ocular*1.6));
        float2 grid=(p+float2(0,t*174.))/float2(37,72);
        float seed=hash21(floor(grid));
        float2 local=turn(fract(grid)-.5,t*seed*3.6);
        float facet=max(max(abs(local.x+.23*local.y),abs(local.y-.26*local.x)*1.4),abs(local.x-local.y)*.82);
        float rock=step(.79,seed)*(1.-smoothstep(.091,.118,facet));
        float ridge=smoothstep(-.011,.01,local.y-.36*local.x);
        float3 shale=mix(float3(.33,.24,.22),float3(.095,.07,.09),ridge);
        if(who<0 || p.y>586.) scene=mix(scene,shale,rock);
    }
    if(id==5){
        scene=c*float3(.63,1.1,.7);
        float side=min(p.x,1672.-p.x);
        float h=(940.-p.y)/941.;
        if(side<369.) for(int i=0;i<4;i++){
            float seed=float(i);
            float x=9.+seed*37.+84.*sin(h*6.+seed*1.1+t*.61)+93.*h;
            float v=side-x;
            float stem=band(v,3.+5.*(1.-h));
            float node=floor((p.y+seed*17.)/87.);
            float y0=87.*node+44.-seed*17., height=1.-y0/941.;
            float anchor=9.+seed*37.+84.*sin(height*6.+seed*1.1+t*.61)+93.*height;
            float facing=hash21(float2(node,seed))>.5?1.:-1.;
            float2 leaf=turn(float2((side-anchor)*facing,p.y-y0),.38+.18*sin(t*1.7+node));
            float4 blade=cel(art,11,leaf*4.55+float2(40,202),1.35);
            float intensity=(who>=0?0.:.93)*(1.-smoothstep(351.,368.,side))*(1.-smoothstep(827.,854.,p.y));
            float3 bark=mix(float3(.021,.046,.043),float3(.22,.27,.15),smoothstep(-7.,6.,v));
            scene=mix(scene,bark,stem*intensity);
            scene=lay(scene,blade,intensity);
        }
        float2 v=(p+float2(sin(t*2.+p.y*.02)*14.,t*41.))/27.;
        scene+=float3(.29,.79,.19)*softLine(length(fract(v)-.5),.09)*step(.83,hash21(floor(v)))*(who<0?1.:smoothstep(62.,90.,length(p-heads[who])));
    }
    if(id==6) {
        float a=atan2(d.y,d.x+.001)+log(1.+r*.047)*3.76+t*1.77;
        float2 spiral=float2(cos(a),sin(a))*sqrt(r*.52);
        float fog=clouds(noise,spiral*.43+float2(t*.43,t*.22));
        float ridges=.5+.5*cos(5.*a+fog*2.7);
        float flare=pow(ridges,9.)*smoothstep(.27,.74,fog);
        float pupil=1.-smoothstep(11.,34.,r);
        float3 whirl=mix(c*float3(.36,.23,.37),float3(.65,.14,.057),ridges*fog);
        whirl+=float3(.94,.42,.13)*(flare+.53*softLine(r-19.+fog*5.,3.));
        whirl*=1.-pupil;
        scene=c*.54+float3(.43,.097,.018)*flare*sky*softLine(r,372.);
        scene=mix(scene,whirl,moon);
        scene+=float3(1.,.12,.03)*halo(p,float2(1215.,224.),float2(12.,8.));
    }
    if(id==7){
        scene=mix(c*.79,puppets(c*.79,p,t,noise,1.,art),sky);
        float2 q=p-fingerTip(2.,localTime(7,u));
        if(q.y<0.){
            float a=atan2(q.x,-q.y)+1.51;
            float phase=fract(a*8.+.14*sin(t*3.6+.015*q.y));
            float strand=softLine(phase-.5,max(.007,4.5/max(length(q),91.)));
            float light=softLine(fract(length(q)*.0027-t*.61)-.5,.04);
            float visible=(who<0?.73:.39*smoothstep(65.,95.,length(p-heads[who])))*(1.-smoothstep(486.,780.,length(q)));
            scene+=float3(.098,.79,1.)*strand*(.57+light)*visible*smoothstep(0.,11.,-q.y);
        }
    }
    if(id==8) {
        float a=atan2(d.y,d.x+.001);
        float slit=abs(d.x)*(1.+1.46*pow(abs(d.y)*.008,2.));
        float iris=sin(a*112.+4.*sin(22.*a)+.052*r);
        float3 gold=float3(1.,.53,.051)*(.79+.14*iris+.11*sin(.14*r-t));
        gold*=smoothstep(5.+3.*sin(3.*t),13.+4.*sin(3.*t),slit);
        gold+=halo(d,float2(-32,-44),float2(9,16))*float3(.96,.9,.7);
        scene=mix(c*float3(1.,.87,.65),gold,moon);
        // Keep the same neck pose at promotion but light the porcelain
        // above the gold grade so its white scales retain their highlights.
        if(who!=11) return serpent(mix(c,scene,k),p,1.5*localTime(8,u),saturate(cueGain(8,u)),viper);
    }
    if(id==9){
        scene=c*float3(1.06,.89,.83);
        if(p.y<490.) for(int j=0;j<8;j++){
            float f=float(j),a=.7854*f+t*.88;
            float depth=1.+.32*sin(a);
            float2 at=float2(838.,145.)+float2(cos(a)*470.,sin(a)*79.);
            if(abs(p.x-at.x)<86.) scene=creature(scene,p,at,t+f*.42,sky,33./depth,art);
        }
        scene+=detonation(p,t,noise);
        scene+=float3(.51,.17,.035)*softLine(t-3.51,.27)*halo(p,float2(1334,86),float2(471,330));
    }
    if(id==10){
        scene=boundMasks(c*.68,p,t,sky,art);
    }
    if(id==11){
        float side=p.x<1066. ? -1.:1.;
        float2 v=float2(abs(p.x-1066.),541.-p.y);
        float open=smoothstep(.16,1.58,t)*(1.-smoothstep(4.14,5.7,t));
        float phase=2.71*t+.17*side;
        // The primaries follow the shoulder with a short delay.
        float2 shoulder=turn(v,.39*(1.-open)+.039*sin(phase))/max(.025,open);
        shoulder.x*=1.14+.033*side;
        float2 joint=float2(146,174);
        float2 outer=turn(shoulder-joint,.58*(1.-open)+.061*sin(phase-.83)+.022*side)+joint;
        float lod=clamp(log2(941.*u.scene.z*1.28/max(.025,open))-.32,0.,3.);
        float4 distal=cel(art,15,float2(outer.x-70.,545.-outer.y),lod);
        float4 inner=cel(art,14,float2(shoulder.x+11.,343.-shoulder.y),lod);
        float4 paper=inner+distal*(1.-inner.a);
        float light=smoothstep(60.,460.,v.y+.27*v.x);
        paper.rgb*=mix(float3(.68,.70,.84),float3(1.,.98,1.),light)*(.95+.05*sin(phase-.009*v.x));
        // A few loose pages separate from the outer folds. Project a
        // hinged sheet on each side of its crease as it turns in the air.
        if(v.x>80. && v.x<496. && v.y>50. && v.y<533. && open>.46) {
            for(int j=0;j<9;j++) {
                float seed=float(j)+side*13.;
                float r=hash21(float2(seed,4.2));
                float cycle=fract(.39*t+seed*.618);
                float h=.49+.43*sin(seed*8.7);
                float2 origin=float2(118.+167.*h,93.+285.*h);
                float2 center=origin+float2(113.+92.*r,107.+73.*r)*cycle;
                center.y+=23.*sin(4.*cycle+seed);
                float2 delta=v-center;
                if(any(abs(delta)>34.)) continue;
                float2 sheet=turn(delta,.66*cos(seed+4.1*t)-.72);
                float roll=cos(5.6*t+seed*3.);
                float width=(13.+13.*r)*smoothstep(.46,1.,open)*sin(3.14159*cycle);
                float height=width*(.14+.34*abs(roll));
                sheet.y-=.16*abs(sheet.x)*roll;
                float dist=max(abs(sheet.x)-width,abs(sheet.y)-height);
                float opacity=1.-smoothstep(-.51,.51,dist);
                float3 white=mix(float3(.52,.59,.76),float3(1.,.93,.94),.5+.4*roll+.1*sign(sheet.x));
                float3 page=mix(white,float3(.12,.09,.19),smoothstep(-1.8,-.54,dist));
                paper=mix(paper,float4(page,1.),opacity);
            }
        }
        bool back=who==1 || who==2 || who==5 || who==6 || who==8 || who==10;
        // The entire back row sits behind the paper, including the faces.
        float vis=(who<0 || back) ? 1.:0.;
        if(paper.a>.001) {
            float aa=clamp(.55*941.*u.scene.z,.32,1.6);
            if(p.x>678. && p.x<895. && p.y>280. && p.y<531. && (p.x>760. || p.y<447.) && (int(u.look.x)&16)==0)
                vis=wingCoverage(p,painWing,sizeof(painWing)/sizeof(float2),aa);
            if(p.x>1189. && p.x<1290. && p.y>433. && p.y<577. && (int(u.look.x)&128)==0)
                vis=wingCoverage(p,sasoriWing,sizeof(sasoriWing)/sizeof(float2),aa);
        }
        // The exported portrait mattes use pixel centres. Pad the foreground by
        // a texel at the wing boundary to cover fractional projection shifts.
        if(vis>0. && paper.a>0. && p.x>884. && p.x<1210. && p.y>373.) {
            for(int z=0;z<4;z++) {
                float2 delta=float2((z&1)==0?-1.:1.,(z&2)==0?-1.:1.);
                if(ownerAt(parts,p+delta)==11) vis=0.;
            }
        }
        float3 ambient=c*float3(.76,.84,1.);
        // The colour grade breathes with the scene. Paper is opaque once
        // unfolded, including while the background grade is still rising.
        float alpha=smoothstep(.04,.14,open)*vis;
        scene=ambient;
        if(who>=0 && !back) scene=mix(c,scene,smoothstep(73.,121.,length(p-heads[who])));
        return lay(mix(c,scene,k),paper,alpha);
    }
    return mix(c,scene,k);
}
