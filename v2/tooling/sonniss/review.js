'use strict';

const byId = id => document.getElementById(id);
const files = JSON.parse(byId('catalog').textContent);
const picks=[];
function group(section,entries){
 for(const [key,title] of entries){
  const matches=files.filter(x=>x.file.includes(key));
  if(matches.length!==1) throw Error('Check '+key);
  picks.push(Object.assign(matches[0],{section,title}));
 }
}
group('Voices',[
 ["Standing By","Team radio · Standing by"],["Need Backup","Team radio · Shots fired, need backup"],
 ["Objective Completed","Announcer · Objective completed"],["Headshot","Announcer · Headshot"],
 ["Monster Kill","Announcer · Monster kill"],
 ["Adult Warrior Breaths","Effort · Warrior breath"],["Schoolgirl Fight Exhale","Effort · Quick exhale"],
 ["Active Yell","Effort · Attack yell"],["Aggressive Yell","Effort · Warrior yell"],
 ["Boxer Level Up","Effort · Boxer"],["Ai yah","Effort · Melee strike"],
 ["Panting Male","Effort · Panting"],["Laughing Female","Emote · Laugh A"],["Police Officer Laugh","Emote · Laugh B"],
 ["Whistle Male","Emote · Whistle"],["Idle Annoyed","Emote · Exasperation"]
]);
group('Movement',[
 ["Blast Off Clean","Boost · Launch"],["Bass Drop & Downer Fast 16","Boost · Low end"],["Whipping Constricted","Glide · Turbulent wind"],
 ["Eye Of The Storm","Glide · Strong wind"],["Flicking Carabiner","Grapple · Hook"],["Tape Measure Pull","Grapple · Reel"],
 ["Screwing Lock","Grapple · Lock"],["Click Deep Mechanism","Wings · Latch"]
]);
group('Combat',[
 ["Foley Coin Flip Single","Ricochet Coin · Toss"],["Swift Melee","Katana · Swing"],["Sword Slide Cuts","Katana · Draw"],
 ["Metallic Body Impact","Katana · Parry"],["Heavy Weapon Swing","Power hammer · Strike"],["Metal Hit Thud","Power hammer · Impact"],
 ["ArcPowerUp","Beacon · Power up"],["Impact Electric Tonal","Beacon · Hit"],["Explosion Small Blast","Rocket · Impact"]
]);
group('Arena & UI',[
 ["Soft Waves Cliffs","Coast · Waves"],["Factory Loop Heavy","Factory · Machinery"],["Roomtone Space","Interior · Room tone"],
 ["Ship Reactor Synth","Reactor · Interior"],["Ambience Jungle Night","Forest · Night"],
 ["Interface Accept Glassy","Menu · Accept"],["Interface Deny Low","Menu · Deny"],["Interface Sci-Fi Ping","Team · Marker"],
 ["Glitch_Corrupted_Data","Hacker · Alert"],["Power Up Bright","Race · Finish"]
]);
const alternatives = JSON.parse(byId('previews').textContent);
for (const x of alternatives) x.section = 'Alternatives';
// Preserve the path of the retired gravel preview for existing feedback.
const gameFiles = JSON.parse(byId('mixes').textContent);
const mixes = gameFiles.filter(x => x.file !== 'grit.wav');
for (const x of mixes) x.section = 'Game mix';
const library = [...gameFiles, ...alternatives, ...picks, ...files.filter(x => !x.section)];

const player = byId('player'), search = byId('search'), filter = byId('filter');
const list = byId('list'), use = byId('use'), notes = byId('notes'), general = byId('general');
const sourcePath = x => x.folder + '/' + x.file;
const label = x => x.title || x.file.slice(0,-4).replaceAll('_',' ');
const choices = ['Keep','Edit','Repurpose','Reject','Unsure'];
const starKey = 'ko-sonniss-gdc26'; // Same key as the original player.
const storageKey = starKey + '-reviews-v1';
const collection = 'Sonniss GDC 2026 Part 9';
const byPath = new Map(library.map(x => [sourcePath(x), x]));
const order = new Map(library.map((x,i) => [x,i]));
let starred = new Set();
let selected = library[0], tab = selected.section, rows = [];
let comparing = false;
let review = new Map();

function element(tag, cls, content) {
  const e = document.createElement(tag);
  e.className = cls;
  e.textContent = content;
  return e;
}

function hasFeedback(r) {
  return !!(r.decision || r.use.trim() || r.comments.trim());
}

function snapshot() {
  return {
    version: 1, collection, general: general.value,
    clips: library.filter(x => review.has(x) || starred.has(x.url)).map(x => {
      const r = review.get(x);
      return {
        source: sourcePath(x), proposedUse: x.title || '', section: x.section || '',
        ...(x.replaces ? {replaces:x.replaces, sources:x.sources} : {}),
        starred: starred.has(x.url), decision: r?.decision || '',
        use: r?.use || '', comments: r?.comments || ''
      };
    })
  };
}

// Validate the whole file before replacing anything. Only the local catalog supplies media URLs.
function parse(data) {
  if (data?.version !== 1 || data.collection !== collection ||
      typeof data.general !== 'string' || !Array.isArray(data.clips)) throw Error('Wrong collection');
  const items = new Map(), stars = new Set(), seen = new Set();
  for (const r of data.clips) {
    const x = byPath.get(r.source);
    if (!x || seen.has(x) || typeof r.starred !== 'boolean' || typeof r.use !== 'string' ||
        typeof r.comments !== 'string' || !(r.decision === '' || choices.includes(r.decision))) {
      throw Error('Invalid clip');
    }
    seen.add(x);
    if (r.starred) stars.add(x.url);
    if (hasFeedback(r)) items.set(x, {decision:r.decision, use:r.use, comments:r.comments});
  }
  return {items, stars, general:data.general};
}

function restore(data) {
  review = data.items;
  starred = data.stars;
  general.value = data.general;
  general.parentElement.open = !!data.general;
}

function status(message) {
  byId('storage').textContent = message;
}

// Apply a local review snapshot once. Later edits and explicit clears belong to the reviewer.
let baselineId = '';
function loadDraft() {
  let saved;
  try {
    saved = JSON.parse(localStorage.getItem(storageKey));
    if (saved) {
      restore(parse(saved));
      baselineId = saved.baselineId || '';
    } else {
      starred = new Set(JSON.parse(localStorage.getItem(starKey) || '[]'));
    }
    status(saved ? 'Draft restored from this browser' : 'Drafts save in this browser');
  } catch {
    status('Could not read a local draft. Export before closing.');
    return;
  }
  try {
    const baseline = JSON.parse(byId('baseline').textContent);
    if (!baseline?.exportedAt || baseline.exportedAt === baselineId) return;
    const updates = parse(baseline);
    if (!saved) {
      for (const url of starred) updates.stars.add(url);
      restore(updates);
    } else {
      for (const [x,entry] of updates.items) {
        const current = review.get(x);
        if (!current) review.set(x,entry);
        else if (!current.use && current.decision === entry.decision) current.use = entry.use;
      }
    }
    baselineId = baseline.exportedAt;
    persist();
  } catch {
    byId('notice').textContent = 'Could not load the saved review. Check the preview files and rebuild the page.';
  }
}
loadDraft();

function persist() {
  try {
    localStorage.setItem(storageKey, JSON.stringify({...snapshot(), baselineId}));
    localStorage.setItem(starKey, JSON.stringify([...starred]));
    status('Draft saved in this browser');
  } catch {
    status('Browser storage is unavailable. Export before closing.');
  }
}

function download(filename, data, type) {
  const link = document.createElement('a');
  link.href = URL.createObjectURL(new Blob([data], {type}));
  link.download = filename;
  link.click();
  setTimeout(() => URL.revokeObjectURL(link.href), 30000);
}

byId('export').onclick = () => {
  const data = {...snapshot(), exportedAt: new Date().toISOString()};
  download('sonniss-feedback.json', JSON.stringify(data, null, 2) + '\n', 'application/json');
  status('Export requested. Check Downloads for sonniss-feedback.json.');
};
byId('save').onclick = () => {
  const paths = library.filter(x => starred.has(x.url)).map(x => x.folder + '\\' + x.file);
  download('sonniss-picks.txt', paths.join('\r\n'), 'text/plain');
};
byId('import').onclick = () => byId('upload').click();
byId('upload').onchange = async event => {
  const file = event.target.files[0];
  if (!file) return;
  event.target.value = '';
  byId('notice').textContent = '';
  let data;
  try {
    data = parse(JSON.parse(await file.text()));
  } catch {
    byId('notice').textContent = 'Choose a feedback JSON exported from this collection. Your draft is unchanged.';
    return;
  }
  if ((review.size || starred.size || general.value) &&
      !confirm('Replace the current draft and stars with this file? It contains ' +
        data.items.size + ' reviews and ' + data.stars.size + ' stars.')) return;
  restore(data);
  persist();
  tab = 'All';
  filter.value = review.size ? 'reviewed' : '';
  search.value = '';
  render(true);
  fillForm();
};

function matches(x) {
  const r = review.get(x);
  if (tab === 'Starred' ? !starred.has(x.url) : tab !== 'All' && x.section !== tab) return false;
  if (filter.value === 'pending' && r) return false;
  if (filter.value === 'reviewed' && !r) return false;
  if (choices.includes(filter.value) && r?.decision !== filter.value) return false;
  if (!search.value.trim()) return true;
  const haystack = [label(x),x.file,x.folder,x.replaces,x.sources,x.note,r?.use,r?.comments,r?.decision].join(' ').toLowerCase();
  return search.value.toLowerCase().trim().split(/\s+/).every(term => haystack.includes(term));
}

function fillForm() {
  const r = review.get(selected);
  notes.value = r?.comments || '';
  use.value = r?.use || '';
  markForm();
}

function markForm() {
  const r = review.get(selected);
  for (const button of byId('decisions').children) {
    button.setAttribute('aria-pressed',button.dataset.choice === r?.decision);
  }
  byId('draft').textContent = r ? (r.decision || 'Comment only') : 'Unreviewed';
  byId('clear').hidden = !r;
  const comparingGroup = tab === 'Alternatives';
  const group = tab === 'Game mix' ? mixes : comparingGroup ? alternatives : picks;
  const done = group.filter(x => review.has(x)).length;
  const groupName = tab === 'Game mix' ? 'game mixes' : comparingGroup ? 'alternatives' : 'shortlisted';
  byId('progress').setAttribute('aria-label','Reviewed · ' + groupName);
  byId('progress').max = group.length;
  byId('progress').value = done;
  byId('total').textContent = done + ' / ' + group.length + ' ' + groupName + ' · ' + review.size + ' reviewed overall';
}

function showProposal(x) {
  byId('proposal').hidden = byId('compare').hidden = !x.replaces;
  if (!x.replaces) return;
  byId('reason').textContent = x.note;
  byId('ingredients').textContent = 'Sources for this preview (' + x.sources.length + ')';
  byId('ingredients').parentElement.open = false;
  byId('sources').replaceChildren(...x.sources.map(path => {
    const source = element('a','',path);
    source.href = byPath.get(path).url;
    source.target = '_blank';
    source.rel = 'noopener';
    return source;
  }));
}

// Switching playback must never move the feedback form onto the rejected recording.
function loadAudio(original) {
  comparing = original;
  const track = original ? byPath.get(selected.replaces) : selected;
  byId('original').setAttribute('aria-pressed',original);
  byId('preview').setAttribute('aria-pressed',!original);
  byId('stamp').disabled = original;
  const source = byId('source');
  const linked = selected.replaces ? byPath.get(selected.replaces) : track;
  source.href = linked.url;
  source.textContent = selected.replaces
    ? (original ? 'Original · ' : 'Replaces · ') + label(linked)
    : track.file;
  source.title = sourcePath(linked);
  byId('message').textContent = '';
  player.src = track.url;
}

function select(x) {
  if (selected !== x || !player.hasAttribute('src')) {
    selected = x;
    byId('title').textContent = label(x);
    showProposal(x);
    loadAudio(false);
    fillForm();
  }
  markSelection();
}

function play(x, original = false, restart = false) {
  if (!restart && selected === x && comparing === original && !player.paused) return player.pause();
  if (x !== selected) select(x);
  if (comparing !== original) loadAudio(original);
  else if (restart) player.currentTime = 0;
  if (player.ended) player.currentTime = 0;
  player.play().catch(error => {
    if (error.name !== 'AbortError' && selected === x) {
      byId('message').textContent = 'Open the filename above to try the WAV in another player.';
    }
  });
}
byId('original').onclick = () => play(selected,true,true);
byId('preview').onclick = () => play(selected,false,true);

function neighbor(direction) {
  const position = order.get(selected);
  if (direction > 0) return rows.find(row => order.get(row.x) > position);
  return rows.findLast(row => order.get(row.x) < position);
}

function markSelection() {
  const index = rows.findIndex(row => row.x === selected);
  for (const row of rows) {
    const current = selected === row.x;
    row.line.classList.toggle('current', current);
    row.open.setAttribute('aria-current', current);
    const playing = current && !comparing && !player.paused;
    row.icon.textContent = playing ? 'Ⅱ' : '▶';
    row.playButton.setAttribute('aria-label', (playing ? 'Pause ' : 'Play ') + label(row.x));
  }
  byId('previous').disabled = !neighbor(-1);
  byId('next').disabled = !neighbor(1);
  const position = index < 0 ? 'Outside filter' : (index + 1) + ' / ' + rows.length;
  const track = comparing ? byPath.get(selected.replaces) : selected;
  byId('position').textContent = position + ' · ' + (track.rate/1000) + ' kHz · ' +
    (track.channels === 1 ? 'mono' : track.channels === 2 ? 'stereo' : track.channels + ' ch');
}

function step(direction) {
  const next = neighbor(direction);
  if (!next) return;
  select(next.x);
  next.line.scrollIntoView({block:'nearest'});
}
byId('previous').onclick = () => step(-1);
byId('next').onclick = () => step(1);

function updateRow(row) {
  const {x, badge, subtitle, star} = row;
  const r = review.get(x);
  const favorite = starred.has(x.url);
  star.textContent = favorite ? '★' : '☆';
  star.setAttribute('aria-pressed',favorite);
  badge.textContent = r ? r.decision || 'Noted' : '';
  badge.dataset.choice = r?.decision || '';
  const context = x.replaces ? 'For ' + label(byPath.get(x.replaces)) :
    x.section !== 'Game mix' ? x.folder :
    x.file === 'flight-test.wav' ? 'Godot capture · steps, boosts, grapple, weapons and radio' :
    x.file === 'music.wav' ? 'Original instrumental · full loop' :
    x.secs === 17 ? 'Ambient sound · nearby layer enters at 0:04' : 'In-game sound';
  subtitle.textContent = r?.use.trim() ? '→ ' + r.use : r?.comments.trim() || context;
  subtitle.title = [context, r?.use, r?.comments].filter(Boolean).join('\n');
}

function makeRow(x) {
  const line = element('div','line','');
  const playButton = element('button','play','');
  const icon = element('span','icon','▶');
  playButton.append(icon);
  playButton.onclick = () => play(x);
  const open = element('button','open','');
  open.title = 'Review without playing · ' + x.file;
  const duration = x.secs < 60 ? x.secs.toFixed(2) + 's' :
    Math.floor(x.secs / 60) + ':' + String(Math.floor(x.secs % 60)).padStart(2,'0');
  const badge = element('span','badge','');
  const subtitle = element('small','','');
  open.append(element('strong','',label(x)),element('span','duration',duration),subtitle,badge);
  open.onclick = () => {
    select(x);
    if (matchMedia('(max-width:900px)').matches) byId('title').closest('section').scrollIntoView({block:'start'});
  };
  const star = element('button','star','');
  star.setAttribute('aria-label','Star ' + label(x));
  star.onclick = () => {
    if (!starred.delete(x.url)) starred.add(x.url);
    persist();
    if (tab === 'Starred') render(false);
    else { updateRow(row); counts(); }
  };
  line.append(playButton,open,star);
  const row = {line,playButton,icon,open,badge,subtitle,star,x};
  updateRow(row);
  return row;
}

function counts() {
  byId('count').textContent = rows.length + ' of ' + library.length + ' clips · ' + starred.size + ' starred';
  byId('save').hidden = !starred.size;
}

function render(selectVisible) {
  rows = library.filter(matches).map(makeRow);
  list.replaceChildren(...rows.map(row => row.line));
  if (!rows.length) {
    list.append(element('p','',tab === 'Starred' && !starred.size
      ? 'Select the star beside a clip to keep it here.'
      : 'No matching clips. Change your search or review filter.'));
  }
  if (selectVisible) {
    list.scrollTop = 0;
    if (rows.length && !matches(selected)) select(rows[0].x);
  }
  counts();
  markForm();
  for (const b of byId('groups').children) b.setAttribute('aria-pressed',b.textContent === tab);
  markSelection();
}

function edit(decision = review.get(selected)?.decision || '') {
  const r = {decision, use:use.value, comments:notes.value};
  if (hasFeedback(r)) review.set(selected,r);
  else review.delete(selected);
  persist();
  markForm();
  // Keep editing the same clip even if this decision removes it from the filtered list.
  const row = rows.find(item => item.x === selected);
  if (!!row !== matches(selected)) render(false);
  else if (row) updateRow(row);
}

for (const choice of choices) {
  const button = element('button','',choice);
  button.dataset.choice = choice;
  button.onclick = () => edit(review.get(selected)?.decision === choice ? '' : choice);
  byId('decisions').append(button);
  filter.add(new Option(choice,choice));
}
const groups = ['Voices','Movement','Combat','Arena & UI','All','Starred'];
if (alternatives.length) groups.unshift('Alternatives');
if (mixes.length) groups.unshift('Game mix');
for (const group of groups) {
  const b = element('button','',group);
  b.onclick = () => {tab = group; search.value = ''; render(true)};
  byId('groups').append(b);
}
search.oninput = () => {tab = 'All'; render(true)};
filter.onchange = () => render(true);
use.oninput = notes.oninput = () => edit();
general.oninput = persist;
byId('stamp').onclick = () => {
  const ticks = Math.round(player.currentTime * 100);
  const time = Math.floor(ticks / 6000) + ':' + ((ticks % 6000) / 100).toFixed(2).padStart(5,'0');
  const pos = notes.selectionEnd;
  const prefix = pos && !/\s/.test(notes.value[pos-1]) ? ' ' : '';
  notes.setRangeText(prefix + '[' + time + '] ',pos,pos,'end');
  notes.focus();
  edit();
};
byId('clear').onclick = () => {
  if (!confirm('Clear the decision, use and comments for this clip?')) return;
  use.value = notes.value = '';
  edit('');
};
player.volume = .38;
player.onplay = player.onpause = markSelection;
player.onerror = () => {
  byId('message').textContent = 'Check the audio drive or open the WAV using the filename above.';
};
select(selected);
render(true);
