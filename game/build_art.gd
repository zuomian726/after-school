extends Control

# A postcard inside the menu, drawn with the same pixels as the world props.
const Pixels=preload("res://game/site_pixels.gd")
class Card extends Node2D:
	var elapsed=0.0
	var scenery={"climate":Vector4.ZERO}

var card=Card.new()
var p=Pixels.new()
var index:int
var stage:int
var choice:int
var step:int
var night:bool

func setup(i:int,phase:int,style:int,work:int=0):
	index=i
	stage=phase
	choice=style
	step=work
	night=Book.hero.time>=1080 or i==6
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	custom_minimum_size=Vector2(400,204)
	size_flags_vertical=Control.SIZE_SHRINK_CENTER
	clip_contents=true
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(card)
	card.draw.connect(_paint)

func _process(delta:float):
	var previous=int(card.elapsed*10)
	card.elapsed+=delta
	if int(card.elapsed*10)!=previous:card.queue_redraw()

func _paint():
	p.begin(card,Vector2.ZERO,choice,{})
	p.night=.8 if night else 0
	p.box(0,0,200,102,p.NAVY if night else p.SKY)
	var t=card.elapsed
	if night:
		for k in 19:
			p.r(7+(k*39)%185,6+(k*17)%33,2,1,p.SUN if (k+int(t))%3 else p.PAPER)
		p.r(169,9,11,11,p.SUN)
		p.r(173,8,9,9,p.NAVY)
	else:
		for x in [13,77,133]:
			var dx=x+roundi(3*sin(t*.4+x))
			p.r(dx,13,30,3,p.PAPER)
			p.r(dx+7,9,14,5,p.PAPER)
	for j in 13:
		var height=9+(j*13+index*3)%22
		p.r(1+j*15,62-height,15,height,p.BLUE if j%2 else p.TEAL)
		for z in 2:p.r(5+j*15+z*6,65-height,3,4,p.GOLD if night else p.SKY)
	p.r(1,62,198,39,p.MOSS if index in [1,7] else p.OAK)
	for x in range(5,190,15):p.r(x,80+x%16,7,2,p.LEAF if index in [1,7] else p.EDGE)
	if index in [0,5]:_basketball(t)
	elif index==1:_garden()
	elif index==2:_lake(t)
	elif index==3:_board()
	elif index==4:_stall()
	elif index==6:_stage(t)
	else:_den()
	if stage<2:
		if stage==1:p.ladder(157,88,52)
		else:
			for j in range(step,3):
				p.box(66+j*21,72+j%2*8,17,13,p.DARK)
				p.timber(66+j*21,71+j%2*8,17,6)
		p.child(39,89,1,"wave")
		for j in 3:p.box(7+j*15,7,13,7,p.GOLD if j<step or stage==1 else p.PAPER)
	else:
		p.garland(18,4,158)
		if index not in [0,5,6]:p.child(36,90,2,"wave")
	p.r(0,98,200,4,p.INK)
	card.draw_set_transform(Vector2.ZERO)

func _basketball(t:float):
	p.box(14,57,171,37,p.BLUE if choice==2 else p.EDGE)
	if stage>0:
		for y in [61,89]:p.r(19,y,160,2,p.PAPER)
		for x in [19,98,177]:p.r(x,62,2,28,p.PAPER)
		for x in [20,148]:p.box(x,68,30,16,p.RUST if choice==2 else p.OAK)
	p.post(157,70,43)
	p.box(140,24,36,23,p.PAPER)
	p.box(149,31,18,12,p.RED)
	p.r(152,33,12,9,p.PAPER)
	p.r(146,42,21,3,p.RUST)
	for k in 5:p.r(148+k*4,45,1,8,p.PAPER)
	if stage==2:
		p.score(25,23,0)
		p.score(36,23,9)
		p.child(74,84,3,"wave")
		var a=fposmod(t*.52,1.0)
		p.ball(82+roundi(a*74),52-roundi(sin(PI*a)*29)-roundi(a*14))
		for x in [13,186]:
			p.post(x,61,36)
			p.lamp(x+2,22)
	else:p.ball(130,84)

func _garden():
	p.timber(10,51,180,7)
	for x in range(14,184,16):p.post(x,71,18)
	for j in 4:p.pot(63+j*31,85,j,stage>0 or step>=2)
	if stage!=2:return
	for x in [77,118]:p.post(x,89,23)
	if choice==2:
		for x in [68,135]:p.post(x,77,51)
		p.timber(64,23,81,7)
		for x in range(72,140,10):p.r(x,29,7,6+x%7,p.LEAF)
	p.timber(72,62,58,8)
	p.timber(71,75,60,7)
	p.child(90,88,0,"wave",true)

func _lake(t:float):
	p.r(1,56,198,40,p.TEAL)
	for j in 20:p.r(4+(j*23)%171,60+j*7%35,5+roundi(3*sin(j+t)),1,p.SKY)
	p.plank_floor(46,87,119)
	for j in 7:p.timber(59,37+j*6,94,7)
	for j in 12:p.r(51+j*4,35-j*2,111-j*8,3,p.DARK if j%2 else p.RUST)
	p.box(90,45,25,34,p.DARK)
	p.box(122,45,21,18,p.GOLD)
	p.r(131,46,2,15,p.DARK)
	p.lamp(82,52)
	p.child(132,88,1,"wave")

func _board():
	p.box(42,14,118,60,p.DARK)
	p.r(46,18,110,52,p.EDGE if choice!=2 else p.TEAL)
	for x in [52,143]:p.post(x,88,15)
	for j in range(4 if stage==2 else step):
		p.comic(52+j*26,24+j%2*6,(j+floori(Book.hero.day/7.0))%5)
		p.r(59+j*26,23+j%2*6,4,3,p.RUST)
		p.r(52+j*26,55+j%2*5,17,3,p.PAPER)
	if stage==2:p.child(166,90,3,"wave")

func _stall():
	for x in [62,139]:
		p.post(x,82,53)
		p.box(x-5,78,15,15,p.INK)
		p.r(x,82,5,6,p.EDGE)
	p.timber(54,64,100,14)
	if stage==2:
		for j in 11:
			p.box(48+10*j,23,11,17,p.PAPER if j%2 else p.accent)
		for j in 5:
			p.box(62+j*17,50+j%2*3,13,15-j%2*3,[p.PINK,p.GOLD,p.JADE][j%3])
		p.child(168,85,0,"wave")
		p.plaque(76,68,50,p.accent)
		p.note(99,70,p.SUN)

func _stage(t:float):
	p.box(14,10,172,77,p.INK)
	p.plank_floor(10,89,180)
	for x in [17,153]:
		for j in 5:p.r(x+j*6,12,6,68-j%3*4,p.RED if j%2 else p.RUST)
	for j in 3:
		p.child(67+j*31,82,j,"wave")
		p.note(63+j*31,19+roundi(sin(t*2+j)*4),[p.GOLD,p.PINK,p.JADE][j])
		p.glow(67+j*31,46,p.GOLD,29)

func _den():
	for j in 6:p.flower(49+j*21,83,j,19+j%2*7)
	p.box(72,46,64,39,p.EDGE)
	for j in 10:p.r(64+j*4,44-j*2,80-j*8,3,p.accent if j%2 else p.trim)
	p.box(91,57,27,28,p.INK)
	p.plaque(88,43,32,p.accent)
	if stage==2:
		p.r(95,72,18,12,p.GOLD)
		for x in [95,107]:
			p.r(x,68,6,5,p.GOLD)
			p.r(x+2,76,2,2,p.INK)
		p.pot(151,87,2)
