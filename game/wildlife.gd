extends RefCounted

# Shared world-space wind and animals. Only visible cells are drawn.
var fringe:Texture2D
var flight={}
var day=-1
const WHITE=Vector2(808,558)
const CACHE=Vector2(480,1058)
const Home=preload("res://game/home.gd")

static func mystery() -> int:
	var h=Book.hero
	if h.props.get("feather_found",-1)==h.day:return 0
	if h.props.get("white_bird",0)==1:return 2 if Book.area==24 else 0
	if h.day%3==0 and Book.area==23 and h.time>=1010 and h.time<1200:return 1
	if h.day%3==2 and Book.area==19 and h.time>=900 and h.time<1140:return 1
	return 0

static func find_secret(app):
	var state=mystery()
	if state==0:return
	var h=Book.hero
	if state==1:
		h.props.white_bird=1
		Music.chime(3)
		Book.save()
		var panel=app.panel(Book.pick("系红线的白鸟","A white bird with a red thread"),app.hud,890,303,true)
		app.text(panel,Book.pick("白鸟松开了爪子。一张学生证大小的旧车票落在草上。背面有行小字，「校车站南边，数第三块松动的石板。」","A faded ticket slips from its claws. On the back someone wrote, “South of the bus stop. Count three loose paving stones.”"),23,app.INK,true)
		return
	h.props.erase("white_bird")
	h.props.feather_found=int(h.day)
	h.props.feathers=h.props.get("feathers",0)+1
	Home.add(10)
	Book.remember(0,Book.pick("校车站石板下夹着一片枫叶，刻着小时候的暗号。","A pressed leaf under a stone at the bus stop bore our childhood code."))
	app.loot([10],Book.pick("一枚星形枫叶，叶脉间夹了根红线。石板背面刻着你小时候和莉莉用过的暗号。","A star-shaped maple leaf tied with red thread. Under the stone is the code you and Lily used as kids."))

func patch(w,kind:int,center:Vector2,span:Vector2,tint:Color):
	if not fringe:fringe=load("res://art/fringe.png")
	var f=fringe.get_size()
	var from=[.081,.353,.647][kind]
	var h=[.23,.277,.281][kind]
	var source=Rect2(0,from*f.y,f.x,h*f.y)
	var wind=roundf(sin(w.elapsed*1.7+center.x*.007)*2.5+sin(w.elapsed*.65+center.y)*2.0)
	var at=(center-span*.5+Vector2(wind,0)).round()
	w.draw_texture_rect_region(fringe,Rect2(at,span),source,tint,false,true)

func seams(w,view,tint):
	# Overlap silhouettes in front of adjoining terrain, including both banks.
	if view.position.y<1518 and view.end.y>1328:
		for j in [-1,0,1]:
			for side in [-1,1]:
				var x=1280*j+640+side*350
				if absf(x+w.position.x-640)<1020:patch(w,0,Vector2(x,1427),Vector2(568,135),tint)
	if view.position.y<89 and view.end.y> -94:
		for i in range(-1,2):
			var x=i*1280
			for k in 3:
				var p=Vector2(x+248+392*k,-8-13*(k%2))
				if view.grow(245).has_point(p):
					patch(w,2,p,Vector2(456,150+(i+k)%3*14),tint*Color(1,1,1,1.0-smoothstep(134,353,Book.pos.y)))
	if view.end.y>600 and view.position.y<825:
		for i in range(-3,6):
			var x=i*640
			if absf(x+w.position.x-640)>1028:continue
			if (i-1)%4==0:
				for side in [-1,1]:patch(w,1,Vector2(x+side*215,718),Vector2(353,103),tint)
			else:patch(w,1,Vector2(x,719),Vector2(670,160),tint)
	# Guard the alley mouths with rounded hedges, leaving clear paved lanes.
	if view.end.y>=0 and view.position.y<389:
		for x in [-1280,0,1280,2560]:
			if absf(x+w.position.x-640)>800:continue
			for side in [-1,1]:
				w.draw_set_transform(Vector2(x+side*76,151),-side*PI/2)
				patch(w,1,Vector2.ZERO,Vector2(368,70),tint)
				w.draw_set_transform(Vector2(x+side*72,321),-side*PI/2)
				patch(w,0,Vector2.ZERO,Vector2(137,52),tint)
				w.draw_set_transform(Vector2.ZERO)
	if view.end.y>=491 and view.position.y<693:
		for x in [-1280,0,1280,2560]:
			if absf(x+w.position.x-640)>1040:continue
			for side in [-1,1]:
				patch(w,1,Vector2(x+side*162,616),Vector2(221,91),tint)
				patch(w,0,Vector2(x+side*136,526),Vector2(171,64),tint)

func flowers(w,tint:Color,x:int,y:int,wind:float):
	var colors=[Color("fff5c6"),Color("ff8698"),Color("ffb23b"),Color("faf7fc")]
	for j in 8:
		var at=Vector2(x+j*8,y+j*11%17)
		var sway=roundf(wind+2.5*sin(w.elapsed*3.4+j*.47+x))
		var stem=at+Vector2(sway,-14-j*7%17)
		w.draw_line(at,stem,Color("4d6a21")*tint,3)
		w.draw_rect(Rect2(at+Vector2(-5,-9),Vector2(9,4)),Color("92ab2b")*tint)
		var hue=colors[absi(x+j)%4]*tint
		w.draw_rect(Rect2(stem-Vector2(6,2),Vector2(12,5)),hue)
		w.draw_rect(Rect2(stem-Vector2(2,6),Vector2(5,12)),hue)
		w.draw_rect(Rect2(stem-Vector2(2,2),Vector2(5,5)),Color("eb822a")*tint)

func bird(w,p:Vector2,side:int,t:float,flying:bool,rare:bool,tint:Color):
	var ink=Color("48263a")*tint
	var down=Color("fff4dc" if rare else "ecae61")*tint
	var coat=Color("efe4e4" if rare else "5b7380")*tint
	var flap=roundf(sin(t*17)*12) if flying else 0.
	w.draw_set_transform(p.round(),0,Vector2(side,1)*(1.48 if rare else 1.0))
	w.draw_rect(Rect2(-16,-9,23,11),ink)
	w.draw_rect(Rect2(-11,-16,22,16),ink)
	w.draw_rect(Rect2(-9,-14,19,12),down)
	w.draw_rect(Rect2(1,-22,13,15),ink)
	w.draw_rect(Rect2(3,-20,10,12),coat)
	w.draw_rect(Rect2(9,-18,3,4),ink)
	w.draw_rect(Rect2(14,-14,5,3),Color("ffb72e")*tint)
	w.draw_rect(Rect2(-22,-12,10,5),ink)
	w.draw_line(Vector2(0,-9),Vector2(-12,-10+flap),ink,11)
	w.draw_line(Vector2(0,-10),Vector2(-12,-11+flap),coat,7)
	if not flying:
		for i in [-6,3]:w.draw_rect(Rect2(i,0,2,5),ink)
	if rare:w.draw_rect(Rect2(2,-8,9,4),Color("e73735")*tint)
	w.draw_set_transform(Vector2.ZERO)

func living(w,view,tint,night):
	var t=w.elapsed
	var wind=sin(t*1.85)*3+sin(t*.79)*2
	var global_pos=Vector2(Book.area%7*2560,floori(Book.area/7.0)*2160)
	if day!=Book.hero.day:
		flight.clear()
		day=Book.hero.day
	for tile in [-1,0,1]:
		for loc in [Vector2(192,605),Vector2(952,615),Vector2(264,969),Vector2(832,1320),Vector2(415,1686),Vector2(415,-474)]:
			var at=loc+Vector2(tile*1280,0)
			if view.grow(83).has_point(at):flowers(w,tint,int(at.x),int(at.y),wind)
		for n in 5:
			var base=Vector2(tile*1280+[355,922,541,1037,418][n],[521,565,1048,1155,1770][n])
			if not view.grow(380).has_point(base) or night>.72 or Book.today.weather in [3,5]:continue
			var key=base+global_pos
			var dt=t-flight.get(key,-40.0)
			if dt>18 and Book.pos.distance_to(base)<165:
				flight[key]=t
				dt=0.0
				if n in [0,2] and w.active:Music.note(19+n,0,-23)
			var side=-1 if n%2 else 1
			var jump=maxf(0,sin(t*4+base.x)) if sin(t*1.3+n)>.1 else 0.
			var p=base+Vector2(15*sin(t+n),-9*jump)
			if dt<18:
				if dt>3:continue
				p+=Vector2(side*dt*193,-dt*172+7*sin(t*8))
			else:w.draw_shadow(base+Vector2(15*sin(t+n),6),Vector2(15,4),Color("49213264"))
			bird(w,p,side,t+n,dt<3,false,tint)
	# A flock banks across the rooftops; the trailing birds beat out of phase.
	if Book.today.weather!=3 and night<.62:
		var phase=fposmod(t+5.0,22.0)
		if phase<13:
			for i in 4:
				var p=Vector2(phase*149-143-i*71,168+sin(phase*.62+i*.46)*43+absi(i-2)*28)-w.position
				if view.grow(48).has_point(p):bird(w,p,1,t+i*.12,true,false,tint)
	if mystery()==1:
		bird(w,WHITE+Vector2(0,sin(t*3)*4),1,t,true,true,tint)
		w.nameplate(WHITE-Vector2(0,57),"?",true)
	if mystery()==2:
		w.sparkle(CACHE,.78+.2*sin(t*4))
		w.nameplate(CACHE-Vector2(0,24),"…",true)
	# Global coordinates keep windborne petals moving in the same direction
	# when the player, a follower and the camera cross a stream together.
	for i in 42:
		var p=Vector2(i*213+t*(20+i%7*5)+wind*6,i*379+t*(14+i%5*4)+11*sin(t*1.6+i))
		p=(p-global_pos-view.position+Vector2(26,24)).posmodv(Vector2(1332,768))+view.position-Vector2(26,24)
		if night>.68:
			var a=.44+.4*sin(t*2.6+i*4)
			w.draw_circle(p,8,Color(1,.83,.27,a*.27))
			w.draw_circle(p,2,Color(1,.94,.49,a))
		else:
			var hue=[Color("fa8b35"),Color("fffbef"),Color("e8a1af"),Color("d6db61")][Book.today.season]
			var size=2+roundf(absf(sin(t*3+i))*5)
			w.draw_rect(Rect2(p.round(),Vector2(size,4)),hue*tint)
			w.draw_rect(Rect2(p.round()+Vector2(2,-2),Vector2(3,7)),hue.lightened(.2)*tint)
