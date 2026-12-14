extends RefCounted

# 世界坐标由街区列、行和脚底坐标共同表示。相邻区块共用整条街和整片河岸。
# 镜头过河时两侧绘制同一个地物，只有地标和人物的索引需要更新。
const WIDTH=2560
const HEIGHT=2160
const LEFT=-640
const RIGHT=1920
const TOP=-360
const BOTTOM=1800
const SPINE=640

static func side_lane(x:float) -> float:
	return 0.0 if x<SPINE else 1280.0

static func edge_open(side:int) -> bool:
	if absi(side)==1 and Book.area%7+side not in range(7):return false
	return Book.opened(Book.area+side)

static func edge_delta(side:int) -> Vector2:
	return Vector2(side*WIDTH,0) if absi(side)==1 else Vector2(0,signi(side)*HEIGHT)

static func pavement(x:float,top:float) -> float:
	return lerpf(top,400.0,smoothstep(567,895,absf(x-SPINE)))

static func clamp_street(p:Vector2,top:float) -> Vector2:
	var point=p.clamp(Vector2(LEFT,TOP),Vector2(RIGHT,BOTTOM))
	var x=point.x
	var y=point.y
	var margin=absf(x-SPINE)
	if y>1220 and y<1710 and margin>62:
		point.y=1220 if y<=1465 else 1710
	elif y>657 and y<988 and margin>62:
		point.y=657 if y<=814 else 988
	elif y<=657 and y> -211 and absf(x-side_lane(x))>56:
		var edge=pavement(x,top)
		if y<edge:point.y=-211 if y<0 else edge
	return point

static func outdoors(old:Vector2,p:Vector2,top:float) -> Vector2:
	# 沿树篱走时可滑向开口；过桥时不会斜穿河面。
	if old.y> -211 and old.y<pavement(old.x,top) and p.y> -211 and p.y<pavement(p.x,top):
		var lane=side_lane(old.x)
		p.x=clampf(p.x,lane-56,lane+56)
	elif (old.y>657 and old.y<988 and p.y>657 and p.y<988) or (old.y>1220 and old.y<1710 and p.y>1220 and p.y<1710):
		p.x=clampf(p.x,578,702)
	return clamp_street(p,top)

# 水平道路与贯通小径依次交替。点击远处时按顺序走过每个路口。
static func band(at:Vector2,top:float) -> int:
	if at.y<=-211:return 0
	if at.y<pavement(at.x,top):return 1
	if at.y<=657:return 2
	if at.y<988:return 3
	if at.y<=1220:return 4
	if at.y<1710:return 5
	return 6

static func walk_path(origin:Vector2,point:Vector2,top:float) -> PackedVector2Array:
	var dest=clamp_street(point,top)
	var start=band(origin,top)
	var end=band(dest,top)
	var lane=side_lane(origin.x if start==1 else dest.x if end==1 else (origin.x+dest.x)*.5)
	var result=PackedVector2Array()
	if start==1 and end==1 and side_lane(origin.x)!=side_lane(dest.x):
		result.append(Vector2(side_lane(origin.x),-277))
		result.append(Vector2(side_lane(dest.x),-277))
	elif start!=end:
		var junctions=[Vector2(lane,-284),Vector2(lane,553),Vector2(640,621),Vector2(640,1023),Vector2(640,1188),Vector2(640,1750)]
		var direction=signi(end-start)
		for i in range(start,end,direction):
			result.append(junctions[mini(i,i+direction)])
	result.append(dest)
	return result
