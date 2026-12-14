extends RefCounted

const Home=preload("res://game/home.gd")
var art=preload("res://game/pet_art.gd").new()
const COLORS={"#":Color("392739"),"o":Color("e4943e"),"s":Color("9e4d2d"),"b":Color("3e948f"),"g":Color("ffe172"),"w":Color("ffefd0"),"p":Color("f87f87")}

var point=Vector2(393,551)
var target=point
var idle=2.0
var timer=0.0
var joy=0.0
var walking=false
var direction=1
var feeding=0.0
var asleep=false
var chase=0.0
var throw_from=Vector2.ZERO
var landing=Vector2.ZERO

func play_together(fetch:bool):
	feeding=0
	asleep=false
	joy=6.0
	chase=3.2 if fetch else 0.0
	throw_from=point+Vector2(0,-44)
	landing=Vector2(point.x+(215 if point.x<640 else -215),clampf(point.y,508,586))

func reset():
	point=Vector2(893,522) if Book.hero.house.floor else Vector2(391,542)
	target=point
	idle=2.0
	joy=0
	feeding=0
	chase=0
	asleep=false
	walking=false

func update(delta:float):
	timer+=delta
	joy=maxf(joy-delta,0)
	feeding=maxf(feeding-delta,0)
	chase=maxf(chase-delta,0)
	idle-=delta
	asleep=Book.hero.time>=1220 and joy<=0 and feeding<=0
	if feeding>0:target=Vector2(1150,457)
	elif chase>1.75:target=landing
	elif asleep:target=Vector2(880,524) if Book.hero.house.floor else Vector2(283,536)
	elif joy>0 or point.distance_to(Book.pos)>410:
		target=Book.pos+Vector2(65 if Book.pos.x<640 else -65,5)
	elif idle<=0:
		idle=randf_range(3,7)
		target=Vector2(randf_range(136,1140),randf_range(504,605))
	target=target.clamp(Vector2(80,453 if Book.hero.house.floor and target.x>600 else 503),Vector2(1190,610))
	walking=target.distance_to(point)>2
	if walking:
		if absf(target.x-point.x)>4:direction=1 if target.x>point.x else -1
		point=point.move_toward(target,delta*(183 if joy>0 or feeding>0 else 95))

func draw(canvas:Node2D):
	var sleeping=asleep and not walking
	var eating=feeding>0 and not walking
	var blink=sleeping or fmod(timer,3.6)<.17
	var beat=timer*(11 if joy>0 or walking else 3)
	var phase=clampi(roundi(2+2*sin(beat)),0,4)
	var step=int(timer*10)%4 if walking else -1
	var bond=Book.hero.get("kinship",{})
	var ribbon=(1+int(bond.get("ribbon",0))) if bond.get("care",0)>=3 else 0
	var skin=art.frame(bool(Book.hero.pet),phase,step,blink,sleeping,joy>0,eating and phase>1,ribbon)
	var lift=roundf(absf(sin(timer*8))*4 if walking else sin(timer*2.7))
	canvas.draw_shadow(point,Vector2(33,7),Color("3a1c2f63"))
	canvas.draw_set_transform((point-Vector2(0,lift)).round(),0,Vector2(direction,1))
	canvas.draw_texture_rect(skin,Rect2(-56,-92,112,96),false)
	canvas.draw_set_transform(Vector2.ZERO)
	if chase>0:
		var flight=clampf((3.2-chase)/1.05,0,1)
		var ball=throw_from.lerp(landing-Vector2(0,15),flight)
		ball.y-=sin(PI*flight)*71
		if chase<=1.75:ball=point+Vector2(direction*21,-34 if Book.hero.pet else -12)
		canvas.draw_set_transform(ball.round(),0,Vector2(3,3))
		canvas.draw_rect(Rect2(-4,-3,8,6),COLORS["#"])
		canvas.draw_rect(Rect2(-3,-4,6,8),COLORS["#"])
		canvas.draw_rect(Rect2(-3,-3,6,6),Color("d84950"))
		for stripe in 5:
			var top=-2+((stripe+int(timer*8))%5)
			canvas.draw_rect(Rect2(stripe-2,top,1,1),COLORS["w"])
		canvas.draw_set_transform(Vector2.ZERO)
	if sleeping or joy>0:canvas.nameplate(point-Vector2(0,98+sin(timer*4)*3),"zZ" if sleeping else "♥",true)
