extends RefCounted

# Small authored trims in the 180 x 256 avatar cell. The parent already
# applied build and reflection, so profile art always faces right.
const INK=Color("321e31")
const PAPER=Color("fff2d1")
const BRASS=Color("ffbf51")
const Collection=preload("res://game/avatar_collection.gd")
const BAGS=[
	[],
	[Color("703c2b"),Color("b8602b"),Color("e89c38"),Color("ffda76")],
	[Color("162340"),Color("233964"),Color("365d96"),Color("83b4ea")],
	[Color("681f41"),Color("ad2746"),Color("e44757"),Color("ff9391")]
]
var pen:Node2D

func _r(x:float,y:float,w:float,h:float,c:Color):
	pen.draw_rect(Rect2(x,y,w,h),c)

func _shape(c:Color,coords:Array):
	var path:=PackedVector2Array()
	for i in range(0,coords.size(),2):path.append(Vector2(coords[i],coords[i+1]))
	pen.draw_colored_polygon(path,c)

func _m(x:int,y:int,unit:int):
	for s in [-1,1]:
		_r(x+s*3*unit-unit,y,unit*2,unit*7,PAPER)
		_r(x+s*2*unit-unit,y+unit,unit*2,unit*2,PAPER)
		_r(x+s*unit-unit,y+2*unit,unit*2,unit*2,PAPER)
	_r(x-unit,y+3*unit,unit*2,unit*2,PAPER)

func _hood(c:Color,side:int):
	var shade:=c.darkened(.54)
	if side==0:
		for s in [-1,1]:
			_shape(INK,[s*7,81,s*15,82,s*23,89,s*18,98,s*4,102,0,97,s*7,93])
			_shape(c,[s*9,83,s*15,84,s*20,89,s*16,96,s*5,99,s*2,97,s*9,93])
			_shape(c.lightened(.35),[s*13,84,s*17,87,s*14,92,s*6,96,s*10,91])
			_r(s*7-2,95,5,5,shade)
			_r(s*7,97,2,14+s*2,PAPER)
			_r(s*7-1,110+s*2,4,4,BRASS)
	elif side==1:
		_shape(INK,[-20,84,-11,80,11,80,20,84,17,104,5,114,-5,114,-17,104])
		_shape(shade,[-18,85,0,82,18,85,15,103,4,112,-4,112,-15,103])
		_shape(c,[-16,86,0,85,16,86,13,101,0,109,-13,101])
		_shape(c.lightened(.26),[-14,87,14,87,10,90,-10,90])
		_r(-1,92,2,17,shade)
	else:
		_shape(INK,[-8,78,-21,81,-31,90,-29,100,-22,104,-13,91,4,87,2,82])
		_shape(c,[-9,80,-20,83,-29,91,-27,99,-23,101,-15,89,2,86,1,83])
		_shape(c.lightened(.42),[-19,84,-27,91,-26,94,-17,87,-4,84])
		_r(13,91,2,17,PAPER)
		_r(12,106,4,4,BRASS)

func _jacket(id:int,dye:Color,side:int):
	if id==1:
		_hood(dye,side)
	elif id==2 and side==0:
		_shape(INK,[-5,92,5,92,3,97,4,102,0,107,-4,102,-3,97])
		_shape(Color("ae3246"),[-3,93,3,93,1,97,3,102,0,105,-2,102,-1,97])
		_r(-2,94,4,2,BRASS)
	elif id==3:
		if side==0:
			_m(-12,99,1)
			for y in [99,109,119,129]:
				_r(-2,y,4,4,INK)
				_r(-1,y,3,3,PAPER)
		elif side==1:
			_m(0,102,3)
			_r(-11,126,22,2,BRASS)
	elif id==4:
		var blue:=Color("326399").lerp(dye,.39)
		if side==0:
			for s in [-1,1]:
				_shape(INK,[s*6,90,s*11,84,s*19,89,s*12,100])
				_shape(blue.lightened(.36),[s*7,90,s*11,86,s*17,89,s*12,97])
				var x:int=s*13
				_r(x-6,105,13,12,INK)
				_r(x-5,106,11,10,blue)
				_r(x-5,106,11,4,blue.lightened(.28))
				_r(x-1,109,3,3,BRASS)
				_r(x-4,114,8,1,Color("ffce82"))
			for y in [98,121,131]:_r(6,y,3,3,BRASS)
		elif side==1:
			_shape(blue.darkened(.5),[-20,95,0,101,20,95,19,99,0,105,-19,99])
			_r(8,131,12,6,Color("ad572e"))
			_r(10,132,8,2,BRASS)
	elif id==5 and side==0:
		_collar(PAPER)
		_stud(0,101,INK)
	elif id==6:
		var tan:=dye.lerp(Color("db993f"),.42)
		if side==0:
			for s in [-1,1]:
				_shape(INK,[s*7,86,s*18,89,s*13,95,s*18,98,0,115])
				_shape(tan.lightened(.36),[s*8,88,s*15,90,s*10,95,s*15,98,s*2,111])
				for y in [111,119,135,146]:
					_r(s*9-2,y,5,5,INK)
					_r(s*9-1,y,3,3,BRASS)
			_r(-6,124,12,7,BRASS)
			_r(-4,126,8,3,INK)
		elif side==1:
			_r(-13,122,5,10,tan.lightened(.2))
			_r(9,122,5,10,tan.lightened(.2))
			_r(-2,101,5,5,INK)
			_r(-1,102,3,3,BRASS)
		else:
			_r(7,125,8,5,BRASS)
			_r(9,126,4,3,INK)

# Small pixel details sit over the shaded, pattern-cut fabric. The
# geometry follows the neck and never crosses into the swinging arms.
func _stud(x:int,y:int,c:Color):
	_r(x-2,y-1,4,3,INK)
	_r(x-1,y-2,2,5,INK)
	_r(x-1,y-1,2,2,c)
	_r(x-1,y-1,1,1,Color.WHITE)

func _seam(a:int,b:int,x:int,y:int,c:Color,w:float=1.5):
	pen.draw_line(Vector2(a,b),Vector2(x,y),c,w)

func _collar(c:Color,wide:bool=false):
	for s in [-1,1]:
		var span:=18 if wide else 14
		var depth:=105 if wide else 100
		_shape(INK,[s*8,86,s*span,90,s*(span-4),depth,0,93])
		_shape(c.darkened(.20),[s*9,87,s*(span-2),91,s*(span-5),depth-3,s*2,93])
		_shape(c,[s*8,87,s*(span-3),90,s*(span-6),depth-5,s*2,92])
		_seam(2*s,92,8*s,87,c.lightened(.34))

func _placket(start:int,count:int,tone:Color,x:int=0):
	for n in count:_stud(x,start+10*n,tone)

func _welt(x:int,y:int,c:Color):
	_r(x-6,y,13,11,c.darkened(.48))
	_r(x-5,y+1,11,8,c)
	_r(x-5,y+1,11,3,c.lightened(.22))
	_r(x-5,y+4,11,1,c.darkened(.35))
	_r(x,y+2,2,2,PAPER)

func _bow(c:Color):
	for s in [-1,1]:
		_shape(INK,[0,95,s*12,91,s*14,94,s*12,104,s*6,102,s*9,111,s*4,109,s,101])
		_shape(c,[s*2,96,s*11,93,s*10,102,s*4,99,s*7,108,s*5,107])
		_seam(s*4,97,s*9,95,c.lightened(.31))
	_r(-3,94,6,6,INK)
	_r(-2,95,4,4,c.lightened(.22))

func _number(c:Color,back:bool):
	# Original two-colour stitched block numerals.
	var u:=3 if back else 2
	var top:=103 if back else 107
	for pair in [[0,[7,5,5,5,7]],[1,[7,1,2,2,2]]]:
		for row in 5:
			for col in 3:
				if pair[1][row] & (4>>col):
					_r((4*pair[0]+col-3.5)*u,top+row*u,u,u,c)

func _lineup(id:int,side:int,long_hair:bool):
	var d:=Collection.cut(id)
	var palette:=Collection.colors(id)
	var base:Color=palette[0]
	var inner:Color=palette[1]
	var denim:Color=palette[2]
	var accent:Color=palette[3]
	var shadow:=base.darkened(.47)
	var rim:=base.lightened(.28)
	var silver:=Color("d6dfed")
	if d==8 or d==14 or d==18:
		if side==0 or not long_hair:_hood(inner if d==14 else base,side)
	if side>=2:
		if d in [1,4,10,15] and not long_hair:
			_shape(INK,[-18,83,-10,81,8,87,15,95,4,93,-14,89])
			_shape(inner if d in [10,15] else base,[-15,84,-9,83,7,88,11,93,4,91,-12,88])
		return
	if side==1:
		if d in [1,4]:
			_r(5,135,12,6,INK)
			_r(6,136,10,4,Color("be8054"))
		if d in [10,13]:
			_shape(shadow,[-22,102,0,107,22,102,21,105,0,110,-21,105])
			_seam(-20,101,0,106,rim)
			_seam(0,106,20,101,rim)
		if d==17 and not long_hair:_number(inner,true)
		if d==12 and not long_hair:_number(base,true)
		if d==10 and not long_hair:
			_shape(inner,[-15,81,15,81,21,92,0,96,-21,92])
		return
	match d:
		0:
			_collar(inner)
			_bow(accent)
			_placket(114,2,inner)
			for s in [-1,1]:
				_seam(2*s,112,15*s,92,shadow,2.0)
				_seam(4*s,111,16*s,94,rim)
		1:
			for s in [-1,1]:
				_shape(shadow,[0,92,11*s,85,17*s,88,14*s,95,0,99])
				_shape(base,[s,93,11*s,87,15*s,88,13*s,93,s,97])
				_seam(3*s,94,12*s,90,inner)
				_seam(16*s,114,11*s,122,shadow,2.4)
				_r(13*s-1,135,3,7,denim.lightened(.35))
			_stud(0,100,silver)
			_r(-4,131,8,5,silver)
			_r(-2,132,4,3,INK)
		2,14:
			if d==2:_placket(96,4,inner)
			for s in [-1,1]:
				_seam(10*s,129,18*s,119,shadow,3)
				_seam(10*s,128,18*s,118,inner)
			_m(-13,103,1)
		3,13:
			_collar(rim)
			_welt(-14,106,base)
			if d==13:
				_welt(14,106,base)
				_seam(-20,136,20,136,shadow,2)
			for s in [-1,1]:
				_seam(s*8,101,s*10,139,shadow,2)
			for y in [104,115,126,137]:_r(9,y,2,2,inner)
			_seam(-5,97,0,105,silver)
			_seam(5,97,0,105,silver)
			_r(-1,104,3,4,accent)
		4,7:
			for s in [-1,1]:
				_shape(shadow,[s*8,87,s*18,92,s*13,96,s*19,99,s*2,119,s,113])
				_shape(rim,[s*9,88,s*16,92,s*11,96,s*17,99,s*3,114])
				_shape(base,[s*10,90,s*13,92,s*10,96,s*14,99,s*4,110])
			if d==4:
				_seam(13,99,-7,127,silver,2)
				_stud(-5,125,silver)
				_seam(-17,110,-9,110,silver)
				_r(-4,131,9,5,silver)
				_r(-2,132,5,3,INK)
			else:
				_collar(inner)
				_shape(accent,[-4,93,4,93,2,98,4,109,0,114,-4,109,-2,98])
				_seam(-3,105,2,101,inner)
				_placket(119,2,BRASS)
				_r(12,119,8,3,inner)
		5:
			_shape(shadow,[-15,86,0,91,15,86,18,95,7,101,-7,101,-18,95])
			_shape(base,[-14,87,0,92,14,87,16,94,5,99,-6,99,-16,94])
			for x in range(-12,13,4):_r(x,92-floori(absf(x)*.25),2,6,rim)
			_seam(-9,100,0,112,Color("bd8f54"))
			_seam(9,100,0,112,Color("bd8f54"))
			_stud(0,112,BRASS)
		6:
			for x in [-13,13]:
				_r(x-3,99,6,7,shadow)
				_stud(x,101,BRASS)
			_shape(shadow,[-11,108,11,108,11,120,0,125,-11,120])
			_shape(rim,[-9,109,9,109,9,119,0,123,-9,119])
			_shape(base,[-8,112,8,112,8,118,0,121,-8,118])
			_r(4,110,6,3,accent)
		9:
			_collar(inner)
			_bow(denim.darkened(.24))
			for s in [-1,1]:
				_seam(s*9,102,s*12,123,base.darkened(.26))
				_seam(s*12,123,s*20,120,base.darkened(.26),2)
		10:
			_collar(inner,true)
			_welt(-14,107,base)
			for s in [-1,1]:
				_seam(7*s,101,10*s,139,shadow,2)
				_seam(11*s,131,18*s,124,rim)
			_r(-19,137,38,4,inner)
		11:
			for s in [-1,1]:
				_seam(0,108,s*14,90,shadow,4)
				_seam(0,108,s*14,90,inner)
			_collar(inner)
		12:
			_placket(99,4,base)
			for s in [-1,1]:_seam(0,99,13*s,88,base,3)
			_r(9,108,10,2,base)
			_r(9,111,6,1,base)
		15:
			_collar(inner,true)
			_stud(0,101,shadow)
		16,18:
			if d==16:
				_r(8,107,11,5,shadow)
				_r(9,108,9,3,inner)
			_r(-1,95,2,42,silver)
			_stud(0,106,silver)
			for s in [-1,1]:_seam(s*17,118,s*12,130,shadow,3)
		17:
			_number(inner,false)
			for s in [-1,1]:_seam(0,96,12*s,89,inner,3)
		19:
			_collar(inner)
			_shape(accent,[-4,93,4,93,2,98,4,110,0,116,-4,110,-2,98])
			_seam(-2,105,3,102,inner)
			_placket(120,2,BRASS)

func _bag(id:int,side:int,long_hair:bool,pose:int):
	var colors:Array=BAGS[id]
	var edge:Color=colors[0]
	var shade:Color=colors[1]
	var cloth:Color=colors[2]
	var light:Color=colors[3]
	if side==0:
		for s in [-1,1]:
			var x:int=s*(21 if pose==0 else 20)
			_shape(INK,[x-s*4,88,x+s*3,89,x+s*2,106,x+s*6,124,x,128,x-s*5,108])
			_shape(cloth,[x-s*3,90,x+s,91,x+s,107,x+s*4,123,x+s,125,x-s*3,108])
			_r(x-2,94,2,12,light)
			_r(x-4,111,9,7,edge)
			_r(x-3,112,7,4,BRASS if id==1 else PAPER)
			_r(x-2,113,5,2,shade)
		return
	var profile:=side>=2
	var x:float=(-48 if long_hair else -46) if profile else -24
	var y:float=94 if id==1 else 89
	if long_hair:y+=9
	var w:=24 if profile else 48
	var h:=143-y
	var mid:=x+w*.5
	# Handle and gusset sit outside the piping. Keep the bag above the
	# 151-pixel profile seam so it never becomes part of a swinging thigh.
	_r(mid-7,y-6,14,9,INK)
	_r(mid-5,y-4,10,6,cloth)
	_r(mid-3,y-2,6,5,edge)
	_r(x-2,y+5,w+4,h-8,INK)
	_r(x+2,y-2,w-4,h+4,INK)
	_r(x,y+2,w,h-2,edge)
	_r(x+2,y,w-4,h-4,shade)
	_r(x+3,y+2,w-7,h-9,cloth)
	_r(x+4,y+2,w-9,3,light)
	_r(x+2,y+7,2,h-17,light)
	if profile:
		_r(x+w-6,y+3,4,h-6,edge)
		_r(x+w-5,y+6,2,h-14,light)
		_r(x+1,y+19,13,18,edge)
		_r(x+2,y+21,11,14,cloth)
		_r(x+2,y+21,11,3,light)
		_r(x+5,y+24,5,5,BRASS if id==1 else PAPER)
		# Stitch the gusset to the moving shoulder and underarm, leaving
		# the central sleeve clear for both pieces of the profile arm.
		_shape(INK,[x+w-4,y+6,-22,88,-13,84,-7,87,-13,90,-19,95,-22,y+13,x+w-4,y+15])
		_shape(cloth,[x+w-3,y+7,-21,90,-13,86,-10,87,-20,93,-23,y+10,x+w-3,y+12])
		_r(x+w-3,128,10,8,edge)
		_r(x+w-3,129,9,3,shade)
	elif id==1:
		_r(x+2,y+16,w-4,5,edge)
		_r(x+2,y+6,w-4,11,cloth)
		_r(-6,y+7,12,6,PAPER)
		_r(-4,y+9,8,2,shade)
		for s in [-1,1]:
			_r(s*14-3,y+1,6,30,edge)
			_r(s*14-2,y+1,3,29,shade)
			_r(s*14-4,y+19,9,7,BRASS)
			_r(s*14-2,y+21,5,3,edge)
			_r(s*14,y+20,2,3,PAPER)
	else:
		_r(x+6,y+7,w-12,3,edge)
		_r(x+7,y+8,w-14,1,light)
		_r(x+w-11,y+8,3,7,BRASS)
		_r(-19,116,38,22,edge)
		_r(-17,118,34,18,shade)
		_r(-16,120,31,13,cloth)
		if id==2:
			_r(-17,121,34,4,PAPER)
			_r(-5,113,10,13,edge)
			_r(-3,115,6,9,BRASS)
			_r(-1,117,2,5,shade)
			_r(9,127,5,4,light)
		else:
			for s in [-1,1]:_r(s*4-3,120,6,4,PAPER)
			_r(-8,123,16,4,PAPER)
			_r(-5,127,10,3,PAPER)
			_r(-2,130,4,2,PAPER)
			_r(-13,110,4,4,BRASS)

func paint(target:Node2D,id:int,pack:int,coat:Color,side:int,long_hair:bool,pose:int):
	pen=target
	if id>=Collection.FIRST:_lineup(id,side,long_hair)
	elif id>0:_jacket(id,coat,side)
	if pack!=0:_bag(pack,side,long_hair,pose)
