extends SceneTree

var app
var b
var stories

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	run.call_deferred()

func catalog():
	assert(stories.rows.size()==500)
	var hooks={}
	for id in 500:
		var row=stories.rows[id]
		assert(row.size()==9 and row[1] in stories.GATES and row[8] in range(6),str(id))
		for n in range(2,8):assert(row[n] is String and row[n].strip_edges()!="")
		if stories.is_site(id):
			assert(row[0] in range(35) and row[8] not in [2,3] and row[1] not in ["cold","friend"])
		else:assert(row[0] in range(88))
		assert(not hooks.has(row[2]),str(id))
		hooks[row[2]]=true
	for i in 88:assert(stories.by_owner[i].size()==(8 if i<25 else 3 if i<85 else 5))
	for area in 35:assert(stories.by_owner[area+100].size()==3)
	print("500 UNIQUE HOOKS · 88 PEOPLE · 35 STREETS")

func day(n:int):
	var h=b.hero
	h.day=n
	b.today=b.calendar(n)
	h.time=1090
	b.Daily.prepare()
	app.School.sync_day()
	b.enter(31,false,Vector2(635,512))
	app.show_world()
	app.world.life.next_call=INF
	app.world.commute.speaker=-1
	app.world.update_people()
	app.world.life.update(app.world,.05)

func button(key:String):
	var item=app.ui.find_child(key,true,false)
	assert(item and item.is_visible_in_tree(),key)
	item.pressed.emit()

func scan():
	for f in 18:stories.tick()

func run():
	b=root.get_node("Book")
	b.reset()
	b.move_in()
	b.option("ai_dialogue",false)
	b.hero.welcome=true
	b.hero.guide=3
	b.hero.encounters.seed=3124
	b.hero.rumors.auto=false
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	app.playing=true
	stories=app.encounters
	catalog()
	var h=b.hero
	day(0)
	assert(stories.enabled())
	app.options()
	button("MomentHints")
	assert(not stories.enabled())
	app.back_action.call()
	day(2)
	scan()
	assert(stories.offer<0 and h.encounters.last<0 and h.encounters.seen.is_empty())
	app.options()
	button("MomentHints")
	assert(stories.enabled())
	app.back_action.call()
	var offered=0
	var previous=-5
	var held={}
	for n in range(50):
		day(n)
		var mood=h.mood
		var energy=h.energy
		var aff=h.feelings.duplicate(true)
		var time=h.time
		var grades=h.school.duplicate(true)
		var study=h.study
		var before=h.encounters.seen.size()
		scan()
		assert(app.screen=="world" and h.time==time)
		if stories.offer<0:continue
		assert(n>0 and n-previous>=2)
		previous=n
		offered+=1
		var id=stories.offer
		assert(id<500,str(n,id))
		assert(not held.has(id))
		if offered%3==1:
			b.pos+=Vector2(275,0)
			stories.tick()
			assert(stories.offer==-1 and app.screen=="world")
		else:
			button("PassingMoment")
			assert(app.screen=="dialog")
			if offered%3==2:button("PassMoment")
			else:
				var item=app.ui.find_child("JoinMoment",true,false)
				button("JoinMoment")
				item.pressed.emit()
				held[id]=true
				assert(h.encounters.seen.size()==before+1)
				app.back_action.call()
		if offered%3!=0:
			assert(h.school==grades and h.study==study and h.time==time)
			assert(h.mood==mood and energy==h.energy and h.feelings==aff and h.encounters.seen.size()==before)
		scan()
		assert(stories.offer==-1 and app.screen=="world")
		var loaded=b.parse_save(b.snapshot())
		assert(loaded and loaded.encounters==h.encounters)
		await process_frame
	assert(offered>=4 and offered<=25)
	print(offered," offers in 50 days, ",held.size()," accepted")
	var valid=b.snapshot()
	var old=b.parse_save(valid)
	old.erase("encounters")
	b.restore(old)
	assert(b.hero.encounters.seen.is_empty())
	var seed_before=b.hero.encounters.seed
	b.restore(old)
	assert(b.hero.encounters.seed==seed_before)
	var saved=b.parse_save(valid)
	saved.encounters.seen.append([500,0,0])
	assert(not b.parse_save(JSON.stringify(saved)))
	b.restore(b.parse_save(valid))
	assert(b.hero.encounters.seen.size()==held.size())
	for locale in 2:
		b.locale=locale
		for sample in [0,201,380,485]:
			stories._card(sample,false)
			await process_frame
			await process_frame
			assert(app.panel_root.get_global_rect().end.x<=1281)
			button("PassMoment")
		stories.journal()
		app.back_action.call()
		app.hud()
	assert(root.get_node("Relay").requests==0)
	app.title()
	root.get_node("Music").silence()
	await create_timer(.35).timeout
	app.queue_free()
	await process_frame
	await process_frame
	print("ENCOUNTERS PASS")
	quit()
