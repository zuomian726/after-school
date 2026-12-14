extends RefCounted

# All coordinates are in small local pixel grids, with the origin at the feet of each piece.
const INK=Color("382139")
const DARK=Color("673334")
const WOOD=Color("a95733")
const HONEY=Color("e59750")
const GOLD=Color("ffd371")
const MILK=Color("fff0bf")
const RAMPS=[
	[Color("782d43"),Color("c64a51"),Color("ef7562"),Color("ffb17b")],
	[Color("18505a"),Color("26867a"),Color("64bd8b"),Color("bddc85")],
	[Color("333965"),Color("5367a1"),Color("809ed1"),Color("bee1e6")],
	[Color("803b23"),Color("d66a2c"),Color("f9a240"),Color("ffdc77")]
]
const PAINT=[["莓果","Berry"],["松针","Pine"],["月蓝","Moon"],["蜜糖","Honey"]]
const MOTIFS=[["星星","Star"],["枫叶","Maple"],["小鱼","Fish"],["信封","Letter"],["星球","Planet"],["花朵","Flower"],["沙漏","Hourglass"],["学士帽","Grad cap"]]
const PATCH=[
	["....1....","...121...","...121...","111222111",".1222221.","..12221..","..12121..",".121.121.",".11...11."],
	["....1....","..1.2.1..","..12221..","112222211",".1222221.","..12221..",".1121211.","....1....","...1....."],
	[".........","...111...","1.12221..","11123221.","112222211","11122221.","1.11111..",".........","........."],
	[".........","111111111","122222221","112222211","121222121","122111221","122222221","111111111","........."],
	[".........","...111...","..12221.1",".1222211.","112111211",".112221..","1.12221..","...111...","........."],
	["...111...","...121...",".1112111.","122232221","112333211","122232221",".1112111.","...121...","...111..."],
	[".1111111.","..12221..","..12221..","...121...","....1....","...121...","..12221..","..12221..",".1111111."],
	["....1....","..11211..","112222211","122222221",".1122211.","..11111.1","..12221.1","..11111.3","........."]
]

static func _p(c,x,y,w,h,color):
	c.draw_rect(Rect2(x,y,w,h),color)

static func _oval(c,x:int,y:int,rx:int,ry:int,color):
	for j in range(-ry,ry+1):
		var dx=roundi(rx*sqrt(maxf(0,1.0-pow(j/(ry+.3),2))))
		_p(c,x-dx,y+j,dx*2+1,1,color)

static func _ray(c,a:Vector2,b:Vector2,thick:int,color):
	var n=ceili(a.distance_to(b))
	for i in n+1:
		var dot=a.lerp(b,i/float(maxi(1,n))).round()
		_p(c,dot.x,dot.y,thick,thick,color)

static func _glow(c,x,y,r,color):
	for i in range(5,0,-1):
		c.draw_circle(Vector2(x,y),r*i*.2,Color(color,.045))

static func _star(c,x,y,color):
	_p(c,x-1,y,3,1,color)
	_p(c,x,y-1,1,3,color)
	_p(c,x,y,1,1,MILK)

static func _legs(c,x:int):
	for k in [-x,x-2]:
		_p(c,k,-6,3,6,INK)
		_p(c,k+1,-5,1,4,HONEY)

static func _base(c,y:int,w:int):
	_p(c,-w,y,w*2,4,INK)
	_p(c,1-w,y+1,w*2-2,2,WOOD)
	_p(c,1-w,y+1,w*2-2,1,HONEY)

static func piece(c,id:int,dye:int,point:Vector2,unit:float,t:float,lit:bool,feed:int,picture,shade:float=0.0):
	var r=RAMPS[dye]
	c.draw_set_transform(point.round(),0,Vector2.ONE*unit)
	if id<8:
		_oval(c,0,-1,15,2,Color("35182977"))
	match id:
		0:
			_legs(c,11)
			_p(c,-14,-14,28,10,INK)
			_p(c,-13,-14,26,9,r[0])
			for k in range(-12,13,4):
				_p(c,k,-12,3,6,r[1])
				_p(c,k+1,-11,1,4,r[2])
			_oval(c,0,-14,15,6,INK)
			_oval(c,0,-14,14,5,r[2])
			_oval(c,0,-14,12,4,r[1])
			for k in [-8,0,8]:
				_p(c,k-1,-15,3,2,r[0])
				_p(c,k,-13,2,1,r[3])
			_p(c,-9,-18,10,1,r[3])
			_p(c,8,-10,2,7,GOLD)
			_p(c,7,-4,4,2,HONEY)
		1:
			if lit:_glow(c,0,-14,22,GOLD)
			_oval(c,0,-3,9,3,INK)
			_oval(c,0,-4,8,2,r[0])
			_p(c,-5,-5,10,1,r[2])
			_p(c,-3,-17,6,13,INK)
			_p(c,-2,-16,4,11,HONEY)
			_p(c,-2,-15,2,10,GOLD)
			_oval(c,0,-16,12,9,INK)
			_oval(c,0,-16,11,8,r[1])
			_oval(c,0,-14,11,4,INK)
			_oval(c,0,-14,10,3,MILK if lit else HONEY)
			_p(c,-11,-17,22,4,r[0])
			_p(c,-10,-17,20,2,r[2])
			for pair in [[-7,-20],[-1,-23],[5,-20]]:_p(c,pair[0],pair[1],3,2,MILK)
			_p(c,8,-13,1,6,GOLD)
			_p(c,7,-8,3,2,r[2])
		2:
			if lit:_glow(c,0,-13,21,Color("53c6ef"))
			_legs(c,12)
			_p(c,-15,-24,30,21,INK)
			_p(c,-14,-23,28,18,Color("254365"))
			_p(c,-13,-21,26,10,Color("27788b"))
			_p(c,-13,-20,26,2,Color("54b3b7"))
			for k in range(-12,13,3):_p(c,k,-8-abs(k)%2,3,3,HONEY if k%2==0 else GOLD)
			for k in [-11,-8,9]:
				var height=7+absi(k)%4
				_p(c,k,-7-height,1,height,Color("5ab771"))
				for j in range(2,height,3):_p(c,k-1,-7-j,3,1,Color("acda80"))
			for i in 1+int(feed>=3)+int(feed>=7):
				var x=roundi(sin(t*.85+i*2.0)*8)
				var y=-17+i*3
				var color=[GOLD,Color("f8805a"),MILK][i]
				_p(c,x-2,y,5,2,color)
				_p(c,x+(-4 if cos(t*.85+i*2.0)>0 else 2),y-1,2,4,color)
				_p(c,x+(1 if cos(t*.85+i*2.0)>0 else -1),y,1,1,INK)
			for j in 3:_p(c,6+j%2,-9-int(fmod(t*3+j*4,11)),1,1,MILK)
			_p(c,-13,-19,1,5,Color("e8ffedaa"))
			_p(c,-15,-24,30,2,r[0])
			_p(c,-14,-24,28,1,r[2])
			_base(c,-6,16)
		3:
			_ray(c,Vector2(-1,-25),Vector2(-11,-2),3,INK)
			_ray(c,Vector2(0,-25),Vector2(9,-2),3,INK)
			_p(c,-16,-23,32,20,INK)
			_p(c,-15,-22,30,18,r[2])
			_p(c,-14,-21,28,16,MILK)
			if picture:c.draw_texture_rect(picture,Rect2(-13,-20,26,14),false)
			else:
				_p(c,-13,-20,26,14,Color("769ab7"))
				_oval(c,6,-16,3,3,GOLD)
				for k in range(-13,13):
					var h=2+roundi(5*absf(sin(k*.23+.75)))
					_p(c,k,-6-h,1,h,Color("2a6370"))
				_p(c,-13,-9,26,3,Color("449caa"))
				_p(c,3,-8,7,1,GOLD)
			_p(c,-3,-24,6,3,HONEY)
		4:
			_legs(c,11)
			_p(c,-13,-20,26,16,INK)
			_p(c,-12,-19,24,14,r[1])
			_p(c,-11,-18,22,1,r[3])
			_p(c,-10,-16,12,10,INK)
			for j in 4:_p(c,-9,-15+j*2,10,1,HONEY)
			_p(c,4,-16,6,3,GOLD)
			_p(c,4+int(fmod(t,4)), -16,1,3,INK)
			for x in [5,9]:
				_oval(c,x,-9,2,2,INK)
				_p(c,x-1,-10,2,2,MILK)
			_ray(c,Vector2(-10,-20),Vector2(-4,-26),1,INK)
			_p(c,-5,-27,2,2,GOLD)
			_p(c,14,-13,2,4,INK)
			_p(c,15,-14,3,2,r[2])
		5:
			_legs(c,11)
			_p(c,-14,-18,28,15,INK)
			_p(c,-13,-17,26,13,WOOD)
			for i in 7:
				var height=7+(i*7)%5
				var x=-12+i*3
				_p(c,x,-5-height,3,height,INK)
				_p(c,x,-5-height,2,height,RAMPS[(dye+i)%4][2])
				_p(c,x,-4-height,2,1,GOLD)
			_ray(c,Vector2(8,-14),Vector2(11,-8),3,r[0])
			_base(c,-6,15)
			_base(c,-20,15)
			_p(c,-9,-25,12,5,INK)
			_p(c,-8,-24,11,3,r[1])
			_p(c,-8,-23,9,1,MILK)
			_p(c,6,-24,5,4,GOLD)
		6:
			for x in [-11,0,11]:
				_ray(c,Vector2(0,-13),Vector2(x,-2),2,INK)
				_ray(c,Vector2(0,-13),Vector2(x,-2),1,HONEY)
			_ray(c,Vector2(-12,-14),Vector2(8,-24),5,INK)
			_ray(c,Vector2(-8,-15),Vector2(8,-23),4,r[1])
			_ray(c,Vector2(-8,-15),Vector2(8,-23),1,r[3])
			_ray(c,Vector2(7,-26),Vector2(11,-19),3,INK)
			_ray(c,Vector2(7,-25),Vector2(10,-20),2,GOLD)
			_oval(c,0,-13,3,3,INK)
			_p(c,-1,-14,3,3,HONEY)
			if sin(t*2)>0:_star(c,14,-24,MILK)
		7:
			_legs(c,12)
			_base(c,-8,16)
			_p(c,-14,-10,28,3,r[1])
			_p(c,-12,-10,24,1,r[3])
			_oval(c,-3,-15,7,6,INK)
			_oval(c,-3,-15,6,5,r[2])
			_p(c,-7,-20,9,2,r[0])
			_p(c,-4,-22,3,2,HONEY)
			_ray(c,Vector2(-9,-14),Vector2(-13,-18),2,r[2])
			_p(c,3,-17,3,5,r[3])
			_p(c,7,-15,6,5,MILK)
			_p(c,7,-15,6,1,WOOD)
			_p(c,13,-14,2,3,HONEY)
			for i in 3:_p(c,9+roundi(sin(t*2+i)),-17-int(fmod(t*3+3*i,9)),1,2,Color("fff7d79a"))
		8,9:
			for side in [-1,1]:
				for k in range(-5,6,2):_p(c,51*side-3,k,7,1,r[3])
			for j in 4:_oval(c,0,0,50-3*j,14-j,[INK,r[2],r[0],r[1]][j])
			for k in range(-32,33,8):
				var y=8 if absi(k)<29 else 6
				for s in [-1,1]:_p(c,k,s*y,3,1,r[3])
			if id==8:
				for k in [-28,-14,0,14,28]:
					for i in range(-5,6):
						var bar=5-absi(i)
						_p(c,k-bar,i,bar*2+1,1,r[2] if absi(k)==14 else MILK)
					_p(c,k-1,-1,3,3,r[0])
			else:
				for k in range(-36,37,3):
					var wave=roundi(sin(k*.25)*3)
					for i in [-3,1]:_p(c,k,wave+i,4,2,r[3] if i<0 else r[0])
		10,11,12:
			var prev=Vector2(-33,-3)
			for k in range(-32,34):
				var point_on_wire=Vector2(k,roundi(6-9*pow(k/33.0,2)))
				_ray(c,prev,point_on_wire,1,INK)
				prev=point_on_wire
				if k%8!=0:continue
				var y=point_on_wire.y+2
				var bright=GOLD if k%16 else r[3]
				if lit:_glow(c,k,y,8+sin(k+t*2),bright)
				_p(c,k-1,y-2,3,2,DARK)
				_p(c,k-2,y,5,3,bright if lit else r[0])
				_p(c,k-1,y+3,3,1,r[2])
				if id==10:_p(c,k-1,y,2,2,MILK if lit else r[1])
				elif id==11:
					_p(c,k-2,y-1,1,2,r[2])
					_p(c,k+2,y-1,1,2,r[2])
					_p(c,k,y+4,1,2,r[1])
				else:_star(c,k,y+3,MILK if lit else r[1])
	if shade>0 and id<8 and (not lit or id not in [1,2]):
		# A short grounding shadow keeps the object seated on the night floor.
		_oval(c,0,0,14,1,Color(.12,.07,.18,shade))
	c.draw_set_transform(Vector2.ZERO)

static func pull(c,point:Vector2,zoom:float,lit:bool):
	c.draw_set_transform(point*zoom,0,Vector2.ONE*zoom*2)
	_p(c,-1,-10,2,9,INK)
	_p(c,-1,-10,1,9,HONEY)
	_oval(c,0,0,6,6,INK)
	_oval(c,0,-1,5,5,WOOD)
	_oval(c,0,-1,4,4,GOLD if lit else Color("436880"))
	_star(c,0,-1,MILK)
	_p(c,-1,5,3,3,INK)
	_p(c,0,5,1,2,HONEY)
	c.draw_set_transform(Vector2.ZERO)

static func patch(c,id:int,x:int,y:int):
	if id<0:return
	var fill=[GOLD,Color("f57849"),Color("5ccee0"),MILK,Color("b9a8fb"),Color("fa88a4"),GOLD,Color("56548b")][id]
	for j in 9:
		for i in 9:
			var value=PATCH[id][j].unicode_at(i)-48
			if value>0:_p(c,x+i,y+j,1,1,[INK,Color("562d42"),fill,GOLD][value])

# The hall already contains the steel door, lock, vents and shared base.
# Attach the player's fittings to it. The inventory preview still draws a full door.
static func hall_locker(c,rect:Rect2,dye:int,stickers:Array,unread:bool,t:float):
	if dye!=0:
		var r=RAMPS[[2,1,0,3][dye]]
		c.draw_rect(rect,Color(r[1],.53))
		c.draw_rect(Rect2(rect.position+Vector2(1,1),Vector2(2,rect.size.y-2)),Color(r[2],.5))
	c.draw_set_transform(rect.position+Vector2(2,1),0,Vector2(2,2))
	_number(c,22)
	patch(c,stickers[0],3,65)
	patch(c,stickers[1],13,69)
	if unread:_letter(c,79,t)
	c.draw_set_transform(Vector2.ZERO)

static func _number(c,y:int):
	_p(c,4,y,16,10,INK)
	_p(c,5,y+1,14,8,MILK)
	_p(c,5,y+8,14,1,GOLD)
	_p(c,7,y+3,2,1,DARK)
	_p(c,8,y+2,2,6,DARK)
	_p(c,12,y+2,5,1,DARK)
	_ray(c,Vector2(16,y+3),Vector2(13,y+7),1,DARK)

static func _letter(c,y:int,t:float):
	_p(c,3,y,14,10,INK)
	_p(c,4,y+1,12,8,MILK)
	for j in 6:_p(c,4+j,y+1+j,12-2*j,1,Color("edbd76"))
	_p(c,9,y+4,3,3,Color("c62842"))
	_star(c,18,y+7+roundi(sin(t*3)),GOLD)

static func door(c,rect:Rect2,dye:int,stickers:Array,unread:bool,t:float):
	var r=RAMPS[[2,1,0,3][dye]]
	c.draw_set_transform(rect.position,0,rect.size/Vector2(24,96))
	_p(c,0,0,24,96,INK)
	_p(c,1,1,22,94,r[0])
	_p(c,2,2,20,91,r[1])
	_p(c,2,2,20,1,r[2])
	_p(c,2,3,1,89,r[2])
	for j in [5,8,11,83,86,89]:
		_p(c,6,j,12,1,r[0])
		_p(c,7,j+1,10,1,r[2])
	_number(c,15)
	patch(c,stickers[0],8,28)
	patch(c,stickers[1],5,41)
	_p(c,17,44,4,12,INK)
	_p(c,18,45,2,8,GOLD)
	_p(c,4,54,12,3,r[0])
	_p(c,4,54,12,1,INK)
	if unread:_letter(c,55,t)
	c.draw_set_transform(Vector2.ZERO)
