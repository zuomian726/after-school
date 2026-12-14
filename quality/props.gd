extends SceneTree

var props
var attention
var book
var app
var rendered=0

# Record primitive bounds in the same 128-unit frame as the front atlas.
# This runs without a renderer and also detects stale transforms on fallback.
class Canvas:
	var life={"clock":2.0,"caller":-1}
	var elapsed=0.0
	var FACE_COLORS=[]
	var bounds=Rect2()
	var calls=0
	var transformed=false
	var pattern=0

	func record(rect:Rect2):
		bounds=rect if not calls else bounds.merge(rect)
		calls+=1
		pattern=pattern^hash(rect)

	func draw_set_transform(pos:Vector2,angle:float=0.0,scale:Vector2=Vector2.ONE):
		transformed=pos!=Vector2.ZERO or angle!=0 or scale!=Vector2.ONE

	func draw_rect(rect:Rect2,_color:Color):
		record(rect)

	func draw_line(a:Vector2,b:Vector2,_color:Color,width:float):
		record(Rect2(a,b-a).abs().grow(width*.5))

	func draw_circle(p:Vector2,r:float,_color:Color):
		record(Rect2(p-Vector2.ONE*r,Vector2.ONE*r*2))

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(2)
		return
	call_deferred("run")

func actor(task:int,act:int) -> Dictionary:
	return {"act":act,"step":0,"task":task,"walk":false,"gait":{"weight":0.0,"facing":0},
		"face":1,"pos":Vector2(300,420),"following":false,"talking":0.0,"listen_until":0.0}

func poses(c) -> bool:
	var examples=[
		[27,6,0,props.BOOK],[23,7,1,props.NOTES],[21,15,1,props.PAINT],
		[22,5,3,props.PHONE],[26,6,7,props.ROUTE],[12,1,7,props.ROUTE],
		[17,7,5,props.CAMERA],[35,7,5,props.CAMERA],[28,6,7,props.CUP],
		[5,4,10,props.WATER],[30,6,7,props.BREAD],[25,6,7,props.FLOWERS],
		[31,16,3,props.STICKS],[19,16,3,props.GUITAR],[3,5,2,props.TALK],
		[85,13,6,props.FAMILY],[86,13,1,props.FAMILY],[87,13,5,props.FAMILY]]
	for e in examples:
		var id=e[0]
		var a=actor(e[1],e[2])
		if props.kind(c,id,a)!=e[3]:return false
		var frames={}
		for frame in 48:
			c.elapsed=frame*.15625
			c.calls=0
			c.pattern=0
			a.face=1 if frame%2 else -1
			if not props.draw(c,id,a.pos,124,a) or c.calls==0 or c.transformed:return false
			var top=[-92,-77,-86][id-85] if id>=85 else -62
			if c.bounds.position.y<top or c.bounds.end.y>0 or c.bounds.size.x>78:return false
			frames[c.pattern]=true
		if frames.size()<2:
			push_error("Props still for "+str(id))
			return false
	return true

func guards(c) -> bool:
	var a=actor(7,5)
	c.calls=0
	for facing in [1,2,3]:
		a.gait.facing=facing
		if props.draw(c,17,a.pos,100,a):return false
	a.gait.facing=0
	a.walk=true
	if props.draw(c,17,a.pos,100,a):return false
	a.walk=false
	a.gait.weight=.2
	if props.draw(c,17,a.pos,100,a):return false
	a.gait.weight=0
	book.hero.classroom=0
	if props.draw(c,17,a.pos,100,a):return false
	book.hero.classroom=-1
	a.talking=4.0
	if props.kind(c,17,a)!=props.TALK:return false
	a.talking=0
	a.listen_until=3.0
	if props.kind(c,17,a)!=props.TALK:return false
	a.listen_until=0
	c.life.caller=17
	if props.kind(c,17,a)!=props.TALK:return false
	c.life.caller=-1
	if c.calls or c.transformed:return false
	for id in 88:
		var task=13 if id>=85 else 7
		for step in 4:
			var act=attention.activity(id,task,step,id,5)
			var test=actor(task,act)
			test.step=step
			props.draw(c,id,test.pos,155,test)
			if c.transformed:return false
	return true

# Also exercise the engine's own CanvasItem methods during a real draw
# callback. No texture readback or window is needed.
func draw_samples():
	for sample in [[12,1,7],[17,7,5],[19,16,3],[21,15,1],[25,6,7],[85,13,6],[86,13,2],[87,13,5]]:
		var a=actor(sample[1],sample[2])
		if props.draw(app.world,sample[0],Vector2(92+rendered*140,350),120,a):
			rendered+=1

func run():
	book=root.get_node("Book")
	book.reset()
	book.typeface=load("res://art/NotoSansCJKsc-Medium.otf")
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	props=load("res://game/activity_props.gd")
	attention=load("res://game/attention.gd")
	var c=Canvas.new()
	c.FACE_COLORS=app.world.FACE_COLORS
	var passed=true
	for check in [poses,guards]:
		if not check.call(c):
			push_error("Props check failed "+str(check))
			passed=false
	app.world.draw.connect(draw_samples,CONNECT_ONE_SHOT)
	app.world.show()
	app.world.queue_redraw()
	await process_frame
	await process_frame
	if rendered!=8:
		push_error("Props canvas draw count "+str(rendered))
		passed=false
	root.get_node("Music").silence()
	await create_timer(.24).timeout
	app.queue_free()
	await process_frame
	await process_frame
	if passed:print("PROPS PASS")
	quit(0 if passed else 1)
