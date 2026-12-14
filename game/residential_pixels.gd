extends RefCounted

# 每户占 96 个原生像素，整条街只烘焙一次。亮窗、飘叶和水上的纸船单独绘制。
const WIDTH=96
const INK=Color("4b3646")
const CREAM=Color("ffedbb")
const ROOFS=[Color("b44d46"),Color("407776"),Color("875170"),Color("54698b"),Color("b56b3d")]
const WALLS=[Color("ffce82"),Color("f7b899"),Color("ffedc2"),Color("aad4c0"),Color("efbc99")]
const LEAVES=[Color("de7840"),Color("609098"),Color("8cb954"),Color("4d9e69")]
var image:Image
var strip:Texture2D
var rng=RandomNumberGenerator.new()

func _r(x:int,y:int,w:int,h:int,c:Color):
	image.fill_rect(Rect2i(x,y,w,h),c)

func _crown(x:int,y:int,r:int,c:Color):
	for i in range(-r,r+1):
		var span=roundi(sqrt(r*r-i*i))
		_r(x-span,y+i,span*2+1,1,c)

func _tree(x:int,y:int):
	var leaf=LEAVES[Book.today.season]
	_r(x-2,y,5,34,INK)
	_r(x-1,y,2,34,Color("ac684a"))
	for k in [-1,1,0]:
		var a=x+k*8
		var b=y+absi(k)*9
		_crown(a,b,12,INK)
		_crown(a,b-1,11,leaf.darkened(.27))
		_crown(a-2,b-4,9,leaf)
		for n in 11:
			var shade=Color("e1f6f2") if Book.today.season==1 else leaf.lightened(.37)
			_r(a+rng.randi_range(-9,3),b-rng.randi_range(2,10),3,2,shade)

func _flowers(x:int,y:int,w:int):
	_r(x,y,w,4,INK)
	_r(x+1,y,w-2,3,Color("c05a45"))
	_r(x-1,y-1,w+2,1,CREAM)
	for i in range(1,w-1,3):
		var h=rng.randi_range(2,5)
		_r(x+i,y-h,2,h,Color("387455"))
		_r(x+i-1,y-h,3,2,[CREAM,Color("ff7491"),Color("ffc44b")][rng.randi()%3])

func _window(x:int):
	_r(x-10,70,20,19,INK)
	_r(x-9,71,18,17,CREAM)
	_r(x-8,72,16,15,Color("477089"))
	for a in [-7,1]:
		_r(x+a,73,6,6,Color("87b7bd"))
		_r(x+a,81,6,5,Color("628c9c"))
		_r(x+a+1,74,1,3,Color("dcf3cf"))
	_r(x-1,71,2,17,CREAM)
	_r(x-9,79,18,2,CREAM)
	_flowers(x-10,91,20)

func _house(x:int,id:int,slot:int):
	var variant=(slot+id*3)%5
	var roof=ROOFS[variant]
	var wall=WALLS[(id+slot*3)%5]
	var eave=59+id%3
	var top=34+slot%4*2
	var chimney=x+(-23 if slot%2 else 20)
	_r(chimney,top-3,7,19,INK)
	_r(chimney+1,top-3,5,17,Color("c4684a"))
	_r(chimney-1,top-5,9,3,INK)
	_r(chimney,top-5,7,1,CREAM)
	_r(x-37,eave,74,101-eave,INK)
	_r(x-35,eave,70,98-eave,wall)
	for y in range(eave,98,4):_r(x-35,y,70,1,wall.darkened(.12))
	_r(x-35,eave,70,6,wall.darkened(.32))
	_r(x-35,97,70,3,Color("96604e"))
	for y in range(top,eave+3):
		var width=40-maxi(0,eave-y)*(1 if variant in [0,3] else 0)
		if variant not in [0,3]:width-=maxi(0,eave-y)/2
		_r(x-width,y,width*2,1,INK)
		if y==top or y>eave:continue
		_r(x-width+2,y,width*2-4,1,roof if y%4!=0 else roof.darkened(.22))
		if y%4==1:
			for j in range(x-width+3,x+width-5,7):_r(j,y,4,1,roof.lightened(.16))
	_r(x-40,eave,80,1,CREAM)
	var peak=x+[-14,0,14][slot%3]
	for i in 12:
		_r(peak-i,top-5+i,2*i+1,1,INK)
		if i>2:_r(peak-i+2,top-5+i,2*i-3,1,CREAM)
	_r(peak-9,top+7,19,7,CREAM)
	_r(peak-5,top+3,11,10,INK)
	for a in [-4,1]:_r(peak+a,top+4,4,8,Color("87b9c3"))
	_r(peak-5,top+8,11,1,CREAM)
	_r(peak-10,top+14,21,2,INK)
	_window(x-22)
	_window(x+22)
	_r(x-10,68,20,32,INK)
	_r(x-9,69,18,30,CREAM)
	_r(x-7,70,14,29,roof.darkened(.18))
	for i in [-5,1]:
		_r(x+i,72,4,8,Color("ffce77"))
		_r(x+i,83,4,13,roof)
	_r(x+4,85,2,2,CREAM)
	_r(x-13,99,26,5,INK)
	_r(x-12,99,24,2,CREAM)
	_r(x-14,102,28,2,Color("b68c78"))
	for side in [-1,1]:
		_r(x+side*36,96,3,8,INK)
		_r(x+side*36,96,2,7,CREAM)
	_flowers(x-31,101,15)
	var post=x+30
	_r(post,99,3,8,INK)
	_r(post-4,94,11,7,INK)
	_r(post-3,95,9,5,Color("de5944"))
	_r(post-2,96,6,1,INK)
	_r(post+4,91,1,6,CREAM)
	_r(post+5,91,3,2,Color("ec4c49"))

func build(houses:Array):
	rng.seed=215+Book.area*33+Book.today.season
	var width=houses.size()*WIDTH
	image=Image.create(width,180,false,Image.FORMAT_RGBA8)
	for y in 100:_r(0,y,width,1,Color("73b9cf").lerp(Color("ffe1ac"),y/78.0))
	for i in range(0,width,16):
		var h=rng.randi_range(45,71)
		_r(i,h,16,88-h,Color("7c9ba1"))
		for a in range(2,14,4):_r(i+a,h+4,2,4,Color("ffdeb3"))
		_crown(i,85,15,Color("477666"))
	_r(0,91,width,20,Color("8dab59"))
	_r(0,108,width,44,Color("b88069"))
	for y in range(108,150,6):
		for x in range(0,width,12):
			var start=x+6 if y%12==0 else x
			_r(start,y,11,5,Color("e2ac82").lightened(rng.randf()*.17))
			_r(start,y,10,1,Color("fbd3a2"))
	for x in range(0,width,8):
		_r(x,147,7,4,Color("f6d899"))
		_r(x,151,8,2,INK)
	_r(0,153,width,27,Color("42838c"))
	for slot in houses.size():
		var x=48+slot*WIDTH
		for i in 3:
			var cloud=x+rng.randi_range(-36,15)
			var y=rng.randi_range(21,38)
			_r(cloud,y,21,2,Color("ffefd2"))
			_r(cloud+6,y-2,10,2,Color("ffefd2"))
		_r(x-12,100,24,9,Color("dfb58c"))
		for i in range(-48,48,4):
			if abs(i)>15:
				_r(x+i,98,3,8,INK)
				_r(x+i,98,2,7,CREAM)
				_r(x+i,102,4,1,CREAM)
		_house(x,houses[slot],slot)
		for n in 20:
			var a=x+rng.randi_range(-45,43)
			_r(a,rng.randi_range(110,145),2,1,Color("c48461"))
			_r(a,rng.randi_range(154,161),5,1,Color("88c5b7"))
	for x in range(96,width,96):
		_tree(x,69-rng.randi_range(0,14))
		if x%192==0:
			_r(x-2,70,4,38,INK)
			_r(x-6,59,12,15,INK)
			_r(x-4,61,8,10,Color("ffce70"))
			_r(x-2,62,4,7,CREAM)
			_r(x-8,58,16,2,INK)
			_r(x-4,55,8,3,INK)
			_r(x-5,105,10,3,INK)
	strip=ImageTexture.create_from_image(image)
	image=null

func light(canvas:Control,x:float):
	for offset in [-88,88]:
		for side in [-28,4]:
			canvas.draw_rect(Rect2(x+offset+side,292,24,24),Color("fff3a6"))
			canvas.draw_rect(Rect2(x+offset+side,324,24,20),Color("ffbd69"))

func paint(canvas:Control,scroll:float,t:float):
	canvas.draw_texture_rect(strip,Rect2(-scroll,0,strip.get_width()*4,720),false)
	var dusk=clampf((Book.hero.time-1050)/154.0,0,1)
	canvas.draw_rect(Rect2(0,0,1280,720),Color(.13,.12,.34,dusk*.54))
	for i in 4:
		var x=roundf(fposmod(i*402+t*27-scroll,1608))-128
		var y=620+roundf(sin(t*2+i))*3
		canvas.draw_rect(Rect2(x-26,y+11,54,3),Color("afe3cc"))
		for k in 5:
			canvas.draw_rect(Rect2(x-22+k*3,y+k*2,44-6*k,2),CREAM)
			canvas.draw_rect(Rect2(x-k*2,y-10+k*2,4*k+2,2),Color("fff7d8"))
	for i in 26:
		var snow=Book.today.weather==5
		var x=roundf(fposmod(i*187-scroll+t*18+sin(i+t)*24,1290))
		var y=roundf(fposmod(i*93+t*(32+i%4*6),570))+55
		canvas.draw_rect(Rect2(x,y,6,4),Color("fff7d9cc") if snow else Color("ffd476b0"))
