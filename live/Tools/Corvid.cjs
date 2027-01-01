// Run from the repository root. Preserve native resolution and transparent
// gutters for the mip chain. Atlas coordinates are shared with Corvid.metal.
const {Resvg} = require('@resvg/resvg-js')
const fs = require('fs')
function cel(name,x,y,width,height) {
  const png=fs.readFileSync(__dirname+'/'+name+'.png').toString('base64')
  return `<image x="${x}" y="${y}" width="${width}" height="${height}" xlink:href="data:image/png;base64,${png}"/>`
}
const svg='<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="2840" height="1280">'+
  cel('CrowFlight',16,13,1254,1254)+cel('CrowPerch',1288,128,1536,1024)+'</svg>'
fs.writeFileSync('live/Assets/Corvid.png',new Resvg(svg).render().asPng())
