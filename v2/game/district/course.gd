extends RefCounted
const District = preload("arena.gd")
const Catalog = preload("res://arena_catalog.gd")

static func options(q: Dictionary) -> Dictionary:
	return {"detail":q.decor>0, "background":q.decor==2, "surfaces":q.detail>0,
		"motion":q.water>0, "sky":q.detail>0, "shadows":q.shadows>0,
		"lights":q.lights>0,"haze":q.fog>0,"weather":q.weather>0,"volumes":q.clouds>0}

static func build(a, district: District) -> Dictionary:
	var id: int = a.arena_id
	var site := district.site
	a.footprints.append_array(site.footprints)
	return {"name":Catalog.TRIALS[id][0],"difficulty":Catalog.TRIALS[id][1],
		"description":Catalog.DESCRIPTIONS[id], "start":site.gates[0],"points":site.gates.slice(1),"radius":10.,
		"floor":site.floor_limit, "channels":site.channels, "alternatives":site.alternatives}
