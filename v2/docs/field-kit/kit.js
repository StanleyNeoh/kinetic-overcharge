"use strict";

const pilots = {
  trio: ["The trio", "Compare the pilots on one floor with the same camera. Select a pilot to inspect their rig and team uniforms."],
  hacker: ["Hacker", "A compact torso, narrow stance and long split coat. Check the angular eyelids with the visor off, then compare the fingertips against the optic.", "Iris Vale"],
  operator: ["Operator", "A deep chest, broad shoulders and wide stance. Check the fist against the opposite gauntlet and the neck under the hairline.", "Bram Ward"],
  rogue: ["Rogue", "A tapered jacket, long legs and staggered boots. Follow the coin toss and check the gaze under the swept fringe.", "Ren Calder"]
};
const study = "../studies/pilots/";
const group = "../../concepts/round-2/characters/trio/";
const hitboxes = "../studies/pilot-hitboxes/";
const trioViews = {
  front: ["Lineup", group + "ink-02.png", "From left to right, Hacker, Operator and Rogue. All three stand at their exported heights."],
  hitbox: ["Free World", hitboxes + "free-world.png", "In Practice → Free World, enable Dummy and choose a nonzero population. The three pilots face you at spawn."],
  teams: ["Teams", study + "teams.png", "Red on the left, blue on the right. Compare the front and rear of each uniform with the wings folded."],
  red: ["Red team", group + "ink-02-red.png", "Hacker’s sleeves and split coat, Operator’s armour and Rogue’s jacket carry the red. Select a pilot for the red GLB."],
  blue: ["Blue team", group + "ink-02-blue.png", "Compare the blue uniforms at the same scale as the red team. Select a pilot for the blue GLB."],
  flight: ["Team wings", study + "team-flight.png", "Red above, blue below. The deployed blades carry the team colour across all three wing shapes."],
  side: ["Profile", study + "body-side.png", "Compare the depth of the chest, the sweep of the coat and the folded wings."],
  pose: ["Poses", study + "body-poses.png", "Hacker adjusts the visor, Operator braces the gauntlet and Rogue watches the coin."],
  concept: ["Concept drawing", group + "ink.png", "The selected full-figure concept for costumes and gestures."],
  ready: ["Ready 1", group + "ink-hands-ready.png", "Hacker supports the rifle wrap. Operator shoulders the launcher with its rear out of frame. Rogue balances the coin."],
  ready2: ["Ready 2", group + "ink-hands-ready-2.png", "Shotgun, minigun and katana. Operator’s left knuckles face forward over the minigun crossbar. Rogue holds one blade centrally with both hands."],
  hook: ["Grapple ready", group + "ink-hands-grapple-ready.png", "Every pilot can fire and reel the Grapple while gliding. The anchor and spool share a forward axis."],
  aim: ["Aim 1", group + "ink-hands-aim.png", "Hacker sees only the circular scope. Operator looks through the launcher sight. Rogue raises the revolver."],
  aim2: ["Aim 2", group + "ink-hands-aim-2.png", "Only the support hand shows under the shotgun. Operator keeps the left hand on the crossbar. Rogue holds a central guard."],
  hookAim: ["Grapple aim", group + "ink-hands-grapple-aim.png", "The three claws frame the anchor. Compare the cuffs and gloves with the tool centered."],
  inspect: ["Inspect 1", group + "ink-hands-inspect.png", "Side views of the wrapped sniper rifle, full-width launcher collar and revolver with coin."],
  inspect2: ["Inspect 2", group + "ink-hands-inspect-2.png", "The left palm supports the idle minigun from below, exposing the handle across the housing. Rogue turns the blade for inspection."],
  hookInspect: ["Grapple inspect", group + "ink-hands-grapple-inspect.png", "Each pilot holds the grapple in one hand. The cable shows above the closed side plate."],
  fan: ["Fan Shot", group + "ink-hands-fan-shot.png", "Rogue sweeps the left hand over the hammer, palm down and thumb toward the viewer."],
  sidearms: ["Rogue’s sidearms", "../../concepts/round-2/equipment/sidearms.png", "Frontier fires once on Fire. Hold Aim and release to fan. Toss a coin with Ability. The blue ring appears after 0.2 seconds. Track it through every shot. Single redirects crit for 90 and kick the coin. Fan redirects deal 35 without a kick. Direct fan headshots deal 105. With Flashpoint, press Ability for Flash Pulse. Tap Aim for Afterimage to sidestep once per second."],
  mirage: ["Mirage SMG", "../../concepts/round-2/equipment/mirage.png", "Hacker’s alternate secondary has a short barrel, an open stock and twin cyan markings. Press Ability to create a clone, then Aim to switch bodies every 0.5 seconds. Only the body you control can fire."],
  marksman: ["Marksman rifle", "../../concepts/round-2/equipment/marksman.png", "Hacker’s open sight frames a single target. Track them with Ability for half a second to share their position for 20 seconds. Mark another after 8 seconds."],
  autocannon: ["Autocannon", "../../concepts/round-2/equipment/autocannon.png", "Operator’s Autocannon fires explosive shells. Deploy a 250 HP dome and wait 10 seconds before recalling it for repairs. Destruction triggers a 30-second rebuild."],
  demolisher: ["Demolisher", "../../concepts/round-2/equipment/demolisher.png", "The red rotary drum fires five grenades as quickly as you tap Fire. Tap Ability to plant a Proximity Mine. Five lights count your mines. Hold Ability to detonate them all."],
  fangs: ["Twin Fang", "../../concepts/round-2/equipment/fangs.png", "Hold Fire for rapid 45-damage strikes. The katana hits for 55. Hold Aim to catch frontal shots and release to refill the meter. Gold blades add a second strike to the next Vaulting Cut. Steer left or right and press Ability. Chain three vaults, regaining one every two seconds."],
  utilities: ["Utilities", "../../concepts/round-2/equipment/utilities.png", "Operator’s deployed minigun, Hacker’s Beacon Round sensor and Rogue’s Ricochet Coin."],
  hammer: ["Power hammer", "../../concepts/round-2/equipment/power-hammer.png", "The shaft meets the center of the head at a right angle."],
  equipment: ["3D equipment", "../studies/equipment/models.png", "Each prop is framed separately. Open the equipment gallery for rotations and source files."]
};

function viewsFor(id) {
  if (id === "trio") return trioViews;
  const pilot = "../../concepts/round-2/characters/" + id + "/";
  const rig = pilot + "ink-02/";
  const views = {
    front: ["Full body", rig + "views.png", "Front, profile and rear with wings folded. Each pilot is framed separately."],
    red: ["Red team", rig + "red.png", "Front, profile and rear in red. Switch to blue to compare the same rig and pose."],
    blue: ["Blue team", rig + "blue.png", "Front, profile and rear in blue. Switch to red to compare the same rig and pose."],
    pose: ["Pose", rig + "pose.png", "The Portrait action rendered in Blender."],
    wings: ["Wings", rig + "flight.png", "Rear view at full deployment in Godot."],
    hitbox: ["Hitbox", hitboxes + pilots[id][0] + "-hitbox.png", "The cyan outline marks where a shot counts as a headshot. All three pilots use the same 1.8 m capsule for movement. Switch pilots to compare their head heights."],
    face: ["Face", rig + "profiles.png", "Orthographic Godot views matched to the portrait reference."],
    drawing: ["Drawing", pilot + "references/turnaround.png", "Green turnaround used for facial proportions and hair shape."],
    gaze: ["Gaze", study + id + "-gaze.png", "Both eyes turn 9° in each direction. The middle column shows the front view."],
    sculpt: ["Sculpt", study + id + "-sculpt.png", "Bare Blender sculpt from the front, three-quarter view and profile."],
    expression: ["Expression", study + id + "-rig.png", "Rest pose and two views of the facial controls in use."],
    turn: ["Body turn", rig + "turn.webp", "Full rotation in the signature pose."],
    bust: ["Head turn", rig + "bust.webp", "Head and collar through a complete turn."]
  };
  if (id === "hacker") views.gaze[2] += " The visor is hidden.";
  return views;
}

function link(label, href, current = false) {
  const a = document.createElement("a");
  a.textContent = label;
  a.href = href;
  if (current) a.setAttribute("aria-current", "true");
  return a;
}

function showView() {
  const [name, key] = location.hash.slice(1).split("/");
  const id = Object.hasOwn(pilots, name) ? name : "trio";
  const views = viewsFor(id);
  const view = Object.hasOwn(views, key) ? key : "front";
  const [role, brief, title = role] = pilots[id];
  const [label, src, caption] = views[view];
  document.title = title + " · " + label + " · V2 Field kit";
  document.querySelector("#title").textContent = title;
  const subtitle = document.querySelector("#class");
  subtitle.hidden = id === "trio";
  subtitle.textContent = role;
  document.querySelector("#brief").textContent = view !== "hitbox" ? brief :
    id === "trio" ? "Select a pilot to see where a shot registers on the model." :
    "Compare the headshot, body shot and miss at the marked heights above the floor.";
  for (const a of document.querySelectorAll("#pilots a")) {
    const target = a.hash.slice(1).split("/")[0];
    a.href = "#" + target + "/" + (Object.hasOwn(viewsFor(target), view) ? view : "front");
    if (id === target) a.setAttribute("aria-current", "true");
    else a.removeAttribute("aria-current");
  }
  const buttons = document.querySelector("#views");
  const focused = buttons.contains(document.activeElement);
  buttons.replaceChildren(...Object.entries(views).map(([k, item]) =>
    link(item[0], "#" + id + "/" + k, k === view)));
  if (focused) buttons.querySelector("[aria-current]").focus({ preventScroll: true });
  const files = document.querySelector("#files");
  if (view === "hitbox") {
    files.replaceChildren(link("Hitbox checks", hitboxes + "README.md"),
      link("Free World lineup", "#trio/hitbox"), link("Play V2", "../../game/README.md"));
  } else if (id === "trio") {
    files.replaceChildren(link("Equipment gallery", "gallery.html#equipment"),
      link("Pilot files", "../../concepts/round-2/characters/README.md"),
      link("All comparisons", "gallery.html#models"));
  } else {
    const base = "../../concepts/round-2/characters/" + id + "/ink-02/" + id;
    if (view === "red" || view === "blue") {
      files.replaceChildren(link(label + " GLB", base + "-" + view + ".glb"),
        link("Base rig in Blender", base + ".blend"), link("Compare teams", "#trio/teams"));
    } else {
      files.replaceChildren(link("Blender", base + ".blend"), link("GLB", base + ".glb"),
        link("Gallery", "gallery.html#" + id));
    }
  }
  const art = document.querySelector("#art");
  art.alt = title + " · " + label + ". " + caption;
  const full = document.querySelector("#full");
  const portrait = id === "trio" && ["ready", "ready2", "hook", "hammer"].includes(view);
  full.classList.toggle("portrait", portrait);
  art.src = src;
  document.querySelector("#full").href = src;
  document.querySelector("#caption").textContent = caption + " Open the image for full resolution.";
}

window.addEventListener("hashchange", showView);
showView();
