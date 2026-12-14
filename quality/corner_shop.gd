extends SceneTree

# Override disk I/O only in this test process, including saves from other modules.
const MEMORY_BOOK="""
extends "res://game/book.gd"
var saved=""
func save(_slot:int=0,_dest:String="") -> bool:
	saved=snapshot()
	return true
"""

var b
var app
var shop

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("run")

func button(prefix:String) -> Button:
	for btn in app.ui.find_children("*","Button",true,false):
		if btn.text.begins_with(prefix):return btn
	assert(false,"Missing button "+prefix)
	return null

func run():
	b=root.get_node("Book")
	# Load after autoloads, so Book exists when its dependencies compile.
	var memory=GDScript.new()
	memory.source_code=MEMORY_BOOK
	if memory.reload()!=OK:
		quit(1)
		return
	b.set_script(memory)
	if b.get_script()!=memory:
		quit(1)
		return
	b._ready()
	b.reset()
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.playing=true
	shop=app.corner
	var h=b.hero
	b.option("ai_dialogue",false)
	h.day=5
	b.today=b.calendar(5)
	h.time=1080
	b.enter(25,false,Vector2(640,465))
	app.School.sync_day()
	app.world.load_area()
	assert(shop.valid(h.corner))
	var old=b.parse_save(b.snapshot())
	old.erase("corner")
	assert(not b.parse_save(JSON.stringify(old)).is_empty())
	var bad=shop.fresh()
	bad.stock[0]=-1
	assert(not shop.valid(bad))
	bad=shop.fresh()
	bad.offers["88"]=1
	assert(not shop.valid(bad))
	for who in 88:
		var pair=shop.tastes(who)
		assert(shop.rating(who,pair[0])>0 and shop.rating(who,pair[1])<0)
	for lang in 2:
		b.locale=lang
		shop.open()
		for shelf in 3:
			button(b.word(shop.SHELVES[shelf])).pressed.emit()
			await process_frame
			await process_frame
			var rack=app.ui.find_child("CornerShelf",true,false)
			for btn in rack.get_child(0).get_children():
				assert(rack.get_global_rect().encloses(btn.get_global_rect()) and btn.size.y>=49,btn.text)
		shop.bag()
	h.money=500
	h.time=1256
	assert(shop._block(0))
	h.time=1080
	h.corner.stock[0]=99
	assert(shop._block(0))
	h.corner.stock[0]=0
	shop._shelf(12)
	assert(button("Earn").disabled)
	shop._buy(12,app.panel_root)
	assert(h.money==500 and shop.count(12)==0)
	h.town.earned=96
	shop._shelf(12)
	var buy=button("Buy one")
	buy.pressed.emit()
	buy.pressed.emit()
	assert(shop.count(12)==1 and h.money==404 and h.time==1085 and h.town.spent==96)
	assert(b.parse_save(b.saved).corner==h.corner)
	shop.bag()
	app.chat(0)
	app.gifts(0)
	var before=b.Feelings.points(0)
	button("Moon cake").pressed.emit()
	assert(shop.count(12)==0 and b.Feelings.points(0)>before and h.gifted[0]==5)
	h.corner.stock[0]=1
	app._give_corner(0,0)
	assert(shop.count(0)==1)
	app.chat(25)
	button("Gift").pressed.emit()
	var dislike=shop.tastes(25)[1]
	h.corner.stock[dislike]=2
	before=b.Feelings.points(25)
	app._give_corner(dislike,25)
	assert(shop.count(dislike)==1 and b.Feelings.points(25)<before)
	b.enter(23,true,Vector2(605,486))
	h.house.floor=1
	app.world.load_area()
	h.corner.stock[1]=2
	before=b.Feelings.points(85)
	app.kinship._family_give(1,0)
	assert(shop.count(1)==1 and b.Feelings.points(85)>before)
	assert(_test_offer())
	assert(_test_birthday())
	assert(_test_resident())
	print("CORNER SHOP PASS")
	app.queue_free()
	await process_frame
	quit()

func _test_offer() -> bool:
	var h=b.hero
	app.hud()
	var w=app.world
	w.life.next_call=w.life.clock+60
	w.life.update(w,.1)
	b.pos=w.person_pos(85)
	h.corner.given["85"]=h.day-1
	h.encounters.seed=1
	while posmod(hash([h.encounters.seed,h.day,85]),100) not in range(15,60):h.encounters.seed+=1
	var nearby=b.pos
	b.pos=Vector2(10,10)
	for i in 36:shop.tick()
	assert(shop._giver==-1 and h.corner.offers.is_empty())
	b.pos=nearby
	var prior=b.snapshot()
	for i in 36:shop.tick()
	assert(shop._giver==85)
	var before=shop.count(1)
	shop._offer.get_child(1).pressed.emit()
	for i in 90:shop.tick()
	assert(shop._giver==-1 and shop.count(1)==before and b.parse_save(b.saved).corner.offers["85"]==h.day)
	b.restore(b.parse_save(prior))
	for i in 36:shop.tick()
	assert(shop._giver==85)
	var receive=shop._offer.get_child(0)
	receive.pressed.emit()
	receive.pressed.emit()
	assert(shop.count(1)==before+1)
	var data=b.parse_save(b.saved)
	assert(data.corner==b.hero.corner and data.corner.offers["85"]==h.day)
	b.restore(data)
	app.hud()
	for i in 90:shop.tick()
	assert(shop._giver==-1)
	return true

func _test_birthday() -> bool:
	var h=b.hero
	var kin=app.kinship
	for day in range(6,380):
		h.day=day
		b.today=b.calendar(day)
		if kin._birthday(0):break
	h.time=1080
	app.School.sync_day()
	h.corner.stock[5]=2
	var before=b.Feelings.points(85)
	kin._show(kin.GIFT)
	button("Fang chews").pressed.emit()
	kin._commit(kin.GIFT,10)
	assert(shop.count(5)==1 and b.Feelings.points(85)<before)
	var row=kin._last(kin.GIFT)
	assert(row[3]==10 and kin._choice(row[0],row[3],row[1])=="Fang chews")
	assert(not b.parse_save(b.saved).is_empty())
	return true

func _test_resident() -> bool:
	var h=b.hero
	b.enter(25,false,Vector2(640,465))
	var w=app.world
	w.load_area()
	app.hud()
	w.neighbors=[37] # Florist, no previous player gift.
	w.schedule.current[37].task=3
	w.life.next_call=INF
	w.life.update(w,.1)
	b.pos=w.person_pos(37)
	h.encounters.seed=1
	while posmod(hash([h.encounters.seed,h.day,37]),100)>=12:h.encounters.seed+=1
	for i in 36:shop.tick()
	assert(shop._giver==-1)
	h.feelings[b.Feelings._key(37,-1)]=[32,h.day,b.Feelings.HELP,0,0,0]
	for i in 36:shop.tick()
	assert(shop._giver==37)
	var amount=shop.count(4)
	shop._offer.get_child(0).pressed.emit()
	assert(shop.count(4)==amount+1 and b.parse_save(b.saved).corner.stock[4]==amount+1)
	return true
