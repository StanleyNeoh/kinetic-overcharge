extends "res://tests/course.gd"

const Mode = Pilot.Modifier

func _initialize():
	await physics_frame
	session = preload("res://main.tscn").instantiate()
	root.add_child(session)
	session.set_physics_process(false)
	p = session.pilot
	await physics_frame
	session.inventory.role = "Operator"
	for id in range(Pilot.MODIFIER_MASK+1):
		session.modifier_id = id
		session.offline("")
		check(session.teams.settings.friendly == bool(id & Mode.FRIENDLY_FIRE),"friendly fire modifier")
		check(p.safe == bool(id & Mode.NO_IMPACT) and session.teams.settings.impact != p.safe,"impact modifier")
		check(p.utility_only == bool(id & Mode.GRAPPLE_ONLY),"grapple modifier")
		p.position = Vector3(0,100,0)
		p.ground = false
		p.step([0.0,0.0,Vector2.ZERO,0])
		check(session.assisted == (id != Mode.STANDARD),"record eligibility")
		if not (id & Mode.PERMANENT_WINGS):
			check(is_equal_approx(p.velocity.y,-0.25 if id & Mode.LOW_GRAVITY else -0.5),"gravity")
		else:
			p.step([0.0,0.0,Vector2.ZERO,Pilot.WING])
			check(p.deployed,"forced wings")
		p.step([0.0,0.0,Vector2.ZERO,Pilot.BOOST])
		check(p.hp == (100 if id & Mode.UNLIMITED_BOOST else 90),"boost cost")
		if not p.utility_only: continue
		session.team_view.select_slot(1)
		check(session.equipped_slot == 3,"locked utility")
		p.step([0.0,0.0,Vector2.ZERO,Pilot.USE_TOOL])
		check(p.tool_equipped and p.tool_cue == "Grapple" and p.rockets.is_empty(),"host tool")
		session.start_practice(false)
		check(session.teams.action(1,"fire",{}) != "","block fire")
		for body in session.roster.values(): check(body.modifier_id == id,"practice rule")
		session.offline("")
	session.modifier_id = Mode.LOW_GRAVITY
	check(not session.teams.settings.friendly,"switching modifiers disables friendly fire")
	p.arena_id = 8
	check(p.gravity == 15,"orbit does not stack")
	session.modifier_id = Mode.STANDARD
	check(p.gravity == 15,"orbit default")
	print("MODIFIERS failures=",failures)
	quit(int(failures > 0))
