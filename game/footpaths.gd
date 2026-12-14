extends RefCounted

# The walkable yard and the classroom use the same obstacle edges for tap,
# joystick and keyboard. Connect corners once per layout, never per frame.
var graph=AStar2D.new()
var limits:Rect2
var barriers:Array[Rect2]=[]
var corners:PackedVector2Array
var layout=-1

func prepare(room:int,world):
	if layout==room:return
	layout=room
	graph.clear()
	barriers.clear()
	corners.clear()
	if room==0:
		limits=Rect2(-640,275,2560,382)
		for block in Book.db.collision:
			var obstacle=Rect2(block.x*1.25,block.y*1.25,block.width*1.25,block.height*1.25).grow(5)
			barriers.append(obstacle.intersection(Rect2(72,0,1136,720)))
	elif room==2:
		limits=Rect2(71,322,1138,314)
		barriers.assign([Rect2(0,0,217,542),Rect2(694,0,586,389),Rect2(1047,454,233,266),Rect2(1160,281,120,180)])
	elif room==3:
		limits=Rect2(71,317,1138,319)
		barriers.assign([Rect2(0,0,351,502),Rect2(1095,436,185,284),Rect2(793,0,487,358)])
	else:
		limits=Rect2(57,304,1163,353)
		for i in 12:
			barriers.append(Rect2(world.desk_point(i)-Vector2(69,24),Vector2(138,48)))
	for block in barriers:
		var box=block.grow(2)
		for v in [box.position,box.end,Vector2(box.position.x,box.end.y),Vector2(box.end.x,box.position.y)]:
			if v!=v.clamp(limits.position,limits.end) or not walkable(v):continue
			_add(corners.size(),v)
			corners.append(v)

func walkable(point:Vector2) -> bool:
	for block in barriers:
		if block.has_point(point):return false
	return true

func nearest(point:Vector2) -> Vector2:
	var p=point.clamp(limits.position,limits.end)
	if walkable(p):return p
	var best=Vector2.INF
	var distance=INF
	for block in barriers:
		if not block.has_point(p):continue
		var outline=block.grow(1)
		for q in [Vector2(p.x,outline.position.y),Vector2(outline.position.x,p.y),Vector2(p.x,outline.end.y),Vector2(outline.end.x,p.y)]:
			var sq=p.distance_squared_to(q)
			if sq<distance and q.clamp(limits.position,limits.end)==q and walkable(q):
				distance=sq
				best=q
	if best.is_finite():return best
	return graph.get_point_position(graph.get_closest_point(p))

func clear_segment(a:Vector2,b:Vector2) -> bool:
	var low=a.min(b)
	var high=a.max(b)
	var normal=(b-a).orthogonal()
	var radii=normal.abs()*.5
	for block in barriers:
		if low.x>=block.end.x or high.x<block.position.x or low.y>=block.end.y or high.y<block.position.y:continue
		if absf((block.get_center()-a).dot(normal))<=block.size.dot(radii):return false
	return true

func _add(id:int,point:Vector2):
	graph.add_point(id,point)
	for k in corners.size():
		if clear_segment(point,corners[k]):graph.connect_points(id,k)

func route(a:Vector2,b:Vector2) -> PackedVector2Array:
	var start=nearest(a)
	var end=nearest(b)
	if clear_segment(start,end):return PackedVector2Array([end])
	var id=corners.size()
	_add(id,start)
	_add(id+1,end)
	var points=graph.get_point_path(id,id+1)
	graph.remove_point(id+1)
	graph.remove_point(id)
	return points.slice(1)

func slide(a:Vector2,b:Vector2) -> Vector2:
	var start=nearest(a)
	# Preserve a chair or an old save's exact spawn until the first movement.
	if start!=a:return start
	var end=b.clamp(limits.position,limits.end)
	if clear_segment(start,end):return end
	var x=Vector2(end.x,start.y)
	var y=Vector2(start.x,end.y)
	if clear_segment(start,x) and x!=start:return x
	if clear_segment(start,y) and y!=start:return y
	# Keep the last safe part of the step even at a low frame rate.
	var safe=start
	for i in 6:
		var middle=safe.lerp(end,.5)
		if clear_segment(start,middle):safe=middle
		else:end=middle
	return safe
