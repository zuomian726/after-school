extends SceneTree

var app
var book
var failures=0

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("run")

func check(ok:bool,reason:String):
	if ok:return
	failures+=1
	if failures<=10:push_error(reason)

func button(label:String) -> Button:
	for btn in app.ui.find_children("*","Button",true,false):
		if btn.text==label and btn.is_visible_in_tree():return btn
	check(false,"Missing button "+label)
	return Button.new()

func layout():
	await process_frame
	await process_frame
	for btn in app.ui.find_children("*","Button",true,false):
		if not btn.is_visible_in_tree():continue
		var box=btn.get_global_rect()
		check(box.position.x>=0 and box.end.x<=1280 and box.end.y<=720,"%s %s"%[btn.text,box])

func run():
	book=root.get_node("Book")
	book.reset()
	var catalog=load("res://game/avatar_collection.gd")
	var seen={}
	var titles=[{},{}]
	var h=book.hero
	var old=book.parse_save(book.snapshot())
	for key in ["brows","lashes","cheeks","mouth"]:old.look.erase(key)
	book.restore(old)
	h=book.hero
	check(h.look.cheeks==0 and h.look.mouth==0,"legacy appearance")
	for n in range(7,207):
		var entry=catalog.item(n)
		var key=str([catalog.cut(n),catalog.colors(n)])
		check(not seen.has(key) and entry[2]>0,"design "+str(n))
		seen[key]=true
		for lang in 2:
			check(not titles[lang].has(entry[lang]),"duplicate name "+str(n))
			titles[lang][entry[lang]]=true
		h.look.garment=n
		check(not book.valid_clothing(h),"unowned "+str(n))
		h.wardrobe.garment.append(n)
		check(book.valid_clothing(h),"owned "+str(n))
	check(seen.size()==200,"200 designs")
	var full=book.parse_save(book.snapshot())
	check(full.wardrobe.garment.size()==204 and full.look.garment==206,"full closet")
	for bad in [206,207,-1,"7"]:
		h.wardrobe.garment.append(bad)
		check(not book.valid_clothing(h),"invalid clothing")
		h.wardrobe.garment.pop_back()
	for field in {"eyes":6,"brows":4,"lashes":4,"cheeks":5,"mouth":4}:
		h.look[field]=6 if field=="eyes" else (5 if field=="cheeks" else 4)
		check(book.parse_save(book.snapshot()).is_empty(),"invalid "+field)
		h.look[field]=0
	print("WARDROBE CATALOG CHECKED ",seen.size()," failures=",failures)
	book.reset()
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	for lang in 2:
		book.locale=lang
		app.enroll()
		button(book.pick("捏脸","Edit face")).pressed.emit()
		await layout()
		for pair in [["青","Aqua"],["弯眉","Arched"],["浓睫","Lashes"],["创可贴","Bandage"],["小圆嘴","Round"]]:
			button(pair[lang]).pressed.emit()
		var look=book.hero.look
		check([look.eyes,look.brows,look.lashes,look.cheeks,look.mouth]==[5,3,3,4,3],"face options")
		button(book.pick("全身","Full body")).pressed.emit()
		await layout()
	app.playing=true
	h=book.hero
	h.day=5
	book.today=book.calendar(5)
	h.time=930
	h.money=160
	book.enter(25,false,Vector2(640,435))
	app.School.sync_day()
	var market=app.town.market
	var fitting=market.fitting
	check(fitting.CATALOG.garment.size()==207,"shop coverage")
	for lang in 2:
		book.locale=lang
		market.shop(25)
		button(book.pick("衣帽店 · 试穿","Boutique · Try on")).pressed.emit()
		var before=book.snapshot()
		for line in 2:
			button([book.pick("女装 100","Girls 100"),book.pick("男装 100","Boys 100")][line]).pressed.emit()
			for page in 10:
				var n=7+100*line+10*page
				var model=app.ui.find_child("FittingMirror",true,false).get_child(0)
				check(model.garment==n and model.coat==catalog.colors(n)[0],"mirror "+str(n))
				check(model.dye.get_shader_parameter("bottom")==catalog.colors(n)[2],"trousers")
				await layout()
				button("▶").pressed.emit()
		button(book.pick("搭配图鉴","Lookbook")).pressed.emit()
		var tested={}
		for line in 2:
			button([book.pick("女装 100","Girls 100"),book.pick("男装 100","Boys 100")][line]).pressed.emit()
			for rotation in 10:
				await layout()
				var strip=app.ui.find_child("OutfitLine",true,false)
				check(strip.get_child_count()==10,"ten mannequin previews")
				for i in 10:
					var model=strip.get_child(i)
					var id=model.garment
					check(not tested.has(id) and model.thumbnail and catalog.cut(id)==line*10+i,"lookbook "+str(id))
					check(model.dye.get_shader_parameter("hem")==float(catalog.hem(id)),"motion hem "+str(id))
					tested[id]=true
				button(book.pick("换组配色","Next colours")).pressed.emit()
		check(tested.size()==200,"all colourways reachable")
		var shown=app.ui.find_child("OutfitLine",true,false).get_child(9).garment
		app.ui.find_child("Outfit19",true,false).pressed.emit()
		check(app.ui.find_child("FittingMirror",true,false).get_child(0).garment==shown,"select pictured colour")
		check(before==book.snapshot(),"preview changed state")
	for n in [7,106,107,206]:
		var price=catalog.item(n)[2]
		var cash=h.money
		var minute=h.time
		fitting._show("garment",n)
		var purchase=button("Buy & wear   $%d"%price)
		purchase.pressed.emit()
		purchase.pressed.emit()
		check(h.money==cash-price and h.time==minute+5,"checkout once")
		check(h.look.garment==n and h.wardrobe.garment.count(n)==1,"purchase "+str(n))
		await process_frame
	button("Owned 4").pressed.emit()
	await layout()
	book.restore(book.read_save(book.path(0)))
	h=book.hero
	check(h.look.garment==206 and h.look.cheeks==4 and h.look.eyes==5,"save and restore")
	book.enter(23,true,Vector2(640,500))
	var cash=h.money
	fitting._apply("garment",8,true)
	fitting._apply("garment",7,false)
	check(h.money==cash and h.look.garment==7 and 8 not in h.wardrobe.garment,"home change")
	app.playing=false
	root.get_node("Music").silence()
	app.queue_free()
	await create_timer(.2).timeout
	print("WARDROBE 200 PASS" if failures==0 else "WARDROBE FAIL "+str(failures))
	quit(int(failures>0))
