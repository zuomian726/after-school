extends RefCounted

const School=preload("res://game/school.gd")
const Transfer=preload("res://game/transfer.gd")
var guided=false
var walker:Button
var speaker=-1
var until=0.0
var said=""
var bubble=Rect2()
var waved={}
var owner:Dictionary
var day=-1

func mount(app):
	walker=null
	if Book.inside or Book.area not in [23,24] or Book.hero.guideHidden or not Book.today.school or Book.hero.time>=545:return
	walker=app.action(app.ui,"",toggle.bind(app.world),true)
	walker.position=Vector2(17,166)
	refresh()

func refresh():
	if not is_instance_valid(walker):return
	walker.visible=Book.hero.time<545
	walker.text=Book.pick("停下逛逛","Stop walk") if guided else Book.pick("步行去学校  ›","Walk to school  ›")

func toggle(w):
	if guided:
		cancel(w)
		return
	if Book.area not in [23,24] or Book.inside:return
	w.walk_to_block(24 if Book.area==23 else 17)
	guided=true
	refresh()

func cancel(w):
	if not guided:return
	guided=false
	w.route.clear()
	w.target=Vector2.INF
	refresh()

func next(w):
	if not guided:return
	if Book.area==24:
		w.walk_to_block(17)
		guided=true
		refresh()
	elif Book.area==17:
		guided=false
		w.walk_outside(w.passages.return_to(17))
	else:cancel(w)

func trusted(index:int) -> bool:
	var h=Book.hero
	if Book.Feelings.value(index)<=-5:return false
	if Transfer.enabled(index):
		return Transfer.stage(index)>Transfer.GUARDED
	if index<25:return h.trust[index]>0 or h.hearts[index]>=2
	return h.familiarity[index-25]>=2

func tick(w):
	var h=Book.hero
	if not is_same(owner,h) or day!=h.day:
		owner=h
		day=h.day
		waved.clear()
		speaker=-1
	if speaker>=0 and (speaker not in w.neighbors or w.elapsed>=until or speaker==w.life.caller or w.person_pos(speaker).distance_to(Book.pos)>454):
		speaker=-1
		bubble=Rect2()
	if speaker>=0 or w.elapsed<until or h.time>=495 or not Book.today.school:return
	var near=INF
	var candidate=-1
	for index in w.neighbors:
		if index>=85 or waved.has(index) or index==w.life.caller or not w.life.actors.has(index):continue
		var dist=w.person_pos(index).distance_to(Book.pos)
		if dist>298:continue
		var familiar=trusted(index)
		# 学校还没熟起来的时候，值日生也会提醒转校生怎么走。
		if not familiar and (h.day!=0 or Book.area not in [23,24] or not School.is_student(index) or waved.has(-1)):continue
		var score=dist-(430 if familiar else 0)
		if score<near:
			near=score
			candidate=index
	if candidate<0:return
	speaker=candidate
	until=w.elapsed+3.9
	waved[speaker]=true
	if trusted(speaker):
		var tag=h.name.left(9)
		var greetings=[
			["%s，早！今天还坐窗边？","Morning, %s! Window seat?"],
			["%s！看谁先到校门！","Race you to school, %s!"],
			["早呀，%s。吃过了吗？","Hey %s, had breakfast?"],
			["%s，我也走这边。","I'm going that way too, %s."],
			["早，%s。树下有只猫。","Hey %s. Cat by the tree!"]]
		said=Book.word(greetings[(speaker+floori(h.day/3.0))%5])%tag
		if h.day>0 and speaker<25 and h.gifted[speaker]==h.day-1:said=Book.pick("%s，谢谢昨天的礼物！","Thanks for yesterday, %s!")%tag
		if Book.today.weather in [2,3]:said=Book.pick("%s，来我伞下。","Share my umbrella, %s.")%tag
		w.life.react(speaker,1)
	else:
		waved[-1]=true
		said=Book.pick("转学生？车站往右。","New here? Bus stop’s east.") if Book.area==23 else Book.pick("校门在桥那边。","School’s over the bridge.")
		w.life.react(speaker,7)

func draw(w):
	if Book.inside:return
	if guided and w.target.is_finite():
		var dir=Book.pos.direction_to(w.target)
		var p=(Book.pos+dir*98).round()
		var ink=Color("6d3431")
		for i in 2:
			var center=p+dir*(23*i+4*sin(w.elapsed*4))
			var lines=PackedVector2Array([center-dir.rotated(.83)*17,center,center-dir.rotated(-.83)*17])
			w.draw_polyline(lines,ink,11)
			w.draw_polyline(lines,Color("ffe384"),6)
	if speaker<0 or w.elapsed>=until or not w.life.actors.has(speaker) or speaker==w.life.caller:return
	var foot=w.person_pos(speaker)
	var width=w.font.get_string_size(said,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+28
	var at=foot-Vector2(width*.5,w.size_for(speaker,foot)+76)
	at.x=clampf(at.x,-w.position.x+12,1268-width-w.position.x)
	at.y=maxf(at.y,148-w.position.y)
	bubble=Rect2(at.round(),Vector2(width,42))
	w.draw_rect(bubble.grow(3),Color("482738"))
	w.draw_rect(bubble,Color("fff2ca"))
	w.draw_string(w.font,bubble.position+Vector2(14,28),said,HORIZONTAL_ALIGNMENT_LEFT,-1,19,Color("753144"))
