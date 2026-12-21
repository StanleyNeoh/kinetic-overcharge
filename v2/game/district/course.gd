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
	return {"courses":Catalog.Flights.lines(Catalog.FOLDERS[id],site),
		"floor":site.floor_limit, "channels":site.channels}
