extends RefCounted

const Rush=preload("res://game/build_rush.gd")
const Shift=preload("res://game/town_shift.gd")
# Unfinished rounds have no effect on a save. All three orders settle in one transaction.
const BLOOMS=[["玫瑰","Rose"],["向日葵","Sunflower"],["鸢尾","Iris"],["薄荷","Mint"]]
const DYES=[Color("a53245"),Color("975116"),Color("614692"),Color("23665f")]
const MENU=[["汉堡","Burger"],["脆薯条","Fries"],["柠檬水","Lemonade"],["苹果派","Apple pie"]]
const PRICES=[7,3,2,4]
const TRAYS=[["牛角包","Croissants"],["肉桂卷","Cinnamon rolls"],["枫糖吐司","Maple toast"]]

# A local Control owns the oven clock. Leaving its panel also stops its processing.
class Oven extends Control:
	var center=0.5
	var tolerance=0.12
	var rate=0.42
	var phase=0.0
	var running=false
	var value=0.0
	var lane

	func _process(delta):
		if not running:return
		phase=fmod(phase+delta*rate*(.62 if lane.run.slow else 1.0),2.0)
		value=1.0-absf(phase-1.0)
		queue_redraw()

	func _draw():
		var width=size.x-24
		var x=12+roundf(width*value)
		var left=12+roundf((center-tolerance)*width)
		var wide=roundf(tolerance*width*2)
		draw_rect(Rect2(4,15,width+16,56),Color("191633"))
		draw_rect(Rect2(12,23,width,40),Color("f75241"))
		draw_rect(Rect2(12,23,left-12,40),Color("49dce5"))
		draw_rect(Rect2(left,23,wide,40),Color("ffcf46"))
		for i in 21:
			draw_rect(Rect2(11+roundf(width*i/20.0),23,3,11 if i%5==0 else 5),Color("191633"))
		draw_string(get_theme_default_font(),Vector2(left,53),"OK",HORIZONTAL_ALIGNMENT_CENTER,wide,19,Color("191633"))
		draw_rect(Rect2(x-6,7,12,73),Color("191633"))
		draw_rect(Rect2(x-2,10,4,67),Color("fff3d0"))
		for i in 4:draw_rect(Rect2(x-12+i*3,4+i*3,24-i*6,3),Color("191633"))

var app
var counter=preload("res://game/town_shift_counter.gd").new()
var participant:Dictionary
var day:int
var minute:float
var inside:bool
var shift_start:int
var product_id:int
var orders=[]
var rng=RandomNumberGenerator.new()
var job=0
var rank=0
var practice=false
var order=0
var score=0
var active=false
var answered=false
var run:Dictionary
var lane:Control
var stack:VBoxContainer
var body:VBoxContainer
var next:Button
var feedback:Label
var submit:Button
var meter:Oven
var figures:Label
var target=0
var selection=[]
var amounts=[]
var ticket=[]

func setup(owner):
	app=owner
	counter.setup(owner)

func live() -> bool:
	return is_instance_valid(body) and body.is_inside_tree() and is_same(participant,app.hero) and day==app.hero.day and minute==app.hero.time and Book.area==app.town.jobs.SITES[job] and Book.inside==inside

func _clear_session():
	active=false
	orders=[]
	participant={}

# A receipt can be used exactly once, in its own panel and save.
func claim(index:int,points:int,trial:bool) -> Array:
	if active or not live() or order!=3 or orders.size()!=3:return []
	if job!=index or points!=score or practice!=trial:return []
	var completed=orders
	orders=[]
	return completed

func start(index:int,level:int,trial:bool):
	if index not in range(app.town.jobs.SITES.size()) or Book.area!=app.town.jobs.SITES[index]:return
	if not trial and not app.town.jobs._block(index).is_empty():return
	var name_tag=app.local("练习","Practice") if trial else app.local("当班","On duty")
	stack=app.panel(name_tag+"   /   "+Book.word(app.town.jobs.ROLES[index]),_leave,1150,692)
	body=app.column(stack)
	body.add_theme_constant_override("separation",7)
	run=Rush.fresh()
	body.tree_exiting.connect(_clear_session,CONNECT_ONE_SHOT)
	participant=app.hero
	day=app.hero.day
	minute=app.hero.time
	inside=Book.inside
	job=index
	rank=level
	practice=trial
	order=0
	score=0
	active=true
	orders=[]
	if job>=Shift.CAFE:
		shift_start=Shift.current(job,day,minute)
		if shift_start<0:shift_start=Shift.slots(job,day)[0]
	if trial:rng.randomize()
	else:rng.seed=app.hero.day*117+job*17+level*3+3549
	_round()

func _leave():
	active=false
	if live():app.town.jobs.desk(job)
	else:app.hud()

func _round():
	for child in body.get_children():
		body.remove_child(child)
		child.queue_free()
	selection=[]
	ticket=[]
	amounts=[]
	answered=false
	var top=app.town.row(body)
	app.text(top,app.local("第 %d 单 / 3","Order %d / 3")%(order+1)+"     ★ %d"%score,22,app.RED)
	app.text(top,Book.word(app.town.jobs.TASKS[job]),19,app.TEAL,true)
	if job>=Shift.CAFE:
		product_id=Shift.request(job,order,rank,app.town.job_state().shifts[job],rng,practice)
		counter.customer(body)
	lane=Rush.add(body,job,run)
	var desk=app.town.card(body,Color("ffe2a1"))
	desk.add_theme_constant_override("separation",8)
	match job:
		0:_books(desk)
		1:_flowers(desk)
		2:_bake(desk)
		3:_till(desk)
		Shift.CAFE,Shift.MART:counter.build(desk)
	var bottom=app.town.row(body,10)
	feedback=app.text(bottom,app.local("节拍只加分，不影响工资。返回放弃本班。","Rhythm adds points only. Back abandons this shift."),18,app.TEAL,true)
	feedback.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	var step=app.local("下一单","Next order") if order<2 else app.local("核对成绩","Check results") if practice else app.local("交班领薪","Clock out")
	next=app.town.hotkey(app.action(bottom,step+"  ↵",_advance.bind(desk),true),KEY_ENTER)
	next.hide()
	app.arcade.decorate(stack,job,run.combo)
	var muted=app.skin(Color("d0c9c2"),Color("62566b"))
	muted.set_corner_radius_all(0)
	muted.shadow_size=0
	for entry in body.find_children("*","Button",true,false):
		entry.add_theme_stylebox_override("disabled",muted)
		entry.add_theme_color_override("font_disabled_color",Color("554865"))

# Detached order buttons cannot operate on a fresh ticket.
func _key(row:Node,label:String,callback:Callable,key:int,primary=false) -> Button:
	var cb=func():
		if is_instance_valid(row) and row.is_inside_tree() and active and not answered and live():
			callback.call()
	return app.town.hotkey(app.action(row,label,cb,primary),key)

func _books(desk):
	var start_code=rng.randi_range(110,844)
	var step=21-5*rank
	for i in 5:
		start_code+=rng.randi_range(2,step)
		ticket.append(start_code)
	target=rng.randi_range(0,3)
	var code=rng.randi_range(ticket[target]+1,ticket[target+1]-1)
	app.text(desk,app.local("归还编号  %03d    /    点选两本书之间的空位","Return  %03d    /    Pick the gap between two books")%code,23,app.RED,true)
	var row=app.town.row(desk,8)
	for i in 5:
		var spine=app.town.card(row,[Color("c9e0c3"),Color("e6c7a5"),Color("b6d5d8")][i%3])
		var number=app.text(spine,str(ticket[i]),22,app.INK)
		number.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		number.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		number.custom_minimum_size=Vector2(55,95)
		if i==4:break
		var button=_key(row,"↓  %d"%(i+1),_insert.bind(i),KEY_1+i)
		button.custom_minimum_size=Vector2(84,88)

func _insert(pos:int):
	if not active or answered:return
	_result(pos==target,app.local("正确位置在 %d 和 %d 之间。","The right gap was between %d and %d.")%[ticket[target],ticket[target+1]])

func _basket(desk):
	figures=app.text(desk,"",21,app.INK,true)
	var row=app.flow(desk)
	_key(row,app.local("撤回一件  Z","Undo  Z"),_undo,KEY_Z)
	submit=_key(row,app.local("扎花束  ↵","Tie bouquet  ↵") if job==1 else app.local("找零  ↵","Give change  ↵"),_send,KEY_ENTER,true)
	_update()

func _flowers(desk):
	amounts=[0,0,0,0]
	for i in 3+rank+order:amounts[rng.randi_range(0,3)]+=1
	var request=[]
	for i in 4:
		if amounts[i]>0:request.append("%s × %d"%[Book.word(BLOOMS[i]),amounts[i]])
	app.text(desk,app.local("花单   ","Order   ")+"   ·   ".join(request),23,app.RED,true)
	var row=app.town.row(desk)
	for i in 4:
		var button=_key(row,"%d   ✿ %s"%[i+1,Book.word(BLOOMS[i])],_pick.bind(i),KEY_1+i)
		button.add_theme_color_override("font_color",DYES[i])
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_basket(desk)

func _till(desk):
	var first=rng.randi_range(0,3)
	var bill=0
	var items=[]
	for offset in 2+int(rank>=2):
		var i=(first+offset)%4
		var count=rng.randi_range(1,2+int(rank>=1))
		items.append("%s $%d × %d"%[Book.word(MENU[i]),PRICES[i],count])
		bill+=PRICES[i]*count
	var paid=10*(floori(bill/10.0)+1+int(rank>=2))
	target=paid-bill
	app.text(desk,"   ·   ".join(items),22,app.INK,true)
	app.text(desk,app.local("顾客递来 $%d   /   从钱箱里点出应找的金额。","Paid $%d   /   Count the change from the till.")%paid,21,app.RED,true)
	var row=app.town.row(desk)
	for i in 4:
		var button=_key(row,"%d    $%d"%[i+1,[1,2,5,10][i]],_pick.bind(i),KEY_1+i)
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_basket(desk)

func _pick(i:int):
	if not active or answered or selection.size()>=(10 if job==1 else 20):return
	selection.append(i)
	lane.move_ok(selection.count(i)<=amounts[i] if job==1 else _sum()<=target)
	_update()

func _undo():
	if not active or answered or selection.is_empty():return
	selection.pop_back()
	_update()

func _update():
	submit.disabled=selection.is_empty()
	if job==1:
		var stems=[]
		for i in 4:stems.append("%s × %d"%[Book.word(BLOOMS[i]),selection.count(i)])
		figures.text=app.local("手里   ","In hand   ")+"    ".join(stems)
	else:
		var coins=[]
		for i in 4:
			if selection.has(i):coins.append("$%d × %d"%[[1,2,5,10][i],selection.count(i)])
		figures.text=app.local("托盘 $%d     ","Tray $%d     ")%_sum()+"    ".join(coins)

func _sum() -> int:
	var total=0
	for i in selection:total+=[1,2,5,10][i]
	return total

func _send():
	if not active or answered or selection.is_empty():return
	if job==1:
		var correct=true
		for i in 4:
			if selection.count(i)!=amounts[i]:correct=false
		_result(correct,app.local("比对花单和手里的数量，没写到的花不用放。","Compare each count. Leave out any flowers not listed."))
	else:_result(_sum()==target,app.local("应找 $%d。","Change due was $%d.")%target)

func _bake(desk):
	app.text(desk,Book.word(TRAYS[order])+"   /   "+app.local("蓝色偏生，金色正好，红色过火。","Blue is raw, gold is ready, red is overdone."),22,app.RED,true)
	meter=Oven.new()
	meter.lane=lane
	meter.custom_minimum_size.y=92
	meter.center=rng.randf_range(0.35,0.78)
	meter.tolerance=0.14-rank*0.016
	meter.rate=0.38+order*0.06+rank*0.04
	desk.add_child(meter)
	submit=_key(desk,app.local("送进烤箱  ·  空格","Start oven  ·  Space"),_oven,KEY_SPACE,true)

func _oven():
	if not active or answered:return
	if not meter.running:
		meter.running=true
		submit.text=app.local("取出烤盘  ·  空格","Take out tray  ·  Space")
		return
	meter.running=false
	var diff=meter.value-meter.center
	_result(absf(diff)<=meter.tolerance,app.local("中心还没熟。","Still raw in the middle.") if diff<0 else app.local("边缘烤焦了。","The edges burned."))

func _result(ok:bool,correction:String):
	if not active or answered or not live():return
	answered=true
	lane.finish(ok)
	app.arcade.decorate(stack,job,run.combo)
	if job>=Shift.CAFE:orders.append([product_id,int(ok)])
	if ok:score+=1
	for button in body.find_children("*","Button",true,false):
		if button==next:continue
		button.disabled=true
		button.shortcut=null
	feedback.text=app.local("✓  正好，交给客人吧。","✓  Perfect. Ready to hand over.") if ok else correction
	feedback.add_theme_color_override("font_color",app.TEAL if ok else app.RED)
	if order==2:feedback.text+="   ★ %d   MAX ×%d"%[run.score,run.peak]
	next.disabled=false
	next.show()

func _advance(desk=null):
	if not active or not answered or not live():return
	if typeof(desk)!=TYPE_NIL and (not is_instance_valid(desk) or not desk.is_inside_tree()):return
	answered=false
	order+=1
	if order<3:
		_round()
		return
	active=false
	app.town.jobs.settle(job,score,practice)
