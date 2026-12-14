extends SceneTree

var book
var app
var game
var outcomes=[]
var exits=0
var failures=[]
var original

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(2)
		return
	call_deferred("run")

func done(score:int,choice:int):
	outcomes.append([score,choice])

func back():
	exits+=1

func check(ok:bool,why:String):
	if not ok:
		failures.append(why)
		push_error(why)

func start(help:int):
	game.start(app,done,back,help)
	game.view.set_process(false)
	check(app.screen=="menu" and game.phase==game.Phase.PLAN,"start")
	check(game.round_id==0 and game.results.is_empty() and game.lanes==[-1,-1,-1],"fresh session")

func tap_button(id:String):
	var button=game.view.buttons[id]
	check(button.size.y>=48 and button.position.x>=0 and button.position.x+button.size.x<=1152 and button.position.y+button.size.y<=640,"button bounds "+id)
	button.pressed.emit()

func touch(point:Vector2,down:bool):
	var e=InputEventScreenTouch.new()
	e.index=2
	e.position=point+Vector2(0,game.BOARD_Y)
	e.pressed=down
	game.view._gui_input(e)

func drag(from:Vector2,to:Vector2):
	touch(from,true)
	var e=InputEventScreenDrag.new()
	e.index=2
	e.position=to+Vector2(0,game.BOARD_Y)
	game.view._gui_input(e)
	touch(to,false)

func mouse(point:Vector2):
	for press in [true,false]:
		var e=InputEventMouseButton.new()
		e.button_index=MOUSE_BUTTON_LEFT
		e.position=point+Vector2(0,game.BOARD_Y)
		e.pressed=press
		game.view._gui_input(e)

func key(code:int,down:bool=true):
	var e=InputEventKey.new()
	e.keycode=code
	e.pressed=down
	game.view._input(e)

func advance(seconds:float):
	while seconds>.000001:
		var dt=minf(1.0/60.0,seconds)
		game.tick(dt)
		seconds-=dt
	game.view.queue_redraw()

func deploy(keyboard:bool=false):
	var row=game.GUARD[game.round_id]
	if keyboard:
		for i in 3:
			key(KEY_1+i)
			key(KEY_DOWN)
			var lane=(row+i)%3
			if lane!=1:key(KEY_UP if lane==0 else KEY_DOWN)
		key(KEY_ENTER)
	else:
		drag(game.START[0],game.slot(0,row))
		mouse(game.slot(1,(row+1)%3))
		var pt=game.slot(2,(row+2)%3)
		touch(pt,true)
		touch(pt,false)
		tap_button("go")
	check(game.phase==game.Phase.RUN and game.screened() and game.spread(),"formation")
	check(game.free_lane(1) and game.free_lane(2),"open lanes")

func run_route(keyboard:bool=false):
	var initial=game.runner
	advance(.2)
	check(game.runner==initial and game.gate==0,"no auto-run")
	key(KEY_SPACE)
	check(game.phase==game.Phase.RUN and game.results.size()==game.round_id,"no early score")
	for i in 2:
		var pt=game.waypoint(i)
		if keyboard:
			var dx=pt.x-game.runner.x
			var dy=pt.y-game.runner.y
			var vertical=KEY_DOWN if dy>0 else KEY_UP
			key(vertical)
			advance(absf(dy)/290.0)
			key(vertical,false)
			key(KEY_RIGHT)
			advance(absf(dx)/290.0+.01)
			key(KEY_RIGHT,false)
		else:
			touch(pt,true)
			touch(pt,false)
			advance(1.82)
		check(game.gate==i+1,"checkpoint "+str(i+1))
	check(game.phase==game.Phase.SET,"release window")

func shoot(action:int,hit:bool,keyboard:bool=false):
	var target=game.WINDOW[action] if hit else .50
	var wait=fposmod(target-game.needle(),1.0)*game.period()
	advance(wait)
	check(game.in_window(action)==hit,"release timing")
	if keyboard:key(KEY_E if action==1 else KEY_SPACE)
	else:tap_button("pass" if action==1 else "shoot")
	check(game.phase==game.Phase.FLIGHT,"flight")
	key(KEY_E)
	advance(1.92)
	check(game.phase==game.Phase.REVIEW and game.results.back()==hit and game.picks.back()==action,"play result")

func special_moves():
	var Match=load("res://game/match.gd")
	for sport in 5:
		var court=Match.new()
		app.ui.add_child(court)
		court.set_process(false)
		court.prepare(sport,0,null)
		court.active=true
		await process_frame
		check(court.special_button.size.y>=30 and court.charge==3,"special control")
		var e=InputEventKey.new()
		e.keycode=KEY_Q
		e.pressed=true
		if sport%2:court.special_button.pressed.emit()
		else:court._unhandled_input(e)
		check(court.spent and court.charge==0,"special activation %d"%sport)
		match sport:
			0:
				check(court.phase=="alley","lob")
				court.pointer=court.landing
				court._process(court.duration*.88)
				court.act(0)
				check(court.phase=="shot" and court.charged_ball,"alley catch")
				court._process(.58)
				check(court.score==1 and court.combo>=2,"dunk")
			1,4:
				court.pointer=court.landing
				court._process(court.duration*.96)
				court.act(0)
				if sport==1:
					check(court.phase=="dig","diving dig")
					court._process(.43)
					court.pointer=court.landing
					court._process(.86)
					court.act(0)
				check(court.phase=="out" and court.charged_ball,"charged return")
				if sport==4:check(court.landing.x<400,"short return")
			2:
				court._process(.8)
				court.act(0)
				check(court.phase=="kick" and absf(court.curl)>35,"curl shot")
			3:
				var side=court.dodge_dir
				court._process(.5)
				court.act(0)
				check(not court.cut_again and side==-court.dodge_dir and court.burst>0,"reverse cut")
		check(court.arcade_score>0 and court.combo>0,"arcade points %d"%sport)
		court.act(3)
		check(court.spent,"no special spam")
		var pos=court.point
		var clock=court.age
		court.active=false
		court._process(.5)
		check(court.point==pos and court.age==clock,"pause")
		await process_frame
		court.queue_free()
		await process_frame
	return true

func run():
	book=root.get_node("Book")
	book.reset()
	book.typeface=load("res://art/NotoSansCJKsc-Medium.otf")
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	game=load("res://game/tenth_ball.gd").new()
	original=book.hero.duplicate(true)
	start(0)
	await process_frame
	await process_frame
	check(game.view.size==Vector2(1152,640),"landscape layout")
	tap_button("go")
	check(game.phase==game.Phase.PLAN,"require all three positions")
	for i in 3:mouse(game.slot(i,0))
	var narrow=game.window_size(1)
	tap_button("reset")
	deploy()
	check(game.window_size(1)>narrow,"screen and spacing help")
	touch(game.waypoint(0),true)
	var extra=InputEventScreenTouch.new()
	extra.index=3
	extra.pressed=true
	var dash_button=game.view.buttons.dash
	extra.position=dash_button.get_global_transform_with_canvas()*(dash_button.size*.5)
	game.view._input(extra)
	check(game.dash>0 and game.rest>0 and game.view.finger==2,"second thumb dash")
	advance(.14)
	check(game.runner.distance_to(game.START[1])>65,"boosted movement")
	touch(game.waypoint(0),false)
	tap_button("board")
	tap_button("go")
	var width=game.window_size(2)
	var speed=game.period()
	run_route()
	tap_button("board")
	check(game.phase==game.Phase.PLAN and game.results.is_empty(),"redraw")
	var stale=app.back_action
	key(KEY_ESCAPE)
	check(not game.active and exits==1 and outcomes.is_empty(),"escape")
	for level in 3:
		book.locale=level%2
		start(level)
		stale.call()
		check(game.active and exits==1,"stale back")
		for i in 3:
			var keyboard=level==1
			deploy(keyboard)
			if i==0 and level>0:
				check(game.window_size(2)>width and game.period()>speed,"assistance")
				width=game.window_size(2)
				speed=game.period()
			await process_frame
			run_route(keyboard)
			await process_frame
			var action=1 if (i+level)%2==0 else 2
			var success=level==0 or level==2 and i==0
			if level==0 and i==1:
				shoot(1,false)
				tap_button("retry")
				check(game.results==[true] and game.round_id==1,"retry keeps previous ball")
				key(KEY_ENTER)
				run_route()
			shoot(action,success,keyboard)
			await process_frame
			if i<2:tap_button("next")
		check(outcomes.size()==level,"wait for result confirmation")
		if level==0:
			check(game.combo()==3 and game.points_total()>=600,"three-ball combo")
			var points=game.points_total()
			tap_button("retry")
			check(game.combo()==2 and game.records.size()==2,"retry removes awarded combo")
			tap_button("go")
			run_route()
			shoot(1,true)
			check(game.points_total()==points,"retry does not duplicate points")
		if level==1:check(game.combo()==0 and game.points_total()==0,"misses")
		var stamp=game.session
		tap_button("submit")
		game.command("submit",stamp)
		check(outcomes.size()==level+1,"single completion")
	check(outcomes==[[3,1],[0,2],[1,1]],"score and last intent")
	start(2)
	deploy()
	run_route()
	key(KEY_E)
	await process_frame
	tap_button("back")
	check(not game.active and exits==2 and outcomes.size()==3,"exit during flight")
	var moves_ok=await special_moves()
	check(moves_ok==true,"five sports")
	check(book.hero==original,"calendar and progress unchanged")
	root.get_node("Music").silence()
	await create_timer(.36).timeout
	app.queue_free()
	await process_frame
	await process_frame
	if failures.is_empty():
		print("TENTH PASS")
		quit()
	else:quit(1)
