extends SceneTree
var book
var app
var ctrl
var data

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("run")

func fresh():
	book.reset()
	book.move_in()
	book.hero.friendOnly=true
	app.School.sync_day()
	book.hero.welcome=true
	app.set_process(false)
	app.playing=true
	app.show_world()

func arrive(i:int,day:int,time=900):
	if day!=book.hero.day:book.rest(day)
	book.hero.time=time
	app.School.sync_day()
	book.enter(data.area(i),data.indoor(i),Vector2(634,461))
	app.show_world()
	ctrl.open_story(i)

func branches(i:int,choice:int):
	fresh()
	var h=book.hero
	var s=h.together.stories[i]
	assert(h.club==-1)
	ctrl.class_lead(i,ctrl.hub)
	ctrl.class_lead(i,ctrl.hub)
	assert(ctrl._bonus(i)==1 and h.together.skills[5]==1)
	ctrl._meet(i,0)
	assert(s.stage==0)
	for step in 2:
		arrive(i,data.DAYS[i][step])
		ctrl._meet(i,step)
		assert(s.stage==step+1)
		ctrl._meet(i,step)
		assert(s.stage==step+1)
	arrive(i,data.DAYS[i][2])
	if i==0 and choice==3:
		ctrl._tell(false)
		assert(s.leaked and not s.healed)
		ctrl._tell(true)
		assert(s.healed)
	ctrl._start(i,2)
	assert(ctrl.game)
	app.back_action.call()
	assert(s.stage==2 and h.together.spent==-1)
	ctrl._score(0 if choice==3 else choice,1,i,2)
	assert(s.stage==3 and s.played)
	var albums=h.together.album.size()
	ctrl._score(3,2,i,2)
	assert(h.together.album.size()==albums)
	ctrl._finish(i,3,choice)
	assert(s.outcome==0)
	arrive(i,data.DAYS[i][3])
	ctrl._finish(i,3,choice)
	assert(s.stage==4 and s.outcome==choice and not s.late)
	if i>0:assert(h.together.sites[data.PROJECT[i]]==2)
	var result=book.parse_save(book.snapshot())
	assert(result and result.together.stories[i]==s)
	book.restore(result)
	assert(book.hero.together.stories[i]==s)
	await process_frame

func run():
	book=root.get_node("Book")
	book.typeface=load("res://art/NotoSansCJKsc-Medium.otf")
	data=load("res://game/together_data.gd")
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	ctrl=app.together
	for i in 3:
		for c in [1,2,3]:
			book.locale=c%2
			await branches(i,c)
	print("NINE ENDINGS PASS")
	fresh()
	ctrl.hub()
	book.rest(9)
	assert(book.hero.together.album==[[4,0,0,4],[6,0,1,4],[8,0,2,4]])
	assert(book.hero.together.skills==[0,0,0,0,0,0])
	for i in 3:
		arrive(i,9+i)
		var s=book.hero.together.stories[i]
		assert(s.outcome==4 and not s.late)
		assert(data.gathering(data.GROUPS[i][0],book.hero.time).is_empty())
		ctrl._gather(i)
		assert(data.gathering(data.GROUPS[i][0],book.hero.time))
		ctrl._score(2,1,i,5)
		assert(s.late)
		ctrl._finish(i,5,2)
		assert(s.late and s.outcome==2)
		await process_frame
	ctrl.hub()
	assert(book.hero.together.sites[2]==2 and book.hero.together.sites[6]==2)
	var existing=book.parse_save(book.snapshot())
	assert(existing)
	for broken in [null,{},{"sites":[1]},{"stories":[[1]]}]:
		var bad=existing.duplicate(true)
		bad.together=broken
		assert(book.parse_save(JSON.stringify(bad)).is_empty())
	existing.erase("together")
	book.restore(book.parse_save(JSON.stringify(existing)))
	assert(book.hero.together.start==11 and book.hero.together.album.is_empty())
	book.rest(15)
	book.advance(689)
	assert(book.hero.together.stories[0].outcome==0)
	book.advance(1)
	assert(book.hero.together.stories[0].outcome==4)
	book.rest(book.db.graduation)
	assert(book.today.grade==4 and book.hero.friendOnly and book.hero.partner==-1)
	assert(book.parse_save(book.snapshot()))
	app.clear("done")
	await process_frame
	root.get_node("Music").silence()
	app.queue_free()
	await create_timer(.3).timeout
	print("TOGETHER PASS")
	quit()
