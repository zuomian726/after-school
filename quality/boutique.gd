extends SceneTree

var app
var b

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("run")

func _button(label:String) -> Button:
	for btn in app.ui.find_children("*","Button",true,false):
		if btn.text==label:return btn
	return null

func _check_layout():
	await process_frame
	await process_frame
	for btn in app.ui.find_children("*","Button",true,false):
		var rect=btn.get_global_rect()
		assert(rect.position.x>=-1 and rect.end.x<=1281,btn.text)

func run():
	b=root.get_node("Book")
	b.reset()
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.playing=true
	var market=app.town.market
	var fitting=market.fitting
	var jobs=app.town.jobs
	b.hero.day=5
	b.today=b.calendar(5)
	b.hero.time=930
	b.enter(25,false,Vector2(640,435))
	app.School.sync_day()
	app.world.load_area()
	var legacy=b.parse_save(b.snapshot())
	legacy.erase("wardrobe")
	for key in fitting.CATEGORIES:legacy.look.erase(key)
	b.restore(b.parse_save(JSON.stringify(legacy)))
	var h=b.hero
	assert(h.wardrobe==b.STARTING_CLOTHES)
	h.money=0
	app.show_world()
	app.world.point_to(app.street_life.DISPLAY_WINDOW)
	for i in 180:app.world._process(.016)
	assert(app.ui.find_child("FittingMirror",true,false) and b.pos.distance_to(Vector2(392,422))<96)
	print("SHOP WINDOW WALK PASS")
	for lang in 2:
		b.locale=lang
		app.phone()
		await _check_layout()
		assert(_button(b.pick("兼职","Jobs")) and _button(b.pick("穿搭","Outfits")))
		app.dashboard._turn(1,0)
		await _check_layout()
		_button(b.pick("兼职","Jobs")).pressed.emit()
		assert(jobs.SITES.size()==6)
		for role in jobs.ROLES:
			var listed=false
			for line in app.ui.find_children("*","Label",true,false):
				if line.text.contains(b.word(role)):listed=true
			assert(listed)
		market.shop(25)
		_button(b.pick("衣帽店 · 试穿","Boutique · Try on")).pressed.emit()
		await _check_layout()
		var original=b.snapshot()
		for key in fitting.CATEGORIES:
			for id in fitting.CATALOG[key].size():
				fitting._show(key,id)
				var mirror=app.ui.find_child("FittingMirror",true,false)
				var painter=mirror.get_child(0)
				assert(painter.look.get(key,0)==id)
				if key=="garment":assert(painter.garment==id and painter.dye.get_shader_parameter("garment")==id)
				if key=="pack":assert(painter.pack==id)
				if key=="shoes":assert(painter.dye.get_shader_parameter("shoes")==id)
			await _check_layout()
		assert(b.snapshot()==original)
	fitting._apply("garment",5,true)
	assert(h.money==0 and h.town.spent==0 and not fitting._owned("garment",5))
	jobs.settle(1,3,false)
	var wage=h.money
	assert(wage>=18 and wage==h.town.earned and h.town.shifts[1]==1)
	_button("Boutique").pressed.emit()
	var start=h.time
	_button("Striped shirt").pressed.emit()
	var buy=_button("Buy & wear   $18")
	buy.pressed.emit()
	buy.pressed.emit()
	assert(h.money==wage-18 and h.town.spent==18 and h.time==start+5)
	assert(h.look.garment==5 and h.wardrobe.garment.count(5)==1)
	var disk=b.read_save(b.path(0))
	assert(disk.look.garment==5 and disk.wardrobe==h.wardrobe)
	h.money=160
	h.time=1256
	fitting._apply("pack",1,true)
	assert(h.money==160)
	b.enter(23,true,Vector2(600,560))
	h.time=1080
	market.boutique()
	fitting._apply("shoes",1,true)
	assert(h.money==160 and h.look.shoes==0)
	fitting._apply("garment",2,false)
	assert(h.look.garment==2 and h.time==1080)
	b.enter(25,true,Vector2(650,575))
	h.town.clothes=[true,true,true,true]
	h.house.outfit=2
	var base=h.look.duplicate()
	market._wear(2)
	assert(market.matches(2) and market.matches(4))
	fitting._apply("pack",2,true)
	fitting._apply("shoes",3,true)
	assert(h.money==118 and h.time==1090 and h.town.spent==60)
	assert(h.look.pack==2 and h.look.shoes==3 and market.matches(4))
	market._wear(3)
	assert(market.matches(5) and not market.matches(4))
	var data=b.read_save(b.path(0))
	assert(data.town.wear==3 and data.look.pack==2)
	market._wear(-1)
	assert(h.look.garment==2 and h.house.outfit==2 and h.look.coat==base.coat)
	market._wear(0)
	var before=b.snapshot()
	fitting._show("garment",4)
	assert(b.snapshot()==before and market.matches(0))
	fitting._apply("garment",4,true)
	assert(not market.matches(0) and h.town.wear==-1 and h.town.casual==[])
	assert(h.house.outfit==0 and h.look.garment==4 and h.look.extra==base.extra)
	assert(h.look.pack==2 and h.look.shoes==3 and h.money==92)
	market._wear(1)
	assert(h.town.casual.size()==3)
	assert(not b.parse_save(b.snapshot()).is_empty())
	market._wear(-1)
	fitting._apply("garment",5,false)
	fitting._apply("pack",0,false)
	fitting._apply("shoes",0,false)
	assert(h.look.garment==5 and h.look.pack==0 and h.look.shoes==0)
	assert(h.money==92 and h.time==1095)
	b.restore(b.read_save(b.path(0)))
	assert(b.hero.look.garment==5 and b.hero.wardrobe.garment.has(4))
	assert(b.hero.wardrobe.pack.has(2) and b.hero.wardrobe.shoes.has(3))
	# Pay another real shift with a work set, plus the purchased bag and boots.
	h=b.hero
	h.day+=1
	h.time=960
	b.today=b.calendar(h.day)
	app.School.sync_day()
	market._wear(1)
	fitting._apply("pack",2,false)
	fitting._apply("shoes",3,false)
	assert(market.matches(1) and h.look.pack==2 and h.look.shoes==3)
	var expected=jobs._base(1)+2+3*int(jobs._rush(1))
	var cash=h.money
	jobs.settle(1,0,false)
	assert(h.town.history[0][4]==expected and h.money==cash+expected)
	fitting._apply("garment",0,false)
	assert(not market.matches(1) and h.look.pack==2 and h.look.shoes==3)
	assert(not b.read_save(b.path(0)).is_empty())
	app.playing=false
	root.get_node("Music").silence()
	app.queue_free()
	await create_timer(.2).timeout
	print("BOUTIQUE PASS")
	quit()
