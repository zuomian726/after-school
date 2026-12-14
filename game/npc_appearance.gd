extends RefCounted

const Sprites=preload("res://game/sprites.gd")
const FRECKLES=1
const BROWS=2
const TIRED=4
const MOLE=8
const NOTCH=16
const SPOTS=32
const CREASE=64
const TAPE=128
const PAINT=256
enum { NONE, PINS, PENCIL, STUD, PETALS, BEADS, CLASP, NOTE }

# Height, shoulder width, skin/brow details, accessory. IDs follow Book.person.
# The last three keep the different adult and child proportions in size_for().
const LOOKS=[
	[96,101,FRECKLES,NONE],       # Lily
	[115,112,BROWS|NOTCH,STUD],   # Ethan
	[108,98,TAPE,NONE],           # Chloe
	[106,90,TIRED|FRECKLES,NONE], # Noah
	[97,93,MOLE,CLASP],           # Madison
	[103,92,SPOTS|TIRED,NONE],    # Mason
	[111,108,BROWS,BEADS],        # Zoe
	[109,99,MOLE,PINS],           # Ava
	[94,106,NOTCH|SPOTS,STUD],    # Jayden
	[98,101,BROWS|FRECKLES,NONE], # Leo
	[105,108,MOLE|BROWS,NONE],    # Isabella
	[102,119,FRECKLES|CREASE,NONE], # Logan
	[112,113,BROWS|TAPE,NONE],    # Carter
	[106,116,SPOTS,NONE],         # Blake
	[108,91,BROWS|MOLE,NONE],     # Henry
	[101,94,NOTCH|MOLE,PINS],     # Grace
	[95,107,TAPE|FRECKLES,NONE],  # Riley
	[98,88,TIRED|MOLE,PENCIL],    # Oliver
	[103,90,MOLE,STUD],           # Sophia
	[110,89,TIRED,NOTE],          # Lucas
	[97,111,FRECKLES,BEADS],      # Harper
	[91,98,PAINT,PENCIL],         # Mia
	[96,108,TIRED|SPOTS,NONE],    # Dylan
	[93,94,FRECKLES|MOLE,CLASP],  # Emma
	[105,92,TIRED|NOTCH,NONE],    # Alex
	# The five blocks alternate six town residents with six students.
	[99,105,FRECKLES,BEADS],[111,116,TIRED|BROWS,NONE],[94,108,CREASE|MOLE,NONE],
	[102,92,SPOTS,STUD],[110,104,BROWS,PENCIL],[96,117,FRECKLES|SPOTS,NONE],
	[104,105,NOTCH,NOTE],[94,96,MOLE,PINS],[113,93,BROWS|TAPE,NONE],
	[96,112,MOLE,PETALS],[108,94,TIRED,NONE],[101,99,FRECKLES,PENCIL],
	[105,114,MOLE|BROWS,PETALS],[101,111,CREASE|TIRED,NONE],[90,104,CREASE,CLASP],
	[109,89,BROWS|SPOTS,STUD],[99,116,FRECKLES,PENCIL],[107,94,TIRED|MOLE,NONE],
	[96,109,FRECKLES,NOTE],[102,100,MOLE,BEADS],[109,90,SPOTS|TAPE,NONE],
	[100,113,TIRED|BROWS,NONE],[106,95,NOTCH,STUD],[92,97,FRECKLES,CLASP],
	[93,112,CREASE|FRECKLES,NONE],[109,119,BROWS|CREASE,NONE],[100,92,TIRED,CLASP],
	[113,107,BROWS|MOLE,STUD],[98,102,CREASE|MOLE,PENCIL],[96,110,SPOTS,PETALS],
	[108,103,MOLE,NOTE],[103,89,SPOTS|TIRED,NONE],[105,98,FRECKLES|TAPE,NONE],
	[95,103,FRECKLES,PETALS],[110,91,TIRED,PENCIL],[91,114,BROWS,NONE],
	[112,95,TIRED|SPOTS,PENCIL],[102,112,MOLE|CREASE,NONE],[92,106,CREASE,PETALS],
	[99,97,FRECKLES,PINS],[111,118,BROWS|NOTCH,NONE],[95,115,MOLE,BEADS],
	[100,116,NOTCH|BROWS,NOTE],[107,93,TIRED,STUD],[97,101,FRECKLES,BEADS],
	[104,96,SPOTS|MOLE,NONE],[92,105,TIRED|FRECKLES,NONE],[111,102,BROWS,PENCIL],
	[96,113,MOLE|FRECKLES,NONE],[108,92,FRECKLES|CREASE,NONE],[104,98,TIRED,BEADS],
	[105,115,BROWS|CREASE,NONE],[93,109,CREASE|TIRED,CLASP],[98,96,SPOTS|FRECKLES,NONE],
	[94,102,SPOTS,NOTE],[111,97,BROWS|MOLE,STUD],[103,100,TAPE,NONE],
	[108,95,MOLE,BEADS],[97,90,TIRED|SPOTS,PENCIL],[101,110,NOTCH|FRECKLES,NONE],
	[102,107,CREASE|BROWS,NONE],[99,96,MOLE|CREASE,NONE],[97,103,FRECKLES,NONE]
]

static func height(id:int) -> float:
	return LOOKS[id][0]*.01

static func width(id:int) -> float:
	return LOOKS[id][1]*.01

# Measured on cast.png, before the two-pixel cell trim.
const FRONT=[
	[156,89],[142,87],[143,90],[115,91],[114,84],
	[151,78],[154,86],[137,84],[118,82],[104,80],
	[151,76],[135,72],[133,77],[106,82],[110,78],
	[155,74],[140,76],[123,79],[120,79],[102,76],
	[150,72],[141,73],[125,71],[118,74],[102,71]
]
# Single visible eye relative to the full right-facing atlas.
const PROFILE=[
	[179,91],[409,89],[665,90],[894,91],[1145,89],
	[169,329],[421,334],[657,334],[891,332],[1137,331],
	[173,579],[405,574],[651,577],[896,582],[1140,579],
	[172,829],[405,829],[651,831],[895,830],[1143,829],
	[169,1075],[414,1076],[651,1074],[903,1077],[1140,1075]
]
const LOCAL_PROFILE=[
	[161,90],[372,89],[608,81],[838,90],[1062,93],[1285,91],
	[160,337],[376,342],[617,350],[830,337],[1062,345],[1286,345],
	[160,572],[372,566],[605,572],[828,572],[1063,577],[1286,578],
	[157,800],[378,807],[603,801],[838,806],[1053,794],[1287,807],
	[162,1017],[371,1019],[606,1021],[825,1010],[1062,1016],[1284,1014]
]
const PEER_PROFILE=[
	[169,74],[386,75],[599,75],[822,74],[1039,73],[1266,76],
	[169,308],[393,314],[601,309],[817,309],[1037,309],[1258,313],
	[173,551],[385,550],[615,554],[826,551],[1036,550],[1254,552],
	[168,787],[385,788],[606,794],[817,787],[1041,790],[1256,787],
	[174,1009],[382,1004],[601,1003],[818,1007],[1034,1004],[1255,1006]
]

static func eyes(id:int,profile:bool) -> Vector2:
	if id>=85:
		return ([Vector2(329,161),Vector2(829,205),Vector2(1310,420)] if profile else
			[Vector2(289,159),Vector2(773,205),Vector2(1273,401)])[id-85]
	var data:Array
	if id<25:
		data=PROFILE[id] if profile else FRONT[id]
		if not profile:return Vector2(data[0],data[1])-Vector2(2,2)
	elif profile:
		data=(PEER_PROFILE if Sprites.student(id) else LOCAL_PROFILE)[Sprites.slot(id)]
	else:
		data=Sprites.metrics(id)
		return Vector2(data[4]-data[0],data[5]-data[1])
	return Vector2(data[0],data[1])

const INK=Color("381e31")
const GOLD=Color("f5b550")
const GLEAM=Color("fff3bd")
const ACCENTS=[Color("d95153"),Color("4fc4bf"),Color("f59347"),Color("96bee5"),Color("e38cb4")]

static func _r(c:CanvasItem,x:float,y:float,w:float,h:float,color:Color):
	c.draw_rect(Rect2(x,y,w,h),color)

# Local eye centres are 36 pixels apart. In profile, the origin is the near eye.
static func paint(c:CanvasItem,id:int,profile:bool=false,portrait:bool=false,mood:int=0):
	var marks:int=LOOKS[id][2]
	var accessory:int=LOOKS[id][3]
	var accent:Color=ACCENTS[id%5]
	var ink:=Color("361a2ad6") if id not in [9,11,12,15,24,39,45,48,68,84] else Color("90452bd4")
	var spot:=Color("78331d9a") if id not in [1,6,8,10,13,20,26,33,38,44,50,52,55,59,62,63,65,66,71,72,73,80,82] else Color("451f28b0")
	for s in ([-1] if profile or portrait and id<25 else [-1,1]):
		var x:int=0 if profile else s*18
		var y:int=2 if s==1 and id%3==0 else 0
		var cheek:=11 if not portrait or id>=25 else 14
		if marks&TIRED:
			var low:=cheek-3
			var shadow:=Color("54234d65") if id in [17,22,24] else Color("672c484d")
			_r(c,x-10,low-2,4,3,shadow)
			_r(c,x-6,low,12,4,shadow)
			_r(c,x+6,low-2,4,3,shadow)
			_r(c,x-4,low+4,8,2,Color("9c47533c"))
			_r(c,x-4,low+1,9,1,Color("5223437e"))
			_r(c,x+s*8-2,low+2,3,2,Color("712d4159"))
		if marks&BROWS and (not portrait or id>=25):
			var arch:=y-18
			_r(c,x-7,arch,14,5,ink)
			_r(c,x-4,arch-2,9,2,ink)
			_r(c,x+s*8-2,arch+1,5,4,ink)
			_r(c,x+s*11-1,arch+3,3,3,ink)
			_r(c,x-s*8-2,arch+2,5,5,ink)
			_r(c,x-5,arch+1,7,1,Color("e3a07456"))
		if marks&NOTCH and s<0 and (not portrait or id>=25 or mood==0):
			_r(c,x-5,-20,3,5,Color("ffcb9aba"))
			_r(c,x-3,-16,3,5,Color("ffcb9aba"))
		if marks&FRECKLES:
			_r(c,x-8,cheek+y,2,2,spot)
			_r(c,x+1,cheek+3-y,2,2,spot)
			_r(c,x+5,cheek-1+y,2,2,spot)
			_r(c,x-3,cheek-2,2,2,spot)
			_r(c,x-5,cheek+3,1,1,spot)
			if not profile:_r(c,s*8,cheek+1,2,2,spot)
		if marks&CREASE:
			_r(c,x+s*12-2,3,6,2,Color("732d4273"))
			_r(c,x+s*14-2,7,5,2,Color("732d4273"))
			_r(c,x-6,cheek,12,2,Color("8233466a"))
		if s>0:continue
		if marks&MOLE:
			_r(c,x-7,cheek+2,4,4,Color("452339dc"))
			_r(c,x-6,cheek+5,2,2,Color("8b4737a8"))
		if marks&SPOTS:
			for p in [Vector2(-10,0),Vector2(-5,5),Vector2(2,3)]:
				_r(c,x+p.x,cheek+p.y,3,3,Color("af394568"))
				_r(c,x+p.x+1,cheek+p.y,2,2,Color("c44449b0"))
		if marks&TAPE:
			var left:int=x-12
			_r(c,left,cheek,17,7,Color("903f39"))
			_r(c,left+1,cheek,15,6,Color("efb678"))
			_r(c,left+5,cheek,7,6,Color("fff0c4"))
			for n in [2,13]:_r(c,left+n,cheek+2,2,2,Color("b47554"))
		if marks&PAINT:
			_r(c,x-11,cheek,9,4,Color("218eac"))
			_r(c,x-7,cheek+3,10,3,Color("59c3d2"))
			_r(c,x+4,cheek,4,4,GOLD)
	if accessory!=NONE and not (portrait and id<25 and accessory in [STUD,BEADS]):
		_trim(c,accessory,accent,profile,portrait and id<25)

static func studs(c:CanvasItem,kind:int,accent:Color,origin:Vector2):
	for n in (3 if kind==BEADS else 1):
		var p:=origin+Vector2(n*3,n*6)
		c.draw_circle(p,4.5,INK)
		c.draw_circle(p,3.4,accent if n==1 else GOLD)
		c.draw_rect(Rect2(p-Vector2(2,2),Vector2(3,3)),GLEAM)

static func _trim(c:CanvasItem,kind:int,accent:Color,profile:bool,photo:bool):
	# Near temple, clear of lashes and the existing glasses.
	var x:float=-32 if profile else (-57 if photo else -35)
	var y:float=-22 if not photo else -32
	match kind:
		PINS:
			for n in 2:
				var top:=y+8*n
				_r(c,x-8,top,18,6,INK)
				_r(c,x-6,top+1,14,3,GOLD if n else accent)
				_r(c,x-5,top+1,5,1,GLEAM)
		PENCIL:
			for n in 6:
				_r(c,x-n*2,y+5*n,8,7,INK)
				_r(c,x+1-n*2,y+5*n,6,5,Color("dd7554") if not n else GOLD)
				_r(c,x+2-n*2,y+5*n,2,5,GLEAM)
			_r(c,x-10,y+30,5,3,Color("e5b580"))
			_r(c,x-10,y+33,3,3,INK)
		STUD,BEADS:
			studs(c,kind,accent,Vector2(x-4,9))
		PETALS:
			for n in 5:
				var p:=Vector2(x,y)+Vector2(0,-6).rotated(n*TAU/5.0).round()
				c.draw_circle(p,5,Color("57233b"))
				c.draw_circle(p,3.5,accent)
				_r(c,p.x-2,p.y-2,3,2,accent.lightened(.55))
			c.draw_circle(Vector2(x,y),4,Color("723143"))
			_r(c,x-2,y-2,5,5,GOLD)
			_r(c,x-2,y-2,3,2,GLEAM)
		CLASP:
			_r(c,x-8,y-3,17,8,INK)
			_r(c,x-7,y-1,15,4,GOLD)
			_r(c,x-4,y-5,9,12,INK)
			_r(c,x-3,y-3,7,8,accent)
			_r(c,x-2,y-3,4,3,GLEAM)
		NOTE:
			_r(c,x-2,y-9,5,17,INK)
			_r(c,x-1,y-8,3,15,GOLD)
			_r(c,x,y-8,8,4,GLEAM)
			_r(c,x-8,y+4,10,7,INK)
			_r(c,x-7,y+5,8,5,accent)
