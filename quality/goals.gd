extends SceneTree

var book
var app
var goals
var model
var returned=false

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("_run")

func _friends(n:int):
	var h=book.hero
	h.feelings.clear()
	for i in 88:
		# Family always has positive feelings and must never inflate this total.
		var points=75 if i>=85 or i==0 and n>0 else 40 if i<n else 39
		h.feelings[book.Feelings._key(i,-1)]=[points,h.day,0,0,0,0]

func _fill(h):
	h.friendOnly=true
	h.study=20
	h.school.grades={"0":90}
	h.school.arcade=[2,2,2,2,2,0,0,0]
	_friends(28)
	h.field.total=3
	for i in 3:h.visits.rooms[str(i)]={"day":h.day,"count":1,"done":0,"story":0}
	h.chapter[0]=6
	h.club=0
	h.skills=[5,1,1,0,0]
	h.matches=5
	h.wins=3
	h.teamChoice[0]=1
	h.visited=range(20)
	h.found=range(15)
	h.trails=[3,3,3,0,0]
	h.fish=[1,2,3,0,0,0]
	h.clues=range(5)
	h.family=[1,1,1]
	h.kinship.kept=1
	h.kinship.care=3
	h.town.shifts=[1,2,1,0,0,0]
	for i in 3:h.favors[i]=2
	h.festivals.pages[str(h.day)]=[0,600,-1,0]
	h.wardrobe.shoes.append(1)
	for i in 3:
		h.together.stories[i].stage=4
		h.together.stories[i].outcome=i+1
	h.together.sites.fill(2)
	h.together.build.adopt=0

func _find(id:String):
	return app.ui.find_child(id,true,false)

func _click(button:Button):
	for down in [true,false]:
		var event=InputEventMouseButton.new()
		event.button_index=MOUSE_BUTTON_LEFT
		event.pressed=down
		event.position=button.get_global_rect().get_center()
		root.push_input(event,true)

func _run():
	book=root.get_node("Book")
	book.reset()
	model=load("res://game/goals.gd")
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	goals=app.goals
	app.School.sync_day()
	assert(model.BADGES.size()==48 and model.valid(book.hero.goals))
	for bad in [null,{},[],{"dates":[],"peak":1}]:assert(not model.valid(bad))
	for invalid in [-1,86,true,"3"]:
		var bad=model.fresh()
		bad.peak=invalid
		assert(not model.valid(bad))
	for invalid in [-2,100001,0.5,true,null]:
		var bad=model.fresh()
		bad.dates[0]=invalid
		assert(not model.valid(bad))
	var h=book.hero
	var empty=model.fresh()
	h.name="Maple"
	_friends(0)
	model.sync()
	assert(h.goals==empty and h.goals.peak==0)
	_friends(9)
	model.sync()
	assert(h.goals.peak==9 and h.goals.dates[10]==-1 and h.goals.dates[8]==0)
	h.day=1
	book.today=book.calendar(1)
	_friends(10)
	model.sync()
	assert(h.goals.peak==10 and h.goals.dates[10]==1)
	_friends(1)
	h.day=2
	book.today=book.calendar(2)
	app.School.sync_day()
	app.School.credit(0,true)
	assert(app.School.bonus()==2)
	h.school.grades={"0":89}
	model.sync()
	assert(h.goals.dates[0]==2 and h.goals.dates[6]==2 and h.goals.dates[7]==-1)
	assert(h.goals.peak==10 and h.goals.dates[10]==1)
	assert("朋友 1 人" in goals.summary())
	var save=book.parse_save(book.snapshot())
	assert(save and save.goals==h.goals)
	var tampered=save.duplicate(true)
	tampered.goals.dates[1]=-3
	assert(book.parse_save(JSON.stringify(tampered)).is_empty())
	var stable=save.goals.duplicate(true)
	book.restore(save)
	model.sync()
	assert(book.hero.goals==stable)
	save.erase("goals")
	book.restore(save)
	model.sync()
	assert(book.hero.goals.peak==1 and book.hero.goals.dates[10]==-1)
	assert(book.hero.goals.dates[6]==2)
	book.reset()
	app.School.sync_day()
	h=book.hero
	h.together.stories[0].stage=4
	h.together.stories[0].outcome=4
	model.sync()
	assert(h.goals.dates[40]==-1)
	h.together.stories[0].late=true
	model.sync()
	assert(h.goals.dates[40]==0 and h.goals.dates[43]==-1)
	for lang in 2:
		book.locale=lang
		if lang==1:
			_fill(h)
			model.sync()
			assert(h.goals.dates.count(0)==48 and "48/48" in goals.summary())
			assert(h.friendOnly and h.partner==-1)
		goals.open(func():returned=true)
		await process_frame
		await process_frame
		assert(_find("Goals") and _find("StudyGoal") and _find("FriendsGoal") and _find("BadgeGoal"))
		if lang==1:
			for id in ["StudyGoal","FriendsGoal","BadgeGoal"]:
				assert("✓" in _find(id).accessibility_name)
		await create_timer(.22).timeout
		_click(_find("Shelf2"))
		await process_frame
		assert(_find("Badge16"))
		for shelf in 6:
			_find("Shelf%d"%shelf).pressed.emit()
			await process_frame
			for n in 8:
				var tile=_find("Badge%d"%(shelf*8+n))
				assert(tile!=null and tile.accessibility_name.contains(model.BADGES[shelf*8+n][2+lang]))
				assert(tile.size.y>=49 and tile.size.x>=215)
			_find("Badge%d"%(shelf*8+7)).pressed.emit()
			await process_frame
			await process_frame
			var link=_find("GoalPlay")
			assert(link and link.size.y>=49)
			assert(link.get_global_rect().end.x<=1280 and link.get_global_rect().end.y<=720)
			var page=_find("Goals")
			assert(page.size.x<=1152 and page.size.y<=page.get_parent().size.y+1)
			for label in page.find_children("*","Label",true,false):
				if label.autowrap_mode!=TextServer.AUTOWRAP_OFF:continue
				var font=label.get_theme_font("font")
				var width=font.get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size")).x
				assert(width<=label.size.x+2,"%s needs %d, has %d"%[label.text,width,label.size.x])
		_find("FriendsGoal").pressed.emit()
		assert(_find("HeartsView"))
		app.back_action.call()
		assert(_find("Goals") and _find("Badge47"))
		app.back_action.call()
		assert(returned)
		returned=false
	goals.open(app.hud)
	_find("StudyGoal").pressed.emit()
	assert(not _find("Goals"))
	goals.open(app.hud)
	_find("Shelf5").pressed.emit()
	_find("GoalPlay").pressed.emit()
	assert(not _find("Goals"))
	goals.open(app.hud)
	_find("BadgeGoal").pressed.emit()
	assert(not _find("Goals"))
	assert(root.get_node("Relay").requests==0)
	app.title()
	root.get_node("Music").silence()
	await create_timer(.35).timeout
	print("GOALS PASS")
	quit()
