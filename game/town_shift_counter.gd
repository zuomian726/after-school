extends RefCounted

const Shift=preload("res://game/town_shift.gd")
const LAYERS=["783f34","fff6df","d57825","8ad6eb","fffefe"]
const WRAPS=["bd4457","698acc","f56b4e","d2893b","ede2bf","f2af55","83ae55","d6ac87"]
const INK=Color("191633")

var app
var game:
	get:return app.town.jobs.games

var recipe=[]
var taps=[]
var bags=[]
var moves=[]
var picked=-1
var controls=[]
var bag_buttons=[]
var bag_labels=[]
var drawings=[]
var readout:Label
var undo:Button
var serve:Button

func setup(owner):
	app=owner

func customer(body):
	var who=Shift.guest(game.job,game.order)
	var when=Shift.arrival(game.job,game.shift_start,game.order)
	var memories={} if game.practice else app.town.job_state().regulars
	var previous=memories.get(str(who),[])
	var line=app.town.row(body,12)
	var mood=0 if previous.is_empty() else 1 if previous[3] else 3
	app.photo(line,app.Face.portrait(who,mood),Vector2(78,78)).mouse_filter=Control.MOUSE_FILTER_IGNORE
	var note=app.column(line)
	note.add_theme_constant_override("separation",3)
	var title=app.local("模拟来客","Practice guest") if game.practice else Book.clock(when)
	if previous:title+=app.local("  ·  熟客","  ·  Regular")
	app.text(note,title+"    "+Book.person(who)+"    /    "+Shift.product(game.job,game.product_id),21,app.RED,true)
	app.text(note,"“"+Shift.greeting(game.job,game.order,memories)+"”",19,app.INK,true)

func _key(row,label:String,code:int,callback:Callable,primary=false) -> Button:
	# A queued press from a removed order must never operate on the next one.
	var click=func():
		if not is_instance_valid(row) or not row.is_inside_tree():return
		if game.active and not game.answered and game.live():callback.call()
	var button=app.town.hotkey(app.action(row,label,click,primary),code)
	button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	return button

func build(desk):
	desk.add_theme_constant_override("separation",9)
	taps=[]
	bags=[[],[]]
	moves=[]
	picked=-1
	controls=[]
	bag_buttons=[]
	bag_labels=[]
	drawings=[]
	var cafe=game.job==Shift.CAFE
	if cafe:_cafe(desk)
	else:_mart(desk)
	var actions=app.town.row(desk,10)
	undo=_key(actions,app.local("撤回  Z","Undo  Z"),KEY_Z,_undo)
	var label=app.local("递出饮品  ↵","Serve  ↵") if cafe else app.local("交给客人  ↵","Hand over  ↵")
	serve=_key(actions,label,KEY_ENTER,_submit,true)
	_update()

func _canvas(row:Node,which:int) -> Control:
	var canvas=Control.new()
	canvas.mouse_filter=Control.MOUSE_FILTER_IGNORE
	canvas.custom_minimum_size=Vector2(112,94)
	row.add_child(canvas)
	canvas.draw.connect(_paint.bind(canvas,which))
	drawings.append(canvas)
	return canvas

func _cafe(desk):
	recipe=Shift.DRINKS[game.product_id][2]
	var order_line=app.town.row(desk,10)
	_canvas(order_line,-1)
	var slip=app.column(order_line)
	app.text(slip,app.local("配方    ","Recipe    ")+_layers(recipe),22,app.RED,true)
	readout=app.text(slip,"",20,app.INK,true)
	var row=app.town.row(desk,8)
	for i in Shift.INGREDIENTS.size():
		var btn=_key(row,"%d   %s"%[i+1,Book.word(Shift.INGREDIENTS[i])],KEY_1+i,_pour.bind(i))
		controls.append(btn)

func _layers(ids:Array) -> String:
	var names=PackedStringArray()
	for id in ids:names.append(Book.word(Shift.INGREDIENTS[id]))
	return "  →  ".join(names)

func _pour(i:int):
	if taps.size()>=recipe.size():return
	game.lane.move_ok(recipe[taps.size()]==i)
	taps.append(i)
	_update()

func _mart(desk):
	recipe=Shift.PACKS[game.product_id][2]
	var items=app.town.row(desk,7)
	for i in recipe.size():
		var goods=Shift.GOODS[recipe[i]]
		var label="%d  %s\n%s"%[i+1,Book.word(goods),Book.word(Shift.TAGS[goods[2]])]
		var btn=_key(items,label,KEY_1+i,_select.bind(i))
		btn.add_theme_font_size_override("font_size",18)
		btn.add_theme_color_override("font_color",[app.INK,Color("265585"),app.RED,Color("75418b")][goods[2]])
		btn.add_theme_stylebox_override("disabled",app.skin(Color("d6bd97")))
		btn.add_theme_color_override("font_disabled_color",Color("695044"))
		controls.append(btn)
	readout=app.text(desk,"",18,app.TEAL,true)
	var row=app.town.row(desk,16)
	for i in 2:
		var side=app.town.row(row,6)
		side.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		_canvas(side,i)
		var column=app.column(side)
		column.add_theme_constant_override("separation",4)
		bag_labels.append(app.text(column,"",18,app.INK,true))
		bag_buttons.append(_key(column,"",KEY_A+i,_bag.bind(i)))

func _select(i:int):
	if recipe[i] in bags[0] or recipe[i] in bags[1]:return
	picked=i
	game.lane.move_ok(true)
	_update()

func _bag(i:int):
	if picked<0 or bags[i].size()>=3:return
	bags[i].append(recipe[picked])
	moves.append(i)
	game.lane.move_ok(Shift.pack_error(bags).is_empty())
	picked=-1
	_update()

func _undo():
	if game.job==Shift.CAFE:
		if taps:taps.pop_back()
	elif moves:
		var bag=moves.pop_back()
		picked=recipe.find(bags[bag].pop_back())
	_update()

func _update():
	for drawing in drawings:drawing.queue_redraw()
	if game.job==Shift.CAFE:
		readout.text=app.local("杯中 %d/%d    ","Cup %d/%d    ")%[taps.size(),recipe.size()]+_layers(taps)
		serve.disabled=taps.size()!=recipe.size()
		undo.disabled=taps.is_empty()
		for btn in controls:btn.disabled=not serve.disabled
		return
	serve.disabled=moves.size()!=recipe.size()
	undo.disabled=moves.is_empty()
	for i in controls.size():
		controls[i].disabled=recipe[i] in bags[0] or recipe[i] in bags[1]
		var paint=controls[i].get_theme_stylebox("normal").duplicate()
		paint.bg_color=Color("49dce5") if picked==i else Color("fff3d0")
		controls[i].add_theme_stylebox_override("normal",paint)
	if picked>=0:
		readout.text=app.local("手里拿着 %s，放进哪一袋？","Holding %s. Which bag?")%Book.word(Shift.GOODS[recipe[picked]])
	elif serve.disabled:readout.text=app.local("点选商品或按数字键，再按 A 或 B 装袋。","Tap an item or press its number, then A or B to pack.")
	else:readout.text=app.local("检查两袋，从左到右是袋底到袋口。","Check both bags. Items run from bottom to top, left to right.")
	for i in 2:
		var names=PackedStringArray()
		for item in bags[i]:names.append(Book.word(Shift.GOODS[item]))
		bag_labels[i].text=" → ".join(names) if names else app.local("空纸袋","Empty bag")
		bag_buttons[i].text=app.local("放入 %s 袋     %d / 3","Pack in %s     %d / 3")%["AB"[i],bags[i].size()]
		bag_buttons[i].disabled=picked<0 or bags[i].size()>=3

func _submit():
	if serve.disabled:return
	if game.job==Shift.CAFE:
		game._result(taps==recipe,app.local("杯子里的顺序不对。配方是 ","Layers out of order. Recipe  ")+_layers(recipe))
	else:
		var error=Shift.pack_error(bags)
		game._result(error.is_empty(),error)

# Pixel art is drawn directly into the order panel. The same ordered arrays
# drive the fill levels, labels, undo operation and final evaluation.
func _px(c:Control,x:int,y:int,w:int,h:int,tint:Color):
	c.draw_rect(Rect2(x*2,y*2,w*2,h*2),tint)

func _paint(c:Control,which:int):
	_px(c,0,0,56,47,INK)
	_px(c,2,2,52,43,Color("312952"))
	_px(c,4,41,48,2,Color("49dce5"))
	_px(c,9,39,39,2,Color("ffcf46"))
	if which<0:_cup(c)
	else:_sack(c,which)

func _cup(c:Control):
	_px(c,36,12,12,19,INK)
	_px(c,36,15,9,13,Color("fff5d4"))
	_px(c,36,17,6,9,Color("ffdfaa"))
	_px(c,8,5,33,33,INK)
	_px(c,11,38,27,3,INK)
	_px(c,10,7,29,30,Color("c2eced"))
	_px(c,12,8,25,28,Color("ecf8ea"))
	var step=floori(27.0/recipe.size())
	for i in taps.size():
		var y=36-step*(i+1)
		var id=taps[i]
		var shade=Color(LAYERS[id])
		_px(c,11,y,27,step,shade)
		_px(c,11,y+step-1,27,1,shade.darkened(.18))
		_px(c,11,y,27,1,shade.lightened(.22))
		if id==3:
			for x in [14,22,30]:_px(c,x,y+1,4,3,Color("e2fbff"))
		if id==4:
			for x in [14,23,31]:_px(c,x,y-1,4,2,shade)
	_px(c,13,10,2,21,Color("ffffff80"))
	_px(c,8,5,33,1,Color("72404c"))
	_px(c,10,6,29,1,Color("ffffff"))

func _sack(c:Control,which:int):
	_px(c,14,3,28,5,INK)
	_px(c,16,5,24,4,Color("ffdfaa"))
	for x in [12,41]:_px(c,x,6,3,14,INK)
	_px(c,6,15,44,27,INK)
	_px(c,8,17,40,23,Color("ffcf46"))
	_px(c,10,18,36,21,Color("8f363c"))
	for i in bags[which].size():
		var id=bags[which][i]
		var y=32-i*9
		var color=Color(WRAPS[id])
		_px(c,12,y,32,9,INK)
		_px(c,13,y+1,30,7,color)
		_px(c,14,y+1,27,1,color.lightened(.33))
		_px(c,17,y+1,3,7,Color("ffedc8"))
		_px(c,25,y+3,12,2,Color("fffade"))
		_px(c,39,y+2,3,5,color.darkened(.17))
	_px(c,8,38,40,2,Color("f75241"))
	_px(c,8,17,2,21,Color("ffe095"))
	_px(c,46,17,2,21,Color("ad6444"))
