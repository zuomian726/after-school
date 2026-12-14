extends HBoxContainer

# 挂在当前 HUD 上。切区、进门、打开对话都会随 HUD 离树，解除追逐和临时配乐。
signal caught(index:int)
const DAMAGE=15
const TAUNTS=[
	["喂，笨蛋！说你呢！","Hey, loser! Yes, you!"],
	["你真讨人嫌！","You’re such a pest!"],
	["胆小鬼，别跑！","Don’t run, coward!"]
]
var app
var state:Dictionary
var scene=[]
var first=-1
var other=-1
var age=0.0
var stationary=0.0
var clash=-1.0
var settled=false
var caption:Label
var hearing=preload("res://game/peer_hearing.gd").new()

func setup(host,i:int,j:int):
	app=host
	state=Book.hero
	scene=[state.day,Book.area,Book.inside]
	first=i
	other=j
	name="DisputeField"
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation",12)
	if j<0:
		Music.arcade(self,2,8)
		var warning=PanelContainer.new()
		warning.name="DisputeOffer"
		warning.add_theme_stylebox_override("panel",app.skin(app.RED))
		warning.mouse_filter=Control.MOUSE_FILTER_IGNORE
		add_child(warning)
		var line=Book.person(i)+Book.pick(" 在追你！追上扣 %d 血"," is chasing you! Caught = −%d HP")%DAMAGE
		app.text(warning,line,22,app.PAPER).vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		var leave=app.action(self,Book.pick("躲开","Escape"),_leave)
		leave.name="DisputeEvade"
		leave.custom_minimum_size=Vector2(154,64)
	else:
		caption=app.text(self,Book.person(i)+Book.pick(" 和 "," and ")+Book.person(j)+Book.pick(" 吵起来了！"," are arguing!"),22,app.PAPER)
		caption.add_theme_color_override("font_outline_color",app.INK)
		caption.add_theme_constant_override("outline_size",9)
	_center()

func _center():
	reset_size()
	position=Vector2(640-size.x/2,558)

func _present(i:int) -> bool:
	return i in app.world.neighbors and app.world.life.actors.has(i)

func _live() -> bool:
	if not is_inside_tree() or is_queued_for_deletion() or not is_same(state,Book.hero):return false
	if app.screen!="world" or not app.world.active or app.world.busy:return false
	if scene!=[state.day,Book.area,Book.inside] or not _present(first):return false
	return (other<0 or _present(other)) and app.world.life.caller<0 and state.school.pending<0

func _leave():
	hide()
	queue_free()

func _process(delta):
	if not _live():
		_leave()
		return
	var w=app.world
	var a:Vector2=w.life.actors[first].pos
	var b:Vector2=Book.pos if other<0 else w.life.actors[other].pos
	age+=delta
	if a.distance_to(Book.pos)>485 or stationary>2.5 or (other>=0 and age>12.0):
		_leave()
		return
	var distance=a.distance_to(b)
	if other<0:
		# 普通招呼暂缓到追逐结束，避免追到半路切成聊天。
		w.life.next_call=maxf(w.life.next_call,w.life.clock+.35)
		var blocked=not Book.inside and Book.area==17 and not w.paths.clear_segment(a,b)
		if age>=1.65 and distance<=91 and not blocked:
			_leave()
			caught.emit(first)
			return
		_move(first,b,276 if age>.75 and (distance>88 or blocked) else 0,delta)
		if age>.75:
			stationary=stationary+delta if a.distance_to(w.life.actors[first].pos)<delta*6 else 0.0
		return
	if clash<0 and distance<=106:
		clash=0.0
		_impact()
	if clash<0:
		_move(first,b,151,delta)
		_move(other,a,98,delta)
		return
	clash+=delta
	if clash>6.8:
		_leave()
		return
	if clash>3.9:return
	# 双方来回挤推，随后各退一步。只在第一次接触时结算。
	var gap=142.0 if clash>2.45 else 94.0+21.0*cos(clash*12.0)
	var drift=0.0 if clash>2.45 else 18.0*sin(clash*7.0)
	var axis=(b-a).normalized() if distance>1 else Vector2.RIGHT
	var correction=(distance-gap)*.5
	_move(first,a+axis*(correction+drift),140,delta)
	_move(other,b+axis*(drift-correction),140,delta)
	if clash>2.45 and not settled:
		settled=true
		caption.hide()
		var label=Book.pick("老师评理 · 旁听","Hearing · Listen")+"   "+hearing.short_result
		app.action(self,label,hearing.listen.bind(app),true).name="HearPeers"
		_center()

func _move(i:int,target:Vector2,speed:float,delta:float):
	var w=app.world
	var actor=w.life.actors[i]
	var start:Vector2=actor.pos
	actor.pause=w.life.clock+.1
	if speed>0:
		# 复用行人绕障与街区限位，只移动现有 actor.pos，不改课表、路线或出发时间。
		w.life._advance(w,i,actor,target,speed,minf(delta,.06),[],false)
	actor.running=speed>200
	actor.gait.advance(actor.pos-start,delta,w.size_for(i,actor.pos),actor.running)
	actor.walk=actor.gait.walking
	actor.mood=5 if not settled else 2
	actor.sign=false
	actor.act=10 if actor.walk else 2
	var listener=Book.pos if other<0 else w.person_pos(other if i==first else first)
	w.life._turn(actor,delta,true,listener)

func _impact():
	Music.arcade(self,2,8)
	Music.fx(1)
	for i in [first,other]:
		var j=other if i==first else first
		Book.Feelings.change(i,j,-12,Book.Feelings.ARGUE)
		Book.remember(i,Book.pick("和%s争吵，互相推搡后被劝开了。","Argued and traded shoves with %s before being separated.")%Book.person(j))
	hearing.hear(first,other)
	caption.text=Book.pick("两人推搡起来了！","They start shoving!")
	_center()

func markers(w):
	if not _live():return
	var a:Vector2=w.life.actors[first].pos
	var tip=a-Vector2(0,w.size_for(first,a)+28)
	if other<0 or clash<0:
		var taunt=Book.word(TAUNTS[(first+state.day)%TAUNTS.size()])
		var width=ceilf(w.font.get_string_size(taunt,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x)+30
		tip.x=clampf(tip.x+w.position.x,width/2+5,1275-width/2)-w.position.x
		tip.y+=roundf(sin(age*12)*3)
		var box=Rect2(tip-Vector2(width/2,20),Vector2(width,40))
		w.draw_rect(box.grow(3),app.INK)
		w.draw_rect(box,app.RED)
		w.draw_string(w.font,box.position+Vector2(0,28),taunt,HORIZONTAL_ALIGNMENT_CENTER,width,21,app.PAPER)
		return
	if settled:return
	var b:Vector2=w.life.actors[other].pos
	var point=(a+b)*.5-Vector2(0,w.size_for(first,a)*.57)
	var pulse=fposmod(clash*2,1)
	for k in 8:
		var spark=point+Vector2.from_angle(k*PI/4+clash*.8)*(9+30*pulse)
		var pixel=Rect2(spark.round(),Vector2.ONE*(9-floori(pulse*6)))
		w.draw_rect(pixel.grow(2),app.INK)
		w.draw_rect(pixel,Color("ffcf66") if k%2 else app.PAPER)
