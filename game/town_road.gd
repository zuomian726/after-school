extends RefCounted

# Each practice lot is a connected 6 x 4 grid. Checkpoints must be acknowledged in order.
const LOTS=[
	[[2,9,13,16],[4,18,23]],
	[[3,7,14,21],[12,5,22]],
	[[8,10,13,17],[11,20,3]]
]
const SIGNS=["A","B","P"]
const STEPS=[-6,-1,6,1]
const KEYS=[KEY_W,KEY_A,KEY_S,KEY_D]
const ARROWS=[KEY_UP,KEY_LEFT,KEY_DOWN,KEY_RIGHT]
var app
var practice=false
var active=false
var blocked=[]
var stops=[]
var squares=[]
var location=0
var stage=0
var faults=0
var status:Label
var note:Label

func start(owner,trial:bool):
	app=owner
	practice=trial
	active=true
	location=0
	stage=0
	faults=0
	squares=[]
	var lot=LOTS[app.hero.day%LOTS.size()]
	blocked=lot[0]
	stops=lot[1]
	var page=app.panel(app.local("场地练习","Practice course") if trial else app.local("路考","Road test"),_leave,1026,607)
	status=app.text(page,"",23,app.RED,true)
	var strip=app.town.row(page,25)
	var lot_grid=GridContainer.new()
	lot_grid.columns=6
	lot_grid.add_theme_constant_override("h_separation",5)
	lot_grid.add_theme_constant_override("v_separation",5)
	strip.add_child(lot_grid)
	for i in 24:
		var tile=app.text(lot_grid,"",23)
		tile.custom_minimum_size=Vector2(78,71)
		tile.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		tile.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		squares.append(tile)
	var panel=app.column(strip)
	app.text(panel,app.local("◆ 是你的车，× 是路障。到达目标格后点「停车」。","◆ is your car. Avoid ×. Stop on each target square."),20,app.TEAL,true)
	var pad=GridContainer.new()
	pad.columns=3
	pad.add_theme_constant_override("h_separation",10)
	pad.add_theme_constant_override("v_separation",10)
	panel.add_child(pad)
	for i in [-1,0,-1,1,2,3]:
		if i<0:
			pad.add_child(Control.new())
			continue
		var key=app.town.hotkey(app.action(pad,["▲ W","◀ A","▼ S","▶ D"][i],_move.bind(i)),KEYS[i])
		var arrow=InputEventKey.new()
		arrow.keycode=ARROWS[i]
		key.shortcut.events=[key.shortcut.events[0],arrow]
		key.custom_minimum_size=Vector2(115,65)
	app.town.hotkey(app.action(panel,app.local("停车   ·   空格","Stop   ·   Space"),_brake,true),KEY_SPACE)
	note=app.text(page,app.local("按 A → B → P 的顺序停车，三次失误结束。","Stop at A → B → P. Three faults end the test."),20,app.TEAL,true)
	_refresh()

func _leave():
	active=false
	app.town.transit.school()

func _refresh():
	status.text=app.local("下一站 %s    /    失误 %d / 3","Next stop %s    /    Faults %d / 3")%[SIGNS[stage],faults]
	for i in 24:
		var index=stops.find(i)
		var color=Color("cfddcf")
		var symbol="·"
		if i in blocked:
			color=Color("d68467")
			symbol="×"
		elif index>=0:
			color=Color("ffd15c") if index==stage else Color("91b9be")
			symbol="✓" if index<stage else SIGNS[index]
		if i==location:
			symbol="◆"+(symbol if index>=stage else "")
			color=Color("772b40")
		var tile=squares[i]
		tile.text=symbol
		tile.add_theme_color_override("font_color",app.PAPER if i==location else app.INK)
		tile.add_theme_stylebox_override("normal",app.skin(color))

func _move(direction:int):
	if not active:return
	var destination=location+STEPS[direction]
	var edge=(direction==1 and location%6==0) or (direction==3 and location%6==5)
	if edge or destination not in range(24) or destination in blocked:
		_fault(app.local("这里过不去，换条路。","Road blocked. Try another route."))
		return
	location=destination
	note.text=app.local("到站，点停车。","At the stop. Brake now.") if location==stops[stage] else app.local("金色格子是下一站。","Go to the gold square.")
	_refresh()

func _brake():
	if not active:return
	if location!=stops[stage]:
		_fault(app.local("还没到指定车位。","Not on the target square yet."))
		return
	stage+=1
	if stage==3:
		_finish(true)
		return
	note.text=app.local("停稳了，开往下一站。","Good stop. On to the next one.")
	_refresh()

func _fault(reason:String):
	faults+=1
	if faults==3:
		_finish(false)
		return
	note.text=reason
	_refresh()

func _finish(passed:bool):
	active=false
	app.town.transit.test_result(passed,practice)
