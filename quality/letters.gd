extends SceneTree

var book
var app
var view
var letters
var returned:=0

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("run")

func back():
	returned+=1
	app.title()

func stamp(day:int,minute:float):
	book.hero.day=day
	book.hero.time=minute
	book.today=book.calendar(day)

func contains_note(bundle:Dictionary,fragment:String) -> bool:
	for note in bundle.notes:
		if fragment in note[1] or fragment in note[2]:return true
	return false

func layout():
	for i in 4:await process_frame
	assert(view.stack.size.x<=view.stack.get_parent().size.x+1)
	assert(view.stack.size.y<=view.stack.get_parent().size.y+1,str(view.stack.size))
	for button in view.stack.find_children("*","Button",true,false):
		var rect:Rect2=button.get_global_rect()
		assert(rect.position.x>=0 and rect.end.x<=1281 and rect.end.y<=721,str(button.name,rect))
	assert(view.stack.find_children("*","TextureRect",true,false).is_empty())
	var messages=view.papers.find_children("Message","Label",true,false)
	assert(messages.size()==5)
	for i in 5:
		var note=book.hero.letters.terms[view.term].notes[view.page*5+i]
		assert(messages[i].text==note[book.locale+1])
		assert(messages[i].get_line_count()<=2,messages[i].text)

func key(code:int):
	for down in [true,false]:
		var event:=InputEventKey.new()
		event.keycode=code
		event.pressed=down
		root.push_input(event,true)

func run():
	book=root.get_node("Book")
	book.typeface=load("res://art/NotoSansCJKsc-Medium.otf")
	book.reset()
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.School.sync_day()
	letters=load("res://game/term_letters.gd")
	view=app.letters
	var h=book.hero
	h.erase("letters")
	assert(not view.has_new() and letters.valid(h.letters))
	view.open(back)
	await process_frame
	assert(view.tabs.size()==8 and view.tabs[0].disabled)
	for i in 8:
		var day:int=letters.DEADLINES[i]
		var d=book.calendar(day)
		assert([d.month,d.num]==([12,15] if i%2==0 else [5,24]))
		assert(d.grade==floori(i/2.0))
		stamp(day,899.9)
		letters.sync()
		assert(h.letters.terms.size()==i)
		stamp(day,900)
		letters.sync()
		letters.sync()
		assert(h.letters.terms.size()==i+1 and letters.valid(h.letters))
	h.letters=letters.fresh()
	stamp(99,890)
	h.circle.log=[[40,2,3,19],[44,4,3,19],[47,4,4,19],[220,9,3,19]]
	h.together.album=[[3,2,0,3],[4,0,0,3],[6,0,1,2],[8,0,2,4],[9,2,2,2]]
	h.agenda.entries={"0":[0,0],"4":[4,0],"15":[15,1]}
	h.field.done[6]=29
	h.feelings[book.Feelings._key(2,-1)]=[-100,99,8,0,0,0]
	h.feelings[book.Feelings._key(4,-1)]=[100,99,14,0,0,0]
	letters.sync()
	assert(not view.has_new())
	stamp(99,960)
	letters.sync()
	var first=h.letters.terms[0]
	assert(view.has_new() and not first.read)
	assert(contains_note(first,"失约了") and contains_note(first,"终于谈开"))
	assert(contains_note(first,"第十个球") and contains_note(first,"观鸟窗"))
	assert(contains_note(first,"没用上的箭头") and contains_note(first,"拍鸟"))
	for story in 3:
		for choice in 6:
			var versions=[]
			for who in letters.Together.GROUPS[story]:
				var line=letters.Lines.story_line(who,story,choice)
				assert(line.size()==2 and not versions.has(line))
				versions.append(line)
	assert(contains_note(first,"补录") and contains_note(first,"after-school"))
	assert(contains_note(first,letters.Days.Stories.ARCS[4][0][0][0]))
	var scores=[]
	for note in first.notes:scores.append(note[0])
	assert(-10 in scores and 10 in scores)
	var snapshot=first.notes.duplicate(true)
	h.feelings[book.Feelings._key(2,-1)]=[90,300,1,0,0,0]
	h.together.album.clear()
	h.agenda.entries.clear()
	stamp(1370,420)
	letters.sync()
	assert(h.letters.terms.size()==8 and first.notes==snapshot)
	assert(not contains_note(h.letters.terms[1],"第十个球"))
	assert(contains_note(h.letters.terms[1],"失约了"))
	assert(not contains_note(h.letters.terms[1],"找词") and contains_note(h.letters.terms[2],"找词"))
	var copy=JSON.parse_string(JSON.stringify(h.letters))
	book.normalize(copy)
	assert(letters.valid(copy) and copy==h.letters)
	assert(not letters.valid(null) and not letters.valid({"terms":[{}]}))
	for field in ["day","read","notes"]:
		var bad=copy.duplicate(true)
		bad.terms[2][field]=null
		assert(not letters.valid(bad))
	for invalid in [[11,"文字","Text"],[-11,"文字","Text"],[0,"","Text"],[0,"文字",""]]:
		var bad=copy.duplicate(true)
		bad.terms[0].notes[0]=invalid
		assert(not letters.valid(bad))
	h.letters=copy
	for lang in 2:
		book.locale=lang
		view.open(back)
		await create_timer(.22).timeout
		assert(view.term==7 and not view.tabs[7].disabled)
		key(KEY_PAGEDOWN)
		await process_frame
		assert(view.page==1)
		for i in 8:
			view.tabs[i].pressed.emit()
			assert(view.term==i and view.page==0 and view.previous.disabled)
			for j in 5:
				view.pages[j].pressed.emit()
				await layout()
			assert(view.following.disabled)
		assert(not view.has_new() and h.letters.terms[0].notes==snapshot)
		app.back_action.call()
		assert(returned==lang+1)
	# Exercise the real clock hooks and save parser without opening a save file.
	book.reset()
	app.School.sync_day()
	stamp(99,898)
	book.advance(1)
	assert(book.hero.letters.terms.is_empty())
	book.advance(6)
	assert(book.hero.letters.terms.size()==1)
	var notes=book.hero.letters.terms[0].notes.duplicate(true)
	book.rest(630)
	assert(book.hero.letters.terms.size()==4 and notes==book.hero.letters.terms[0].notes)
	var parsed=book.parse_save(book.snapshot())
	assert(not parsed.is_empty() and parsed.letters==book.hero.letters)
	book.restore(parsed)
	letters.sync()
	assert(book.hero.letters.terms.size()==4 and notes==book.hero.letters.terms[0].notes)
	parsed=parsed.duplicate(true)
	parsed.letters.terms[0].notes[0][0]=99
	assert(book.parse_save(JSON.stringify(parsed)).is_empty())
	root.get_node("Music").silence()
	await create_timer(.45).timeout
	print("LETTERS PASS")
	quit()
