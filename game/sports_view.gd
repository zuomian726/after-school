extends Node2D

const INK := Color("191633")
const GOLD := Color("ffcf46")
const CREAM := Color("fff4d2")
const MINT := Color("49dce5")
const CORAL := Color("ff7962")
const HOME := Color("f75241")
const AWAY := Color("2264a3")
const KIT := [HOME,HOME,AWAY,AWAY,Color("e4a338")]
const FACE := ["ffc598","b56b4e","ffbd82","ffc699","ffce9b","fac08d","995036","f0b177","b16a47","ffcc92","995536","b56445","ffbb86","975137","f6b982","ffcf9d","b67452","f9bb8b","ffc093","eeae7c","ffd2a1","ad6147","ffd49b","fcb37f","ae6045"]
# Original two-pixel heads with a shared neck pivot. Body movement and
# facing still follow actual displacement, even after swapping teammates.
const HAIR = ["672c37","352337","522944","c75736","754337","763b2c","2f263e","583149","e1a83a","2b2841","a03843","663031","493149","aa552f","563043","8e394a","463553","bc7833","332b46","562c35","6b342d","292040","744646","8e393a","422139"]
const LONG = [0,2,3,4,7,8,11,13,15,16,17,20,21,24]
var side_hold := [0.0,0.0,0.0,0.0,0.0]
var turn_time := [0.0,0.0,0.0,0.0,0.0]
var c
var font:Font
var feet:Array[Vector2] = []
var gait := [0.0,1.7,.3,1.4,0.0]
var motion:Array[Vector2] = []
var stride_px := [40.0,40.0,40.0,40.0,40.0]
var facing := [1,1,-1,-1,-1]

func setup(court,typeface:Font):
	c = court
	font = typeface
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST

func _positions() -> Array[Vector2]:
	return [c.point,c.mate,c.rival,c.runner,Vector2(574,c.goalie)]

func reset_poses():
	feet = _positions()
	motion.resize(feet.size())
	motion.fill(Vector2.ZERO)
	side_hold.fill(0.0)
	turn_time.fill(0.0)
	facing = [1,1,-1,-1,-1]
	queue_redraw()

func update_poses(dt:float):
	if dt <= 0: return
	var current := _positions()
	for i in feet.size():
		var step := current[i] - feet[i]
		var distance := step.length()
		var speed := distance / dt
		# 冲刺时增大步幅。停步只收脚，原地或换人不累计步数。
		if distance > 0:
			stride_px[i] = 32.0 + speed * .22
			gait[i] = fmod(gait[i] + TAU * distance / stride_px[i],TAU)
		var target := step.normalized() * minf(1.0,speed / 135.0)
		motion[i] = motion[i].move_toward(target,dt * 14.0)
		if i == int(c.teammate_controls):
			if absf(motion[i].x) > .16: facing[i] = int(signf(motion[i].x))
		else:
			_orient(i,step.x,distance,dt)
	feet = current

func _orient(i:int,dx:float,distance:float,dt:float):
	# 进入侧身与转回正脸用不同角度，防止斜跑和短暂停球时来回切图。
	var threshold := .40 if side_hold[i]>0 else .62
	if distance<6.0*dt or absf(dx)<distance*threshold:
		side_hold[i] = maxf(0,side_hold[i]-dt)
		turn_time[i] = 0.0
		return
	var direction := int(signf(dx))
	turn_time[i] = turn_time[i]+dt if direction!=facing[i] else 0.0
	if side_hold[i]<=0 or turn_time[i]>=.06:
		facing[i] = direction
		turn_time[i] = 0.0
	side_hold[i] = .18

func _box(x:float,y:float,w:float,h:float,color:Color):
	draw_rect(Rect2(roundf(x),roundf(y),maxf(1,roundf(w)),maxf(1,roundf(h))),color)

func _ellipse(p:Vector2,rx:float,ry:float,color:Color,stroke:float = -1.0):
	draw_set_transform(p,0,Vector2(1,ry/rx))
	draw_circle(Vector2.ZERO,rx,color,stroke < 0,stroke)
	draw_set_transform(Vector2.ZERO)

func _dashes(a:Vector2,b:Vector2,color:Color):
	var d := a.distance_to(b)
	if d < 7: return
	var unit := (b-a) / d
	for i in range(0,int(d)-5,10):
		var p := (a+unit*i).round()
		draw_line(p,(p+unit*5).round(),color,2)

func _star(at:Vector2,size:int,paint:Color):
	_box(at.x-size,at.y-1,2*size+1,3,paint)
	_box(at.x-1,at.y-size,3,2*size+1,paint)

func _draw():
	if feet.is_empty(): return
	_stands()
	if c.wait <= 0: _routes()
	var actors := [0,2]
	if c.sport != 4: actors.append(1)
	if c.defense: actors.append(3)
	if c.sport == 2 and not c.defense: actors.append(4)
	actors.sort_custom(func(a,b): return feet[a].y < feet[b].y)
	for i in actors:
		_ellipse(feet[i]+Vector2(2,-1),15,4,Color("241e3955"))
	_ellipse(c.ground,clampf(7-c.height*.042,3,7),2.5,Color("2a183c75"))
	_ellipse(c.point,17,7,INK,4)
	_ellipse(c.point,17,7,GOLD,2)
	if c.sport != 4:
		_ellipse(c.mate,14,5,BLUE_DARK,3)
		_ellipse(c.mate,14,5,MINT,2)
	for i in actors: _athlete(i)
	_ball()
	_effects()
	_hud()

const BLUE_DARK := Color("193045")
func _stands():
	# 两侧看台挥动小旗，得分时反应更快。
	for n in 6:
		var x := 34 + n * 110
		var lift := roundi(2.5 * sin(c.age*5 + n*1.8)) - (4 if c.wait > 0 and c.won else 0)
		draw_line(Vector2(x,45),Vector2(x+3+lift,27+lift),INK,1.3)
		for i in 4:
			_box(x+4+i*3+lift,27+lift+i,3,8-i*2,HOME if n%2 else GOLD)
		_box(x+5+lift,29+lift,3,3,CREAM)

func _ring(pos:Vector2,radius:float,progress:float,ready:bool):
	var color := GOLD if ready else CREAM
	_ellipse(pos,radius,radius*.8,Color("ffe56c40") if ready else Color("fff2cb2a"))
	_ellipse(pos,radius,radius*.8,INK,3.5)
	_ellipse(pos,radius,radius*.8,color,2)
	var r := radius + 17*(1-clampf(progress,0,1))
	for i in 4:
		var a := PI * .5 * i
		draw_set_transform(pos,0,Vector2(1,.8))
		draw_arc(Vector2.ZERO,r,a-.32,a+.32,10,color,2.6)
		draw_set_transform(Vector2.ZERO)
	_star(pos,4,INK)
	_star(pos,3,color)

func _routes():
	if c.phase=="alley":
		_ring(c.landing,44,c.flight/.65,c.flight>=.65)
		_dashes(c.point,c.landing,GOLD)
		return
	if c.pointer != Vector2.INF and c.point.distance_to(c.pointer)>12:
		_ellipse(c.pointer,7,4,CREAM,2)
		_dashes(c.point,c.pointer,Color("fff8d2a1"))
	if c.defense:
		var radius:float = c.steal_range() * (.86 if c.phase == "rival_pass" else 1.0)
		var close:bool = c.zone_distance(c.ground) <= radius and c.recovery <= 0
		_ring(c.ground,radius,1,close)
		_dashes(c.rival,c.runner,CORAL if c.phase == "rival_pass" else Color("ffece583"))
		return
	if c.net_sport():
		var target:Vector2 = c.attack_target(c.aim)
		for sign_y in [-1,1]:
			var mark:Vector2 = c.attack_target(sign_y)
			_ellipse(mark,19,9,Color("28173488"),3)
			_ellipse(mark,18,8,GOLD if c.aim == sign_y else Color("fff3be89"),2)
			if c.aim == sign_y: _star(mark,4,GOLD)
		if c.phase in ["incoming","set","bounce","dig"]:
			var pos:Vector2 = c.set_target() if c.phase=="dig" else c.ground if c.phase=="bounce" else c.landing
			var open:bool = c.phase!="dig" and c.flight>=c.ready_time()
			_ring(pos,c.reach(),0.0 if c.phase=="dig" else c.flight / maxf(.001,c.ready_time()),open)
			if c.sport == 1 and c.phase == "incoming":
				var zone := Vector2(294,c.target_lane)
				_box(zone.x-21,zone.y-21,40,42,Color("ffd97780") if c.can_block() else Color("233c514e"))
				draw_rect(Rect2(zone-Vector2(21,21),Vector2(40,42)),GOLD if c.can_block() else CREAM,false,1.5)
			if c.phase=="set" or c.sport==4: _dashes(pos,target,Color("ffeb9b99"))
		return
	if c.phase == "rebound":
		_ring(c.landing,37,c.flight/.58,c.flight >= .58)
		return
	if c.phase == "carry":
		if c.sport != 3 or not c.passes:
			var closest := Geometry2D.get_closest_point_to_segment(c.rival,c.point,c.mate)
			var blocked:bool = closest.distance_to(c.rival) < 19
			_dashes(c.point,c.mate,CORAL if blocked else Color("23566ca1"))
		if c.sport == 2:
			_dashes(c.ball,Vector2(594,c.goal-8),Color("fff9ccc7"))
			var p := Vector2(594,c.goal-8)
			draw_circle(p,9,INK)
			draw_circle(p,7,GOLD)
			draw_circle(p,3,HOME)
		if c.sport == 3:
			_box(550,85,4,179,GOLD)
			for i in 3:
				var p := Vector2(508 + 11*i,175)
				draw_polyline(PackedVector2Array([p+Vector2(-5,-8),p+Vector2(2,0),p+Vector2(-5,8)]),Color("fff4b3b5"),3)
		if c.point.distance_to(c.rival) < 67: _ellipse(c.rival,21,9,CORAL,2)
	elif c.phase == "pass":
		_dashes(c.ground,c.landing,CREAM)
		_ring(c.landing,23,c.flight,c.flight>=c.catch_window())

func _who(i:int) -> int:
	var round_id:int = c.turn - int(c.wait>0)
	var teammate:int = Book.db.teams[c.sport].players[round_id % 3]
	if i == 0: return teammate if c.teammate_controls else -1
	if i == 1: return -1 if c.teammate_controls else teammate
	if i == 4: return 23
	var second:bool = (i==3) != c.rival_swapped
	return 16 + (c.sport + round_id + (3 if second else 0)) % 7

func _limb(a:Vector2,b:Vector2,color:Color,width:float):
	draw_line(a,b,INK,width+2)
	draw_line(a,b,color,width)
	draw_circle(b,(width+1)*.5,INK)
	draw_circle(b,(width-1)*.5,color)

func _head(who:int,shift:Vector2,profile:bool):
	var look:Dictionary=Book.hero.look
	var skin=Color(Book.db.skin[look.skin]) if who<0 else Color(FACE[who])
	var locks=Color(Book.db.hair[look.hair]) if who<0 else Color(HAIR[who])
	var long_hair=look.get("long",false) if who<0 else who in LONG
	var glasses=look.get("glasses",false) if who<0 else who in [7,12,18]
	var style=int(look.get("style",0)) if who<0 else who%5
	var x=int(shift.x)+(2 if profile else 0)
	var y=int(shift.y)-54
	var sweat=GOLD if who<0 else MINT if who%2 else HOME
	var flutter=roundi(sin(c.age*14+who)*2)
	if long_hair:
		_box(x-17,y+6,12,19+flutter,INK)
		_box(x-15,y+8,8,15+flutter,locks)
		_box(x-20,y+9,6,8,INK)
		_box(x-18,y+10,5,5,locks)
		_box(x-16,y+8,7,3,sweat)
	_box(x-10,y,20,26,INK)
	_box(x-13,y+4,26,18,INK)
	_box(x-8,y+23,16,5,INK)
	_box(x-10,y+8,21,13,skin)
	_box(x-7,y+19,15,6,skin)
	_box(x-10,y+10,4,11,skin.darkened(.24))
	_box(x-12,y+15,5,5,skin)
	_box(x-10,y+2,20,9,locks)
	_box(x-11,y+5,6,10,locks)
	_box(x-7,y+3,10,2,locks.lightened(.32))
	match style%5:
		0:
			for i in 3:_box(x-9+i*6,y+8,4,5-i,locks)
		1:
			for i in 4:
				_box(x-10+i*5,y-3+i%2,6,5,INK)
				_box(x-8+i*5,y-1+i%2,3,5,locks)
		2:
			_box(x-9,y+9,14,5,locks)
			_box(x+3,y+10,4,6,locks)
		3:
			_box(x-5,y-4,14,6,INK)
			_box(x-3,y-2,10,6,locks)
			_box(x+9,y+5,5,5,locks)
		_:
			_box(x-11,y+7,22,4,sweat)
			_box(x-11,y+7,22,1,CREAM)
	if c.sport==3:
		_box(x-14,y-1,25,13,INK)
		_box(x-12,y+1,21,9,HOME if who<0 else AWAY)
		_box(x-5,y+1,4,9,CREAM)
		_box(x-13,y+9,8,10,INK)
		_box(x-11,y+11,4,6,GOLD)
		_box(x+4,y+19,12,2,INK)
		_box(x+14,y+14,2,7,INK)
	var blink=fposmod(c.age+.41*who+12.0,3.4)<.09
	for side in [-1,1]:
		var ex=x+(4 if profile else 1)+side*5
		_box(ex-2,y+13,5,2,INK)
		_box(ex-1,y+15,3,2 if blink else 5,INK)
		if not blink:_box(ex,y+15,1,2,CREAM)
		if glasses:draw_rect(Rect2(ex-4,y+13,9,8),INK,false,1)
	_box(x+(2 if profile else -1),y+22,6,2,INK)
	if c.hot>0 or c.charged_ball:
		_box(x+2,y+22,3,2,HOME)

# 支撑脚相对髋部后移，抵消球场位移。离地后先屈膝收脚，再向前送。
func _footstep(phase:float,cycle:float,axis:Vector2,pace:float) -> Vector2:
	# 斜向和纵深步幅按透视缩短，到达腿长上限即离地。
	var reach := 7.5 * pace / (1.0 + 1.5*absf(axis.y))
	var contact := reach / cycle
	if phase <= contact or phase >= 1.0-contact:
		return -axis * (phase if phase < .5 else phase-1.0) * cycle
	var t := (phase-contact)/(1.0-2.0*contact)
	var swing := lerpf(-reach,reach,smoothstep(.12,.88,t))
	var lift := sin(PI*t) * (5.8-1.8*t) * pace
	return axis * swing + Vector2.UP * lift

func _athlete(i:int):
	var who := _who(i)
	var skin := Color(Book.db.skin[Book.hero.look.skin]) if who < 0 else Color(FACE[who])
	var jersey:Color = GOLD if i==0 and (c.hot>0 or c.charged_ball) else KIT[i]
	var action:float = c.swing if i==0 else c.mate_swing if i==1 else c.rival_swing if i==2 else .0
	var raised := clampf(action*4.6,0,1)
	var airborne := 0.0
	if i == 0 and c.jump>0: airborne = (24 if c.charged_ball else 17)*sin(PI * minf(1,c.jump/.50))
	var leaning:bool = i == 0 and c.dodge > 0
	var foot := feet[i].round()
	var sign_x:int = facing[i]
	if action>0: sign_x = 1 if i<=1 else -1
	if i==0 and c.sport==3 and c.specialty==1 and c.dodge>.08 and c.dodge<.24:
		sign_x = -sign_x
	var mirror := Vector2(sign_x,1)
	var axis := motion[i].normalized() * mirror
	var pace := motion[i].length() * maxf(0,1.0-airborne/15.0)
	var kick := clampf(action*4.0,0,1) if i==0 and c.sport==2 and c.phase=="kick" else 0.0
	var wave := sin(gait[i])
	var step := wave * pace * (.45+.55*absf(axis.x))
	if kick>0: step = -.95 * kick
	var bounce := (2.0*wave*wave-.65) * pace * (1.0-kick)
	var shift := Vector2(6 if leaning else 3 if i==0 and c.burst>0 else 0,-roundf(airborne+bounce))
	if i==0 and (c.burst>0 or c.dodge>0 or c.hot>0):
		_speed_trail(foot,sign_x,shift.y)
	draw_set_transform(foot,0,mirror)
	# 前臂与同侧腿反向。侧移保留站距，直跑时双脚向中线收拢。
	for side in [-1,1]:
		var phase := fmod(gait[i]/TAU + (.5 if side>0 else 0.0),1.0)
		var hip := Vector2(side*3 + (1 if leaning else 0),shift.y-13)
		var shoe := Vector2(side*(4.0-2.0*absf(motion[i].x)),-2-airborne)
		shoe += _footstep(phase,stride_px[i],axis,pace)
		if kick>0: shoe = shoe.lerp(Vector2(17,-12) if side>0 else Vector2(-4,-2),kick)
		# 鞋底按球场坐标只取整一次，支撑时不会来回跳一个像素。
		shoe = (shoe + (feet[i]-foot)*mirror).round()
		var leg := shoe-hip
		var bend := sqrt(maxf(0.0,36.0-leg.length_squared()*.25)) * maxf(pace,kick)
		var knee := (hip.lerp(shoe,.5) + Vector2(leg.y,-leg.x).normalized()*bend).round()
		_limb(hip,knee,jersey.darkened(.35),4)
		_limb(knee,shoe,CREAM,3)
		_box(shoe.x-3,shoe.y-2,9,5,INK)
		_box(shoe.x-2,shoe.y-1,7,2,CREAM)
		_box(shoe.x-2,shoe.y-2,3,2,jersey)
	draw_set_transform(foot+Vector2(shift.x*sign_x,shift.y),0,Vector2(sign_x,1))
	var far := Vector2(-9+roundf(4*step),-17-roundf(raised*13))
	_limb(Vector2(-6,-24),far,skin,4)
	_box(-9,-28,18,17,INK)
	_box(-8,-27,16,14,jersey)
	_box(-8,-24,3,11,jersey.darkened(.25))
	_box(-8,-15,16,2,CREAM)
	_box(-3,-27,6,2,CREAM)
	_box(-3,-23,6,5,jersey.darkened(.22))
	_box(-1,-23,2,5,CREAM)
	_box(-2,-22,1,1,CREAM)
	_box(-6,-27,12,1,skin)
	var profile:bool = side_hold[i]>0 or action>0 or leaning or (i==4 and c.phase=="kick")
	_head(who,Vector2(0,2 if leaning else 0),profile)
	var hand := Vector2(9-roundf(step*4),-17)
	if action > 0: hand += Vector2(7,-roundf(raised * (24 if c.sport in [0,1] else 9)))
	if leaning:hand+=Vector2(4,-4)
	if i==0 and c.sport==1 and c.burst>0:hand+=Vector2(7,1)
	if i==4 and c.phase=="kick": hand += Vector2(6,-8)
	_limb(Vector2(7,-24),hand,skin,4)
	_box(5,-26,6,5,jersey)
	_box(5,-22,6,1,CREAM)
	if c.sport == 4:
		var tip := hand+Vector2(8+5*raised,-14+13*raised)
		draw_line(hand,tip,INK,3)
		draw_line(hand,tip,GOLD,1.4)
		draw_arc(tip,7,0,TAU,18,INK,4)
		draw_arc(tip,7,0,TAU,18,MINT,2)
		for sign_y in [-1,1]:
			draw_line(tip+Vector2(-5,sign_y*2),tip+Vector2(5,sign_y*2),CREAM,1)
			draw_line(tip+Vector2(sign_y*2,-5),tip+Vector2(sign_y*2,5),CREAM,1)
	draw_set_transform(Vector2.ZERO)
	if i == 0:
		var marker := foot + Vector2(0,shift.y-54)
		for row in 4:
			_box(marker.x-7+row*2,marker.y-8+row*2,14-row*4,3,INK)
			_box(marker.x-5+row*1.5,marker.y-8+row*2,10-row*3,2,GOLD)
	elif i == 1:
		var marker := foot + Vector2(0,-56)
		_ellipse(marker,5,5,BLUE_DARK)
		_star(marker,3,MINT)

func _speed_trail(at:Vector2,side:int,shift:float):
	var vel:Vector2=motion[0]
	var axis=vel.normalized() if vel.length()>.15 else Vector2(side,0)
	var ink=Color("49dce582") if c.hot>0 else Color("ffcf4678")
	for i in range(3,0,-1):
		var p=(at-axis*(i*10)+Vector2(0,shift)).round()
		_box(p.x-9,p.y-48,20,14,ink)
		_box(p.x-6,p.y-33,13,18,ink)
	for i in 7:
		var off=(i*19+int(c.age*134))%29
		var a=at+Vector2(0,-7-i*6+shift)-axis*(15+off)
		var b=a-axis*(8+i%3*5)
		draw_line(a.round(),b.round(),INK,3)
		draw_line(a.round(),b.round(),GOLD if i%2 else MINT,1)

func _ball():
	if c.phase != "carry":
		for i in range(6,0,-1):
			var t:float = c.flight - i*.023 / c.duration
			if t < 0: continue
			var trail:Vector2 = c.trajectory(t) - Vector2(0,c.elevation(t))
			if c.charged_ball or c.phase=="alley":
				_box(trail.x-8,trail.y-8,16-i,16-i,HOME if i%2 else GOLD)
				_star(trail.round(),3,CREAM)
			else:
				draw_circle(trail.round(),maxf(1,6-i*.8),Color(1,.89,.6,.38-i*.052))
	var center:Vector2 = c.ball.round()
	var turn:float = c.flight * TAU * 1.35 if c.phase!="carry" else sin(c.age*7)
	if c.sport == 3:
		draw_set_transform(center,turn*.27,Vector2(1,.61))
		draw_circle(Vector2.ZERO,10,INK)
		draw_circle(Vector2.ZERO,8.5,Color("bf5d32"))
		_box(-5,-2,10,2,CREAM)
		for x in [-3,0,3]: _box(x,-4,1,6,CREAM)
	else:
		draw_set_transform(center,turn)
		var radius := 5 if c.sport == 4 else 7
		draw_circle(Vector2.ZERO,radius+1.5,INK)
		draw_circle(Vector2.ZERO,radius,[Color("ff8939"),CREAM,CREAM,CREAM,Color("deff68")][c.sport])
		match c.sport:
			0:
				_box(-7,-.5,14,1.3,INK)
				_box(-.5,-7,1.3,14,INK)
				for x in [-1,1]:
					draw_arc(Vector2(x*11,0),7,(-.8 if x<0 else PI-.8),(.8 if x<0 else PI+.8),8,INK,1)
			1:
				for j in 3:
					var center2 := Vector2(4,0).rotated(j*TAU/3)
					draw_arc(center2,4,PI+j*TAU/3,PI*1.62+j*TAU/3,7,AWAY,1.9)
			2:
				draw_circle(Vector2.ZERO,2.7,INK)
				for j in 5: draw_circle(Vector2(5.7,0).rotated(j*TAU/5),1.55,INK)
			4: draw_arc(Vector2(5,0),5,PI-.95,PI+.95,7,CREAM,1.6)
		_box(-3,-4,2,2,Color("fffce4ce"))
	draw_set_transform(Vector2.ZERO)

func _effects():
	if c.award_time>0:
		var y=clampf(c.point.y-67-18*(1-c.award_time/.78),69,246)
		var x=clampf(c.point.x+15,45,574)
		_box(x-30,y-13,60,17,INK)
		_text("+%d"%c.award,x-29,y,58,GOLD,13)
	if c.wait>0 and c.won:
		var jump=roundi(3*sin((.9-c.wait)*17))
		_box(232,38+jump,176,31,INK)
		_box(235,40+jump,170,26,HOME)
		_text(Book.pick("得分！","SCORE!")+"  ×%d"%c.combo,237,59+jump,166,CREAM,17)
	if c.flash <= 0 and c.wait <= 0: return
	var amount:float = c.wait/.9 if c.wait>0 else c.flash/.23
	var center:Vector2 = c.ball if c.wait>0 else c.spark
	for i in 12:
		var ray := Vector2.RIGHT.rotated(TAU*i/12 + .24)
		var near := center + ray*(11 + (1.0-amount)*20)
		var outer=near+ray*amount*(24 if i%2 else 14)
		draw_line(near.round(),outer.round(),INK,5)
		draw_line(near.round(),outer.round(),GOLD if i%2==0 else MINT,3)
		if i%3==0:_star(outer.round(),3,CREAM)
	if c.wait>0 and c.won:
		for i in 27:
			var pos := Vector2(30 + (i*111)%583,6 + fmod(i*34 + (1-amount)*119,90))
			_box(pos.x,pos.y,4,2,[GOLD,MINT,CORAL][i%3])

func _text(s:String,x:float,y:float,w:float,color:Color,size:int = 11):
	var actual := size
	while actual > 8 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,actual).x > w: actual -= 1
	draw_string(font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_CENTER,w,actual,color)

func _ribbon(s:String,x:int,w:int,color:Color):
	_box(x,4,w,21,INK)
	_box(x+2,6,w-4,17,Color("332954"))
	_box(x+2,6,3,17,color)
	_box(x+w-5,6,3,17,color)
	_text(s,x+6,18,w-12,color)

func _action_caption() -> String:
	if c.phase=="alley":return Book.pick("金圈内按投篮空接","Shoot in gold for an alley-oop")
	if c.hot>0 and c.phase=="carry" and not c.defense:
		if c.sport==2:return Book.pick("瞄准球门，金区射门","Aim at goal, shoot in gold")
		if c.sport==3 and c.cut_again:return Book.pick("金区按突破，二段变向","Cut again in gold")
	if c.defense:
		return Book.pick("换人拦截传球","Switch to intercept") if c.phase=="rival_pass" else Book.pick("进圈抢断","Close in and steal")
	if c.phase == "rebound": return Book.pick("追抢篮板","Chase the rebound")
	if c.phase == "pass":
		if c.sport==3: return Book.pick("准备接球","Get ready to catch")
		return Book.pick("跟进传球","Follow the pass")
	if c.phase == "set": return Book.pick("扣向空当","Spike into space")
	if c.phase == "dig": return Book.pick("去网前接应","Chase the set")
	if c.phase == "out": return Book.pick("对方接球","Rival return")
	if c.phase == "bounce": return Book.pick("弹地后挥拍","Swing after the bounce")
	if c.phase == "incoming":
		if c.can_block(): return Book.pick("现在拦网","Block now")
		return Book.pick("金圈内垫球","Dig inside gold") if c.sport==1 else Book.pick("追球，点对场选边","Chase, then tap their half to aim")
	if c.phase in ["kick","shot","swish"]: return Book.pick("出手！","Shot!")
	if c.sport==0: return Book.pick("金区出手","Shoot in gold")
	if c.sport==2: return Book.pick("点球门选角度","Tap the goal to aim")
	return Book.pick("向右冲线","Run to the right")

func _meter(x:float,width:float,value:float,lo:float,hi:float):
	_box(x-2,281,width+4,15,Color("100f20"))
	_box(x,283,width,11,Color("65455a"))
	_box(x+lo*width,283,(hi-lo)*width,11,GOLD)
	_box(x+(lo+hi)*.5*width-1,283,2,11,Color("fff8df"))
	var p := x + clampf(value,0,1)*width
	_box(p-3,279,6,19,INK)
	_box(p-1.5,280,3,17,CREAM)

func _meter_special(value:float,lo:float,hi:float):
	_box(220,32,200,19,INK)
	_box(223,35,194,13,Color("573057"))
	_box(223+lo*194,35,(hi-lo)*194,13,GOLD)
	var p=223+value*194
	_box(p-3,30,6,23,INK)
	_box(p-1,31,2,21,CREAM)

func _hud():
	_box(7,28,160,28,INK)
	_box(9,30,156,24,Color("35295c"))
	_text("%05d"%c.arcade_score,10,46,63,CREAM,13)
	_text("%d COMBO"%c.combo,74,46,88,GOLD if c.combo>0 else MINT,12)
	if c.hot>0 and c.phase=="carry" and c.sport in [2,3] and not c.defense:
		var soccer:bool=c.sport==2
		_meter_special(1.0-c.hot/(1.6 if soccer else 1.25),.30,.77 if soccer else 1)
	var team:Dictionary = Book.db.teams[c.sport]
	var title := Book.word(team.plays[c.tactic])
	if c.specialty: title += " · " + Book.word(team.signature[c.specialty-1])
	_ribbon(title,7,163,CREAM)
	var name := Book.pick("防守","Defense") if c.defense else Book.pick("进攻","Attack")
	if c.net_sport(): name = Book.pick("对拉","Rally") + "  " + str(c.returns+1)
	elif c.teammate_controls: name += " · " + Book.person(_who(0))
	else: name += " · " + Book.pick("我","Me")
	_ribbon(name,496,137,MINT)
	if c.wait > 0:
		_ribbon(c.verdict,183,300,GOLD if c.won else CORAL)
	elif not c.active:
		var matchup := Book.word(Book.db.opponents[c.opponent]) if c.mode else Book.pick("训练","Practice")
		var start := matchup + Book.pick("  ·  点下方「开球」","  ·  Tap Start")
		_ribbon(Book.pick("已暂停  ·  点下方「继续」","Paused  ·  Tap Resume") if c.started else start,188,290,GOLD)
	elif c.feedback_left > 0: _ribbon(c.feedback,201,256,GOLD)
	else: _ribbon(_action_caption(),201,256,CREAM)
	_box(0,275,640,28,INK)
	var remain:float = maxf(0,c.LIMIT - c.age)
	var clock_color := CORAL if remain < 3 else CREAM
	_text("%.1f"%remain,6,293,39,clock_color,13)
	_box(51,286,91,6,Color("664456"))
	_box(51,286,remain/c.LIMIT*91,6,clock_color)
	for j in range(1,6): _box(51+j*15,286,1,6,INK)
	_text(Book.pick("冲刺","Dash"),493,293,45,MINT if c.cooldown<=0 else CREAM)
	_box(541,286,88,6,Color("664456"))
	_box(541,286,(1-c.cooldown/c.DASH_REST)*88,6,MINT)
	if c.wait > 0:
		_text(Book.pick("我方得分","Our point") if c.won else Book.pick("对方得分","Rival point"),151,293,331,GOLD if c.won else CORAL,13)
	elif c.defense:
		_text(Book.pick("抢断冷却中","Recovering") if c.recovery>0 else Book.pick("贴近球抢断  ·  换人封传球","Close in to steal  ·  Switch to cut off passes"),151,293,331,CREAM)
	elif c.sport==0 and c.phase in ["carry","shot","swish"]:
		_text(Book.pick("投篮","Shot"),153,293,64,GOLD)
		_meter(222,245,c.power,.68-c.window_size(),.68+c.window_size())
	elif c.phase in ["incoming","set","bounce","rebound","alley"] or (c.sport==3 and c.phase=="pass"):
		_text(Book.pick("触球","Contact"),153,293,64,GOLD)
		var low:float = c.catch_window() if c.phase=="pass" else .58 if c.phase=="rebound" else .65 if c.phase=="alley" else c.ready_time()
		_meter(222,245,c.flight,low,1.0)
	elif c.sport==2 and c.phase=="carry":
		_text(Book.pick("上","Up"),153,293,48,CREAM)
		_text(Book.pick("下","Down"),439,293,48,CREAM)
		_box(204,285,231,7,Color("376275"))
		var marker:float = 204 + (c.goalie-131)*2.62
		var save_width := (14 if c.specialty==2 else 20)*2.62
		var low := maxf(204,marker-save_width)
		_box(low,283,minf(435,marker+save_width)-low,11,CORAL)
		_box(204+(c.goal-131)*2.62-2,280,5,17,GOLD)
	elif c.sport==3 and c.phase=="carry":
		_text(Book.pick("距达阵线  %d 码","%d yd to go")%maxi(0,ceili((c.END_ZONE-c.point.x)/4.64)),151,293,331,CREAM)
	else:
		_text(_action_caption(),151,293,331,GOLD)
