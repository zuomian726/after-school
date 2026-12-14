extends RefCounted

const Home=preload("res://game/home.gd")
const PLOT=Vector2(389,1270)
const FISH=Vector2(784,1566)
var effect_end=-1.0
var drops_end=-1.0

func key() -> String:
	return "sunflower_%d"%Book.area

func growth() -> int:
	var day=Book.hero.props.get(key(),-1)
	if day<0:return 0
	return 1 if Book.hero.day==day else 2

func name_of(id:int) -> String:
	if id==10:return Book.pick(["浇花","看花苗","采向日葵"][growth()],["Water flowers","Seedlings","Pick sunflower"][growth()])
	return Book.pick("喂锦鲤","Feed koi")

func act(app,id:int):
	var h=Book.hero
	if id==11:
		if effect_end>app.world.elapsed:return
		effect_end=app.world.elapsed+6.0
		if h.props.get("koi",-1)!=h.day:
			h.props.koi=int(h.day)
			h.mood=mini(h.mood+5,100)
			Music.chime(1)
		else:Music.fx(1)
		Book.save()
		return
	if growth()==2:
		h.props.erase(key())
		Home.add(8)
		app.loot([8],Book.pick("花盘里还挂着露珠。带去送给同学吧，纸袋放在书包侧面。","Still covered in dew. Wrap it in the paper bag and give it to a friend."))
		return
	if growth()==1:
		app.info(name_of(10),Book.pick("叶子舒展开了。明天回来，看看有没有开花。","The leaves are unfurling. Come back tomorrow to see if it blooms."),app.hud)
		return
	if not h.house.water:
		var body=app.panel(name_of(10),app.hud,818,300,true)
		app.text(body,Book.pick("花箱的泥土裂开了。左边的石泉还在流水，去灌一壶吧。","The soil is cracked. The stone fountain on the left still works."),21,app.INK,true)
		app.action(app.flow(body),Book.pick("走到石泉边","Walk to fountain"),app.street_life.approach.bind(1),true)
		return
	h.house.water=false
	h.props[key()]=int(h.day)
	drops_end=app.world.elapsed+2.1
	Music.chime(0)
	app.elapse(2)

func draw(w,tint:Color,view:Rect2):
	if view.has_point(PLOT):
		var at=PLOT
		var phase=growth()
		# 木板、铁包角和湿润的土壤。
		w.draw_set_transform(at)
		w.draw_rect(Rect2(-82,-19,164,49),Color("482632")*tint)
		w.draw_rect(Rect2(-76,-15,152,34),Color("80402b" if not phase else "482a2f")*tint)
		for i in 4:
			w.draw_rect(Rect2(-85,-2+i*8,170,6),Color("da8849" if i==0 else "ac6033")*tint)
		for x in [-75,63]:
			w.draw_rect(Rect2(x,-3,12,32),Color("614044")*tint)
			w.draw_rect(Rect2(x+4,3,4,4),Color("e9ca86")*tint)
		for i in 5:
			var x=i*30-60
			var y=-12-i%2*6
			var height=[6,27,43][phase]
			var sway=roundf(sin(w.elapsed*2.3+i*.72)*phase*1.8)
			var stem=Vector2(x+2+sway,y-height)
			w.draw_line(Vector2(x+2,y+4),stem,Color("3b5720")*tint,5)
			w.draw_line(Vector2(x+3,y+3),stem+Vector2.RIGHT,Color("769d2a")*tint,2)
			w.draw_rect(Rect2(stem+Vector2(-12,3),Vector2(12,5)),Color("9fb93a")*tint)
			w.draw_rect(Rect2(stem+Vector2(1,-2),Vector2(10,6)),Color("668d2a")*tint)
			if phase==2:
				var center=stem-Vector2(0,6+i*11%15)
				w.draw_line(stem,center,Color("406718")*tint,4)
				for petal in 10:
					var angle=petal*TAU/10+i*.34+sway*.06
					var tip=(center+Vector2(cos(angle),sin(angle))*11).round()
					w.draw_rect(Rect2(tip-Vector2(4,4),Vector2(8,9)),Color("a4401c")*tint)
					w.draw_rect(Rect2(tip-Vector2(3,4),Vector2(6,7)),Color("ffd52b" if petal%2==0 else "ffac23")*tint)
				w.draw_circle(center,9,Color("f18816")*tint)
				w.draw_circle(center,7,Color("71371d")*tint)
				for seed in [Vector2(-4,-3),Vector2(2,-5),Vector2(-1,1)]:
					w.draw_rect(Rect2(center+seed,Vector2(3,3)),Color("c67e27")*tint)
		w.draw_set_transform(Vector2.ZERO)
		if phase==1 and drops_end>w.elapsed:
			for i in 21:
				var f=Vector2(i*17%141-73,-104+fposmod(63*i+w.elapsed*203,90))
				w.draw_rect(Rect2(at+f,Vector2(3,8)),Color("9de9ff"))
			w.nameplate(at-Vector2(0,110),Book.pick("明早来看花","Check in tomorrow"),true)
	if effect_end<=w.elapsed:return
	var pool=FISH if Book.pos.y>0 else FISH-Vector2(0,2160)
	if not view.has_point(pool):return
	var t=6.0-effect_end+w.elapsed
	for fish in 5:
		var phase=fish*1.37+t*1.28
		var radius=54+100*absf(3.0-t)*.5+fish*8
		var center=pool+Vector2(120+cos(phase)*radius*.74,-5+sin(phase)*radius*.40)
		w.draw_set_transform(center,phase+PI*.5)
		w.draw_rect(Rect2(-23,-3,51,10),Color("00414788")*tint)
		w.draw_rect(Rect2(-30,-7,12,14),Color("f7954f")*tint)
		w.draw_rect(Rect2(-20,-5,41,10),Color("fff1cd")*tint)
		w.draw_rect(Rect2(-8,-8,24,16),Color("fb6c27")*tint)
		w.draw_rect(Rect2(3,-7,6,14),Color("fff5db")*tint)
		w.draw_rect(Rect2(15,-4,3,3),Color("361c22")*tint)
		w.draw_set_transform(Vector2.ZERO)
		w.draw_arc(pool+Vector2(35+fish*12,fish*5-42),fposmod(t*36+fish*12,61)+2,0,TAU,22,Color("fffbbe9f")*tint,2)
	if t<2:w.nameplate(pool-Vector2(0,80),Book.pick("鱼群游过来了！","Here they come!"),true)
