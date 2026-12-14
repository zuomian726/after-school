extends Control

signal moved(value:Vector2)
var pointer=-1
var axis=Vector2.ZERO
var outer_ring=false

func configure(level:int):
	var width=[148,180,211][level]
	size=Vector2(width,width)
	position=Vector2(22,695-width)
	mouse_filter=Control.MOUSE_FILTER_STOP

func aim(point:Vector2):
	var centered=axis==Vector2.ZERO
	axis=((point-size*.5)/(size.x*.38)).limit_length(1)
	# Separate enter/exit thresholds keep a resting thumb from switching
	# repeatedly between standing, walking and running.
	if axis.length()<(.18 if centered else .13):axis=Vector2.ZERO
	outer_ring=axis.length()>(.73 if outer_ring else .82)
	moved.emit(axis)
	queue_redraw()

func release():
	pointer=-1
	aim(size*.5)

func _input(event):
	if event is InputEventScreenTouch:
		if event.pressed and pointer==-1 and get_global_rect().has_point(event.position):
			pointer=event.index
			aim(event.position-global_position)
		elif not event.pressed and pointer==event.index:release()
		else:return
	elif event is InputEventScreenDrag and event.index==pointer:aim(event.position-global_position)
	else:return
	get_viewport().set_input_as_handled()

func _gui_input(event):
	if pointer>=0:return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:aim(event.position)
		else:release()
	elif event is InputEventMouseMotion and event.button_mask&MOUSE_BUTTON_MASK_LEFT:aim(event.position)

func _notification(what):
	if what==NOTIFICATION_WM_WINDOW_FOCUS_OUT:release()

func _draw():
	var center=size*.5
	var radius=size.x*.45
	var gold=Color("ffe4a2")
	draw_circle(center,radius,Color("3c2036a5"))
	draw_circle(center,radius,gold,false,3)
	if outer_ring:
		var angle=axis.angle()
		draw_arc(center,radius+4,angle-.58,angle+.58,18,Color("49dce5"),4)
	for direction in [Vector2.LEFT,Vector2.UP,Vector2.RIGHT,Vector2.DOWN]:
		var point=center+direction*radius*.81
		var left=direction.orthogonal()*radius*.09
		draw_polyline(PackedVector2Array([point+left-direction*7,point,point-left-direction*7]),gold,4)
	var knob=center+axis*radius*.61
	draw_circle(knob,radius*.38,Color("522139"))
	draw_circle(knob,radius*.34,Color("f7b353") if outer_ring else gold)
	draw_circle(knob,radius*.25,Color("ac3f4b"))
