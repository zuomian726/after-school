extends SceneTree

var book
var app
var reports=[]
var exits=0

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("run")

func _done(score:int,choice:int):
	assert(score in range(4) and choice in [1,2])
	reports.append([score,choice])
	app.clear("menu")

func _back():
	exits+=1
	app.clear("menu")

func _key(code:int):
	var event=InputEventKey.new()
	event.keycode=code
	event.pressed=true
	root.push_input(event,true)
	event.pressed=false
	root.push_input(event,true)

func _tap(view,p:Vector2):
	var event=InputEventScreenTouch.new()
	event.index=0
	event.position=view.get_global_transform_with_canvas()*(p*view.zoom)
	event.pressed=true
	root.push_input(event,true)
	event.pressed=false
	root.push_input(event,true)

func _layout(v):
	assert(v.live() and app.screen=="menu" and not app.world.active)
	assert(v.size==Vector2(1064,430) and is_equal_approx(v.zoom,1.0))
	assert(v.row.size.x<=1080 and v.get_global_rect().end.y<=v.info.global_position.y)
	assert(v.get_global_rect().end.x<app.panel_root.get_global_rect().end.x)
	assert(v.row.get_global_rect().end.y<=app.panel_root.get_global_rect().end.y-16)
	assert(v.info.get_line_count()<=2)
	for b in v.row.get_children():
		assert(b.size.y>=48 and b.get_global_rect().end.x<=app.panel_root.get_global_rect().end.x-15)

func _put(board,slot:int,piece:int):
	var source=board.places.find(piece)
	assert(source>=6)
	_key(KEY_1+source-6)
	_key(KEY_A+slot)
	assert(board.places[slot]==piece)

func run():
	book=root.get_node("Book")
	book.reset()
	# 无头环境使用随工程打包的字体，不依赖系统字体服务。
	book.typeface=load("res://art/NotoSansCJKsc-Medium.otf")
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	var before=book.hero.duplicate(true)
	var board=load("res://game/cabin_repair.gd").new()
	var stage=load("res://game/empty_stage.gd").new()
	for lang in 2:
		book.locale=lang
		board.start(app,_done,_back,lang*2)
		await process_frame
		await process_frame
		_layout(board.view)
		assert(board.correct()==lang*2)
		var attempts=board.tries
		_key(KEY_ENTER)
		assert(board.tries==attempts)
		# 右下角工作台必须与第六块的实际绘制重合。
		_tap(board.view,Vector2(1040,407))
		if board.places[11]>=0:
			assert(board.selected==11)
			_tap(board.view,Vector2(1040,407))
		assert(board.selected==-1)
		var tray=board.places.find(1)-6
		_tap(board.view,board.RACK+board.SLOT*tray+Vector2(61,48))
		assert(board.selected==tray+6)
		_tap(board.view,board._origin(1)+Vector2(46,31))
		assert(board.places[1]==1)
		_key(KEY_Z)
		assert(board.places[1]==-1)
		for i in 6:
			if board.places[i]!=i:_put(board,i,i)
		_key(KEY_ENTER)
		assert(board.finishing and board.rating==3)
		await process_frame
		await process_frame
		_layout(board.view)
		_key(KEY_1+lang)
		_key(KEY_2-lang)
		_key(KEY_1+lang)
		await process_frame
		assert(board.view.score==3 and board.view.choice==lang+1)
		var panel=board.view
		_key(KEY_ENTER)
		panel.claim()
		assert(reports.size()==1+lang*2 and reports.back()==[3,lang+1])
		stage.start(app,_done,_back,lang*2)
		await process_frame
		await process_frame
		_layout(stage.view)
		stage.view.set_process(false)
		_key(KEY_1+lang)
		assert(stage.mode==lang+1)
		_key(KEY_P)
		stage.tick(2)
		assert(stage.timeline==-4.0)
		_key(KEY_P)
		await process_frame
		await process_frame
		_layout(stage.view)
		stage.tick(stage.interval*4)
		for i in stage.chart.size():
			var lane=stage.chart[i]
			if i%2:_key([KEY_A,KEY_S,KEY_D][lane])
			else:_tap(stage.view,Vector2(1040 if lane==2 else stage.LEFT+lane*stage.LANE+110,stage.TARGET))
			assert(stage.hits==i+1)
			stage.tick(stage.interval)
			if i%5==0:
				stage.view.queue_redraw()
				await process_frame
		assert(stage.view.score==3 and stage.best==stage.chart.size())
		_key(KEY_ENTER)
		assert(reports.back()==[3,lang+1] and reports.size()==2+lang*2)
	board.start(app,_done,_back,0)
	for i in 6:_put(board,i,(i+1)%6)
	for i in 3:board.inspect()
	assert(board.finishing and board.rating==0)
	board.decorate(2)
	assert(board.view.score==0)
	_key(KEY_R)
	assert(board.view.score==-1 and board.correct()==0 and reports.size()==4)
	_key(KEY_ESCAPE)
	assert(exits==1 and not board.view.active)
	stage.start(app,_done,_back,0)
	stage.begin(2)
	var narrow=stage.window
	var fast=stage.interval
	stage.tick(4*stage.interval)
	stage.strike((stage.chart[0]+1)%3)
	assert(stage.hits==0 and stage.next_note==1)
	stage.tick(20)
	assert(stage.view.score==0)
	stage.view.claim()
	assert(reports.back()==[0,2])
	stage.start(app,_done,_back,2)
	stage.begin(2)
	assert(stage.window>narrow and stage.interval>fast)
	stage.tick(4*stage.interval)
	stage.strike(stage.chart[0])
	_key(KEY_ESCAPE)
	assert(exits==2 and reports.size()==5)
	# 保留中档成绩，同时防止在每条轨道上连按刷满分。
	for total in [10,13,16]:
		stage.start(app,_done,_back,0)
		stage.begin(1)
		stage.tick(4*stage.interval)
		for n in 16:
			if n<total:stage.strike(stage.chart[n])
			if total==16:stage.strike((stage.chart[n]+1)%3)
			stage.tick(stage.interval)
		assert(stage.view.score==(1 if total==10 else 2 if total==13 else 0))
		stage.view.leave()
	assert(book.hero==before and root.get_node("Relay").requests==0)
	assert(await _booths())
	assert(await _fishing())
	assert(root.get_node("Relay").requests==0)
	print("CRAFT PASS")
	root.get_node("Music").silence()
	await create_timer(.30).timeout
	app.queue_free()
	await process_frame
	quit()

func _booths():
	var booths=load("res://game/festivals_games.gd")
	var routes=load("res://game/festivals_story.gd")
	var old=book.hero.duplicate(true)
	for lang in 2:
		book.locale=lang
		for indices in [[0,0],[1,0],[0,1],[3,1]]:
			var game=booths.new()
			game.start(app,{"event":indices[0],"option":indices[1],"day":int(book.hero.day)},3)
			await process_frame
			await process_frame
			assert(game.skip_button.visible and not game.won)
			assert(game.banner.get_global_rect().end.x<=app.panel_root.get_global_rect().end.x)
			if game.kind==routes.BEAT:
				game._toggle_speed()
				assert(game.slow)
				game._slide(0)
				game._hit()
				assert(not game.moves)
				for n in 3:
					game._slide(game.aim)
					game._hit()
			else:
				game._hint()
				assert(not game.advice.text.is_empty())
				var steps=game.solution.slice(1) if game.kind==routes.TRAIL else game.solution
				game._pick(steps[0])
				_key(KEY_Z)
				assert(game.moves.is_empty() and game.points==0)
				for i in steps:game._pick(i)
			await process_frame
			assert(game.won and game.finish_button.visible and not game.skip_button.visible)
			assert(game.points>0 and game.chain>0)
	assert(book.hero==old)
	return true

func _fishing():
	app.set_process(false)
	book.locale=0
	book.area=13
	book.hero.time=430
	app.School.sync_day()
	var energy=book.hero.energy
	var count=book.hero.fish[1]
	assert(book.path(0).begins_with("user://qa_"))
	app.cast_line()
	await process_frame
	await process_frame
	_key(KEY_ESCAPE)
	assert(not app.fishing and book.hero.energy==energy and book.hero.time==430)
	app.cast_line()
	await process_frame
	await process_frame
	app._switch_reel_speed()
	assert(app.reel_slow)
	for i in 3:
		app.reel=app._bait_mark(i)
		_key(KEY_A)
	assert(app.reel_combo==3)
	app.reel=app.reel_goal
	_key(KEY_SPACE)
	app.reel_in()
	assert(book.hero.fish[1]==count+1 and book.hero.time==445 and book.hero.energy==energy-4)
	await process_frame
	book.locale=1
	app.cast_line()
	await process_frame
	await process_frame
	app.reel=app.reel_goal+11
	_tap_fish()
	assert(book.hero.fish[1]==count+2 and not app.fishing)
	await process_frame
	return true

func _tap_fish():
	var touch=InputEventScreenTouch.new()
	touch.position=app.reel_view.get_global_rect().get_center()
	touch.pressed=true
	root.push_input(touch,true)
	touch.pressed=false
	root.push_input(touch,true)
