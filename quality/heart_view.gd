extends SceneTree

var app
var book
var view
var returned:=0

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("run")

func back():
	returned+=1
	app.title()

func key(code:int):
	for down in [true,false]:
		var event:=InputEventKey.new()
		event.keycode=code
		event.pressed=down
		root.push_input(event,true)

func click(button:Button):
	var p:=button.get_global_rect().get_center()
	var move:=InputEventMouseMotion.new()
	move.position=p
	root.push_input(move,true)
	for down in [true,false]:
		var event:=InputEventMouseButton.new()
		event.position=p
		event.button_index=MOUSE_BUTTON_LEFT
		event.pressed=down
		root.push_input(event,true)

func check_card(tag:String,a:int,b:int):
	var card=view.details.get_node(tag)
	assert(card.get_meta("from_id")==a and card.get_meta("to_id")==b)
	assert(card.find_child("Hearts",true,false).amount==book.Feelings.value(a,b))
	assert(card.find_child("Reason",true,false).text==book.Feelings.reason(a,b))
	assert(card.find_child("Status",true,false).text==book.Feelings.status(a,b))
	var label=card.find_child("Partner",true,false)
	assert(label.visible==(a<25 and not book.hero.friendOnly))
	var partner:int=book.Feelings.partner(a)
	if partner>=-1:assert(label.text.contains(book.Feelings.label(partner)))

func layout():
	for i in 5:await process_frame
	for b in view.body.find_children("*","Button",true,false):
		if not b.is_visible_in_tree():continue
		var rect:Rect2=b.get_global_rect()
		assert(rect.position.x>=0 and rect.end.x<=1281 and rect.end.y<=721,str(b.name,rect))
	for l in view.details.find_children("*","Label",true,false):
		if l.is_visible_in_tree():assert(l.size.y>=l.get_minimum_size().y)

func run():
	book=root.get_node("Book")
	book.typeface=load("res://art/NotoSansCJKsc-Medium.otf")
	book.reset()
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.School.sync_day()
	view=app.hearts_view
	var h=book.hero
	h.friendOnly=false
	h.partner=0
	h.peer_pairs[1]=5
	h.peer_pairs[5]=1
	for row in [[1,-1,-50],[-1,1,20],[1,5,80],[5,1,100],[1,85,-100],[0,-1,80]]:
		h.feelings[book.Feelings._key(row[0],row[1])]=[row[2],h.day,3 if row[2]<0 else 2,0,0,0]
	for lang in 2:
		book.locale=lang
		h.name="WWWWWWWWWWWWWW" if lang else book.Feelings.label(1)
		var snapshot=h.duplicate(true)
		var stack=app.panel("Test",back,700,350)
		var link=view.link(stack,1,back)
		assert(link is Button and not link.disabled)
		link.pressed.emit()
		await create_timer(.28).timeout
		await layout()
		assert(view.visible_ids.size()==88 and not view.visible_ids.has(1))
		check_card("Outgoing",1,-1)
		check_card("Incoming",-1,1)
		assert(view.tiles[0].get_meta("status")==book.pick("敌人","Enemies"))
		assert(view.tiles[0].get_meta("value")==-5)
		click(view.tiles[5])
		await process_frame
		check_card("Outgoing",1,5)
		check_card("Incoming",5,1)
		assert(view.tiles[5].get_meta("status")==book.pick("恋人","Dating"))
		key(KEY_F2)
		await process_frame
		check_card("Outgoing",5,1)
		view.swap_key.pressed.emit()
		key(KEY_PAGEDOWN)
		await process_frame
		assert(view.page==1)
		for i in 6:view.following.pressed.emit()
		assert(view.following.disabled and view.tiles[3].get_meta("person")==87)
		view.tabs[3].pressed.emit()
		assert(view.visible_ids==[85,86,87])
		view.tiles[0].pressed.emit()
		check_card("Incoming",85,1)
		view.tabs[2].pressed.emit()
		assert(view.visible_ids.size()==60)
		view.tiles[0].pressed.emit()
		check_card("Incoming",25,1)
		view.tabs[0].pressed.emit()
		view.sort_key.pressed.emit()
		for i in range(1,88):
			assert(book.Feelings.value(1,view.visible_ids[i-1])>=book.Feelings.value(1,view.visible_ids[i]))
		view.search.text="___"
		view.search.text_changed.emit(view.search.text)
		assert(view.no_results.visible and view.following.disabled)
		view.search.text=book.Feelings.label(0)
		view.search.text_changed.emit(view.search.text)
		view.search.text_submitted.emit(view.search.text)
		check_card("Incoming",0,1)
		await layout()
		view.swap_key.pressed.emit()
		view.me.pressed.emit()
		check_card("Outgoing",0,-1)
		await layout()
		assert(snapshot==h)
		for button in app.ui.find_children("*","Button",true,false):
			if button.text==book.pick("返回","Back"):
				button.pressed.emit()
				break
		assert(returned==lang+1)
	h.friendOnly=true
	view.open(-1,back)
	check_card("Outgoing",-1,0)
	check_card("Incoming",0,-1)
	app.title()
	root.get_node("Music").silence()
	await create_timer(.45).timeout
	print("HEART VIEW PASS")
	quit()
