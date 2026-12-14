extends Control

# Logical outdoor pixels. The walk target, boarding radius and sign use one anchor.
const FEET={23:Vector2(956,504),24:Vector2(685,459),17:Vector2(695,529)}
const RANGE=94.0
const Motion=preload("res://game/film_motion.gd")
const INK=Color("382338")
const HONEY=Color("ffbf39")
const IVORY=Color("fff3cd")
const BLUE=Color("345581")
var phase=0.0
var leaving=false
var world
var done:Callable
var age=0.0

static func sign_point(area:int) -> Vector2:
	return FEET[area]+Vector2(78,-102)

static func near(area:int) -> bool:
	return not Book.inside and Book.area==area and FEET.has(area) and Book.pos.distance_to(FEET[area])<=RANGE

# The timetable clock pauses during the short door animation. The overlay
# belongs to the screen, so changing screens cancels its callback.
func play(app,depart:bool,callback:Callable):
	world=app.world
	leaving=depart
	done=callback
	phase=1.0 if depart else -2.0
	app.clear("bus",Callable() if depart else app.hud)
	name="BusMotion"
	app.ui.add_child(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_STOP
	world.queue_redraw()

func _process(delta:float):
	age+=delta
	var part=minf(1.0,age/.96)
	phase=lerpf(1.0,3.0,part) if leaving else lerpf(-2.0,0.0,part)
	world.queue_redraw()
	if part>=1:
		set_process(false)
		if done.is_valid():done.call()

static func _marker(w,area:int,open:bool):
	var p=sign_point(area)
	w.draw_set_transform(p,0,Vector2(2,2))
	w.draw_rect(Rect2(-12,48,25,4),Color("27173360"))
	w.draw_rect(Rect2(-3,8,6,41),INK)
	w.draw_rect(Rect2(-1,9,3,38),Color("90b5bb"))
	w.draw_rect(Rect2(-7,45,14,5),INK)
	w.draw_rect(Rect2(-5,45,10,2),Color("acb6bb"))
	w.draw_rect(Rect2(-17,-20,34,37),INK)
	w.draw_rect(Rect2(-19,-17,38,31),INK)
	w.draw_rect(Rect2(-16,-17,32,31),IVORY)
	w.draw_rect(Rect2(-15,-16,30,29),BLUE if open else Color("856574"))
	# Enamel bus pictogram with lamp pair, route panel and split windshield.
	w.draw_rect(Rect2(-10,-10,20,17),INK)
	w.draw_rect(Rect2(-8,-12,16,3),INK)
	w.draw_rect(Rect2(-9,-9,18,15),HONEY)
	w.draw_rect(Rect2(-7,-11,14,2),HONEY)
	w.draw_rect(Rect2(-4,-10,8,1),INK)
	for x in [-7,1]:
		w.draw_rect(Rect2(x,-7,6,7),INK)
		w.draw_rect(Rect2(x+1,-6,4,4),Color("8cdeec"))
		w.draw_rect(Rect2(x+1,-6,4,1),IVORY)
		w.draw_rect(Rect2(x,2,4,2),IVORY)
		w.draw_rect(Rect2(x+1,6,4,3),INK)
	w.draw_set_transform(Vector2.ZERO)
	if near(area):w.nameplate(p-Vector2(0,55),Book.pick("校车站","Bus stop"),true)

static func draw_stop(w,morning:Array,evening:Array):
	var area=Book.area
	if Book.inside or not FEET.has(area):return
	if area==24 and w.avenue.maple:
		var light=w.scenery.Palette.outdoor_modulate(w.scenery.climate)
		w.draw_texture_rect(w.avenue.maple,Rect2(80,-58,305,333),false,light)
		w.draw_texture_rect(w.avenue.maple,Rect2(425,22,231,250),false,light)
	var active=Book.today.school and Book.today.grade<4
	var phase_now=10.0
	var motion=w.get_parent().ui.get_node_or_null("BusMotion")
	if active:
		if motion:phase_now=motion.phase
		else:
			# Include the final drop-off even when nobody can board there.
			var am=0 if area==23 else 3 if area==24 else 7
			var delta=Book.hero.time
			for run in morning:
				if absf(delta-run-am)<=3:phase_now=delta-run-am
			for run in evening:
				if absf(delta-run-(7-am))<=3:phase_now=delta-run-(7-am)
	if phase_now>=-2 and phase_now<3:
		var approach=clampf(-phase_now/2.0,0,1)
		var away=clampf((phase_now-1.22)/1.78,0,1)
		var shift=1510*(away*away-approach*approach)
		var doors=smoothstep(-.24,0.0,phase_now)*(1.0-smoothstep(1.0,1.22,phase_now))
		var brake=1.0-smoothstep(.01,.52,maxf(approach,away))
		# Align the folding door just beyond the sign, clear of the avatar.
		var travel=(FEET[area].x-74-306+580+shift)/3.0
		Motion.bus(w,travel,8.0+w.elapsed,brake,doors,2.0,184 if area==24 else 306 if area==23 else 262)
	_marker(w,area,active)
