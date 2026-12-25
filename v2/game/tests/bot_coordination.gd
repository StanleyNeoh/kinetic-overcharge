extends SceneTree

const Coordinator = preload("res://bot_coordinator.gd")
const Teams = preload("res://team_match.gd")

var checks := 0
var failures := 0

func check(ok: bool, label: String):
	checks += 1
	if ok: return
	printerr("FAIL ",label)
	failures += 1

func context(mode: String, size: int, enemy := 4) -> Dictionary:
	return {"mode":mode,"team":0,"phase":"sandbox" if mode=="sandbox" else "live",
		"timer":0 if mode=="sandbox" else 1800, "wins":[0,0], "living":[size,enemy],
		"effective":[size,enemy],"reserved":[0,0],"hill_owner":-1,"holder":0,"escort":0,
		"locked":false,"home":Teams.BASES[0],"away":Teams.BASES[1],"threat":Vector3(2,1,-15)}

func reports(size: int) -> Array:
	var members := []
	for i in size:
		var pos := Vector3(2*(i%4)-3,1,40+i/4)
		members.append({"id":100+i,"slot":i+1,"spawn":1,"role":["Rogue","Operator","Hacker","Rogue"][i%4],
			"human":false,"position":pos,"velocity":Vector3.ZERO,"ground":true,"ready":true,
			"cover":true,"recovering":false,"hurt":false,"blocked":false,"carrying":false,
			"contact":0,"arrived":true,"retreat":pos+Vector3.BACK*14.})
	return members

func step(brain, tick: int, c: Dictionary, pilots: Array) -> Dictionary:
	for p in pilots: p.tick = p.get("sample_tick",tick)
	var orders: Dictionary = brain.plan(tick,c,pilots)
	for p in pilots:
		p.revision = orders.get(p.id,{}).get("revision",-1)
	return orders

func jobs(orders: Dictionary) -> Array:
	return orders.values().map(func(order): return order.job)

func scale() -> bool:
	# Pure simulation reports exercise the coordinator beyond the room cap.
	for mode in Teams.MODES+["sandbox"]:
		for n in [1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,24,40]:
			var c := context(mode,n,2 if n>8 else 11)
			var pilots := reports(n)
			var brain := Coordinator.new()
			var orders: Dictionary = brain.plan(1,c,pilots)
			var label := " %s x%d"%[mode,n]
			check(orders.size()==n,"one order per bot"+label)
			var group := {}
			for id in orders:
				var order: Dictionary = orders[id]
				group[order.squad] = group.get(order.squad,0)+1
				if order.partner:
					check(order.partner!=id and orders.has(order.partner),"living partner"+label)
				if n==1: check(not order.wait and not order.partner,"solo"+label)
			check(group.size()==ceili(n/4.),"squad count"+label)
			check(group.values().max()<=4 and group.values().max()-group.values().min()<=1,"balanced"+label)
			var reverse := pilots.duplicate()
			reverse.reverse()
			check(Coordinator.new().plan(1,c,reverse)==orders,"order independent"+label)
			check(brain.plan(31,c,reverse)==orders,"jobs stable"+label)
			if n>=5:
				pilots.pop_at(1)
				var smaller: Dictionary = brain.plan(32,c,pilots)
				check(smaller.size()==n-1 and not smaller.has(101),"departure"+label)
				for order in smaller.values():
					check(order.partner!=101,"stale dependency"+label)
			check(brain.plan(33,c,[]).is_empty(),"empty team"+label)
	return true

func roles() -> bool:
	var pilots := reports(4)
	var brain := Coordinator.new()
	var c := context("hill",4)
	var orders := step(brain,1,c,pilots)
	check(orders[101].job=="support" and orders[102].job=="watch","class fit")
	check(orders[100].lane != orders[103].lane,"split entry")
	pilots[0].position = Vector3(0,1,5)
	orders = step(brain,2,c,pilots)
	check(orders[100].job=="anchor" and "relief" not in jobs(orders),"healthy holder")
	pilots[0].hurt = true
	orders = step(brain,3,c,pilots)
	check(orders[100].job=="anchor" and orders[100].hold and "relief" in jobs(orders),"relieve wounded holder")
	pilots[1].position = Vector3(0,1,8)
	orders = step(brain,4,c,pilots)
	check(orders[101].job=="anchor" and orders[100].job!="anchor","relief actually inside")
	pilots[1].human = true
	orders = step(brain,5,c,pilots)
	check(not orders.has(101) and not "anchor" in jobs(orders),"human takes over")
	pilots[1].position.y = 8.1
	orders = step(brain,6,c,pilots)
	check(orders[100].job=="anchor","human overflies hill")
	pilots[0].recovering = true
	orders = step(brain,7,c,pilots)
	check(orders[100].job=="recover" and orders[100].partner==0,"recovery overrides hold")
	check("entry" in jobs(orders),"reopen entry")
	pilots = reports(4)
	c = context("ctf",4)
	orders = step(brain,8,c,pilots)
	check("steal" in jobs(orders) and "defend" in jobs(orders),"cover both bases")
	pilots[2].carrying = true
	c.escort = pilots[2].id
	orders = step(brain,9,c,pilots)
	check(orders[102].job=="carrier" and not orders[102].air and orders[102].ground,"carrier restriction")
	check("escort" in jobs(orders),"screen carrier")
	c.locked = true
	c.holder = 99
	orders = step(brain,10,c,pilots)
	check("intercept" in jobs(orders) and "escort" in jobs(orders),"recover and escort")
	c.phase = "break"
	check(step(brain,11,c,pilots).is_empty(),"round reset")
	return true

func push() -> bool:
	var c := context("hill",4)
	c.hill_owner = 1
	var pilots := reports(4)
	var brain := Coordinator.new()
	var orders := step(brain,1,c,pilots)
	var air: int
	var entry: int
	for p in pilots:
		match orders[p.id].job:
			"air":
				air = p.id
				p.duration = 76
			"entry":
				entry = p.id
				p.duration = 36
	check(orders[entry].wait and orders[air].wait and not orders[102].wait,"overwatch optional")
	pilots[1].ready = false
	orders = step(brain,2,c,pilots)
	check(orders[air].wait and orders[entry].wait,"wait for pressure")
	pilots[1].ready = true
	orders = step(brain,3,c,pilots)
	check(orders[entry].wait and not orders[air].wait and orders[air].air,"air departs first")
	for t in range(4,68):
		pilots[air-100].duration -= 1
		orders = step(brain,t,c,pilots)
		if t==36: check(orders[101].wait and orders[entry].wait,"staggered delay")
		if t==37: check(not orders[101].wait and orders[entry].wait,"support then entry")
	check(not orders[entry].wait and orders[entry].stage=="engage","coordinated arrival")
	var pair := reports(2)
	c = context("hill",2)
	c.hill_owner = 1
	brain.reset()
	orders = step(brain,1,c,pair)
	c.timer = 60
	orders = step(brain,2,c,pair)
	check(not orders[100].wait and not orders[101].wait,"last second contest")
	c.timer = 1800
	brain.reset()
	orders = step(brain,1,c,pair)
	pair[0].ready = false
	orders = step(brain,121,c,pair)
	check(not orders[100].wait and not orders[101].wait,"no endless staging")
	brain.reset()
	pair[0].ready = true
	orders = step(brain,1,c,pair)
	pair[1].recovering = true
	orders = step(brain,2,c,pair)
	check(orders[101].job=="recover" and not orders[100].wait,"abort lost air route")
	return true

func retreat() -> bool:
	for mode in ["deathmatch","elimination","lts","sandbox","hill"]:
		var c := context(mode,2)
		var pilots := reports(2)
		pilots[0].hurt = true
		var brain := Coordinator.new()
		var orders := step(brain,1,c,pilots)
		check(orders[100].wait and orders[101].job=="cover","first establish cover "+mode)
		var rev: int = pilots[1].revision
		pilots[1].revision = rev-1
		orders = step(brain,2,c,pilots)
		check(orders[100].wait,"stale revision refused")
		pilots[1].sample_tick = 1
		orders = step(brain,25,c,pilots)
		check(orders[100].wait,"expired signal refused")
		pilots[1].erase("sample_tick")
		orders = step(brain,26,c,pilots)
		check(not orders[100].wait and orders[100].point==pilots[0].retreat,"withdraw to previous safe point")
		pilots[0].arrived = false
		orders = step(brain,27,c,pilots)
		check(orders[101].job=="cover","wait for crossing")
		pilots[0].arrived = true
		pilots[0].ready = false
		orders = step(brain,28,c,pilots)
		check(orders[101].job=="cover","clear while reloading")
		pilots[0].ready = true
		orders = step(brain,29,c,pilots)
		check(orders[101].job=="withdraw" and orders[100].job=="cover","transfer cover")
		pilots[0].cover = false
		orders = step(brain,30,c,pilots)
		check(orders[101].stage!="regroup","smoke cancels transfer")
	return true

func failed_push() -> bool:
	var c := context("hill",4)
	c.hill_owner = 1
	var pilots := reports(4)
	var brain := Coordinator.new()
	var orders := step(brain,1,c,pilots)
	var entry: int
	for id in orders:
		if orders[id].job=="entry": entry = id
	orders = step(brain,2,c,pilots)
	check(orders[entry].wait,"ground entry follows the air pilot")
	pilots[entry-100].hurt = true
	orders = step(brain,3,c,pilots)
	check(jobs(orders).count("cover")==2 and jobs(orders).count("withdraw")==2,"retake into covered retreat")
	orders = step(brain,4,c,pilots)
	check(not orders[entry].wait,"wounded pilot first")
	orders = step(brain,5,c,pilots)
	var first := 0
	var last := 0
	for id in orders:
		var order: Dictionary = orders[id]
		if order.job=="withdraw" and not order.hold: first = id
		if order.job=="cover" and order.stage=="withdraw": last = id
	check(first!=0 and last!=0 and first!=entry,"separate guard exits")
	pilots[first-100].arrived = false
	orders = step(brain,6,c,pilots)
	check(orders[last].job=="cover","second guard waits")
	pilots[first-100].arrived = true
	orders = step(brain,7,c,pilots)
	check(orders[last].job=="withdraw","first guard clear")
	orders = step(brain,8,c,pilots)
	check("withdraw" not in jobs(orders) and "cover" not in jobs(orders),"regroup after final guard")
	return true

func split() -> bool:
	var c := context("hill",11,3)
	c.hill_owner = 1
	var pilots := reports(11)
	var brain := Coordinator.new()
	var orders := step(brain,1,c,pilots)
	for pilot in pilots:
		if orders[pilot.id].squad==1: pilot.ready = false
	orders = step(brain,2,c,pilots)
	var active := []
	for id in orders:
		if orders[id].job=="air" and not orders[id].wait: active.append(orders[id].squad)
		if orders[id].squad==0 and orders[id].job=="air": pilots[id-100].duration = 175
	check(active.size()==2 and 0 in active and 2 in active,"one stalled squad leaves other schedules intact")
	orders = step(brain,3,c,pilots)
	for order in orders.values():
		if order.squad==0: check(order.stage=="active","cancel lost overlap")
		if order.squad==2 and order.job=="entry": check(order.wait,"other approach unaffected")
	return true

func duties() -> bool:
	var c := context("ctf",3)
	var pilots := reports(3)
	var brain := Coordinator.new()
	pilots[0].hurt = true
	var orders := step(brain,1,c,pilots)
	check("defend" in jobs(orders) and "cover" in jobs(orders) and orders[100].wait,"protect home throughout retreat")
	c.locked = true
	c.holder = 87
	orders = step(brain,2,c,pilots)
	check("intercept" in jobs(orders) and "withdraw" not in jobs(orders),"recover the hammer immediately")
	pilots[0].hurt = false
	pilots[2].position = c.home
	pilots[2].human = true
	c.locked = false
	c.holder = 0
	orders = step(brain,3,c,pilots)
	check("defend" not in jobs(orders),"human present at home")
	pilots[2].ground = false
	orders = step(brain,4,c,pilots)
	check("defend" in jobs(orders),"reopen home guard")
	var rev: int = orders[100].revision
	pilots[0].spawn += 1
	orders = step(brain,5,c,pilots)
	check(orders[100].revision>rev,"respawn invalidates orders")
	var pair := reports(2)
	var push := Coordinator.new()
	c = context("ctf",2)
	c.timer = 1200
	check("air" in jobs(step(push,1,c,pair)),"tied pair sends support on the last attack")
	c.wins[0] = 1
	check("defend" in jobs(step(push,32,c,pair)),"winning pair protects the lead")
	c.holder = 87
	c.locked = true
	check("intercept" in jobs(step(push,33,c,pair)),"a thief interrupts the attack")
	c = context("deathmatch",2)
	pilots = reports(2)
	pilots[1].hurt = true
	c.threat = Vector3.ZERO
	orders = step(brain,6,c,pilots)
	check("cover" not in jobs(orders),"no promise without a known crossing")
	c = context("lts",2)
	c.timer = 60
	c.effective = [1,3]
	orders = step(brain,7,c,pilots)
	check("cover" not in jobs(orders),"no wait when behind on the last return")
	c.effective = [3,1]
	orders = step(brain,8,c,pilots)
	check("cover" in jobs(orders),"preserve a late lead")
	c = context("hill",2)
	c.hill_owner = 1
	c.timer = 300
	c.wins = [0,4]
	pilots = reports(2)
	orders = step(brain,9,c,pilots)
	check(not orders[100].wait and not orders[101].wait,"contest immediately when behind by four seconds")
	return true

func attack() -> bool:
	for mode in ["deathmatch","lts","elimination","sandbox","ctf"]:
		var c := context(mode,2)
		var pilots := reports(2)
		var brain := Coordinator.new()
		c.threat = Vector3(0,1,6)
		if mode=="ctf":
			pilots.append(reports(3)[2])
			pilots[2].human = true
			pilots[2].position = c.home
			for i in 2: pilots[i].position = c.away+Vector3(i*2-1,0,31)
		var orders := step(brain,1,c,pilots)
		var air := 100 if orders[100].job=="air" else 101
		var entry := 201-air
		check(orders[entry].job==("steal" if mode=="ctf" else "entry"),"low route "+mode)
		check(orders[entry].wait and orders[air].wait and orders[air].lane!=orders[entry].lane,"stage "+mode)
		orders = step(brain,2,c,pilots)
		check(orders[air].stage=="commit" and orders[air].air and orders[entry].wait,"air first "+mode)
		if mode=="ctf":
			check(not orders[air].has("attack"),"retain CTF routes")
		else:
			check(orders[air].attack==c.threat,"flank shared sighting "+mode)
		for tick in range(3,30):
			pilots[air-100].position.z -= .333
			orders = step(brain,tick,c,pilots)
		check(orders[entry].stage=="engage" and orders[air].stage=="engage","engage "+mode)
		if mode=="ctf":
			c.escort = entry
			pilots[entry-100].carrying = true
			orders = step(brain,30,c,pilots)
			check(orders[entry].job=="carrier" and orders[air].job=="escort","transition to escort")
		else:
			check(orders[entry].ground and orders[entry].attack==c.threat,"low entry "+mode)
			c.threat = Vector3.ZERO
			orders = step(brain,30,c,pilots)
			check(not orders[entry].has("attack") and orders[air].stage=="active","expired target "+mode)
		if mode!="sandbox":
			brain.reset()
			c.timer = 40
			c.escort = 0
			pilots[entry-100].carrying = false
			c.threat = Vector3(0,1,6)
			orders = step(brain,1,c,pilots)
			check(not orders[entry].wait and not orders[air].wait,"skip late setup "+mode)
	return true

func _initialize():
	for test in ["scale","roles","push","retreat","failed_push","split","duties","attack"]:
		if call(test)!=true: check(false,"incomplete "+test)
	print("BOT COORDINATION COMPLETE ",checks," checks, ",failures," failures")
	quit(int(failures>0))
