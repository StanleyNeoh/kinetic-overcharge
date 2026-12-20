// Metres. Site rows give name, east, south, width, depth, lowest public level,
// roof, footprint and purpose. Connections give the two site numbers, level and use.
const plans = [
{
  id: "overcharge", name: "Overcharge", type: "Flight test campus", size: [880,720],
  idea: "A runway on the west feeds a test ring. Aircraft return through maintenance and calibration on the east. The second flight line passes under the control tower.",
  run: "Dive from Flight Control to the runway, line up the ring, then bank over the recovery net towards the tunnel.",
  gap: "Keep the runway axis open from the launch hall through the ring.",
  sites: [
    ["Launch hall",218,594,232,124,-90,70,"hangar","The runway follows the hangar roof to a shaded underpass. An aircraft lift opens to the return line underneath."],
    ["Test ring",296,334,180,96,-130,164,"ring","The bridge crosses the aperture. Two inspection shoulders give access to its bearings."],
    ["Recovery hangar",370,105,224,108,-108,52,"hangar","A net gantry and brake house catch test craft. The apron faces back down the runway."],
    ["Flight Control",686,136,134,174,-54,320,"tower","A glazed control room overlooks both flight lines. A radio balcony wraps the blind side."],
    ["Wind tunnel",704,419,158,240,-204,112,"split","Twin ducts sit above a recessed intake yard. Fly between them or turn beneath the yard."],
    ["Calibration lab",482,570,150,142,-172,194,"court","Open instrument bays face the tunnel. The roof holds a tracking dish and a sheltered work yard."]],
  links: [[1,6,28,"Parts conveyor"],[6,5,-96,"Pressure service walk"],[5,4,84,"Observation gallery"],[4,3,36,"Crew return"],[3,2,-64,"Brake line"],[2,6,124,"Instrument span"]],
  course: [3,2,6]
},
{
  id: "vertigo", name: "Vertigo", type: "Cliffside business district", size: [720,680],
  idea: "A funicular arrives at a public lobby halfway up a pair of office towers. A hotel, a winter garden and a lower tram interchange each have an entrance at a different street level.",
  run: "Leave the hotel crown, pass through the open lobby and skim the tram roof before pulling up the far façade.",
  gap: "Keep the dive below the executive bridge clear down to the tram.",
  sites: [
    ["Funicular terminus",128,533,170,146,-250,48,"hangar","Cars arrive through the hillside. The departure canopy becomes the first public square."],
    ["Sky lobby",201,296,188,152,-128,228,"court","A brass arcade links a double-height reception hall to the funicular. Open both ends for flight."],
    ["Hotel crown",132,92,138,126,-70,404,"tower","The rooftop pool and setback service balconies give separate launch heights."],
    ["Winter garden",422,134,186,132,40,246,"court","Terraced gardens enclose a café atrium. Its planted rim hides a low transfer to the hotel."],
    ["Exchange tower",590,340,150,198,-196,352,"split","Two glazed office wings face the lobby across the drop. The executive bridge crosses high."],
    ["Tram interchange",458,568,262,110,-288,-48,"split","Parallel station roofs form the lower street. The space between tracks carries fast traffic."]],
  links: [[1,2,32,"Arrival concourse"],[2,5,186,"Executive bridge"],[2,3,146,"Hotel arcade"],[3,4,204,"Garden promenade"],[4,5,132,"Lunch passage"],[5,6,-152,"Staff entrance"],[6,1,-208,"Tram viaduct"]],
  course: [3,2,1]
},
{
  id: "freefall", name: "Freefall", type: "Hanging aqueduct", size: [890,800],
  idea: "The islands follow a water supply system. A spring feeds a reservoir and a temple bath. Below them, a mill and a harbour collect the falling water. Each landing is cut into stone.",
  run: "Follow the spillway over the bath, dive inside the shattered crown and recover beneath the mill arch.",
  gap: "Leave the crown hollow. Keep chains to its outside edge.",
  sites: [
    ["Spring sanctuary",174,134,192,156,92,354,"rock","A broken column walk follows a spring line. A chiseled forecourt overlooks the reservoir."],
    ["Header reservoir",467,119,214,142,64,264,"court","Sluice gates retain the highest pool. The masonry coping doubles as a narrow overlook."],
    ["Temple baths",735,265,174,202,-88,172,"ruin","Separate bathing courts stand on either side of the cascade. Their roofs shelter a low turn."],
    ["Shattered crown",418,391,262,204,-162,134,"ring","An open annulus of fallen arches surrounds the main drop. Its inside lip is the recovery edge."],
    ["Water mill",614,624,190,194,-286,44,"rock","Water wheels sit below the mill yard. Use the arched tailrace to turn back uphill."],
    ["Chain harbour",230,654,250,146,-314,-38,"ruin","Mooring towers flank a sunken quarry port. Its crane apron opens onto the lower mist."]],
  links: [[1,2,194,"Spring aqueduct"],[2,3,112,"Spillway"],[3,4,36,"Pilgrim crossing"],[4,1,112,"Cloister stairhead"],[4,6,-94,"Quarry causeway"],[6,5,-204,"Grain towpath"],[5,3,-64,"Mill race"]],
  course: [3,4,5]
},
{
  id: "velocity", name: "Velocity", type: "Two-way freight terminal", size: [880,570],
  idea: "Cargo enters by train, passes inspection, then travels to a dispatch shed. Empty carriers use a separate return track two streets lower. The two ends have different silhouettes.",
  run: "Accelerate along the loading sheds, dive under the dispatch crane and return through the empty-carrier trench.",
  gap: "Reserve the east–west slot between freight lines for the longest acceleration run.",
  sites: [
    ["Railhead",122,140,174,146,-160,60,"split","A pair of elevated tracks ends at a transfer crane. The train canopy provides a long firing line."],
    ["Customs shed",396,107,238,120,-54,154,"hangar","Yellow inspection ribs span drive-through bays. Service rooms occupy the roof edges."],
    ["Dispatch crane",731,166,196,166,-118,239,"court","A gantry straddles the dispatch apron. A control cabin commands the turn at the east end."],
    ["Sorting depot",694,443,226,128,-236,28,"hangar","Stacked container cells frame a sorting street. Descend through its crane slot."],
    ["Carrier workshop",403,395,158,150,-190,90,"split","Two repair sheds share a lowered service pit. Their office mezzanines overlook the return track."],
    ["Power house",128,451,150,134,-140,182,"tower","A transformer yard and chimney service ring mark the braking end of the circuit."]],
  links: [[1,2,24,"Inbound rail"],[2,3,72,"Customs conveyor"],[3,4,-60,"Dispatch lift access"],[4,5,-158,"Empty return"],[5,6,-86,"Maintenance passage"],[2,5,-32,"Inspection return"],[6,1,-42,"Feeder viaduct"]],
  course: [2,5,4]
},
{
  id: "rift", name: "Rift", type: "Broken mining crossing", size: [820,920],
  idea: "Two former mining towns face each other across a fault. The ore bridge snapped, so traffic detours through an upstream viaduct or the old workings below.",
  run: "Drop from the crusher past the snapped bridge, cut under the natural arch and rise through the quarry.",
  gap: "Keep the collapsed bridge gap open. The long route bends with the riverbed.",
  sites: [
    ["Upstream fort",338,122,262,148,-68,248,"rock","A customs fort guards the intact crossing. Cliff stairs link its upper square to the toll road."],
    ["Ore crusher",162,357,182,208,-134,308,"split","A rock hopper feeds the high bridge. The crusher roof steps down to the loading lip."],
    ["East abutment",650,329,192,194,-126,178,"ruin","The severed truss ends at a crane court. Tunnels cut through the ridge behind the crane."],
    ["Quarry town",598,591,232,164,-214,94,"court","Courtyards step out from the sandstone. The lower haul road passes through the foundations."],
    ["River arch",422,800,244,136,-288,62,"rock","A natural arch carries the old footpath. Shelter beside the lower pumping cavern."],
    ["Old workings",164,649,172,210,-240,12,"ruin","Timbered mine mouths open onto a rail shelf. A lift shaft climbs towards the crusher."]],
  links: [[1,2,136,"Upper haul road"],[1,3,88,"Toll viaduct"],[3,4,-16,"Town road"],[4,5,-104,"Pump gallery"],[5,6,-192,"Mine railway"],[6,2,-96,"Hoist service road"]],
  course: [2,1,3]
},
{
  id: "reactor", name: "Reactor", type: "Containment shaft", size: [620,660],
  idea: "A service street spirals down the shaft wall. Clean machinery sits high on the west side. The fuel crane and the shielded unloading bay share the east wall. Two bridges reach the core at different heights.",
  run: "Descend around the blue column, duck beneath the fuel bridge and exit between the coolant pumps.",
  gap: "Keep a vertical slot for the fuel crane and an open path around the core.",
  sites: [
    ["Turbine hall",111,178,138,196,-58,226,"hangar","A turbine casing splits the floor. The crane rail above it gives a second entrance from the shaft."],
    ["Exhaust stacks",298,84,154,102,74,304,"split","Paired fan housings vent hot air. Recessed inspection steps provide cover behind the grilles."],
    ["Fuel crane",512,170,118,168,-118,186,"tower","The hoist cabin overlooks the core. A shield wall separates the crane throat from the crew passage."],
    ["Transfer lock",482,487,172,204,-292,18,"court","A recessed unloading bay receives fuel beneath the crane. Its upper doors face the core."],
    ["Coolant pumps",148,503,188,186,-318,48,"split","Twin intake pits feed the lower manifold. The dry access road slips under a pipe header."],
    ["Core jacket",303,321,108,112,-254,160,"ring","A ceramic collar surrounds live plasma. Two maintenance lips face different service bridges."]],
  links: [[1,2,138,"Steam gallery"],[2,3,100,"Filter access"],[3,4,-58,"Hoist rail"],[4,5,-220,"Washdown main"],[5,1,-22,"Pump return"],[3,6,64,"Fuel bridge"],[5,6,-144,"Cooling manifold"]],
  course: [1,6,3]
},
{
  id: "undertow", name: "Undertow", type: "Offshore supply base", size: [900,700],
  idea: "Resupply ships enter from the south between two lines of storm piers. Cranes unload onto the drilling rig. A separate high route takes crews from the rig to shelter and airlift.",
  run: "Follow the shipping channel beneath the pipe bridge, climb the outside of the derrick and dive under the storm shelter.",
  gap: "Keep the ship entrance clear between the pier legs. Waves sit below all working levels.",
  sites: [
    ["Pilot wharf",139,563,196,128,-214,-72,"split","Two low berths receive pilot boats. Their sheltered waiting rooms sit under a concrete wave deflector."],
    ["Supply crane",209,321,226,146,-188,112,"hangar","A high cable drum overhangs the unloading shed. The leeward wall opens to a freight lift."],
    ["Drilling rig",434,130,202,162,-146,276,"tower","The derrick rises through the drill floor. Setback pipe racks let crews cross behind the wellhead."],
    ["Storm refuge",729,134,232,146,4,182,"hangar","An armoured canteen supports the evacuation helipad. The muster stair coils down a braced leg."],
    ["Substation",627,387,164,186,-126,96,"court","Electrical switch rooms surround a dry court. The cable gallery faces the cranes across the channel."],
    ["Dive bell",764,591,170,126,-224,-26,"ring","A workboat enters under the moon pool. A circular winch walk surrounds the open water."]],
  links: [[1,2,-132,"Supply ramp"],[2,3,42,"Pipe rack"],[3,4,114,"Evacuation bridge"],[4,5,48,"Crew passage"],[5,6,-78,"Dive umbilical"],[2,5,16,"Pipe bridge"],[3,5,-44,"Power conduit"]],
  course: [4,3,2]
},
{
  id: "avalanche", name: "Avalanche", type: "Alpine field station", size: [820,880],
  idea: "A cable lift carries samples up the west ridge. Across the valley a research station shares a rescue road with an avalanche shelter. A bore in the glacier connects the two sides below the snow.",
  run: "Launch from the summit, pass the orange lab and drop along the ribbed shed into the lower station approach.",
  gap: "Keep cables on the west ridge so the middle of the valley stays clear for rescue aircraft.",
  sites: [
    ["Lift base",168,741,232,160,-256,-24,"hangar","A vehicle ramp reaches the gondola shed. Ski patrol launches from the canopy above the queue."],
    ["Glacier bore",183,452,178,214,-326,78,"rock","A freight tunnel opens on the ice face. Its drill yard and survey ledge look across the valley."],
    ["Summit lift",112,144,152,176,42,368,"tower","A counterweight tower marks the ridge. The upper unloading apron leads onto an exposed snow traverse."],
    ["Weather lab",472,158,234,168,28,262,"court","Orange offices wrap a heated yard. Sample lockers sit under the dish terrace on the sheltered side."],
    ["Rescue hangar",684,384,190,188,-138,156,"hangar","The cliff hangar opens towards the pass. A refuelling canopy and beacon roof step down the slope."],
    ["Snow shed",542,652,280,206,-268,6,"split","Parallel concrete vaults carry the road through a slide path. Land on the drift roof or beside the tunnel."]],
  links: [[1,2,-182,"Sample tunnel"],[2,3,60,"Lift changeover"],[3,4,202,"Ridge traverse"],[4,5,86,"Emergency road"],[5,6,-70,"Shelter approach"],[6,1,-202,"Valley road"],[2,6,-238,"Subglacial haulway"]],
  course: [4,5,6]
},
{
  id: "orbit", name: "Orbit", type: "Orbital transfer yard", size: [900,760],
  idea: "Two transfer hoops line up on an arrival path. Dock workers move cargo down the west spine while passengers transfer to habitation on the east. A power truss keeps the solar wings clear of the approach.",
  run: "Line up both white hoops, roll under the arrivals concourse and swing back along the outside of the shipyard.",
  gap: "Keep an axial approach through both hoops. Route cross traffic above or below their centres.",
  sites: [
    ["Arrival hoop",442,591,242,100,-140,142,"ring","A lilac approach rim frames the docking axis. Crews can land on its lower service saddle."],
    ["Transfer hoop",441,201,188,84,-82,216,"ring","A narrower customs ring opens onto the passenger bridge. A raised inspection box overlooks the exit."],
    ["Drydock",155,493,210,330,-260,94,"split","Two repair arms grip a ship. The parts lift reaches the open keel channel from below."],
    ["Cargo spindle",191,141,172,164,-108,302,"tower","A rotating cargo store has docking collars on opposite sides. Its stacked doors face the drydock."],
    ["Transit hotel",729,197,228,216,20,316,"court","Cabins surround an earth-view garden. A baggage hall below the rooms leads into the customs ring."],
    ["Solar workshop",742,545,166,238,-196,64,"hangar","An insulated workshop houses sail motors. Land on the maintenance rail beside the fragile panels."]],
  links: [[1,3,-72,"Tug access"],[3,4,28,"Cargo spine"],[4,2,106,"Bonded freight"],[2,5,138,"Arrivals concourse"],[5,6,38,"Passenger spine"],[6,1,-114,"Power truss"],[2,3,-40,"Service bypass"]],
  course: [4,2,5]
},
{
  id: "neon-district", name: "Neon District", type: "Hillside night market", size: [740,660],
  idea: "A train opens onto a food street built on top of a wholesale market. Across the gap, a cyan tunnel enters a cinema halfway up its façade. Deliveries arrive from another street far below.",
  run: "Take off from the magenta food stalls, cut across the wet gap into the cyan tunnel and drop behind the cinema into the delivery alley.",
  gap: "Leave the diagonal jump from the market to the cinema open. Drop the delivery crossing beneath it.",
  sites: [
    ["Rail station",115,278,154,220,-108,168,"split","An elevated rail canopy catches rain. Commuters leave through a ticket hall facing the food street."],
    ["Night market",248,522,238,156,-206,88,"court","Magenta stalls line the roof. A produce auction opens to a truck street three storeys below its cold store."],
    ["Cinema arcade",501,239,180,194,-78,214,"hangar","A cyan marquee forms a real entrance. The tunnel passes under the screens to a second box office."],
    ["Broadcast tower",228,106,172,124,42,390,"tower","A relay mast rises above the studios. The lower news terrace connects to the station roof."],
    ["Chiller plant",592,516,184,192,-288,8,"split","Cooling pipes run along a sunken service road. Twin fan rooms shelter the rear delivery entrance."],
    ["Upper town",661,94,106,116,92,278,"tower","Apartments sit on a small uphill shopping street. The cinema roof is their neighbourhood square."]],
  links: [[1,2,62,"Food street"],[1,4,112,"Studio crossing"],[4,3,162,"Media arcade"],[3,6,182,"Upper street"],[3,5,-34,"Cooling main"],[5,2,-168,"Delivery road"],[2,3,-54,"Produce tram"]],
  course: [2,3,6]
}
];

// Flight lines are schematic plan projections. Each stop is a named surface
// on the matching course site, with its own elevation in metres.
const details = {
  overcharge: {
    colour: "#ccff47", line: "M686 136 C591 336 65 689 221 584 L296 334 Q335 184 370 105 C474 30 561 367 704 419",
    art: "White concrete against cobalt sky. Repeat the runway’s lime lamps inside the wind tunnel and on the brake house.",
    escape: "Use the shaded underpass, turn under the parts conveyor and climb the rear of the lab. The control room loses sight of you behind the tunnel.",
    test: "Can the tower see the whole recovery apron? Step the brake house forward if it can.",
    stops: [["Brake house roof",52],["Bearing bridge",12],["Lab yard",124]]
  },
  vertigo: {
    colour: "#ffb47a", line: "M132 92 C128 204 215 180 201 296 S252 564 458 568 Q642 554 590 340",
    art: "Brass arches catch the sunrise on each approach. Peach marble marks public squares against the lavender glass.",
    escape: "Slip behind the garden, cut below the high bridge and rise through the gap between the exchange wings. The hotel pool hides the final turn.",
    test: "Can a pilot below the lobby see both exits before the dive commits them to the tram line?",
    stops: [["Pool terrace",226],["Reception arcade",146],["Departure canopy",48]]
  },
  freefall: {
    colour: "#62ffda", line: "M467 119 Q710 115 735 265 C736 406 422 269 418 391 S558 624 614 624 Q487 757 238 657",
    art: "Broken limestone, green coping and bright falls pick out the watercourse. Silhouette the mooring chains against cloud.",
    escape: "Follow the quarry causeway down to the crane apron. Cross behind the hanging rock to reach the mill from its wheel side.",
    test: "Does mist obscure the inside lip of the crown before the pilot can pull out?",
    stops: [["Bath court",112],["Inner arch",36],["Mill yard",0]]
  },
  velocity: {
    colour: "#ffdc54", line: "M53 235 L652 235 C849 235 832 375 705 375 L424 395 C265 398 138 369 74 295",
    art: "Yellow loading ribs and white concrete frame blue shadows. Break the long wall with coloured containers and recessed bay lights.",
    escape: "Turn down through the customs inspection pit to reach the workshop. Rejoin from behind the transformer yard before the next train canopy.",
    test: "Can a pursuer cut across through customs without the shortcut dominating the long straight?",
    stops: [["Inspection yard",72],["Repair mezzanine",14],["Sorting street",-60]]
  },
  rift: {
    colour: "#ff8765", line: "M162 357 Q342 263 415 392 C500 510 293 693 422 800 C572 882 700 644 598 591 L650 329",
    art: "Rusted red trusses frame the sunset. Repeat their diagonal braces at the mine lift. Pale sandstone picks out the intact arch.",
    escape: "Climb the hoist to the west bridge stub or take the toll road to the eastern crane. The fort hides the crossing from the crusher.",
    test: "Do the snapped ends read as launch lips while the intact high road still looks continuous?",
    stops: [["Loading lip",136],["Toll square",88],["Crane court",28]]
  },
  reactor: {
    colour: "#5abcff", line: "M111 178 C209 19 550 102 520 318 S132 572 149 316 C155 162 447 141 433 338 Q429 429 302 417 Q196 395 148 546",
    art: "Amber rails wrap the dark steel wall. Reserve electric blue for the column and its reflections inside each intake.",
    escape: "Duck through the turbine casing and use the outer filter passage to flank the fuel crane. The shield wall blocks the view from the core.",
    test: "Is there room to bank between crane rail and plasma without losing sight of the next opening?",
    stops: [["Gantry landing",138],["Upper collar",64],["Crane throat",-18]]
  },
  undertow: {
    colour: "#73e8ff", line: "M362 671 Q441 398 416 252 C381 64 473 44 558 138 Q718 262 762 134 L852 222",
    art: "Cyan waterline markers repeat on the dive bell and wharf. Warm cabin lights sit above wet, rust-stained braces.",
    escape: "Approach from the dive bell, hide under the switch rooms and rise beside the cable drum. Piers screen the ascent from the helipad.",
    test: "Can a low pilot tell the ship channel from the braces in rain and spray?",
    stops: [["Helipad",182],["Drill floor",42],["Unloading shed",-32]]
  },
  avalanche: {
    colour: "#c1ebff", line: "M112 144 Q247 83 472 158 Q624 220 475 389 C361 505 564 531 542 652 Q472 775 168 741",
    art: "Echo the weather lab’s orange band at both lift stops. Dark concrete ribs and amber lamps separate the road from snow.",
    escape: "Enter the bore from the lift base, emerge under the snow shed and rise behind the hangar. Its beacon marks the blind corner.",
    test: "Can the hangar roof and the snowy road be distinguished against the bright ridge at flight speed?",
    stops: [["Sample yard",86],["Beacon roof",156],["Shelter entrance",-70]]
  },
  orbit: {
    colour: "#bcadff", line: "M442 724 L442 201 C442 28 204 36 118 196 Q44 389 68 640",
    art: "White hull panels and lilac guidance lights separate the two rings from the planet. Yellow latches mark the service side.",
    escape: "Approach along the solar workshop’s shaded side, thread the hotel garden and turn onto the freight collar behind customs.",
    test: "When both hoops overlap in view, can the pilot still identify the nearer bridge and the far exit?",
    stops: [["Freight collar",106],["Customs box",38],["Garden entrance",138]]
  },
  "neon-district": {
    colour: "#ff73e4", line: "M248 522 Q291 428 501 239 C609 138 647 237 630 351 L592 516 Q499 612 359 548",
    art: "Rain catches magenta on the food street and cyan at the box office. Reuse each colour on the corresponding lower street entrance.",
    escape: "Take the lower produce tram, use the fan rooms to break sight and climb the cinema’s rear stairs. The upper street comes out above the marquee.",
    test: "From the auction entrance, can a pilot recognize the same market overhead and find the cinema without following a sign?",
    stops: [["Food street",62],["Box office",106],["Shopping street",182]]
  }
};
