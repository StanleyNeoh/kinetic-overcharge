extends RefCounted

const Combat = preload("res://team_combat.gd")
const Pilot = preload("res://pilot.gd")
const Menu = preload("res://practice_menu.gd")
# Centre lane stays on the starting crosshair. The side targets face the same firing point.
const LINEUP = [["Operator",0.],["Hacker",-3.0],["Rogue",3.0]]
var game
var paths := {}
var inputs := {}
var speed := 1.
var age := 0

func add(id: int,role: String):
	var body := Pilot.new()
	game.add_child(body)
	game.configure_pilot(body)
	body.tool_id = id
	game.roster[id] = body
	game.bots[id] = preload("res://practice_bot.gd").new(false)
	game.teams.join(id,body,"",true)
	var p: Dictionary = game.teams.players[id]
	p.team = 1
	# Paths provide motion and prepare() queues any return fire. Only a
	# displaced target steps its pilot, always with the neutral team input.
	inputs[id] = [PI,0.,Vector2.ZERO,0]
	p.next = role
	if role == "Rogue": p.loadout.revolver = "Frontier"
	p.practice_spawn = Vector3(0,1,30)

func place(id: int,kind: int,base: Vector3,axis := Vector3.RIGHT,span := 6.,health := 100.):
	var p: Dictionary = game.teams.players[id]
	p.practice_spawn = base
	game.teams._spawn(p)
	if p.role == "Rogue" and game.training.map >= 4: p.slot = 1
	p.body.hp = health
	paths[id] = {"kind":kind,"base":base,"axis":axis,"span":span,"time":0.,"last":base,"health":health,"dead":false,"eliminated":false,"dodge":0.,"spawn":p.spawn_id,"physics":false,"returning":false}

func free_world(options: Dictionary):
	speed = [0.5,1.,1.5,2.][options.speed]
	var enabled := []
	for k in Menu.TYPES.size():
		if k not in options.disabled: enabled.append(k)
	if not enabled: return
	var count: int = [0,16,32,40][options.count]
	var a = game.arena
	var fixed := LINEUP.size() if 0 in enabled else 0
	var roles: Array = game.inventory.ROLES
	for i in count:
		var id := i+2
		if i < fixed:
			var role: String = LINEUP[i][0]
			var at := Vector3(LINEUP[i][1],.903,30)
			add(id,role)
			place(id,0,at)
			var facing := at.direction_to(game.pilot.spawn)
			var yaw := atan2(-facing.x,-facing.z)
			game.headings[id] = yaw
			game.teams.aim(id,yaw,0.)
			paths[id].lineup = true
			continue
		# The lineup already fills the first Dummy slot. Offset each repeat
		# so even a single enabled pattern cycles through all three pilots.
		var n := i-fixed
		var pattern := n+int(fixed>0)
		var index := pattern%enabled.size()
		var kind: int = enabled[index]
		var cycle := int(pattern/enabled.size())
		add(id,roles[(index+cycle)%roles.size()])
		var lane := n%9
		var row := int(n/9)
		var x := (lane-4)*21.
		# Keep the launch channel and both support columns clear.
		var base := Vector3(x,.903,[149,162,222,238,254][row])
		if n<4:
			# At z=32 the full lateral sweep crosses the starting pillars.
			base = Vector3([-28,29,-52,54][n],.903,26)
		if kind in [4,6,7]: base.y += 15+row*4
		place(id,kind,base,Vector3.RIGHT,9.)
		if kind==7:
			# The pendulum rotates around a fixed training mount. A real
			# tether here would apply a second constraint during knockback.
			var pivot: Vector3 = base+Vector3.UP*paths[id].span+game.ToolView.GRIP
			paths[id].pivot = pivot
			a.box(pivot+Vector3.UP*.18,Vector3(1.6,.36,1.6),a.ICE,false)
		paths[id].time = fmod(i*.47,2.4)
		a.label(base+Vector3.UP*4,Menu.TYPES[kind].to_upper(),a.ICE,.007,0. if n<4 else PI)
	if count==0: return
	for side in [-1,1]:
		var sign := Vector3(8*side,3,30)
		a.box(sign,Vector3(5.8,.94,.08),a.DARK,false)
		var words := "<  TURN LEFT    /    TARGET FIELD" if side < 0 else "TARGET FIELD    /    TURN RIGHT  >"
		a.label(sign+Vector3.BACK*.055,words,a.WHITE,.0027)
		a.label(Vector3(22*side,22,136),"TARGET FIELD",a.LIME,.022,PI)

# Pause the route while the ordinary pilot controller resolves a push or pull.
func displaced(p: Dictionary,path: Dictionary,dt: float) -> bool:
	var body: Pilot = p.body
	var pulled: bool = game.pilot.tethered and game.pilot.anchor_id==p.id
	if p.influence>0 or pulled:
		path.physics = true
		body.deployed = false
	if path.physics:
		if p.influence>0 or pulled or not body.ground or body.velocity.length()>.1:
			body.heal = 1.
			return true
		path.physics = false
		path.returning = true
	if path.returning:
		var next := body.position.move_toward(path.last,12.*dt*body.motion_rate)
		body.velocity = (next-body.position)/dt
		body.position = next
		body.ground = path.kind not in [3,4,5,6,7]
		path.returning = not next.is_equal_approx(path.last)
		return true
	return false

func move(id: int,path: Dictionary,dt: float):
	var p: Dictionary = game.teams.players[id]
	var b = p.body
	if not p.alive: return
	if path.spawn != p.spawn_id:
		path.spawn = p.spawn_id
		path.physics = false
		path.returning = false
		path.dead = false
		path.eliminated = false
		path.time = 0.
		b.hp = path.health
	if b.frozen: return
	if game.training.map==0 or p.influence or path.physics or path.returning:
		if displaced(p,path,dt): return
	path.time += dt*b.motion_rate*speed
	var t: float = path.time
	var u := fmod(t,2.4)/2.4
	var x := 0.
	var h := 0.
	match path.kind:
		1: x = 2*pingpong(t*.65,1.)-1
		2: x = sin(t*2.7)*.63+sin(t*6.4)*.36
		3:
			x = sin(t*1.8)
			h = 2.5*4*pingpong(t,1.)*(1-pingpong(t,1.))
		4:
			x = 2*u-1
			if t>=2.4 and game.training.map>=4:
				path.time = 0.
				path.axis = -path.axis
				x = -1.
			elif t>=2.4:
				b.disabled = true
				p.alive = false
				p.respawn = 24
				path.dead = true
				return
		5:
			x = 2*u-1
			h = 4*u*(1-u)*path.span*1.3
		6:
			x = sin(t*1.6)
			h = 12*cos(t*2.)
		7:
			var angle := 1.25*sin(t*1.7)
			x = sin(angle)
			h = path.span*(1.-cos(angle))
		8:
			for rocket in game.pilot.rockets:
				if rocket[0].distance_to(b.position)<18: path.dodge = 1. if b.position.x<=path.base.x else -1.
			x = lerpf(sin(t*2.)*.45,float(path.dodge),absf(path.dodge))
			path.dodge = move_toward(path.dodge,0.,dt*1.6)
		9: x = pingpong(t*.36,1.)
	var pos: Vector3 = path.base+path.axis*x*path.span+Vector3.UP*h
	b.position = pos
	b.velocity = ((pos-path.last)/dt).limit_length(42.)
	b.ground = path.kind not in [3,4,5,6,7]
	b.deployed = path.kind in [4,6]
	b.heal = 1.
	path.last = pos

func describe(id: int,state: Dictionary):
	var path: Dictionary = paths[id]
	if path.has("lineup"): state.lineup = true
	if path.has("pivot") and state.alive and not path.physics and not path.returning:
		state.anchor = path.pivot

func prepare(fire_level: int,wave: int):
	age += 1
	for id in paths:
		var path: Dictionary = paths[id]
		move(id,path,Pilot.DT)
		var p: Dictionary = game.teams.players[id]
		if not p.alive or not fire_level or age<60: continue
		var delta: Vector3 = game.pilot.position-p.body.position
		if delta.length()>100 or p.blind or p.body.ray(p.body.position,game.pilot.position):
			if p.charging: game.teams.action(id,"cancel_charge",{})
			continue
		var interval := maxi(36,155-40*fire_level-wave*8)
		if p.role == "Rogue":
			delta -= p.body.eye_offset
		var aim := delta.normalized()
		var yaw := atan2(-aim.x,-aim.z)
		game.headings[id] = yaw
		game.teams.aim(id,yaw,asin(aim.y))
		if p.role == "Rogue":
			if p.slot == 0: game.teams.action(id,"slot_2",{})
			elif (age+id*29)%interval == 0: game.teams.action(id,"fire",{})
			continue
		if (age+id*29)%interval: continue
		if p.role=="Hacker":
			game.teams.action(id,"fire",{})
		elif wave>0 and not p.missile and p.ammo[0]: game.teams.action(id,"ability1",{})
		else: game.teams.action(id,"fire",{})
