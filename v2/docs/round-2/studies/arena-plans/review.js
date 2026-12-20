const number = n => String(n).padStart(2,"0");
const signed = n => n < 0 ? "−"+(-n) : n > 0 ? "+"+n : "0";
const altitude = n => n > 195 ? "#fed486" : n > 50 ? "#84deda" : "#a8b6fd";
const range = p => [Math.min(...p.sites.map(s=>s[5])),Math.max(...p.sites.map(s=>s[6]))];
const nav = document.querySelector("nav");
const main = document.querySelector("main");

// Show the pieces that define the void around the buildings. The background
// strokes indicate terrain, water or equipment and carry no walkable surface.
function context(p) {
  const stroke=(curve,colour,width,dash="")=>`<path d="${curve}" stroke="${colour}" fill="none" stroke-width="${width}" stroke-dasharray="${dash||'none'}"/>`;
  const bank=(curve,colour,width)=>stroke(curve,colour,width)+stroke(curve,colour,width-18)+stroke(curve,colour,width-42);
  const water="#44b6dc31",rock="#fdb58428",snow="#bbddff28",yard="#90b4e528";
  switch(p.id){
    case "overcharge":
      return bank("M171 710L361 118",yard,112)+stroke("M171 710L361 118","#ccff4773",6,"17 13")
        +stroke("M326 350Q495 368 563 577 M270 316Q72 386 114 557","#adc7eb42",24);
    case "vertigo":
      return bank("M0 176Q121 375 13 677",snow,138)+stroke("M6 619L127 535","#ffb47a80",15,"8 3")
        +stroke("M46 627Q220 677 442 575T705 578",yard,35);
    case "freefall":
      return bank("M161 104Q393 12 710 177T446 414Q400 612 696 752",water,67)
        +stroke("M225 672L166 111 M592 614L232 642","#bdcece77",7,"11 7");
    case "velocity":
      return stroke("M6 263H875 M6 313H875","#ffdc5450",5,"33 13")
        +stroke("M0 129H780 M0 151H780",yard,12)+stroke("M5 446H853",yard,18,"9 5");
    case "rift":
      return bank("M56 3Q367 71 142 384Q-9 644 172 918 M795 0Q573 115 694 479T651 916",rock,248)
        +bank("M569 0Q397 307 388 581T456 916",water,56)
        +stroke("M161 357L340 345 M478 338L650 329","#bb7653",27)
        +stroke("M161 357L340 345 M478 338L650 329","#563933",19,"17 6");
    case "reactor":
      return stroke("M310 329m-252 0a252 282 0 1 0 504 0a252 282 0 1 0 -504 0","#ffae563c",61)
        +stroke("M310 329m-227 0a227 252 0 1 0 454 0a227 252 0 1 0 -454 0","#ffbd658a",6,"18 10");
    case "undertow":
      return [0,1,2,3,4,5,6,7,8,9].map(i=>stroke(`M10 ${19+i*68}q113 -26 227 0t225 0t216 0t211 0`,water,5)).join("")
        +stroke("M372 686L372 315 M476 686L476 315","#58b9cd6c",5,"9 38");
    case "avalanche":
      return bank("M51 0Q179 273 91 522T155 872 M768 0Q490 75 681 370Q801 592 489 844",snow,204)
        +stroke("M120 752L63 152 M129 752L72 152","#fbb47699",3)+stroke("M126 752L69 152","#fbb476",13,"15 65");
    case "orbit":
      return stroke("M388 3V757 M496 3V757","#c7aff86b",4,"30 13")
        +stroke("M655 394V719 M854 394V719","#858be14d",58,"17 4")
        +stroke("M655 493H854 M655 616H854",yard,9);
    case "neon-district":
      return bank("M8 0L118 203V375Q195 456 187 655",yard,108)
        +stroke("M32 12Q104 190 84 325T68 648","#dd70d555",12,"11 8")
        +stroke("M200 608H682V275Q719 90 561 21","#60cee649",26);
  }
}

function footprint([name,x,z,w,d,lo,hi,kind],idx,p) {
  const tint=altitude(hi);
  const pattern=`url(#hatch-${p.id})`;
  const outline={
    rock:"M-41 -36 -18 -49 22 -44 47 -19 42 27 18 48 -25 42 -49 19Z",
    hangar:"M-48 -44 31 -44 49 -24 49 44 -48 44Z",
    ring:"M-50 0 A50 50 0 1 0 50 0 A50 50 0 1 0 -50 0Z M-30 0 A30 30 0 1 0 30 0 A30 30 0 1 0 -30 0Z",
    tower:"M-42 -28 -19 -49 28 -49 47 -27 47 30 24 48 -25 48 -42 31Z",
    split:"M-49 -42 -17 -42 -10 -28 -10 47 -49 47Z M10 -48 49 -48 49 41 21 41 10 31Z",
    court:"M-49 -46 49 -46 49 46 -49 46Z M-23 -21 23 -21 23 21 -23 21Z",
    ruin:"M-48 -18 -34 -45 7 -45 7 -30 39 -30 39 -13 15 -13 15 8 47 8 47 38 17 38 17 48 -30 48 -30 29 -48 29Z"
  }[kind];
  const ribs={
    rock:"M-18 -49 -7 -25 31 -13 47 -19 M31 -13 18 48 M-49 19 -28 13 -7 -25 M-28 13 -25 42",
    hangar:"M-32 -44V44 M-17 -44V44 M-2 -44V44 M13 -44V44 M28 -44V44 M-48 -25H47 M-48 24H49",
    ring:"M0 -50V-30 M0 50V30 M-50 0H-30 M30 0H50 M-35 -35L-21 -21 M35 -35L21 -21 M-35 35L-21 21 M35 35L21 21",
    tower:"M-33 -23 -14 -39 24 -39 37 -22 37 24 18 38 -21 38 -33 24Z M-24 -18H26V18H-24Z",
    split:"M-40 -41V47 M-19 -41V47 M19 -48V39 M40 -48V41 M-49 -18H-10 M10 18H49",
    court:"M-49 -46 -23 -21 M49 -46 23 -21 M-49 46 -23 21 M49 46 23 21 M-37 -33H37V33H-37Z",
    ruin:"M-36 29V-16L-25 -33H7 M-30 20H15 M-10 -45V48 M17 8V38 M30 8V38"
  }[kind];
  return `<g data-site="${idx+1}" class="shape" transform="translate(${x} ${z}) scale(${w/100} ${d/100})" fill-rule="evenodd" stroke="${tint}">
    <title>${name} · ${signed(lo)} to ${signed(hi)} m</title>
    <path d="${outline}" fill="#101c2a"/>
    <path d="${outline}" fill="${tint}" fill-opacity=".22"/>
    <path d="${outline}" fill="${pattern}" stroke-width="1.5"/>
    <path d="${ribs}" fill="none" stroke-opacity=".72" stroke-width=".85"/>
  </g>`;
}

function chart(p) {
  const [w,h]=p.size, info=p.detail;
  const scale=Math.min(606/w,458/h), x=(648-w*scale)/2, y=(496-h*scale)/2;
  const links=p.links.map(([a,b,level,label])=>{
    const [,ax,ay]=p.sites[a-1], [,bx,by]=p.sites[b-1];
    const line=`M${ax} ${ay}L${bx} ${by}`;
    return `<g data-pair="${a} ${b}"><title>${label} · ${signed(level)} m</title>
      <path d="${line}" stroke="#b8c8d4" stroke-width="16"/><path d="${line}" stroke="#425168" stroke-width="12"/>
      <path d="${line}" stroke="#112032" stroke-width="7" stroke-dasharray="3 11"/></g>`;
  }).join("");
  const pins=p.sites.map(([name,u,v],i)=>{
    const order=p.course.indexOf(i+1);
    return `<g transform="translate(${u} ${v}) scale(${1/scale})" data-site="${i+1}" class="pin">
      <title>${name}</title><circle r="15" fill="#0a1422" stroke="white" stroke-width="1.75"/>
      <text class="caption" y="30" text-anchor="middle" font-size="12.5" font-weight="600" stroke="#101a26" stroke-width="4" stroke-linejoin="round" paint-order="stroke" fill="#fff">${name}</text>
      <text y="5" text-anchor="middle" font-size="14" font-weight="700" fill="white">${i+1}</text>
      ${order<0?"":`<g class="hill"><circle cx="16" cy="-15" r="10" fill="#ff956d" stroke="#141920" stroke-width="2"/>
      <text x="16" y="-11.5" font-size="11" fill="#191720" font-weight="800" text-anchor="middle">${"ABC"[order]}</text></g>`}</g>`;
  }).join("");
  const ticks = Array.from({length:11},(_,i)=>i*100);
  return `<svg class="plan" viewBox="0 0 648 516" role="img" aria-label="${p.name} site plan. North is up. ${p.gap}">
    <defs>
      <pattern id="hatch-${p.id}" width="6" height="6" patternUnits="userSpaceOnUse">
        <path d="M0 6L6 0" stroke="#c9e0ff" stroke-width=".45" opacity=".23"/>
      </pattern>
      <pattern id="grid-${p.id}" width="100" height="100" patternUnits="userSpaceOnUse">
        <path d="M100 0H0V100" fill="none" stroke="#425269" stroke-width="1.7"/>
        <path d="M45 50H55M50 45V55" fill="none" stroke="#3a5068" stroke-width="1.2"/>
      </pattern>
      <marker id="arrow-${p.id}" markerWidth="6" markerHeight="6" refX="5" refY="3" orient="auto">
        <path d="M0 0L6 3 0 6 1.6 3Z" fill="#f3ff85"/>
      </marker>
    </defs>
    <g transform="translate(${x} ${y}) scale(${scale})">
      <rect width="${w}" height="${h}" fill="url(#grid-${p.id})" stroke="#61718a" stroke-width="1.3"/>
      <clipPath id="frame-${p.id}"><rect width="${w}" height="${h}"/></clipPath>
      <g clip-path="url(#frame-${p.id})">${context(p)}</g>
      <g stroke="#8ba5bb" stroke-width="2">
        ${ticks.filter(t=>t<w).map(t=>`<path d="M${t} 0v-6 M${t} ${h}v6"/>`).join("")}
        ${ticks.filter(t=>t<h).map(t=>`<path d="M0 ${t}h-6 M${w} ${t}h6"/>`).join("")}
      </g>
      ${links}
      ${p.sites.map((s,i)=>footprint(s,i,p)).join("")}
      <g class="line" fill="none" stroke-width="${2.9/scale}">
        <path d="${info.line}" stroke="#0d1926" opacity=".8" stroke-width="${6/scale}"/>
        <path d="${info.line}" stroke="#f3ff85" stroke-dasharray="${8/scale} ${4/scale}" marker-end="url(#arrow-${p.id})"/>
        <circle r="${5/scale}" fill="#f3ff85" stroke="#172132" class="origin"/>
      </g>
      ${pins}
    </g>
    <g class="small" fill="#ccdbeb">
      <text x="24" y="505">N ↑</text>
      <path d="M69 496v7h${scale*100}v-7" fill="none" stroke="#ccdbeb" stroke-width="1.5"/>
      <text x="${78+scale*100}" y="505">100 m</text>
      <text text-anchor="end" x="623" y="505">${w} × ${h} m</text>
    </g>
  </svg>`;
}

// Unfold each site into its own column. Only endpoint dots indicate access.
function elevation(p) {
  const x = n => 90+(n-1)*510/(p.sites.length-1), y = h => 116-h*.22;
  const refs=[400,200,0,-200].map(h=>`<text x="48" y="${y(h)+4}" text-anchor="end" fill="#aebfd3">${signed(h)}</text><path d="M59 ${y(h)}H625" stroke="#334458" stroke-dasharray="3 4"/>`).join("");
  const bars=p.sites.map((s,i)=>`<g data-site="${i+1}">
    <rect x="${x(i+1)-14}" y="${y(s[6])}" width="28" height="${(s[6]-s[5])*.22}" stroke="${altitude(s[6])}" fill="${altitude(s[6])}" fill-opacity=".18"/>
    <text x="${x(i+1)}" y="${y(s[6])-7}" text-anchor="middle" fill="${altitude(s[6])}">${signed(s[6])}</text>
    <text x="${x(i+1)}" y="${y(s[5])+15}" text-anchor="middle" fill="#bed0db">${signed(s[5])}</text>
    <text x="${x(i+1)}" y="222" font-weight="bold" text-anchor="middle" fill="white">${i+1}</text></g>`).join("");
  const lines=p.links.map(([a,b,h,t])=>`<g data-pair="${a} ${b}"><title>${t} · ${signed(h)} m</title>
    <path d="M${x(a)} ${y(h)}H${x(b)}" stroke="#b8cbd9" stroke-width="1.4"/>
    <circle cx="${x(a)}" cy="${y(h)}" r="3.3" fill="#eef6ff" stroke="#121d2a"/>
    <circle cx="${x(b)}" cy="${y(h)}" r="3.3" fill="#eef6ff" stroke="#121d2a"/></g>`).join("");
  return `<svg class="section small" viewBox="0 0 648 232" role="img" aria-label="Heights in metres by site number. Dots mark the two ends of each connection.">${refs}${lines}${bars}</svg>`;
}

function board(p,i) {
  const info=p.detail, [lo,hi]=range(p), [w,d]=p.size;
  const image=`../../../../concepts/round-2/maps/${p.id}/study-01.png`;
  const sites=p.sites.map(([title,,,,,bottom,top,,use],j)=>`<button class="site" data-site="${j+1}" aria-pressed="false">
    <b style="color:${altitude(top)}">${j+1}</b><span><strong>${title}</strong><em>${signed(bottom)} to ${signed(top)} m</em><span>${use}</span></span></button>`).join("");
  const links=p.links.map(([a,b,z,t])=>`<div data-pair="${a} ${b}"><b>${a}–${b}</b><span>${t}</span><em>${signed(z)} m</em></div>`).join("");
  const stops=info.stops.map(([n,h],k)=>`<div><b>${"ABC"[k]}</b> ${n} <em>${signed(h)} m</em></div>`).join("");
  return `<article id="board-${p.id}" style="--accent:${info.colour}">
    <div class="mast">
      <div><small>Kinetic Overcharge &nbsp; / &nbsp; V2.2 &nbsp; / &nbsp; Site plan ${number(i+1)} of 10</small>
        <h1>${p.name}</h1></div>
      <div class="measures"><div><small>Site plan</small>${w} × ${d} m</div><div><small>Occupied height</small>${hi-lo} m</div></div>
    </div>
    <div class="spread">
      <section class="brief">
        <a class="reference" href="${image}" target="_blank" rel="noopener"><img src="${image}" alt="${p.name} Study-01 painting"><small>Study 01 &nbsp; ↗</small></a>
        <h2>${p.type}</h2><p>${p.idea}</p>
        <h3>Material &amp; light</h3><p>${info.art}</p>
        <h3 class="route">Flight line</h3><p>${p.run}</p>
        <h3>Second approach</h3><p>${info.escape}</p>
        <div class="review"><h3>Combat layout</h3><p>${info.choice}</p></div>
      </section>
      <section class="drawing">
        <div class="key"><span>Site plan</span><button data-layer="line" aria-pressed="true">┄ Flight</button><button data-layer="hill" aria-pressed="true">● Hill</button><span>═ Link</span></div>
        ${chart(p)}
        <p class="gap">${p.gap}</p>
        <div class="key"><span>Levels by landmark</span><span>● &nbsp;Access points &nbsp; / &nbsp; metres</span></div>
        ${elevation(p)}
        <p class="datum">Zero is a height reference. Each pair of dots connects two entrances.</p>
      </section>
      <section class="program">
        <h3>Landmarks <span>Lowest access to roof</span></h3>
        ${sites}
        <h3>Connections <span>Street level</span></h3>
        <div class="links">${links}</div>
        <div class="stops"><h3>Possible hill rotation <span>A → B → C → B</span></h3>
        ${stops}<p>One active site at a time. Free flight stays open.</p></div>
      </section>
    </div>
    <div class="folio">Flight lines &nbsp; / &nbsp; District plan &nbsp; / &nbsp; Playtest pending <span>${p.name} &nbsp; · &nbsp; ${number(i+1)}</span></div>
  </article>`;
}

nav.innerHTML=plans.map((p,i)=>`<a href="#${p.id}"><small>${number(i+1)}</small> ${p.name}</a>`).join("");
main.innerHTML=plans.map(board).join("");
// The first path command is the takeoff. Use the plan projection for the start marker.
for(const el of main.querySelectorAll(".origin")){
  const path=el.previousElementSibling;
  const point=path.getPointAtLength(0);
  el.setAttribute("cx",point.x);
  el.setAttribute("cy",point.y);
  for(const t of [.18,.44,.75]){
    const d=t*path.getTotalLength(), pos=path.getPointAtLength(d), next=path.getPointAtLength(d+1);
    const angle=Math.atan2(next.y-pos.y,next.x-pos.x)*180/Math.PI;
    const k=Number(el.getAttribute("r"))/5;
    el.insertAdjacentHTML("afterend",`<path transform="translate(${pos.x} ${pos.y}) rotate(${angle}) scale(${k})" d="M-6 -6L8 0 -6 6 -3 0Z" stroke="#151b23" fill="#f3ff85" stroke-width="1"/>`);
  }
}
let index=0;
function show(){
  index=Math.max(0,plans.findIndex(p=>p.id===location.hash.slice(1)));
  for (const [i,a] of [...nav.children].entries()) {
    a.setAttribute("aria-current",index===i?"page":"false");
    main.children[i].classList.toggle("active",index===i);
  }
  document.title=plans[index].name+" · Flight lines"+" · V2.2";
  document.documentElement.style.setProperty("--accent",plans[index].detail.colour);
  nav.children[index].scrollIntoView({block:"nearest",inline:"nearest"});
}
window.addEventListener("hashchange",show);
show();
document.addEventListener("keydown",e=>{
  if(e.altKey||e.ctrlKey||e.metaKey) return;
  const change={ArrowRight:1,ArrowLeft:-1}[e.key];
  if(change) location.hash=plans[(index+change+plans.length)%plans.length].id;
  if(/^[0-9]$/.test(e.key)) location.hash=plans[(Number(e.key)+9)%10].id;
});
main.addEventListener("click",e=>{
  const el=e.target.closest("[data-site],[data-layer]");
  if(!el) return;
  const page=el.closest("article");
  if(el.dataset.layer) {
    const hidden=page.classList.toggle("hide-"+el.dataset.layer);
    el.setAttribute("aria-pressed",String(!hidden));
    return;
  }
  const key=el.dataset.site;
  const picked=page.dataset.selected===key ? "" : key;
  page.dataset.selected=picked;
  for(const s of page.querySelectorAll("[data-site]")){
    const on=s.dataset.site===picked;
    s.classList.toggle("picked",on);
    if(s.tagName==="BUTTON") s.setAttribute("aria-pressed",String(on));
  }
  for(const link of page.querySelectorAll("[data-pair]")){
    link.classList.toggle("dim",!!picked&&!link.dataset.pair.split(" ").includes(picked));
  }
});
document.querySelector("#print").onclick=()=>window.print();
