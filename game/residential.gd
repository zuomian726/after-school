extends RefCounted

const Lane=preload("res://game/residential_lane.gd")
const Neighbours=preload("res://game/neighbours.gd")
const ANCHOR=22
var app

func setup(owner):
	app=owner

# 同一个街景入口也供本街区的门牌列表调用。跨区交给镇上的统一导航。
func open() -> bool:
	return open_street(ANCHOR)

func open_street(area:int,near:int=-1) -> bool:
	if Book.inside or Book.area!=area or not Neighbours.STREETS.has(area):return false
	if near!=-1 and Neighbours.district(near)!=area:return false
	if Book.hero.school.pending>=0:
		app.hud()
		return false
	app.world.target=Vector2.INF
	app.clear("residential",Callable(app,"hud"))
	var lane=Lane.new()
	lane.name="ResidentialLane"
	app.ui.add_child(lane)
	lane.setup(app,area,near,open_street)
	return true
