// Right profile, in 400 x 200 drawing units. The neck pivots at (42,102).
// Build from Desktop with the same local resvg install as Corvid.cjs.
const fs=require('fs')
const {Resvg}=require('@resvg/resvg-js')
const ink='#0b0b1a'
const path=(d,f,s='none',w=1)=>'<path d="'+d+'" fill="'+f+'" stroke="'+s+'" stroke-width="'+w+'"/>'
const pen=(d,s=ink,w=3)=>path(d,'none',s,w)
const grad=(id,colors)=>'<linearGradient id="'+id+'" x1="0%" x2="8%" y1="0%" y2="100%">'+colors.split(' ').map((c,i,a)=>'<stop offset="'+i/(a.length-1)+'" stop-color="#'+c+'"/>').join('')+'</linearGradient>'
const defs=grad('porcelain','ffdfcc eee7e6 babbd0 797aa0 505175')+grad('jaw','e0d6da a5a7c3 4b4b6b')+grad('gold','b5350b ff910e fff0a0')
const silhouette='M13 65 C57 55 74 31 123 24 Q176 14 213 29 Q246 30 269 52 L321 66 Q352 68 373 85 Q390 96 381 113 L373 123 Q365 150 339 158 Q287 170 214 166 Q139 174 99 158 Q71 145 26 144'
let art=path(silhouette,'url(#porcelain)',ink,8)
+path('M20 111 Q62 137 92 123 L143 111 L196 153 L275 163 L159 171 L102 157 L58 144 L23 142Z','#656589')
+path('M38 68 Q119 17 198 33 L179 42 L216 41 L166 57 L142 52 L85 73 L111 55Z','#f7f1eb')
+path('M85 119 Q123 95 149 71 L178 70 L197 55 L251 57 L277 85 L338 82 L322 105 L211 118 L145 126Z','#777895')
+path('M107 116 C154 135 236 163 351 128 L373 119 Q375 151 336 158 Q248 174 148 157Z','url(#jaw)',ink,5)
+path('M122 117 Q175 131 207 127 Q285 137 376 109 L370 130 Q286 161 216 143 Q163 137 122 117Z','#330f26',ink,5)
+path('M204 140 Q292 149 354 131 Q312 155 204 140','#a63550')
+path('M294 122 Q301 137 291 150 Q307 144 314 119Z','#fff8e4',ink,3.5)
+path('M129 117 L173 93 Q213 101 259 94 L289 82 L342 79 Q369 72 382 99 L380 111 Q321 132 251 131 Q195 135 129 117Z','url(#porcelain)',ink,4)
+path('M161 116 Q195 120 207 111 L239 112 L253 106 L308 102 Q342 106 371 96 L377 105 Q241 141 161 116Z','#e7e1e6')
+pen('M163 111 L177 109 L188 126 M204 110 L215 114 L219 130 M238 111 L250 114 L252 130 M272 105 L281 110 L282 128 M307 103 L313 106 L314 123 M339 99 L346 103 L346 116 M365 94 L370 100 L369 113','#35324c',3)
+pen('M214 146 L214 154 M239 149 L244 158 M274 150 L276 159 M303 146 L309 155 M330 142 L338 150','#454363',2.5)
+path('M310 84 L327 75 L351 79 L342 95 L321 99Z','#cbc5d3')
+path('M319 92 Q332 76 344 83 Q340 93 319 92Z',ink)
+pen('M319 83 Q330 72 347 80','#fff1e5',3)
+path('M119 118 L183 80 Q191 60 201 55 L263 64 L283 88 L249 105 L220 107 L197 98 L173 101Z','#242032')
+path('M158 106 Q199 91 217 92 L205 104 L165 110 L132 119Z','#504968')
+path('M198 64 Q229 50 269 78 Q261 108 223 100 Q203 96 198 64Z',ink)
+path('M210 66 Q243 61 262 79 Q253 98 230 95 Q211 94 210 66Z','url(#gold)')
+path('M238 66 Q247 77 238 96 Q231 83 238 66Z','#190a19')
+path('M203 72 Q225 64 265 83 L255 72 L209 59Z','#5c151b')
+'<circle cx="225" cy="76" r="4.8" fill="#fffbe2"/><circle cx="249" cy="85" r="2.4" fill="#fffcd8"/>'
+path('M150 58 Q178 41 209 45 L241 49 L277 81 Q244 62 214 64 L184 77 L194 63Z','#b6b3c7')
+path('M165 53 L201 36 Q235 37 250 55 L276 79 L243 62 L209 52Z','#fff4eb')
+path('M153 63 L200 54 Q237 53 282 84 L277 87 Q228 61 203 68 L170 84 L189 66Z',ink)
+pen('M151 48 L165 36 L194 30 M247 43 L267 64 L277 65 L291 79 L301 72 M271 54 L289 61 M144 70 L116 90 L113 101 M96 89 L91 103 L78 112 M143 132 L156 140 L169 139 M180 142 L194 147 L195 153','#4d4b69',3)
+pen('M79 55 Q126 11 207 31 L232 36 M262 52 L328 70 Q369 74 382 99','#fa6b56',6)
+pen('M98 43 Q146 19 202 32 M277 59 L319 69 M343 73 L367 82','#fff1cf',3.5)
+pen('M92 148 Q144 172 211 164 M352 151 L365 141','#b85a68',3)
for(let i=0;i<3;i++)for(let j=0;j<3-i;j++){
 const x=44+j*23+i*12,y=74+i*21
 art+=path('M'+x+' '+y+' l20 -7 l8 10 l-19 8Z',i===2?'#8b89a4':'#c4c3d5')+pen('M'+x+' '+y+' l8 11 l18 -6','#575573',2.3)
}
const svg='<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="600" viewBox="0 0 400 200" stroke-linecap="round" stroke-linejoin="round"><defs>'+defs+'</defs>'+art+'</svg>'
fs.writeFileSync('live/Assets/Serpent.png',new Resvg(svg).render().asPng())
