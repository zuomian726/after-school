extends RefCounted

# 56×48 painted sprites. Alternate paw contact, ears and tail independently.
const COAT={
	"k":"3c2233","e":"632f2d","d":"9c4a2c","s":"d96b30","a":"ed933d","h":"ffbc59","g":"ffdc82",
	"b":"a96a62","l":"ebb98c","m":"ffdea8","w":"fff1d1","f":"fff9e8","t":"27616a","v":"409494","u":"8edad1",
	"p":"ef6c79","r":"a3334b","c":"f7a6a1","z":"455373","i":"85b8b0","y":"ffcf4e","j":"e38032","x":"377ec3"
}
var cache={}
var canvas:Image
var tones={}
var y0=0
var x0=0
var pet=false

func _init():
	for k in COAT:tones[k]=Color(COAT[k])

func _dot(x:int,y:int,key:String):
	if x+x0>=0 and y+y0>=0 and x+x0<56 and y+y0<48:canvas.set_pixel(x+x0,y+y0,tones[key])

func _box(x:int,y:int,w:int,h:int,key:String):
	var area=Rect2i(x+x0,y+y0,w,h).intersection(Rect2i(0,0,56,48))
	if area.has_area():canvas.fill_rect(area,tones[key])

func _oval(x:int,y:int,rx:int,ry:int,key:String):
	for offset in range(-ry,ry+1):
		var half=roundi(rx*sqrt(maxf(0,1.0-pow(offset/(ry+.22),2))))
		_box(x-half,y+offset,half*2+1,1,key)

func _rim(x:int,y:int,w:int,h:int,tone:String):
	_oval(x,y,w,h,"k")
	_oval(x,y,w-1,h-1,tone)

func _tail(phase:int,lying:bool):
	var t=phase-2
	for inner in [false,true]:
		for n in 19:
			var a=n/18.0
			var x=roundi(25-19*a+5*a*a*a+t*1.8*a*a)
			var y=roundi(40-11*sin(a*1.23)-5*a*a-t*a*a*1.3)
			if lying:
				x=roundi(19-7*sin(a*4.4)+a*6)
				y=roundi(31+10*sin(a*2.0))
			var r=(3 if pet else 2)+(0 if inner else 1)
			_oval(x,y,r,r,"k" if not inner else ("w" if n>13 else "s" if n in [6,7,8] else "a"))
			if inner:_dot(x-1,y-1,"f" if n>13 else "h")

func _paw(x:int,y:int,tone:String):
	_rim(x,y-3,3,6,tone)
	_oval(x,y,3,3,"k")
	_oval(x,y,2,2,"l")
	_box(x-2,y-1,5,2,"w")
	_dot(x-1,y+1,"b")
	_dot(x+1,y+1,"b")

func _body(step:int,nap:bool):
	var walking=step>=0
	var lead=[-2,-1,2,1][step] if walking else 0
	if nap:
		_rim(25,34,15,10,"s")
		_oval(24,32,13,7,"a")
		_oval(21,29,8,3,"h")
		for x in [16,20,24]:
			_box(x,26,2,5,"d")
			_dot(x+2,31,"s")
		_tail(2,true)
		return
	if walking:
		_paw(22-lead,40-(2 if step==2 else 0),"d")
		_paw(33+lead,40-(2 if step==0 else 0),"l")
		_rim(27,33,13,8,"s")
		_oval(25,31,10,5,"a")
		_oval(24,29,7,2,"h")
		_oval(29,37,7,2,"m")
		_paw(18+lead,42-(2 if step==0 else 0),"a")
		_paw(37-lead,42-(2 if step==2 else 0),"w")
		if not pet:
			for x in [18,21,24]:_box(x,28,2,5,"d")
		return
	_rim(29,34,10,10,"s")
	_oval(29,34,9,7,"a")
	_rim(21,38,5,6,"s")
	_oval(21,37,4,4,"a")
	_oval(20,36,2,2,"h")
	_oval(31,34,6,8,"m")
	_oval(31,33,5,5,"w")
	_paw(26,42,"a")
	_paw(35,42,"a")

func _ears(phase:int):
	if pet:
		_rim(20,17,6,9,"d")
		_rim(41,17,6,9,"d")
		for x in [19,41]:
			_oval(x,18,4,7,"e")
			_oval(x,15,4,6,"d")
			_oval(x,13,3,3,"s")
			_dot(x-1,12,"a")
	else:
		for side in [-1,1]:
			var tip=30+side*10
			for y in 12:
				var x=tip-side*floori(y*.26)
				var r=1+int(y*.4)
				if side==1 and phase==4:x+=maxi(0,3-y)
				_box(x-r,3+y,r*2+1,1,"k")
				if y>0:_box(x-r+1,3+y,r*2-1,1,"a")
				if y>2:_box(x-r+2,3+y,r*2-3,1,"c" if y>4 else "p")

func _head(phase:int,blink:bool,nap:bool,joy:bool,feed:bool):
	_ears(phase)
	_rim(30,18,12,11,"s")
	_oval(30,17,11,9,"a")
	_oval(29,13,8,4,"h")
	_oval(27,11,4,1,"g")
	if pet:
		_oval(31,17,2,7,"m")
		_oval(31,18,1,5,"w")
		for side in [-1,1]:
			_oval(30+side*6,17,4,4,"s")
			_oval(30+side*6,15,3,2,"h")
	else:
		for i in range(-1,2):
			_box(30+i*4,9,2,4-abs(i),"s")
			_box(30+i*4,9,1,3-abs(i),"d")
		for side in [-1,1]:
			for num in 2:
				_box(30+side*10-1,17+3*num,3,1,"d")
				_dot(30+side*8,18+3*num,"s")
	_oval(30,24,7,4,"m")
	_oval(27,23,5,3,"w")
	_oval(34,23,5,3,"w")
	for side in [-1,1]:
		var x=30+side*6
		if blink:
			_box(x-2,19,5,1,"k")
			_dot(x-2,18,"k")
			_dot(x+2,18,"k")
		else:
			_oval(x,18,2,3,"k")
			_box(x-1,20,3,1,"d" if pet else "v")
			_dot(x,20,"g" if pet else "u")
			_box(x-1,16,2,2,"f")
			_dot(x+2,18,"k")
		_box(x-1,22,3,1,"c")
		if not pet:
			_box(30+side*10-3,22,6,1,"e")
			_box(30+side*11-2,24,5,1,"e")
	_oval(30,21,2 if pet else 1,1,"k")
	_dot(30,21,"z" if pet else "p")
	if (pet and not nap and not blink) or joy or feed:
		_rim(30,25,2,2,"p")
		_box(29,25,2,1,"c")
	_box(27,24,3,1,"k")
	_box(31,24,3,1,"k")
	_dot(30,23,"k")

func frame(dog:bool,phase:int,step:int,blink:bool,nap:bool,joy:bool,feed:bool,ribbon:int) -> Texture2D:
	var state=[dog,phase,step,blink,nap,joy,feed,ribbon]
	var id=hash(state)
	if cache.has(id):return cache[id]
	pet=dog
	canvas=Image.create(56,48,false,Image.FORMAT_RGBA8)
	x0=0
	y0=0
	if not nap:_tail(phase,false)
	_body(step,nap)
	x0=6 if step>=0 else 0
	y0=13 if nap else 5 if feed else -1 if step in [0,2] else 0
	if not nap:
		_rim(30,28,8,3,"t")
		_box(23,28,15,2,"v")
		_box(25,28,10,1,"u")
		if ribbon:
			for row in 6:
				_box(24+row,29+row,13-row*2,1,"e" if ribbon==1 else "z")
				_box(25+row,29+row,11-row*2,1,"r" if ribbon==1 else "x")
		_rim(30,31,2,2,"y")
		_dot(30,30,"f")
	_head(phase,blink,nap,joy,feed)
	if cache.size()>=160:cache.erase(cache.keys()[0])
	cache[id]=ImageTexture.create_from_image(canvas)
	return cache[id]
