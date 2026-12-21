// The survey stores positions in Godot metres with Y up. The plan looks north.
const maps = [
 ["overcharge","Overcharge","Flight test grounds","#ffc650","Follow the wind tunnels beneath the salt flats. Ride the launch sled or climb the service tower beside the orange rocket.","Walk around the bearings to the centre. Look for the low passages beneath the bright apron.","Follow the twin intakes beneath the runway."],
 ["vertigo","Vertigo","Cliffside opera","#ffa589","Step backstage at the opera and take the tram below the hotel. Cross the luthiers’ quarter to climb the giant organ.","Descend the seating tiers or step into the backstage spaces. The tram gives a sheltered return below the plaza.","Drop from the summit past the high crossing and look below the hotel for the turn."],
 ["freefall","Freefall","Hanging forest","#90e69b","Follow the mill stream through the falls to the baths. The potters’ stair leads to a porcelain teapot above the clouds.","Walk the fern shelves beneath the water. The mill wheel announces the west side and bamboo frames the east.","Drop past the falls into the crown and bank around the bell island."],
 ["velocity","Velocity","Freight yard","#ffcf65","Explore the postal train and its inspection pit. Ride the rack railway or head for the theatre and the raised drawbridge.","Take the short way past the central turntable or follow the gangway between carriages.","Hold the straight approach between the cranes and turn wide around the tracks."],
 ["rift","Rift","River canyon","#ef9964","Follow the river through the sandstone arch. The old mine hides a vault and apricot markets climb the canyon wall.","The riverbed gives a low approach. Look for a route carved into the red cliffs.","Duck under the weathered railway and sweep around the sandstone cliffs."],
 ["reactor","Reactor","Containment works","#6bddf5","Find the side tunnels beneath the containment drum. Climb past the roof to the lightning collector.","Take a side slope to the pump floor. The amber work lights lead up the spiral to the inspection lip.","Fly the crane bend and bank past the turbine for the final turn."],
 ["undertow","Undertow","Tidal harbour","#56c4d9","Go below deck on the stranded ship. Follow the fish road to a storm station tethering an enormous manta kite.","Use the sheltered ship spaces and slipways to approach the waterfront.","Race low along the hull before banking back toward the lighthouse."],
 ["avalanche","Avalanche","Glacial valley","#bddff8","Walk the blue gallery through the glacier. Follow the mountain mail service up to the courier balloon.","Follow the sheltered path through ice, then use the tree line for cover on the way out.","Fly the blue gallery and arc back across the frozen tarn."],
 ["orbit","Orbit","Orbital shipyard","#bda0ff","Walk the Moth from bridge to engine room. Orbit an orchard, a rescue hangar and a listening station shaped like a whale.","Cross the inhabited ship and inspect the maintenance spaces beyond the pressure doors.","Skim the keel of the Moth after passing through the alignment rings."],
 ["neon-district","Neon District","After-hours market","#ff83cb","Duck into the night market and the cinema. Follow the canal lights or climb past the bell pavilion to the moon observatory.","Look behind the public shopfronts. Delivery passages link the service entrances.","Follow the cinema signs over Lantern Square and turn back toward the market."]
]
const $ = id => document.getElementById(id)
const two = i => String(i).padStart(2,"0")
const safe = value => String(value).replaceAll("&","&amp;").replaceAll("<","&lt;").replaceAll(">","&gt;")
const art = slug => "../../../../concepts/round-2/maps/"+slug+"/study-01.png"
const photo = slug => "../../../../game/previews/"+slug+".jpg"
const sheets = new Map()
const clamp = (n,lo,hi) => Math.min(hi,Math.max(n,lo))
const swatch = ["#58e0ff","#ff796f","#ffc449","#caff74"]
const pins = [["V",0,12,96],["E",0,12,-96],["H",0,0,0]]
const nav = document.querySelector("nav")
nav.innerHTML = [["all","All ten"],...maps].map(([id,name])=>'<a href="#'+id+'">'+name+'</a>').join("")
let active=-1,selected=-1,trail=0,drag=null,frame=0
let view={x:0,z:0,zoom:1}
const course = (data,index) => index===0 ? data.gates : data.alternatives[index-1]
function register(data){
  sheets.set(data.id,data)
  const n=maps.findIndex(row=>row[0]===data.id)
  data.index=n
  data.title=maps[n][1]
  data.colour=maps[n][3]
  const marks=[...data.gates,...data.alternatives.flat(),...data.stops.map(s=>s.slice(1)),...data.channels,...data.walks.flat()]
  const bounds = i => [Math.min(-130,...marks.map(p=>p[i]))-32,Math.max(130,...marks.map(p=>p[i]))+32]
  data.bounds=[bounds(0),bounds(2)]
  data.lo=Math.floor(Math.min(-5,...marks.map(p=>p[1]))-8)
  data.hi=Math.ceil(Math.max(30,...marks.map(p=>p[1]))+36)
  data.shapes.sort((a,b)=>a[4]+a[7]/2-b[4]-b[7]/2)
  data.inks=data.paints.map(p=>{
    const col=p.split(/[@!]/)[0].slice(0,6)
    return [0,2,4].map(i=>parseInt(col.substring(i,i+2),16))
  })
  const card=$("card"+n)
  paint(card,data,fit(data),{race:true,mini:true})
  if(active===n) openSheet()
  if(sheets.size===maps.length && !$("directory").hidden) listFlights()
}
function fit(d){
  const [[x1,x2],[z1,z2]]=d.bounds
  return {x:(x1+x2)/2,z:(z1+z2)/2,zoom:1}
}
function axes(canvas,d,v){
  const [[x1,x2],[z1,z2]]=d.bounds
  const w=canvas.width,h=canvas.height
  const scale=Math.min(w/(x2-x1),h/(z2-z1))*v.zoom
  return [scale,w/2-v.x*scale,h/2-v.z*scale]
}

// Project a top face with Godot's YXZ rotation order. End-on cylinders
// are round in plan. Long tubes project to capsules between their end caps.
function paint(canvas,d,v,opt){
  const ctx=canvas.getContext("2d")
  const w=canvas.width,h=canvas.height
  const [k,ox,oz]=axes(canvas,d,v)
  const u=opt.mini ? w/490 : w/(opt.paper ? 1040 : Math.max(510,canvas.clientWidth))
  const px=x=>ox+x*k, pz=z=>oz+z*k
  const cut=opt.cut ?? Infinity
  const dark="#111320",green=swatch[3]
  const begin=()=>ctx.beginPath(),circle=(x,y,r)=>{begin();ctx.arc(x,y,r,0,Math.PI*2)}
  ctx.fillStyle=dark
  ctx.fillRect(0,0,w,h)
  ctx.lineWidth=u
  ctx.strokeStyle="#242737"
  const grid=k/u<6 ? 25 : k/u<20 ? 5 : 1
  for(let x=ox%(grid*k);x<w;x+=grid*k){begin();ctx.moveTo(x,0);ctx.lineTo(x,h);ctx.stroke()}
  for(let z=oz%(grid*k);z<h;z+=grid*k){begin();ctx.moveTo(0,z);ctx.lineTo(w,z);ctx.stroke()}
  const rad=Math.PI/180
  for(const row of d.shapes){
    const [material,kind,solid,x,y,z,sx,sy,sz,rx=0,ry=0,rz=0]=row
    const cx=px(x),cy=pz(z),span=Math.max(sx,sy,sz)*k
    if(span<.74*u||cx< -span||cx>w+span||cy< -span||cy>h+span)continue
    if(sx>880&&sz>880)continue
    const ax=Math.cos(rx*rad),bx=Math.sin(rx*rad),ay=Math.cos(ry*rad),by=Math.sin(ry*rad),az=Math.cos(rz*rad),bz=Math.sin(rz*rad)
    const depth=(Math.abs(ax*bz)*sx+Math.abs(ax*az)*sy+Math.abs(bx)*sz)/2
    if(y-depth>cut || (Number.isFinite(cut)&&y+depth<cut-(d.id==="reactor" ? 40 : 24)))continue
    const rgb=d.inks[material]
    const light = clamp(.82+(y+depth-(Number.isFinite(cut)?cut:0))*.0025,.36,1.19)
    ctx.fillStyle="rgb("+rgb.map((n,i)=>Math.min(255,Math.round(n*light+[6,8,14][i]))).join(",")+")"
    ctx.strokeStyle=solid ? "#111525a0":"#24264252"
    ctx.lineWidth=Math.min(1.1*u,span*.07)
    if(kind===0){
      const a=(ay*az+by*bx*bz)*sx*k/2,b=(-by*az+ay*bx*bz)*sx*k/2
      const c=(by*bx*az-ay*bz)*sy*k/2,e=(by*bz+ay*bx*az)*sy*k/2
      const f=by*ax*sz*k/2,g=ay*ax*sz*k/2
      const t=Math.abs(a*g-b*f),side=Math.abs(c*g-e*f),end=Math.abs(a*e-b*c)
      let m=a,n=b,r=f,s=g
      if(side>t&&side>end){m=c;n=e}
      else if(end>t){r=c;s=e}
      begin();ctx.moveTo(cx-m-r,cy-n-s);ctx.lineTo(cx+m-r,cy+n-s);ctx.lineTo(cx+m+r,cy+n+s);ctx.lineTo(cx-m+r,cy-n+s);ctx.closePath()
    }else if(kind===1&&Math.abs(ax*az)<.93&&sy>sx){
      const a=(by*bx*az-ay*bz)*sy*k/2,b=(by*bz+ay*bx*az)*sy*k/2
      ctx.lineCap="round";ctx.strokeStyle=ctx.fillStyle;ctx.lineWidth=Math.max(.6,sx*k)
      begin();ctx.moveTo(cx-a,cy-b);ctx.lineTo(cx+a,cy+b);ctx.stroke();continue
    }else{
      begin();ctx.ellipse(cx,cy,Math.max(.3,sx*k*.5),Math.max(.3,sz*k*.5),-ry*rad,0,Math.PI*2)
    }
    ctx.fill()
    if(span>5*u)ctx.stroke()
  }
  const line=(route,ink,width,dash=[])=>{
    ctx.strokeStyle=ink;ctx.lineWidth=width*u;ctx.lineJoin="round";ctx.setLineDash(dash.map(m=>m*u))
    begin()
    for(const [x,,z] of route)ctx.lineTo(px(x),pz(z))
    ctx.stroke();ctx.setLineDash([])
  }
  function dot(x,z,s,ink,r=10){
    circle(px(x),pz(z),r*u);ctx.fillStyle=ink;ctx.fill()
    ctx.strokeStyle=dark;ctx.lineWidth=u*1.8;ctx.stroke()
    if(s!==""){
      ctx.fillStyle=dark;ctx.font="900 "+11*u+"px Arial";ctx.textAlign="center";ctx.textBaseline="middle";ctx.fillText(s,px(x),pz(z)+u*.6)
    }
  }
  if(opt.walk)for(const path of d.walks){
    line(path,"#101322ac",4);line(path,"#fff6de",2,[4,4])
  }
  if(opt.race){
    const gates=course(d,opt.trail||0)
    line(gates,"#121321aa",5);line(gates,green,2)
    gates.forEach(([x,,z],i)=>dot(x,z,opt.mini?"":i||"S",green,opt.mini?3.8:8.2))
  }
  if(opt.bases){
    circle(px(0),pz(0),24*k);ctx.strokeStyle=swatch[2];ctx.lineWidth=u*2;ctx.stroke()
    pins.forEach(([s,x,,z],i)=>dot(x,z,s,swatch[i],11))
    for(const [x,,z] of d.channels)dot(x,z,"↑",swatch[0])
  }
  if(opt.points)d.stops.forEach(([,x,,z],i)=>dot(x,z,i+1,i===selected?swatch[2]:"#fff6e3",10))
  if(!opt.mini){
    const length=k/u<3?50:k/u<13?10:2
    ctx.textAlign="left";ctx.textBaseline="alphabetic";ctx.font="bold "+12*u+"px Consolas,monospace"
    ctx.fillStyle="#10121ece";ctx.fillRect(9*u,h-47*u,length*k+30*u,39*u)
    ctx.fillStyle="#fff6df";ctx.fillText(length+" m",20*u,h-27*u)
    ctx.fillRect(20*u,h-21*u,length*k,3*u)
    ctx.fillStyle=dark;ctx.fillRect(w-45*u,10*u,34*u,43*u)
    ctx.fillStyle="#fff6df";ctx.fillText("N",w-32*u,46*u)
    begin();ctx.moveTo(w-28*u,14*u);ctx.lineTo(w-36*u,32*u);ctx.lineTo(w-28*u,28*u);ctx.lineTo(w-20*u,32*u);ctx.fill()
  }
}

function altitude(d,courseId=0){
  const gates=course(d,courseId),ys=gates.map(g=>g[1]),lo=Math.min(...ys)-8,hi=Math.max(...ys)+9
  let span=0
  const distances=gates.map((pt,i)=>{
    if(i)span+=Math.hypot(...pt.map((c,j)=>c-gates[i-1][j]))
    return span
  })
  const points=gates.map(([,y],i)=>[44+distances[i]/span*1112,129-(y-lo)/(hi-lo)*85])
  const line=points.map(a=>a.join(",")).join(" ")
  return '<svg viewBox="0 0 1200 166" role="img" aria-label="Race gate heights in metres"><text fill="'+d.colour+'" x="22" y="24" font-family="Consolas,monospace" font-size="14">GATE HEIGHTS  /  METRES</text><text x="1178" y="24" text-anchor="end" font-size="13" fill="#ccc9df">'+Math.round(span)+' m along gate centres</text><polygon fill="'+d.colour+'" opacity=".1" points="44,136 '+line+' 1156,136"/><polyline stroke="#caff74" stroke-width="2" fill="none" points="'+line+'"/>'+points.map(([x,y],i)=>'<g transform="translate('+x+',0)" text-anchor="middle"><path d="M0 '+y+'V136" stroke="#59596e"/><circle cy="'+y+'" r="4" fill="#caff74"/><text y="'+(y-10)+'" fill="#fff7de" font-size="14">'+Math.round(ys[i])+'</text><text y="155" fill="#cec8dc" font-size="13">'+(i||"Start")+'</text></g>').join("")+'</svg>'
}
function sync(){
  const d=sheets.get(maps[active]?.[0])
  if(!d)return
  const c=$("map")
  const cut=+$("cut").value
  c.width=Math.round(c.clientWidth*Math.min(2,window.devicePixelRatio||1));c.height=Math.round(c.clientHeight*Math.min(2,window.devicePixelRatio||1))
  $("metres").textContent=cut===d.hi?"All":cut+" m"
  paint(c,d,view,{cut:cut===d.hi?Infinity:cut,walk:$("walk").checked,bases:$("objectives").checked,race:$("race").checked,points:$("points").checked,trail})
}
function redraw(){
  cancelAnimationFrame(frame)
  frame=requestAnimationFrame(sync)
}
function centre(){
  const d=sheets.get(maps[active]?.[0])
  if(!d)return
  view=fit(d)
  selected=-1
  $("cut").value=d.hi
  for(const el of $("stops").children)el.classList.remove("active")
  redraw()
}
function inspect(i){
  const d=sheets.get(maps[active][0])
  const [,x,y,z]=d.stops[i]
  view={x,z,zoom:Math.max(7,Math.round((d.bounds[1][1]-d.bounds[1][0])/40))}
  selected=i
  $("cut").value=Math.ceil(y+2.1)
  $("points").checked=true
  $("race").checked=false
  $("walk").checked=false
  $("objectives").checked=false
  Array.from($("stops").children).forEach((node,index)=>node.classList.toggle("active",index===i))
  redraw()
}
const courseKey = name => name.toLowerCase().replace(/[^a-z0-9]+/g,"-").replace(/^-|-$/g,"")
function requestedCourse(d){
  const key=location.hash.split("/")[1]
  return Math.max(0,d.courses.findIndex(([name])=>courseKey(name)===key))
}
function route(i){
  const d=sheets.get(maps[active][0])
  trail=i
  const [name,rank,note]=d.courses[i]
  document.title=name+" · "+d.title+" · Ink atlas"
  $("edition").textContent=two(active+1)+"  /  "+maps[active][2].toUpperCase()+"  /  "+name.toUpperCase()
  $("air").textContent=rank+"   /   "+(course(d,i).length-1)+" gates. "+note
  if(selected!==-1)$("points").checked=false
  $("race").checked=true
  $("profile").innerHTML=altitude(d,i)
  Array.from($("courses").children).forEach((b,n)=>{
    b.classList.toggle("active",n===i)
    b.setAttribute("aria-pressed",String(n===i))
  })
  centre()
}
function openSheet(){
  const [id,title,,colour,about,ground]=maps[active]
  const d=sheets.get(id)
  if(!d)return
  $("title").textContent=title
  $("about").textContent=about
  $("ground").textContent=ground
  $("brief").href="worlds/"+id+".md"
  $("painting").href=art(id)
  $("vista").src=photo(id)
  $("vista").alt=title+" in Godot"
  $("rooms").innerHTML=rooms[id].map(i=>{
    const path="interiors/"+id+"-"+i+".jpg"
    const caption=safe(d.stops[i][0])
    return '<figure><a href="'+path+'"><img loading="lazy" alt="'+caption+'" src="'+path+'"></a><figcaption>'+caption+'<button data-spot="'+i+'">Show on plan</button></figcaption></figure>'
  }).join("")
  $("places").open=false
  $("discover").open=false
  $("stops").innerHTML=d.stops.map(([name,x,y],i)=>'<button data-stop="'+i+'">'+two(i+1)+' &nbsp;'+safe(name)+'<span>'+y+' m</span></button>').join("")
  $("clues").innerHTML=d.clues.map(([hint,answer],i)=>'<details><summary>'+two(i+1)+' &nbsp;'+safe(hint)+'</summary><p>'+safe(answer)+'</p></details>').join("")
  $("courses").innerHTML=d.courses.map(([label],i)=>'<button data-trail="'+i+'">'+safe(label)+'</button>').join("")
  $("cut").min=d.lo;$("cut").max=d.hi
  $("walk").checked=true;$("objectives").checked=true;$("points").checked=false
  document.documentElement.style.setProperty("--accent",colour)
  route(requestedCourse(d))
}
function show(){
  const page=location.hash.slice(1).split("/")[0]
  const previous=active
  active=maps.findIndex(row=>row[0]===page)
  if(active>=0 && active===previous){
    const d=sheets.get(page)
    if(d)route(requestedCourse(d))
    return
  }
  Array.from(nav.children).forEach((a,i)=>a.classList.toggle("active",active+1===i))
  $("index").hidden=active>=0
  $("reader").hidden=active<0
  if(active>=0){
    nav.children[active+1].scrollIntoView({block:"nearest",inline:"nearest"})
    openSheet()
  }else{
    const flights=page==="flights", plans=page==="plans"
    document.title=flights ? "Flight courses · Ink atlas" : "Ink · Arena atlas"
    $("collection").classList.toggle("plans",plans)
    $("collection").hidden=flights
    $("directory").hidden=!flights
    for(const [id,current] of [["photoBtn",!flights&&!plans],["planBtn",plans],["flightBtn",flights]]){
      $(id).classList.toggle("active",current)
      $(id).setAttribute("aria-pressed",current)
    }
    if(flights)listFlights()
    document.documentElement.style.setProperty("--accent","#ffc449")
  }
  window.scrollTo(0,0)
}
function zoom(factor,x,z){
  const canvas=$("map"),d=sheets.get(maps[active]?.[0])
  if(!d)return
  const before=axes(canvas,d,view)[0]
  view.zoom=clamp(view.zoom*factor,.5,64)
  const after=axes(canvas,d,view)[0]
  if(x!==undefined){
    view.x+=(x*canvas.width/canvas.clientWidth-canvas.width/2)*(1/before-1/after)
    view.z+=(z*canvas.height/canvas.clientHeight-canvas.height/2)*(1/before-1/after)
  }
  redraw()
}
$("rooms").onclick=e=>{
  const spot=e.target.closest("button")
  if(!spot)return
  inspect(Number(spot.dataset.spot))
  $("places").open=true
  $("map").scrollIntoView({block:"center"})
}
$("plus").onclick=()=>zoom(1.5)
$("minus").onclick=()=>zoom(1/1.5)
$("overview").onclick=()=>{centre();$("walk").checked=$("objectives").checked=$("race").checked=true;$("points").checked=false}
$("street").onclick=()=>{centre();$("cut").value=15;redraw()}
$("summit").onclick=()=>{
  const d=sheets.get(maps[active][0])
  const highest=d.stops.reduce((best,spot)=>spot[2]>best[2]?spot:best)
  inspect(d.stops.indexOf(highest))
  $("places").open=true
}
$("above").onclick=()=>{$("cut").value=$("cut").max;redraw()}
$("stops").onclick=e=>{const el=e.target.closest("button");if(el)inspect(+el.dataset.stop)}
$("courses").onclick=e=>{
  const i=e.target.dataset.trail
  if(i===undefined)return
  const d=sheets.get(maps[active][0])
  const link="#"+d.id+"/"+courseKey(d.courses[i][0])
  if(location.hash===link)route(+i)
  else location.hash=link
}
for(const input of document.querySelectorAll("input"))input.oninput=redraw
$("map").addEventListener("wheel",e=>{
  e.preventDefault()
  zoom(Math.exp(-.0018*e.deltaY),e.offsetX,e.offsetY)
},{passive:false})
$("map").onpointerdown=e=>{
  const d=sheets.get(maps[active][0])
  const k=axes($("map"),d,view)[0]
  drag={x:e.clientX,z:e.clientY,v:{...view},scale:$("map").width/($("map").clientWidth*k)}
  $("map").setPointerCapture(e.pointerId)
}
$("map").onpointermove=e=>{
  if(!drag)return
  view.x=drag.v.x+(drag.x-e.clientX)*drag.scale
  view.z=drag.v.z+(drag.z-e.clientY)*drag.scale
  redraw()
}
$("map").onlostpointercapture=()=>drag=null
window.onresize=redraw
window.onhashchange=show
window.onkeydown=e=>{
  if(e.ctrlKey||e.altKey||e.metaKey||["INPUT","SELECT"].includes(e.target.tagName))return
  const step=Number(e.key==="ArrowRight")-Number(e.key==="ArrowLeft")
  if(step)location.hash=maps[(Math.max(active,0)+step+maps.length)%maps.length][0]
  if(/^[0-9]$/.test(e.key)) location.hash=maps[(+e.key+9)%10][0]
  if(e.key==="Escape")location.hash="all"
}
function pages(){
  if($("paper").children.length===maps.length)return
  $("paper").replaceChildren()
  maps.forEach(([id,title,type,colour,about,ground,air],n)=>{
    const d=sheets.get(id)
    if(!d)return
    const printed=n===active ? trail : 0
    const page=document.createElement("article")
    page.style.setProperty("--accent",colour)
    page.innerHTML='<div class="intro"><div><small>INK &nbsp; / &nbsp; '+two(n+1)+' &nbsp; / &nbsp; '+type.toUpperCase()+'</small><h1>'+title+'</h1></div><p>'+about+'</p></div><div class="split"><canvas width="2400" height="1440"></canvas><aside class="guide"><img class="printPic" src="'+photo(id)+'" alt=""><small>ON THE GROUND</small><p>'+ground+'</p><small>TIME TRIALS &nbsp; / &nbsp; GATES</small><p class="trails">'+d.courses.map(([label],i)=>'<span'+(i===printed?' class="green"':'')+'>'+safe(label)+' &nbsp; '+(course(d,i).length-1)+'</span>').join("")+'</p><small>FIELD NOTES</small><p>'+d.stops.length+' surveyed locations<br>'+d.channels.length+' launch channels<br>'+d.clues.length+' hidden details</p></aside></div><div class="key">'+document.querySelector("#reader .key").innerHTML.replace(/<span>Drag.*$/,"")+'</div>'+altitude(d,printed)
    $("paper").append(page)
    // Flatten the plan once. A print driver otherwise has to keep over
    // 120,000 individual surfaces in the vector description of the PDF.
    const target=page.querySelector("canvas")
    const flat=document.createElement("canvas")
    flat.width=target.width;flat.height=target.height
    paint(flat,d,fit(d),{walk:true,race:true,bases:true,paper:true,trail:printed})
    const ctx=flat.getContext("2d")
    target.getContext("2d").putImageData(ctx.getImageData(0,0,flat.width,flat.height),0,0)
    flat.width=0
  })
}
window.onbeforeprint=pages
window.onafterprint=()=>$("paper").replaceChildren()
$("print").onclick=()=>{pages();window.print()}
maps.forEach(([slug,title,type,tint],n)=>{
  const a=document.createElement("a")
  a.className="card";a.href="#"+slug;a.style.setProperty("--t",tint)
  a.innerHTML='<img src="'+photo(slug)+'" alt=""><canvas id="card' +n+'" width="740" height="480"></canvas><div><small>'+two(n+1)+' &nbsp; / &nbsp; '+type.toUpperCase()+'</small><h2>'+title+'</h2></div>'
  $("collection").append(a)
  const script=document.createElement("script")
  script.src="worlds/"+slug+".js"
  document.body.append(script)
})
show()

function listFlights(){
  if(sheets.size!==maps.length)return
  const q=$("search").value.trim().toLowerCase(), rank=$("rank").value
  let count=0, gates=0
  $("flightList").innerHTML=maps.map(([id,title,type,tint])=>{
    const d=sheets.get(id)
    const rows=d.courses.map(([name,difficulty],i)=>{
      if(rank && rank!==difficulty)return ""
      if(!(title+" "+name).toLowerCase().includes(q))return ""
      const n=course(d,i).length-1
      count++
      gates+=n
      return '<a href="#'+id+'/'+courseKey(name)+'"><b>'+safe(name)+'</b><span>'+difficulty+'</span><span>'+n+' gates</span></a>'
    }).join("")
    if(!rows)return ""
    return '<section style="--t:'+tint+'"><div><img alt="" src="'+photo(id)+'"><h2>'+safe(title)+'</h2></div>'+rows+'</section>'
  }).join("")
  $("results").textContent=count ? count+(count===1?" course":" courses")+"  ·  "+gates+" gates" : "No matches. Try another arena or difficulty."
}
$("rank").onchange=listFlights
$("search").oninput=listFlights
$("photoBtn").onclick=()=>location.hash="all"
$("planBtn").onclick=()=>location.hash="plans"
$("flightBtn").onclick=()=>location.hash="flights"
