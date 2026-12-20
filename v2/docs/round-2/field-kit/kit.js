"use strict";

const pilots = {
  trio: ["The trio", "Compare the pilots on one floor with the same camera. Switch between the earlier and current builds to see how their proportions changed."],
  hacker: ["Hacker", "A compact torso, narrow stance and long split coat. Check the angular eyelids with the visor off, then compare the fingertips against the optic."],
  operator: ["Operator", "A deep chest, broad shoulders and wide stance. Check the fist against the opposite gauntlet and the neck under the hairline."],
  rogue: ["Rogue", "A tapered jacket, long legs and staggered boots. Follow the coin toss and check the gaze under the swept fringe."]
};
const study = "../studies/ink-02/";
const group = "../../../concepts/round-2/characters/trio/";
const trioViews = {
  front: ["Lineup", group + "ink-02.png", "From left to right, Hacker, Operator and Rogue. All three stand at their exported heights."],
  before: ["Earlier", study + "body-before.png", "The earlier builds in the same positions. Compare shoulder width and the spacing between the boots."],
  side: ["Profile", study + "body-side.png", "Compare the depth of the chest, the sweep of the coat and the folded wings."],
  pose: ["Poses", study + "body-poses.png", "Hacker adjusts the visor, Operator braces the gauntlet and Rogue watches the coin."],
  eyes: ["Eyelids", study + "eye-comparison.png", "Drawing, earlier model and current model from left to right. Operator above, Hacker below."],
  concept: ["Ink drawing", group + "ink.png", "The selected full-figure concept for costumes and gestures."],
  hands: ["Equipment", group + "ink-hands.png", "First-person concepts for the scoped rifle, launcher and revolver with Ricochet Coin."]
};

function viewsFor(id) {
  if (id === "trio") return trioViews;
  const pilot = "../../../concepts/round-2/characters/" + id + "/";
  const rig = pilot + "ink-02/";
  const views = {
    front: ["Full body", rig + "views.png", "Front, profile and rear with wings folded. Each pilot is framed separately."],
    pose: ["Pose", rig + "pose.png", "The Portrait action rendered in Blender."],
    wings: ["Wings", rig + "flight.png", "Rear view at full deployment in Godot."],
    face: ["Face", rig + "profiles.png", "Orthographic Godot views matched to the portrait reference."],
    drawing: ["Drawing", pilot + "references/turnaround.png", "Green turnaround used for facial proportions and hair shape."],
    gaze: ["Gaze", study + id + "-gaze.png", "Both eyes turn 9° in each direction. The middle column shows the front view."],
    sculpt: ["Sculpt", study + id + "-sculpt.png", "Bare Blender sculpt from the front, three-quarter view and profile."],
    expression: ["Expression", study + id + "-rig.png", "Rest pose and two views of the facial controls in use."],
    turn: ["Body turn", rig + "turn.webp", "Full rotation in the signature pose."],
    bust: ["Head turn", rig + "bust.webp", "Head and collar through a complete turn."]
  };
  if (id === "hacker") views.gaze[2] += " The visor is hidden.";
  if (id === "operator") {
    views.nape = ["Bare neck", study + "operator-nape.png", "Previous sculpt above, connected neck below. Profile, rear and head turn with the hair and armour hidden."];
  }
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
  const [title, brief] = pilots[id];
  const [label, src, caption] = views[view];
  document.title = title + " · " + label + " · V2.2 Field kit";
  document.querySelector("#title").textContent = title;
  document.querySelector("#brief").textContent = brief;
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
  if (id === "trio") {
    files.replaceChildren(link("Pilot files", "../../../concepts/round-2/characters/README.md"),
      link("All comparisons", "gallery.html#models"));
  } else {
    const base = "../../../concepts/round-2/characters/" + id + "/ink-02/" + id;
    files.replaceChildren(link("Blender", base + ".blend"), link("GLB", base + ".glb"),
      link("Gallery", "gallery.html#" + id));
  }
  const art = document.querySelector("#art");
  art.alt = title + " · " + label + ". " + caption;
  art.src = src;
  document.querySelector("#full").href = src;
  document.querySelector("#caption").textContent = caption + " Open the image for full resolution.";
}

window.addEventListener("hashchange", showView);
showView();
