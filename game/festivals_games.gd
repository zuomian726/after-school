extends RefCounted

# 临时摊位。退出时不扣时间、不结算；所有题面只用当天的局部随机种子。
const Pixel=preload("res://game/craft_pixels.gd")
const Story=preload("res://game/festivals_story.gd")
const TITLES=[
 ["九格点灯","Nine lights"],["踩准节拍","On the beat"],
 ["连线寻路","Trail markers"],["刚好的配比","Just the right mix"]
]
const RULES=[
 ["点一格，自己和上下左右一起翻转。让九颗星全部亮起。","Tap a square to flip it and its four direct neighbors. Light all nine stars."],
 ["金色指针经过湖蓝区时点按或按空格。命中三次，失手不扣分。","Tap or press Space as the gold bar crosses the blue zone. Land three hits. Misses cost nothing."],
 ["从起点沿上下左右相邻格，按顺序走到 1、2、3、4。绕开障碍，不走回头路。","Tap adjacent squares from S to 1, 2, 3, then 4. No diagonals, obstacles or repeated tiles."],
 ["每次点入一份材料，凑齐指定份数和总点数。每种都能重复。","Add one scoop per tap. Match both the scoop count and the total points. Repeats allowed."]
]
const TRAILS=[
 [0,1,6,5,10,15,16,17,12,7,2,3,4,9,14,19],
 [5,0,1,2,7,6,11,10,15,16,17,18,13,8,9,4],
 [15,10,5,6,1,2,3,8,7,12,17,18,19,14,9,4],
 [1,0,5,10,11,16,17,18,13,12,7,2,3,4,9,14]
]

var app
var ticket:Dictionary
var rng=RandomNumberGenerator.new()
var kind:int
var level:int
var playfield:VBoxContainer
var status:Label
var advice:Label
var controls:HBoxContainer
var finish_button:Button
var skip_button:Button
var cells:Array=[]
var solution:Array=[]
var moves:Array=[]
var values:Array=[]
var won:bool
var markers:Array=[]
var barriers:Array=[]
var target:int
var area:ColorRect
var needle:ColorRect
var aim:float
var half_width:float
var cursor:float
var swing:Tween
var slow:bool
var banner:Control
var flash_layer:Control
var chain:=0
var points:=0
var stamp:=-10.0
var hot_cell:=-1
var record:Array=[]
var flashed_at:=Vector2.ZERO
var gold_hit:=false

func start(owner,t:Dictionary,level_index:int):
	app=owner
	chain=0
	points=0
	stamp=-10.0
	hot_cell=-1
	won=false
	slow=false
	moves=[]
	record=[]
	cells=[]
	values=[]
	markers=[]
	barriers=[]
	solution=[]
	cursor=0.0
	aim=0.0
	ticket=t
	var event=app.db.events[t.event]
	var route=Story.STORIES[t.event].routes[t.option]
	kind=route[0]
	level=mini(3,level_index)
	rng.seed=37+int(t.day)*109+int(t.option)*571
	var stack=app.panel(event[3+app.lang]+"   /   "+Book.word(TITLES[kind]),app.festivals.open,1120,674)
	var summary=event[5+2*t.option+app.lang]+"   ·   "+Book.word(route[3])
	app.text(stack,summary,21,app.TEAL,true)
	var frame=PanelContainer.new()
	var edge=app.skin(Pixel.INK,Pixel.BLUE)
	edge.set_corner_radius_all(0)
	frame.add_theme_stylebox_override("panel",edge)
	frame.custom_minimum_size.y=330
	stack.add_child(frame)
	var row=HBoxContainer.new()
	row.add_theme_constant_override("separation",22)
	frame.add_child(row)
	var center=CenterContainer.new()
	center.custom_minimum_size.x=516
	row.add_child(center)
	playfield=app.column(center)
	var side=app.column(row)
	side.add_theme_constant_override("separation",8)
	banner=Pixel.Display.new(84,_draw_round)
	banner.key=_command
	side.add_child(banner)
	flash_layer=Pixel.Display.new(0,_draw_sparks)
	frame.add_child(flash_layer)
	app.text(side,Book.word(RULES[kind]),19,app.PAPER,true)
	status=app.text(side,"",21,Pixel.GOLD,true)
	advice=app.text(side,"",18,Color("beeddb"),true)
	advice.custom_minimum_size.y=57
	controls=HBoxContainer.new()
	controls.add_theme_constant_override("separation",10)
	side.add_child(controls)
	var end_row=app.flow(stack)
	finish_button=_button(end_row,app.local("收下星章","Claim star pin"),_finish.bind(true),true)
	finish_button.visible=false
	skip_button=_button(end_row,app.local("轻松参加 · 跳过挑战","Relax · Skip challenge"),_finish.bind(false))
	app.text(stack,app.local("两种方式都能留下票根，过关加赠小徽章。返回可重选，不消耗时间。","Both routes keep the ticket. Solve for a bonus pin. Back lets you change choices for free."),18,app.TEAL,true)
	match kind:
		Story.LIGHTS:_lights()
		Story.BEAT:_beat()
		Story.TRAIL:_trail()
		Story.MIX:_mix(Book.word(route[6]).split("/"))
	if kind!=Story.BEAT:
		_button(controls,app.local("撤回","Undo"),_undo)
		_button(controls,app.local("重置","Reset"),_reset)
		_button(controls,app.local("提示","Hint"),_hint)
		_refresh()
	app.arcade.decorate(stack,kind,chain)

func _button(parent,caption:String,work:Callable,primary=false) -> Button:
	var button=app.action(parent,caption,work,primary)
	button.focus_mode=Control.FOCUS_ALL
	var focus=StyleBoxFlat.new()
	focus.draw_center=false
	focus.border_color=Pixel.GOLD
	focus.set_border_width_all(4)
	focus.set_corner_radius_all(0)
	button.add_theme_stylebox_override("focus",focus)
	return button

func _live() -> bool:
	return is_instance_valid(playfield) and playfield.is_inside_tree()

func _finish(clear:bool):
	if _live() and clear==won:app.festivals.settle(ticket,clear)

func _grid(columns:int,count:int,span:Vector2):
	var grid=GridContainer.new()
	grid.columns=columns
	grid.add_theme_constant_override("h_separation",9)
	grid.add_theme_constant_override("v_separation",9)
	playfield.add_child(grid)
	for i in count:
		var cell=_button(grid,"",_pick.bind(i))
		cell.custom_minimum_size=span
		cells.append(cell)

func _color(i:int,caption:String,tint:Color):
	var button=cells[i]
	button.text=caption
	Pixel.style(button,tint)
	button.add_theme_color_override("font_hover_color",Pixel.INK if tint.get_luminance()>.32 else Pixel.PAPER)

func _win():
	won=true
	points+=500
	status.text=app.local("完成！  ★  小徽章 +1","Success!  ★  Pin +1")
	advice.text=app.local("收下星章，写下今天的结尾。","Claim your pin and write today’s ending.")
	controls.hide()
	skip_button.hide()
	finish_button.show()
	for cell in cells:cell.focus_mode=Control.FOCUS_NONE
	finish_button.grab_focus()
	Music.fx(1)

func _pick(i:int):
	if not _live() or won:return
	advice.text=""
	if i<0 or i>=cells.size() or kind==Story.BEAT:return
	if kind==Story.TRAIL:
		var prev=_location()
		var distance=absi(i%5-prev%5)+absi(floori(i/5.0)-floori(prev/5.0))
		if distance!=1 or i in barriers or i==solution[0] or i in moves:
			advice.text=app.local("走到相邻空格，走错可以撤回。","Use an adjacent free tile or undo a step.")
			return
		if i in markers and markers.find(i)!=_passed():
			advice.text=app.local("先去第 %d 站。","Visit marker %d first.")%(_passed()+1)
			return
	if kind==Story.MIX and moves.size()==solution.size():
		advice.text=app.local("份数已满，先撤回一份。","Full. Undo a scoop first.")
		return
	var useful=true
	if kind==Story.LIGHTS:useful=i in _remaining()
	if kind==Story.MIX:
		var total=values[i]
		for pick in moves:total+=values[pick]
		useful=total<=target
	record.append(points)
	moves.append(i)
	_strike(i,useful)
	_refresh()

func _undo():
	if not _live() or won:return
	if moves:
		moves.pop_back()
		points=record.pop_back()
	chain=0
	hot_cell=-1
	advice.text=""
	_refresh()

func _reset():
	if not _live() or won:return
	moves.clear()
	record.clear()
	points=0
	chain=0
	hot_cell=-1
	advice.text=""
	_refresh()

func _refresh():
	match kind:
		Story.LIGHTS:_show_lights()
		Story.TRAIL:_show_trail()
		Story.MIX:_show_mix()

# 九格按相同位置两次会抵消。由完成状态反推题面，提示也适用于走乱后的局面。
func _lights():
	_grid(3,9,Vector2(122,78))
	var pool=range(9)
	for n in 3+level:solution.append(pool.pop_at(rng.randi_range(0,pool.size()-1)))

func _remaining() -> Array:
	var left=solution.duplicate()
	for i in moves:
		if i in left:left.erase(i)
		else:left.append(i)
	return left

func _show_lights():
	var mask=0
	for i in _remaining():
		for j in 9:
			if absi(i%3-j%3)+absi(floori(i/3.0)-floori(j/3.0))<=1:mask=mask^(1<<j)
	var lit=0
	for i in 9:
		var on=(mask&(1<<i))==0
		if on:lit+=1
		_color(i,("★  " if on else "·  ")+str(i+1),Pixel.GOLD if on else Pixel.DEEP)
	status.text=app.local("亮灯 %d / 9   ·   %d 步","Lit %d / 9   ·   %d taps")%[lit,moves.size()]
	if lit==9:_win()

# 路径经镜像和倒序变化，障碍只放在保底解之外；也允许玩家自己找到捷径。
func _trail():
	_grid(5,20,Vector2(89,63))
	var flip_x=rng.randi_range(0,1)
	var flip_y=rng.randi_range(0,1)
	for i in TRAILS[rng.randi_range(0,TRAILS.size()-1)]:
		var x=i%5
		var y=floori(i/5.0)
		solution.append((4-x if flip_x else x)+5*(3-y if flip_y else y))
	if rng.randi_range(0,1):solution.reverse()
	for i in [rng.randi_range(2,4),rng.randi_range(6,8),rng.randi_range(10,12),15]:
		markers.append(solution[i])
	for i in 20:
		if i not in solution and barriers.size()<1+level:barriers.append(i)

func _location() -> int:
	return moves.back() if moves else solution[0]

func _passed() -> int:
	var count=0
	for marker in markers:
		if marker in moves:count+=1
	return count

func _show_trail():
	var here=_location()
	var count=_passed()
	for i in 20:
		if i==here:_color(i,app.local("起","S") if not moves else "◆",Pixel.BLUE)
		elif i==solution[0] or i in moves:_color(i,"·",Pixel.LILAC)
		elif i in barriers:_color(i,"×",Pixel.DEEP)
		elif i in markers:_color(i,str(markers.find(i)+1),Pixel.GOLD if markers.find(i)==count else Pixel.PAPER)
		else:_color(i,"",Color("443667"))
	status.text=app.local("到站 %d / 4   ·   %d 步","Stops %d / 4   ·   %d steps")%[count,moves.size()]
	if count==4:_win()

func _mix(names:PackedStringArray):
	_grid(3,3,Vector2(154,104))
	var base=rng.randi_range(1,3)
	values=[base,base+rng.randi_range(1,3),base+rng.randi_range(4,6)]
	target=0
	for i in 3:
		cells[i].text=names[i]+"\n+ %d"%values[i]
		cells[i].add_theme_font_size_override("font_size",19)
	for i in 3+level:
		var choice=rng.randi_range(0,2) if i>1 else i*2
		solution.append(choice)
		target+=values[choice]
	app.text(playfield,app.local("配方纸  ·  %d 份，共 %d 点","Recipe  ·  %d scoops, %d points")%[solution.size(),target],22,app.PAPER).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER

func _show_mix():
	var score=0
	for i in moves:score+=values[i]
	for i in 3:
		var heading=cells[i].text.get_slice("\n",0)
		_color(i,heading+"\n+%d    × %d"%[values[i],moves.count(i)],[Pixel.GOLD,Pixel.BLUE,Pixel.RED][i] if moves.has(i) else Pixel.PAPER)
	status.text=app.local("份数 %d / %d   ·   点数 %d / %d","Scoops %d / %d   ·   Points %d / %d")%[moves.size(),solution.size(),score,target]
	if moves.size()==solution.size():
		if score==target:_win()
		else:advice.text=app.local("相差 %d 点，试试撤回换一种材料。","Off by %d. Undo and swap a scoop.")%absi(target-score)

func _hint():
	if not _live() or won:return
	match kind:
		Story.LIGHTS:
			var left=_remaining()
			advice.text=app.local("试试第 %d 格，余下共 %d 步。","Try tile %d. %d taps left including this one.")%[left.front()+1,left.size()]
		Story.TRAIL:
			var n=0
			while n<moves.size() and n+1<solution.size() and moves[n]==solution[n+1]:n+=1
			if n<moves.size():
				advice.text=app.local("参考路线和你的走法不同。可撤回 %d 步再看提示。","For the sample path, undo %d steps and ask again.")%(moves.size()-n)
			else:
				var direction=[-5,5,-1,1].find(solution[n+1]-_location())
				advice.text=app.local("参考路线  ","Try  ")+["↑","↓","←","→"][direction]
		Story.MIX:
			advice.text=app.local("一种配方，从左到右各加 %d、%d、%d 份。","One recipe from left to right uses %d, %d and %d scoops.")%[solution.count(0),solution.count(1),solution.count(2)]

# 来回走动的指针没有倒计时。命中后才换目标；慢速与普通模式奖励相同。
func _beat():
	app.text(playfield,"1       ·       2       ·       3       ·       4",19,app.PAPER).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var track=ColorRect.new()
	track.color=Pixel.DEEP
	track.custom_minimum_size=Vector2(480,64)
	playfield.add_child(track)
	area=app.rect(track,Vector2.ZERO,Vector2.ZERO,Pixel.BLUE)
	needle=app.rect(track,Vector2.ZERO,Vector2(10,64),Pixel.GOLD)
	var hit=_button(playfield,app.local("点一下   /   空格","Tap   /   Space"),_hit,true)
	hit.custom_minimum_size.y=82
	hit.action_mode=BaseButton.ACTION_MODE_BUTTON_PRESS
	hit.focus_mode=Control.FOCUS_NONE
	var key=InputEventKey.new()
	key.keycode=KEY_SPACE
	hit.shortcut=Shortcut.new()
	hit.shortcut.events=[key]
	cells.append(hit)
	cells.append(_button(controls,app.local("切到慢速","Slow down"),_toggle_speed))
	half_width=0.123-level*.014
	_next_beat()
	swing=playfield.create_tween().set_loops()
	var span=1.55-.13*level
	swing.tween_method(_slide,0.0,1.0,span)
	swing.tween_method(_slide,1.0,0.0,span)

func _next_beat():
	var next=rng.randf_range(.16,.84)
	if absf(next-aim)<.21:next=.82 if aim<.5 else .18
	aim=next
	area.position=Vector2((aim-half_width)*480,6)
	area.size=Vector2(half_width*960,52)
	status.text=app.local("合拍 %d / 3","Hits %d / 3")%moves.size()

func _slide(value:float):
	cursor=value
	needle.position=Vector2(480*value-5,0)

func _toggle_speed():
	if not _live() or won:return
	slow=not slow
	swing.set_speed_scale(.5 if slow else 1.0)
	cells[1].text=app.local("恢复原速","Normal speed") if slow else app.local("切到慢速","Slow down")

func _hit():
	if not _live() or won:return
	if absf(cursor-aim)>half_width:
		chain=0
		Music.fx(2)
		advice.text=app.local("差一点！等指针折回来再试。","Almost! Try when the bar swings back.")
		return
	_strike(0,absf(cursor-aim)<half_width*.55)
	moves.append(cursor)
	if Music.effects:Music.note([0,4,7][moves.size()-1],0,-15)
	if moves.size()==3:
		swing.kill()
		cells[0].disabled=true
		_win()
	else:
		advice.text=app.local("正好！留意下一段蓝区。","Right on time! Watch the next zone.")
		_next_beat()

# 街机分只属于本局。计时不限制解题，慢速、提示和跳过保留原奖励规则。
func _strike(index:int,precise:bool):
	var recent=banner.time-stamp<=(6.0 if slow else 3.4)
	chain=chain+1 if recent else 1
	points+=(150 if precise else 60)+25*mini(8,chain-1)
	hot_cell=index
	stamp=banner.time
	gold_hit=precise
	if kind==Story.BEAT:flashed_at=needle.get_global_rect().get_center()-flash_layer.global_position
	else:
		flashed_at=cells[index].get_global_rect().get_center()-flash_layer.global_position
		Music.note([0,4,7,9,12][mini(chain-1,4)],2 if kind==Story.TRAIL else 0,-13)

func _command(code:int) -> bool:
	if not _live() or won or kind==Story.BEAT:return false
	if code in [KEY_Z,KEY_BACKSPACE]:_undo()
	elif code==KEY_H:_hint()
	elif kind==Story.TRAIL:
		var d=[KEY_W,KEY_A,KEY_S,KEY_D].find(code)
		if d<0:return false
		_pick(_location()+[-5,-1,5,1][d])
	elif code>=KEY_1 and code<KEY_1+cells.size():_pick(code-KEY_1)
	else:return false
	return true

func _draw_round(c):
	var w:float=c.size.x
	if w<180:return
	var age:float=c.time-stamp
	var burst:=clampf(1.0-age*2.7,0,1)
	var held=chain if won or age<=(6.0 if slow else 3.4) else 0
	Pixel.box(c,0,0,w,84,Pixel.DEEP)
	for n in 6:
		var x=fposmod(n*51-c.time*73,w)
		Pixel.box(c,x,n*14+4,29,2,Pixel.LILAC)
	Pixel.actor(c,-1,Vector2(44,78),2,c.time,burst)
	Pixel.burst(c,Vector2(83,37),burst,Pixel.GOLD if gold_hit else Pixel.BLUE,33)
	Pixel.words(c,"%05d   %d HIT"%[points,held],111,31,w-118,21,Pixel.GOLD)
	var hotkeys=["1 – 9","SPACE","W A S D","1   2   3"][kind]
	if kind!=Story.BEAT:hotkeys+="    Z "+app.local("撤回","Undo")+"   H "+app.local("提示","Hint")
	else:hotkeys=app.local("空格  ·  慢速同奖","Space  ·  Equal rewards on slow")
	Pixel.words(c,app.local("过关！","CLEAR!") if won else hotkeys,97,62,w-102,17,Pixel.PAPER)
	var fill=0.0
	if kind==Story.LIGHTS:fill=1.0-_remaining().size()/9.0
	elif kind==Story.TRAIL:fill=_passed()*.25
	elif kind==Story.BEAT:fill=moves.size()/3.0
	elif solution:fill=float(moves.size())/solution.size()
	Pixel.box(c,99,73,w-108,6,Pixel.INK)
	Pixel.box(c,99,73,(w-108)*fill,6,Pixel.BLUE)

func _draw_sparks(c):
	if not _live() or cells.is_empty():return
	var offset:Vector2=c.global_position
	var power:=clampf(1.0-(banner.time-stamp)*2.55,0,1)
	if kind==Story.BEAT:
		var p:Vector2=needle.get_global_rect().get_center()-offset
		var goal:Vector2=area.get_global_rect().get_center()-offset
		Pixel.box(c,goal.x-2,goal.y-22,5,44,Pixel.INK)
		Pixel.star(c,p,10,Pixel.PAPER)
		if absf(cursor-aim)<=half_width:Pixel.star(c,p+Vector2(0,-20),7,Pixel.GOLD)
	if kind==Story.TRAIL:
		var prev:Vector2=cells[solution[0]].get_global_rect().get_center()-offset
		for i in moves:
			var pt:Vector2=cells[i].get_global_rect().get_center()-offset
			c.draw_line(prev,pt,Pixel.INK,10)
			c.draw_line(prev,pt,Pixel.BLUE,4)
			prev=pt
		Pixel.star(c,prev,10,Pixel.GOLD)
	if kind==Story.MIX:
		for i in 3:
			var rect:Rect2=cells[i].get_global_rect()
			var x=rect.position.x-offset.x+12
			var y=rect.end.y-offset.y-14
			for n in moves.count(i):Pixel.box(c,x+n*18,y,15,6,Pixel.INK)
	if hot_cell>=0 and power>0:
		Pixel.burst(c,flashed_at,power,Pixel.GOLD if gold_hit else Pixel.BLUE,54)
		if kind==Story.LIGHTS:
			for n in 9:
				if absi(n%3-hot_cell%3)+absi(floori(n/3.0)-floori(hot_cell/3.0))==1:
					var end:Vector2=cells[n].get_global_rect().get_center()-offset
					Pixel.star(c,flashed_at.lerp(end,1-power),7,Pixel.PAPER)
	if won:
		for i in 16:
			var x=fposmod(i*113+8*sin(c.time*3+i),c.size.x)
			var y=fposmod(c.time*(48+i%4*17)+31*i,c.size.y)
			Pixel.box(c,x,y,5,9,[Pixel.RED,Pixel.BLUE,Pixel.GOLD][i%3])
