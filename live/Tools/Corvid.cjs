// Source artwork for the six independently animated crow layers.
// From Desktop: npm ci && node live/Tools/Corvid.cjs
const {Resvg}=require('@resvg/resvg-js')
const fs=require('fs')
const black='#060815'
const path=(d,f='none',s='none',w=1)=>'<path d="'+d+'" fill="'+f+'" stroke="'+s+'" stroke-width="'+w+'"/>'
const edge=(d,s,w=1.6)=>path(d,'none',s,w)
const fill=(d,f)=>path(d,f,black,3.1)
const group=(t,v)=>'<g transform="'+t+'">'+v+'</g>'
const repeat=(n,fn)=>Array.from({length:n},(_,i)=>fn(i)).join('')
const gradient=(id,colors)=>'<linearGradient id="'+id+'" x1="22%" y1="0%" x2="58%" y2="95%">'+colors.map((c,i)=>'<stop offset="'+i/(colors.length-1)+'" stop-color="#'+c+'"/>').join('')+'</linearGradient>'
const defs=gradient('body',['323a58','15192f','0a0d1b','090910'])+gradient('ink',['556782','232c48','171b30','090b18'])+gradient('flint',['695470','302b45','1b1b2e','0b0c1a'])+gradient('steel',['8493ad','394660','18192a','0c0e18'])+gradient('wing',['474f70','262d46','111324','090b15'])
const ink='url(#ink)',body='url(#body)',metal='url(#steel)',wing='url(#wing)',flint='url(#flint)'
const claws=group('translate(181 295)',foot(-1))+group('translate(217 306)',foot(1))
function foot(side){
 return fill('M-12 -72 L8 -73 Q4 -58 -6 -38 L4 -7 Q12 -6 20 -4 Q28 -2 28 9 L23 3 L14 2 Q19 8 15 14 L11 6 L2 1 L-7 2 L-14 8 L-13 3 L-8 -2 L-3 -7 L-15 -39Z',metal)
 +edge('M-11 -37 L1 -4 L14 -2 L21 0 M2 -4 L11 2 L14 7','#796274',2)
 +edge('M-11 -25 l6 -2 M-9 -19 l6 -2 M-6 -13 l5 -2 M-4 -8 l6 -3',black,1.7)
}
// Three large shadow masses. No metallic gradient or repetitive scales on the bird.
const down='#252633', slate='#363846', shade='#11121d', dark='#191a26', wash='#494c60'
const tail=fill('M167 202 Q102 233 22 271 L26 283 L37 285 L34 289 L43 297 L57 294 L54 298 L62 304 L82 297 L89 298 Q147 268 190 229Z',dark)
 +path('M26 274 L140 222 L57 268 L78 258 L30 283Z',slate)
 +path('M44 286 L145 238 L55 289 L78 281 L58 296 L123 255 L70 293 L172 231Z',shade)
 +edge('M32 285 L107 249 M56 296 L129 256',black,1.65)
const torso=fill('M102 230 Q135 177 167 144 L160 145 L193 120 L222 89 L279 111 L283 143 L289 150 L283 148 Q292 173 282 193 L282 187 Q272 220 237 237 L234 249 L228 245 L218 258 L206 251 L193 258 L184 251 L171 254 L162 246 L141 249 L144 244 L104 249Z',down)
 +path('M142 231 L250 158 L274 160 L265 189 L278 177 Q267 222 226 231 L238 220 L196 234 L203 225 L167 242Z',dark)
 +path('M147 235 Q221 238 264 218 L238 237 L234 248 L229 245 L218 257 L205 249 L194 255 L180 249 L163 251Z',shade)
 +edge('M284 175 Q280 215 240 234','#8b4852',1.9)
 +edge('M275 193 L269 207 M263 210 l-6 8 M246 225 l8 -5 M245 216 l-3 4','#4c4052',1.3)
const head=fill('M158 147 Q183 126 192 101 L185 107 Q198 79 220 69 L210 70 Q233 54 259 59 Q282 60 296 77 L310 86 L316 110 L297 119 L313 142 L302 136 L309 153 L291 145 L294 160 L281 152 L284 177 L272 166 L269 186 L254 172 L246 185 L236 171 L228 180 L225 166 L206 172 L208 156 L179 165 L188 151Z',down)
 +path('M189 131 L202 106 L193 112 L212 83 L205 86 Q245 48 283 75 L265 70 L270 74 Q239 66 216 93 L228 87Z',slate)
 +path('M175 145 L208 119 L199 136 L240 110 L223 128 L253 115 L231 144 L253 132 L244 153 L265 132 L268 154 L280 137 L278 163 L270 158 L268 180 L253 164 L246 181 L238 167 L226 177 L226 162 L206 171 L208 153Z',dark)
 +path('M240 102 Q259 90 281 89 L295 93 L285 104 Q276 118 252 114 L257 110 L244 111 L251 106Z',shade)
 +path('M243 97 Q270 80 293 92 L278 89 L250 97Z',slate)
 +path('M254 103 Q269 94 287 94 Q281 113 262 110Z','#0b0b13')
 +'<circle cx="271" cy="102.5" r="8.9" fill="#b32032" stroke="#060710" stroke-width="1.8"/><circle cx="271" cy="102.5" r="6.7" fill="#f03639"/>'
 +repeat(4,i=>group('rotate('+90*i+' 271 102.5)',path('M271 102.5 Q271 96 278 95 L274 99 L274 104Z','#150d1b')))
 +'<circle cx="271" cy="102.5" r="1.7" fill="#f85b4d"/><circle cx="267.7" cy="99.7" r="1.5" fill="#ffe7ce"/>'
 +path('M241 103 L283 91 L292 92 L269 96Z',black)
 +fill('M289 84 C317 86 362 94 378 132 Q346 127 313 132 L289 125 L295 117 L285 118 L296 110 L287 110 L296 100 L290 98 L298 93Z','#363540')
 +path('M294 117 Q324 105 372 128 Q342 125 314 130 L292 125 L302 118Z','#191824')
 +path('M293 118 Q332 104 376 131 Q329 113 294 121Z',black)
 +path('M300 88 Q350 96 369 119 L338 103 L311 98Z','#535261')
 +path('M302 102 Q309 97 318 101 L310 103Z',black)
 +edge('M220 69 Q257 49 291 73 M306 87 Q350 93 370 119','#b76470',2.2)
 +edge('M226 67 L244 62 M257 61 L268 63','#f3b0a9',1.25)
 +edge('M214 97 l10 -8 M212 106 l13 -12 M225 105 l7 -5 M242 121 l8 -3 M278 121 l4 -4 M280 125 l3 -3 M289 130 l9 11 M295 136 l5 6','#10121c',1.3)
 +path('M197 111 L201 100 L230 75 L212 94 L220 91Z',wash)
const folded=fill('M198 140 Q240 145 231 179 Q227 201 195 216 L200 215 L158 233 L163 234 L116 250 L121 251 L55 268 L67 258 L48 261 L92 224 L111 213 Q141 150 198 140Z',dark)
 +path('M56 259 Q106 229 128 205 L187 202 L123 228 L142 225 L80 251 L97 240Z',slate)
 +path('M120 202 Q167 125 219 149 Q236 164 215 188 L222 186 L209 196 L211 188 L195 201 L199 192 L184 202 L182 196 L166 206 L170 198 L146 209 L153 201 L120 215Z',down)
 +path('M138 188 Q175 132 214 148 L194 148 L205 151 L174 159 L180 152 L156 171 L166 168Z',slate)
 +edge('M124 208 Q162 143 199 142 L216 146','#9f5667',2.15)
 +edge('M68 257 L143 218 M102 243 L169 214 M115 242 L188 214 M132 237 L172 224 M156 193 L144 202 L156 198 M196 174 L184 186 M173 182 l-9 7 M180 181 l-8 9 M209 191 l-9 9','#0d0e18',1.8)
// The raised wing extends up from its shoulder. Long primaries fan out
// from the wrist, short coverts overlap them on the downstroke.
const spread=group('translate(276 304)',
 repeat(12,i=>group('rotate('+(-73+i*7.9)+')',fill('M-23 -15 Q-50 -115 -20 -'+(152+Math.round(88*Math.sin(i*.218)))+' L-14 -'+(138+Math.round(88*Math.sin(i*.218)))+' Q-9 -141 8 -70 L12 -13Z',i%3?down:dark)
 +edge('M-6 -57 Q-30 -120 -20 -'+(140+Math.round(83*Math.sin(i*.218))),'#161723',2)))
 +fill('M-26 27 Q-96 -11 -134 -90 L-115 -83 L-135 -115 L-106 -107 L-122 -136 L-90 -125 L-88 -156 L-66 -145 L-53 -175 L-42 -158 L-25 -189 L-12 -166 L11 -186 L20 -157 L50 -168 L48 -131 Q31 -96 33 -56 Q40 -1 18 25Z',down)
 +repeat(9,i=>group('rotate('+(-53+9*i)+')',fill('M-15 -24 Q-35 -56 -27 -128 Q-22 -151 -19 -144 Q7 -101 8 -41Z',i%2?dark:down)
 +edge('M-9 -61 L-19 -125','#11121c',1.9)))
 +path('M-38 8 Q-72 -2 -98 -57 L-76 -45 L-91 -71 L-68 -62 L-75 -88 L-53 -76 L-55 -110 L-30 -87 L-27 -117 L-9 -99 L10 -121 L28 -97 L25 -38 L18 9Z',slate)
 +edge('M20 5 Q41 -36 29 -85 L48 -131 L50 -167','#c36a79',2.6))
let layers=[claws,tail,torso,head,folded,spread]
let svg='<svg xmlns="http://www.w3.org/2000/svg" width="3072" height="2048" viewBox="0 0 1200 800" stroke-linecap="round" stroke-linejoin="round"><defs>'+defs+'</defs>'+layers.map((l,i)=>group('translate('+400*(i%3)+' '+400*Math.floor(i/3)+')',l)).join('')+'</svg>'
fs.writeFileSync('live/Assets/Corvid.png',new Resvg(svg).render().asPng())
