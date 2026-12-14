extends RefCounted

# Coordinates are local to World. The camera translates World itself.
# Locations use the drawing baseline, not the hero's nearest walkable tile.
const Art=preload("res://game/site_activity.gd")
const AREA=[14,17,12,17,25,31,17,19]
const INSIDE=[true,false,false,true,false,false,true,false]
const BASE=[
	Vector2(848,346),Vector2(494,260),Vector2(975,396),Vector2(439,375),
	Vector2(1087,393),Vector2(970,400),Vector2(713,390),Vector2(864,495)
]
const FEET=[
	Vector2(848,418),Vector2(494,303),Vector2(975,433),Vector2(439,415),
	Vector2(1087,433),Vector2(970,434),Vector2(713,418),Vector2(864,547)
]
const LABELS=[
	["旧馆","Old gym"],["天台花园","Rooftop"],["湖边木屋","Lake cabin"],["走廊公告栏","Hall board"],
	["街角小摊","Market stall"],["露天球场","Street court"],["礼堂","Auditorium"],["公园救助角","Pet shelter"]
]
const WIDTH=[106,68,119,86,104,122,119,123]
const HEIGHT=[158,221,201,140,155,162,133,167]
var art=Art.new()

static func title(i:int) -> String:
	return Book.word(LABELS[i])

func _sites() -> Array:
	if Book.hero.get("classroom",-1)>=0:return []
	return Book.hero.get("together",{}).get("sites",[])

func _here(i:int) -> bool:
	return AREA[i]==Book.area and INSIDE[i]==Book.inside

# Leave passage placards, the locker and existing souvenirs available even
# before the new projects have been started. A seed prop is at least 76 px.
func _bounds(i:int,stage:int) -> Rect2:
	if stage==0:
		if i==1:return Rect2(BASE[i]+Vector2(-17,-91),Vector2(80,98))
		return Rect2(BASE[i]+Vector2(-43,-72),Vector2(86,80))
	var x:int=WIDTH[i]
	var h:int=HEIGHT[i] if stage==2 else mini(HEIGHT[i],117)
	var bounds:=Rect2(BASE[i]-Vector2(x,h),Vector2(x*2,h+7))
	if i==1:bounds=bounds.grow_individual(-12,0,4,0)
	return bounds

func tap(point:Vector2) -> int:
	var sites:=_sites()
	for i in mini(AREA.size(),sites.size()):
		if _here(i) and _bounds(i,sites[i]).has_point(point):return i
	return -1

func near(point:Vector2) -> int:
	var sites:=_sites()
	for i in mini(AREA.size(),sites.size()):
		if not _here(i):continue
		var delta:Vector2=(point-FEET[i]).abs()
		if delta.x<=91 and delta.y<=85:return i
	return -1

# The latest completed version controls the trim. Narrative outcomes stay
# independent of the construction option, including a later return.
func _choice(data:Dictionary,i:int) -> int:
	var plans:Array=data.get("build",{}).get("style",[])
	if i<plans.size() and plans[i]>0:return plans[i]
	var pages:Array=data.get("album",[])
	for j in range(pages.size()-1,-1,-1):
		var record:Array=pages[j]
		if record[1]==1 and record[2]==i:return record[3]
	return 0

func draw(w):
	var sites:=_sites()
	if sites.is_empty():return
	var visible:=Rect2(-w.position,Vector2(1280,720)).grow(32)
	var cursor:Vector2=w.get_local_mouse_position()
	var nearby:=near(Book.pos)
	for i in mini(sites.size(),AREA.size()):
		if not _here(i):continue
		var stage:int=sites[i]
		var rect:=_bounds(i,stage)
		if not visible.intersects(rect):continue
		var data:Dictionary=Book.hero.together
		var stories:Array=data.get("stories",[])
		var story_id:int=[0,1,1,1,1,0,2,2][i]
		var story:Dictionary=stories[story_id] if stories.size()>story_id else {}
		var choice:=_choice(data,i) if stage==2 else 0
		art.paint(w,BASE[i],i,stage,choice,story)
		w.draw_set_transform(Vector2.ZERO)
		var focus:bool=w.active and (nearby==i or rect.has_point(cursor))
		var marker:=Vector2(rect.get_center().x,rect.position.y+4)
		# Avoid the HUD when the camera comes right up to the rooftop.
		if marker.y+w.position.y<116:marker.y=rect.end.y-32
		if focus:
			w.nameplate(marker+Vector2(0,-5),title(i),true)
		elif stage<2:
			var phase:=fposmod(w.elapsed*.54+i*.13,1.0)
			var size:=2+roundi(4.0*sin(PI*phase))
			var p:Vector2=marker+Vector2(18,-roundf(5*phase))
			var color:=Color("ffda60") if stage==0 else Color("a4ffe1")
			w.draw_rect(Rect2(p.x-size,p.y-1,2*size+1,3),color)
			w.draw_rect(Rect2(p.x-1,p.y-size,3,2*size+1),color)
			w.draw_rect(Rect2(p.x-1,p.y-1,3,3),Color("fff9e4"))
