const $ = selector => document.querySelector(selector)
const groups = {
  Weapons: ['Sniper','Beacon loaded','Beacon scope','Beacon','Shotgun','Rocket launcher','Minigun','Grapple','Katana','Revolver','Fan fire','Coin active','Coin reload'],
  Pilots: ['Hacker','Operator','Rogue','Glide'],
  Arenas: ['Overcharge','Vertigo','Freefall','Velocity','Rift','Reactor','Undertow','Avalanche','Orbit','Neon District','Underpass'],
  Menus: ['Home','Practice','School','Coin wall bounce','Reel in','Combat courses','Swing City','HUD','Lobby','Teams','Pause','Classes','Pilot','Graphics','Audio','Comfort'],
  Surfaces: [],
}
const suffixes = {Color:'Base color',NormalGL:'Normal',Roughness:'Roughness'}
for (const material of ['Concrete023','Fabric036','Ground037','Metal009','Rock030']) {
  for (const suffix of Object.keys(suffixes)) {
    if (suffix==='Color' && /Metal|Fabric/.test(material)) continue
    if (suffix==='Roughness' && /Ground|Rock/.test(material)) continue
    groups.Surfaces.push(material+' • '+suffix)
  }
}
const slug = label => label.toLowerCase().replaceAll(' ','-')
const notes = {
  Weapons:'The gold revolver sights mark a live coin. Each hit returns a round. After fan fire, the left hand slides one round per hit into the closed cylinder.',
  Menus:'Try Coin wall bounce in Rogue or Reel in under Tools and impact. Swing City uses the same 4 m minimum line length.',
  Surfaces:'1K material maps from ambientCG, released under CC0.',
  Arenas:'Ten map previews and a lighting study inside the underpass.'
}
const viewer = $('dialog')
const [closeButton,prev,next] = viewer.querySelectorAll('button')
let current, gallery
function show(index) {
  current=(index+gallery.length)%gallery.length
  const img=gallery[current]
  $('dialog img').src=img.src
  $('dialog img').alt=$('dialog strong').textContent=img.alt
  $('dialog a').href=img.src
  $('dialog span').textContent=(current+1)+' / '+gallery.length
  if (!viewer.open) viewer.showModal()
}
prev.onclick=()=>show(current-1)
next.onclick=()=>show(current+1)
closeButton.onclick=()=>viewer.close()
viewer.onclick=e=>{if(e.target===viewer || e.target.tagName==='IMG') viewer.close()}
viewer.onkeydown=e=>{
  if (e.key==='ArrowRight') next.click()
  if (e.key==='ArrowLeft') prev.click()
}
for (const name of ['Overview','Sound',...Object.keys(groups)]) {
  const link=document.createElement('a')
  link.href='#'+slug(name)
  link.textContent=name
  $('nav').append(link)
  if (!groups[name]) continue
  const section=document.createElement('section')
  section.className=slug(name)
  section.innerHTML='<h2>'+name+' <small>'+String(groups[name].length).padStart(2,'0')+'</small></h2>'
    +(notes[name]?'<p>'+notes[name]+'</p>':'')+'<div class="grid"></div>'
  $('#collections').append(section)
  groups[name].forEach((label,i)=>{
    let src='captures/'+slug(label)+'.png'
    if(name==='Arenas' && i<10) src='../../game/previews/'+i+'.jpg'
    if(name==='Surfaces'){
      const [material,channel]=label.split(' • ')
      src='../../game/surfaces/'+material+'_1K-JPG_'+channel+'.jpg'
      label=material+' / '+suffixes[channel]
    }
    const card=document.createElement('button')
    card.innerHTML='<img loading="lazy" alt="'+label+'" src="'+src+'"><span>'+label+'</span>'
    card.onclick=()=>{gallery=section.querySelectorAll('img');show(i)}
    section.lastElementChild.append(card)
  })
}
function navigate(){
  const active=[...document.querySelectorAll('nav a')].find(a=>a.hash===location.hash)||$('nav a')
  for(const a of document.querySelectorAll('nav a')) a.setAttribute('aria-current',a===active?'page':'false')
  const tab=active.hash.slice(1)
  $('#intro').hidden=tab!=='overview'
  $('#sound').hidden=tab!=='sound'
  for(const section of document.querySelectorAll('#collections section')) section.hidden=tab!=='overview' && section.className!==tab
  if(viewer.open) viewer.close()
  if(tab!=='sound') $('audio').pause()
  window.scrollTo(0,0)
}
window.onhashchange=navigate
navigate()

const player=$('audio')
const names={accept:'Menu click',back:'Menu back',pulse:'Boost'}
const keys=Object.keys(waves)
let selected, sequence=-1
function playNext(){
  if(++sequence===keys.length){
    if(!$('#loop').checked){sequence=-1;return}
    sequence=0
  }
  const key=keys[sequence]
  play(key,(sequence+1)+' / '+keys.length+' · '+title(key),$('#full'))
}
function title(key){return names[key] || key[0].toUpperCase()+key.slice(1)}
function play(key,label,button) {
  player.loop=sequence<0 && $('#loop').checked
  if(selected) selected.classList.remove('active')
  selected=button
  $('#now').textContent=label
  $('#wav').href=player.src='audio/'+key+'.wav'
  player.play().catch(err=>{if(err.name!=='AbortError') $('#now').textContent='Playback unavailable'})
}
player.onplaying=()=>selected?.classList.add('active')
player.onpause=()=>selected?.classList.remove('active')
$('#full').onclick=()=>{sequence=-1;playNext()}
player.onended=()=>{if(sequence>=0)playNext()}
$('#loop').onchange=e=>player.loop=sequence<0 && e.target.checked
for(const [key,{peaks,seconds}] of Object.entries(waves)){
  const label=title(key)
  const item=document.createElement('button')
  const max=Math.max(...peaks)
  item.innerHTML='<span>▶ &nbsp; '+label+'</span><small>'+seconds.toFixed(2)+' s</small><div aria-hidden="true">'+
    peaks.map(v=>'<i style="height:'+Math.max(4,100*v/max)+'%"></i>').join('')+'</div>'
  item.onclick=()=>{sequence=-1;play(key,label,item)}
  $('#clips').append(item)
}
