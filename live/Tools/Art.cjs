// Original cels, 400 units square.
// Run from Desktop with the same resvg installation as Corvid.cjs.
const fs=require('fs'), {Resvg}=require('@resvg/resvg-js')
const ink='#12111f',light='#e5e0df',slate='#797787'
const path=(d,f='none',s=ink,w=4)=>'<path d="'+d+'" fill="'+f+'" stroke="'+s+'" stroke-width="'+w+'"/>'
const fill=(d,c)=>path(d,c,'none',0)
const edge=(d,c=ink,w=4)=>path(d,'none',c,w)
const g=(t,v)=>'<g transform="'+t+'">'+v+'</g>'
const rep=(n,f)=>Array.from({length:n},(_,i)=>f(i)).join('')
const mirror=f=>f+g('translate(400 0) scale(-1 1)',f)
const dot=(x,y,rx,ry,f,s=ink,w=5)=>'<ellipse cx="'+x+'" cy="'+y+'" rx="'+rx+'" ry="'+ry+'" fill="'+f+'" stroke="'+s+'" stroke-width="'+w+'"/>'
const mask=dot(200,202,140,162,'#868697',ink,10)
+dot(209,190,126,151,'#c6c2ca','none')
+fill('M92 186 Q104 48 205 46 Q310 55 330 168 L303 127 L308 151 Q257 91 166 119 L117 150 L124 116Z','#f3e7db')
+rep(23,i=>g('rotate('+i*360/23+' 200 202)',edge('M193 26 Q195 45 202 59',ink,11)+edge('M192 28 L196 47','#605365',3)))
const eyes=mirror(dot(132,163,17,22,'#fcf6ec',ink,8))
const red=mask+edge('M99 184 L99 126 Q201 101 301 126 L301 184 L268 184 Q201 120 132 184Z')
+eyes+mirror(dot(179,189,5,7,ink))
+path('M87 214 Q200 194 313 214 L304 273 Q200 251 96 273Z','#9f1540',ink,6)
+path('M108 233 Q200 217 292 233 L290 250 Q200 235 110 250Z','#ddd6d4')
+rep(9,i=>edge('M'+(120+i*20)+' '+(225+.004*(i-4)**2*100)+'l1 13',ink,3))
const yellow=mask+mirror(path('M90 147 Q29 126 55 41 Q27 69 26 159 Q26 204 68 216 L83 296 L45 320 L76 356 L89 319 L99 242Z','#a4a0ae',ink,6))
+edge('M84 166 C110 64 290 64 316 166 L84 166 M200 165 Q195 96 138 109 M200 165 Q205 96 262 109')
+eyes+path('M184 165 L216 165 L239 225 Q200 241 161 225Z','#df9a3a')
+path('M104 244 L294 244 L281 296 L119 296Z','#dedade',ink,7)
+edge('M117 247 L143 287 L165 247 L190 288 L211 247 L231 288 L255 247 L276 287',ink,5)
const blue=mask+mirror(edge('M83 156 Q136 52 177 172Z')+path('M79 204 Q113 225 162 195 Q123 243 126 286 Q71 262 79 204Z','#163e80'))
+eyes+path('M149 227 Q200 196 251 227 L252 263 Q201 294 148 263Z','#bdb8bf')
+mirror(dot(176,239,7,11,ink))+edge('M105 292 Q199 253 295 292',ink,7)
const broken=mask+eyes+mirror(path('M84 152 Q109 210 164 193 Q125 241 84 152','#70b2d2'))
+edge('M137 60 L182 132 L161 161 L216 210 M202 41 L223 113 L208 146',ink,5)
+path('M136 175 L181 184 L210 128 L224 182 L282 209 L252 230 L271 265 L224 269 L204 336 L166 278 L129 257 L167 226Z','#181520',ink,9)
+rep(6,i=>edge('M'+(172+8*i)+' 210 q-28 65 10 150','#302537',5))
// Articulated puppet body and sleeve. Pivots on the wooden shoulder joint.
const robe=path('M161 91 L122 141 L157 157 L141 211 L89 297 L117 288 L88 343 L153 318 L138 369 L195 328 L231 361 L225 331 L303 362 L269 312 L327 335 L270 237 L243 144 L271 145 L246 96 L219 92Z','#621d32',ink,7)
+fill('M152 144 L205 166 L156 120 L196 138 L247 114 L229 189 L268 287 L235 268 L240 312 L204 257 L182 306 L190 227 L129 303 L162 211Z','#2a1527')
+path('M158 109 L193 153 L249 97 L274 147 L238 180 L208 217 L168 175 L143 141Z','#491729')
+edge('M147 147 L196 190 L193 152 L244 119 M240 209 L278 301 M144 227 L119 277 M177 292 L152 342','#b34745',4)
+path('M163 49 L230 47 L241 95 L214 130 L189 126 L161 94Z','#b49383',ink,6)
+path('M159 86 L148 100 L155 74 L142 78 L157 50 L147 42 L168 43 L180 26 L181 35 L200 15 L206 30 L227 19 L228 32 L251 36 L241 45 L263 71 L246 69 L255 94 L238 83 L215 61 L222 77 L192 64 L198 77 L174 68 L166 91Z','#1a1729')
+mirror(path('M165 78 L194 84 L189 93 L174 90Z',ink)+dot(184,87,5,3,'#ffe07a','#d43630',2)+edge('M178 92 L185 116 L199 120 M186 98 L198 99','#412437',3))
+path('M184 108 L216 108 L212 115 L189 115Z','#fff0c9')
const sleeve=path('M44 172 L123 165 L223 200 L234 265 L69 227 L44 206Z','#691e30',ink,6)
+fill('M57 198 L183 214 L117 191 L211 204 L222 247 L113 222Z','#251527')
+edge('M59 176 L120 169 L207 198','#ad4741',4)
+dot(45,192,24,23,'#ad8174',ink,6)+dot(45,192,9,8,ink)
+path('M205 204 L309 199 L319 219 L222 237Z','#aa8376',ink,6)
+edge('M242 204 L244 230 M269 202 L274 226 M295 201 L301 220',ink,4)
+dot(311,210,14,14,'#b99d8a',ink,5)
+path('M312 212 L316 194 L363 64 L357 144 L333 214Z','#b5c3cf',ink,5)
+edge('M328 201 L353 128','#fff2df',4)
// Three-pronged tail, black bead eyes and feather notches.
const bird=path('M170 267 L118 345 L173 322 L200 363 L230 321 L281 344 L229 260 Q266 208 226 151 L233 130 Q234 87 200 84 Q159 85 165 131 L174 149 Q126 220 170 267Z','#a5a3b5',ink,6)
+fill('M162 215 L186 147 L170 126 Q167 92 203 91 Q232 96 229 128 L214 144 L234 206 Q224 262 205 274 L200 325 L191 281 Q167 262 162 215Z','#f5f0ea')
+mirror(edge('M189 160 L176 235 L197 261 M186 282 L160 315','#67677a',3)
+dot(181,119,6,7,ink)+dot(179,117,2,2,'#ffffff','none')+edge('M166 128 L179 141 L195 141',ink,3))
+path('M188 133 L211 133 L199 152Z','#948689')
+edge('M164 113 Q181 71 220 95','#ff9984',5)
const wing=path('M30 198 Q96 153 188 161 L372 139 L333 176 L317 172 L319 184 L284 203 L268 198 L267 213 L229 228 L215 219 L209 233 L173 244 L160 235 L151 251 L82 257 L35 241Z','#acaabb',ink,6)
+fill('M38 204 Q98 163 192 167 L351 146 L301 163 L271 181 L211 184 L187 199 L139 198 L98 218 L52 222Z','#f7f2ed')
+edge('M31 198 Q106 155 187 162 L342 144','#f49c83',5)
+edge('M151 250 L157 226 L174 206 M210 231 L216 207 L231 195 M267 212 L276 192 L289 183 M319 183 L328 164','#595866',3)
const shark=path('M97 188 L147 173 Q183 153 191 83 Q230 107 233 163 L302 173 Q364 183 384 211 L358 217 L366 224 Q332 254 266 246 L294 276 L248 246 L212 245 L139 302 L159 237 L89 219 L63 232 L21 271 L43 211 L16 110 L73 183Z','#29495f',ink,5)
+fill('M87 204 Q205 226 270 211 L378 207 L351 215 L355 224 Q323 247 259 237 L220 233 L168 253 L172 229Z','#9fbdcb')
+fill('M141 180 L194 127 L214 166 L176 181 L239 172 L305 180 L353 196 L294 190 L245 187 L213 193 L199 184 L103 199Z','#5386a1')
+path('M287 228 L309 216 L360 216 L345 229 L324 233Z',ink)
+rep(8,i=>fill('M'+(305+6*i)+' 218 l5 1 -3 5Z','#d2ebea'))
+rep(4,i=>edge('M'+(244+9*i)+' 199 q-5 10 0 21',ink,3))
+dot(318,198,6,5,'#fcdb88',ink,3)
const leaf=path('M36 196 Q193 61 383 164 Q306 162 256 207 L258 184 L195 226 L188 202 L137 236 L133 212 L74 242Z','#4b6034',ink,5)
+fill('M39 194 Q193 66 367 159 Q195 127 39 194Z','#85905b')
+edge('M55 199 Q210 128 370 161','#152423',5)
+edge('M83 166 Q238 87 365 157','#b2bc83',3)
const masked=robe.replaceAll("#621d32","#54253a")+path("M163 67 Q187 43 230 60 L237 101 L217 126 L184 117Z","#ab988e")+edge("M170 85 L187 87 M208 89 L226 79 M180 101 L218 107",ink,8)
const hooded=robe.replaceAll("#621d32","#712332")+path("M151 97 L129 64 L162 23 L204 12 L246 35 L258 89 L229 73 L207 55 L170 69Z","#682236",ink,8)+edge("M168 104 L222 115",ink,7)
// Folded sheets in shoulder space, y up. The two groups share an elbow
// at (146, 174). The free corners show the dark underside of the paper.
function fan(tip) {
 const colors=['#535476','#72799c','#8e9abb','#b0bdd7','#d4dbea','#e2e5ef','#fff5eb']
 function sheet(x,y,u,v,width,tone,j) {
  const angle=Math.atan2(v-y,u-x)*180/Math.PI
  const len=Math.hypot(u-x,v-y)
  const skew=16+14*Math.sin(j*4.7), fold=26+12*Math.cos(1.36*j)
  const bright=colors[tone+1],shade=colors[tone-1]
  const silhouette='M0 -9 L49 -16 L'+(100-skew)+' -20 L100 13 L48 19 L0 12Z'
  return g('translate('+x+' '+y+') rotate('+angle+') scale('+len/100+' '+width/38+')',
   path(silhouette,colors[tone],'#24223f',1.25)
   +fill('M1 -8 L49 -17 L'+(99-skew)+' -19 L'+fold+' 2 L45 18 L1 11Z',shade)
   +fill('M'+fold+' 2 L99 13 L48 18 L5 12Z',bright)
   +fill('M1 -8 L'+fold+' 2 L47 18 L4 11Z',colors[Math.max(0,tone-2)])
   +edge('M'+fold+' 2 L'+(99-skew)+' -19',colors[tone],.74)
   +edge('M47 18 L100 13 L'+(100-skew)+' -20',j%3?'#fff2ef':'#ffb2af',1.13)
   +(j%3?'':path('M100 13 L87 14 L94 4Z',shade,'#585873',.6)))
 }
 const primaries=[
  [155,160,342,237,43],[172,184,404,287,45],[169,194,385,311,49],
  [175,208,394,355,44],[174,215,377,368,48],[171,225,368,409,40],
  [160,235,338,438,45],[153,238,309,478,42],[150,234,262,478,41],
  [137,206,222,422,36],[126,191,176,362,33],[108,171,142,327,32]]
 const secondaries=[
  [31,-6,185,28,38],[40,9,203,57,39],[51,33,257,87,41],
  [72,56,266,126,52],[79,74,316,159,47],[83,98,346,203,47],
  [91,118,306,224,55],[106,141,281,263,51],[90,131,231,286,46],
  [66,108,185,275,40],[47,101,132,241,41],[31,64,91,186,37]]
 const rays=tip?primaries:secondaries
 let result=''
 for (let row=0;row<3;row++) {
  rays.forEach(([x,y,u,v,w],i)=>{
   const phase=i*2.37+row*1.73
   const span=[1,.69,.41][row]+.052*Math.sin(phase)
   const dx=row*7*Math.cos(phase),dy=row*6*Math.sin(phase)
   const tone=Math.max(1,Math.min(5,Math.round((tip?4:2.7)+.98*Math.sin(phase)+.095*i-row*.45)))
   result+=sheet(x+dx,y+dy,x+(u-x)*span-dy,y+(v-y)*span+dx,w*(1-row*.12),tone,i+row)
  })
 }
 return g(tip?'translate(-70 545) scale(1 -1)':'translate(11 343) scale(1 -1)',result)
}
const list=[broken,red,yellow,blue,'','',robe,sleeve,bird,wing,shark,leaf,masked,hooded,fan(false),fan(true)]
const svg='<svg xmlns="http://www.w3.org/2000/svg" width="2048" height="2048" viewBox="0 0 1600 1600" stroke-linecap="round" stroke-linejoin="round">'+list.map((v,i)=>g('translate('+400*(i%4)+' '+400*Math.floor(i/4)+')',v)).join('')+'</svg>'
fs.writeFileSync('live/Assets/Art.png',new Resvg(svg).render().asPng())
