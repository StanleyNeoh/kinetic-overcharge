extends RefCounted

# Centres and radii in Godot metres. Local banks follow the architecture.
# Each record ends with RGB, optical density and drift in local coordinates.
const BANKS := [
	[[[-144,-10,-26],[98,36,75],"6dcbff",1.15,[.03,.04,.02]],[[263,48,174],[79,72,100],"dedff6",1.4,[.02,.02,.07]]],
	[[[-10,-80,88],[264,108,220],"ffd6bb",1.7,[.015,.02,.02]],[[-170,115,-130],[96,64,130],"ffdda3",.7,[.04,.02,.02]]],
	[[[185,-194,114],[88,131,72],"d6ebff",4.24,[.05,.047,.018]],[[277,-109,242],[86,104,78],"b8e2ff",3.43,[.05,.035,.013]],[[32,-263,-250],[96,138,70],"c5edff",3.98,[.05,.068,.023]],[[-29,15,64],[90,34,100],"cbecff",2.49,[.07,.02,.016]],[[48,39,-272],[76,109,77],"defeff",4.9,[.02,-.07,0]],[[-128,-173,119],[262,134,115],"f8fdff",4.25,[.022,.02,.01]],[[31,-37,-187],[91,143,117],"ceecff",3.88,[.036,.025,.012]],[[395,12,-129],[51,176,54],"bcf9ff",2.65,[.03,-.08,0]],[[73,35,-310],[32,176,85],"defdff",2.6,[.01,-.07,0]],[[-27,-117,-9],[172,115,158],"ceefff",2.7,[.014,.04,.01]],[[285,-70,-185],[135,126,68],"9fd5fa",2.2,[.05,.05,0]]],
	[[[278,21,-83],[64,55,64],"dec4a2",1.5,[.05,.09,.02]],[[-299,-75,40],[81,34,84],"98b5cf",1.35,[.03,.07,.01]]],
	[[[19,-142,209],[136,76,59],"8694de",1.04,[.04,.04,.04]],[[-74,-192,68],[111,83,249],"9391b9",2.24,[.028,.029,.01]],[[66,22,-168],[76,53,96],"ffc879",2.06,[.069,.009,.016]],[[6,-76,65],[173,117,264],"f3ad74",.65,[.024,.029,0]],[[-156,65,-109],[73,42,61],"ffbc86",1.3,[.02,-.04,.01]],[[-221,218,332],[75,153,68],"463442",3.3,[.07,.14,0]]],
	[[[4,17,9],[44,49,39],"8abfff",6.4,[.07,.18,.02]],[[42,120,-23],[18,36,25],"c7d4ff",4.24,[.03,.21,.03]],[[35,-43,10],[18,63,24],"69a6ff",4.,[.02,.12,0]],[[-25,79,-55],[26,51,23],"df9b6b",3.42,[.08,.128,0]],[[-7,-167,-9],[205,106,187],"518bd8",2.2,[.02,.04,0]],[[80,65,-95],[24,54,32],"b9ddf8",2.9,[.08,.14,0]],[[-136,48,176],[57,95,52],"779bd4",2.3,[.05,.12,0]]],
	[[[-85,-255,52],[34,17,37],"d5efff",4.46,[.19,.12,.04]],[[26,-256,171],[24,19,39],"bddbf1",3.89,[.19,.1,.04]],[[160,-255,153],[45,21,21],"c3ddee",4.2,[.12,.04,0]],[[0,-246,43],[238,39,225],"99c2e1",.89,[.06,.04,.03]],[[80,-163,-168],[90,52,83],"68b5dd",1.2,[.04,.04,.01]]],
	[[[-47,225,-261],[151,52,70],"c2d8f7",1.91,[.08,.014,.027]],[[38,54,188],[165,46,108],"ecf6ff",2.8,[.124,.01,0]],[[-50,-61,93],[262,124,222],"d9edff",2.6,[.04,.015,.018]],[[35,258,-317],[80,99,69],"e8efff",1.24,[.08,.086,.01]]],
	[[[-183,68,-16],[19,40,27],"badbff",1.6,[.16,.03,.04]]],
	[[[-100,-64,34],[187,73,168],"863eb4",1.65,[.02,.022,.024]],[[224,32,104],[43,76,49],"56bbe8",1.65,[.026,.10,.035]],[[-167,86,190],[18,37,19],"ff82c4",1.5,[.02,.12,.01]]]
]
const LAMPS := [
	[[[-144,39,-25],"32caff",4.,82.],[[-229,88,189],"c0ff8f",2.,74.]],
	[[[-148,242,-91],"ffb551",2.3,73.],[[22,192,-23],"ffb581",1.8,107.]],
	[[[-21,165,-14],"fdf9c3",1.3,120.],[[265,122,-168],"5ddfff",1.6,98.]],
	[[[-120,116,-69],"ffe190",2.8,128.],[[284,94,-78],"ffb738",2.9,82.]],
	[[[-135,101,-100],"ff8529",3.1,85.],[[171,107,-121],"ffd479",2.9,78.]],
	[[[-7,52,-9],"338dff",3.4,176.],[[-7,-156,-9],"337dff",2.5,160.],[[135,6,-118],"ff841e",3.7,93.],[[-129,84,92],"ff981d",2.8,112.]],
	[[[64,-157,-169],"ffa03b",4.1,113.],[[-180,-140,-21],"ff9926",3.3,111.],[[142,-144,120],"49d7ff",3.3,86.]],
	[[[55,293,-231],"ff9d36",2.3,85.],[[106,14,218],"ffb642",2.8,77.]],
	[[[-8,1,211],"b773ff",2.8,132.],[[-9,16,-179],"b3b5ff",2.6,116.]],
	[[[131,122,0],"26d9ff",3.7,65.],[[-128,99,111],"ff299d",3.,63.],[[47,129,-60],"ff54a0",2.2,52.]]
]

static func volumes(arena: Node3D, parent: Node3D, id: int):
	for data in BANKS[id]:
		var cloud := MeshInstance3D.new()
		var shell := BoxMesh.new()
		shell.size = arena.xyz(data[1])*2.
		cloud.position = arena.xyz(data[0])
		cloud.mesh = shell
		var fog := ShaderMaterial.new()
		fog.shader = preload("volume.gdshader")
		fog.render_priority = -60
		fog.set_shader_parameter("origin",cloud.position)
		fog.set_shader_parameter("radii",shell.size*.5)
		fog.set_shader_parameter("grain",arena.scan("rock_face_03"))
		fog.set_shader_parameter("colour",Color(data[2]))
		fog.set_shader_parameter("density",data[3])
		fog.set_shader_parameter("drift",arena.xyz(data[4]))
		cloud.material_override = fog
		cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(cloud)

static func lights(arena: Node3D, parent: Node3D, id: int):
	for data in LAMPS[id]:
		lamp(parent,arena.xyz(data[0]),data[1],data[2],data[3])
	for stop in arena.flight.stops:
		var tint: String = ["ceff74","ffe3ad","b8f4ff","ffd767","ffa454","ff9629","55b4ff","ffc980","c08aff","ff309e"][id]
		if id==9 and stop.sector!=1: tint="31dcff"
		lamp(parent,arena.xyz(stop.at)+Vector3(-10,6,-4),tint,1.9,34.)
	if id==0:
		lamp(parent,Vector3(-144,47,11),"28b8ff",11.,99.)
		lamp(parent,Vector3(-222,51,243),"ffe995",3.1,57.)
	if id==3:
		for site in arena.flight.sectors:
			var roof: Array=arena.flight.decks[site.levels.back()].at
			for sign in [-1,1]:
				lamp(parent,arena.xyz(site.center)+Vector3(0.,roof[1]-25.,sign*(site.size[1]*.32+9.)),"ff8d29",8.4,32.)
	if id==4:
		lamp(parent,Vector3(-166,146,-32),"ffb764",3.4,31.)
	if id==5:
		lamp(parent,Vector3(-16,68,38),"ff8a29",5.,24.)
		lamp(parent,Vector3(-126,142,-54),"ff8d37",3.72,27.)
		for h in [-232,-76,64,159]:
			for j in 3:
				var axis:=Vector3.FORWARD.rotated(Vector3.UP,j*TAU/3.+.4)
				lamp(parent,Vector3(-7,h+7,-9)+axis*48.,"ff8a29",4.,68.)
	if id==1:
		for site in arena.flight.sectors:
			lamp(parent,arena.xyz(site.at)+Vector3(-site.size[0]*.45,5,-4),"ffba74",3.2,30.)
	if id==8:
		for z in [-179,211]:
			for side in [-1,1]:
				lamp(parent,Vector3(-9+53*side,22,z),"ad59ff",5.66,58.)
	if id==9:
		for i in 4:
			lamp(parent,Vector3(109,110,-i*23),"09e7ff",4.,34.)
			lamp(parent,Vector3(153,110,-i*23),"39ceff",4.,34.)
		for j in 5:
			lamp(parent,Vector3(-212+j*12,66,207),"ffc24a" if j%2 else "ff402b",2.2,14.)
	if id in [3,5,6,7]:
		for site in arena.flight.sectors:
			var edge: Vector3=arena.xyz(site.at)
			lamp(parent,edge+Vector3(-33,-15,8),"ff9932",5.8,79.)

static func lamp(parent: Node3D, at: Vector3, tint: String, power: float, radius: float):
	var bulb := OmniLight3D.new()
	bulb.position = at
	bulb.light_color = Color(tint)
	bulb.light_energy = power*1.58
	bulb.omni_range = radius
	bulb.omni_attenuation = .54
	bulb.distance_fade_enabled = true
	bulb.distance_fade_begin = radius*3.
	bulb.distance_fade_length = radius
	parent.add_child(bulb)
