extends SceneTree

const Seminar = preload("res://game/seminar.gd")
var app
var book
var school
var solutions = 0

func _initialize():
	if "--demo-test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	call_deferred("run")

func inspect_page(course:int,day:int,moves:Array):
	var task = Seminar.new(course,day,0,moves)
	var english = Seminar.new(course,day,1,moves)
	assert(task.valid==english.valid and task.steps==english.steps)
	if moves.size()==task.steps:
		assert(task.reflection() and english.reflection())
		solutions+=1
		return
	assert(task.valid and task.hint and english.hint and task.prompt and english.prompt)
	for pick in task.valid:
		assert(pick in range(task.labels.size()) and pick in range(english.labels.size()))
		inspect_page(course,day,moves+[pick])

func tap(label:String):
	for button in app.ui.find_children("*","Button",true,false):
		if button.text==label and not button.disabled:
			button.pressed.emit()
			return button
	assert(false,"Missing "+label)

func prepare(course:int,locale:int,level:int=2):
	book.reset()
	book.locale=locale
	book.hero.welcome=true
	for day in 14:
		if not book.calendar(day).school: continue
		for group in 5:
			if school.subject(day,group,0)!=course: continue
			book.hero.day=day
			book.today=book.calendar(day)
			book.hero.group=group
			book.hero.time=school.STARTS[0]
			school.sync_day()
			school.attend(0,level)
			assert(book.hero.school.marked==[level,0] and book.hero.time==school.ENDS[0])
			return
	assert(false)

func progress():
	var h=book.hero
	# JSON 将整分钟读回为 int，时钟推进时使用 float。统一数值类型再比对完整精度。
	return [h.study,h.energy,float(h.time),h.school.periods,h.school.effort,h.school.advice,h.field.lessons.duplicate(),h.school.marked.duplicate()]

func run():
	book=root.get_node("Book")
	book.typeface=load("res://art/NotoSansCJKsc-Medium.otf")
	school=load("res://game/school.gd")
	for course in 8:
		for day in 56:
			inspect_page(course,day,[])
			var a=Seminar.new(course,day,0,[])
			var b=Seminar.new(course,day+1,0,[])
			assert(a.board!=b.board or a.prompt!=b.prompt)
	print("seminar paths ",solutions)
	book.reset()
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	app.playing=true
	for locale in 2:
		for course in 8:
			prepare(course,locale)
			var day=book.hero.day
			var clean=[]
			var original=school.projected()
			app.lesson_scene(course,0)
			for step in Seminar.new(course,day,locale,[]).steps:
				var exercise=Seminar.new(course,day,locale,clean)
				var hit=exercise.valid.front()
				tap(["自己作答","Write an answer"][locale])
				var field=app.ui.find_child("Message",true,false)
				assert(field and field.is_visible_in_tree())
				field.text="xyz_unknown"
				field.text_submitted.emit(field.text)
				assert(field.is_inside_tree())
				assert(app._answer_index(exercise.labels[hit],exercise.labels)==hit)
				field.text="#%d"%(hit+1) if step%2 else exercise.labels[hit]
				field.text_submitted.emit(field.text)
				clean.append(hit)
				assert(app._seminar_record(course).moves==clean)
			assert(school.bonus()==2 and school.projected()==mini(100,original+2))
			assert(school.credit(course,true)==0)
			for extra in 8:school.credit(extra,true)
			assert(school.bonus()==10 and school.projected()<=100)
			prepare(course,locale)
			var before=progress()
			assert(app._seminar_record(course).is_empty())
			app.lesson_scene(course,0)
			if course==0:
				tap(["课堂挑战","Challenge"][locale])
				assert(app.puzzle.kind==course and app.puzzle.who==-1)
				app.lesson_scene(course,0)
			await process_frame
			tap(["问同桌","Ask partner"][locale])
			var moves=[]
			var task=Seminar.new(course,day,locale,moves)
			for i in task.labels.size():
				if i not in task.valid:
					tap(task.labels[i])
					assert(app._seminar_record(course).missed)
					break
			var old=tap(task.labels[task.valid[0]])
			old.pressed.emit()
			assert(app._seminar_record(course).moves.size()==1)
			tap(["撤回一步","Undo"][locale])
			while moves.size()<task.steps:
				task=Seminar.new(course,day,locale,moves)
				var pick=task.valid.back()
				tap(task.labels[pick])
				moves.append(pick)
				if moves.size()==1:
					var save=book.read_save(book.path(0))
					assert(save.field.seminar[str(course)].moves==moves)
					book.restore(save)
					app.seminar_notes()
					tap(book.word(school.COURSES[course])+"   ·   "+task.title+"   ·   1 / %d"%task.steps)
			assert(progress()==before,str([course,locale,before,progress()]))
			assert(school.bonus()==1)
			app.lesson_scene(course,0)
			assert(app._seminar_record(course).moves==moves)
			assert(progress()==before)
			book.hero.time=905
			book.area=Seminar.PLACES[course]
			app.seminar_notes()
			tap(Seminar.CLUES[course][locale])
			assert(app._seminar_record(course).found)
			assert(book.read_save(book.path(0)).field.seminar[str(course)].found)
			prepare(course,locale,1)
			before=progress()
			app.lesson_recap(course,0)
			assert(app._seminar_record(course).is_empty() and progress()==before)
			book.hero.field.seminar={str(course):{"day":day,"moves":[-1],"found":false,"help":false,"missed":false}}
			assert(app._seminar_record(course).is_empty())
			for button in app.ui.find_children("*","Button",true,false):
				assert(button.text!=["问同桌","Ask partner"][locale])
			await process_frame
	await create_timer(.35).timeout
	root.get_node("Music").silence()
	app.playing=false
	app.queue_free()
	await create_timer(.25).timeout
	await process_frame
	print("SEMINAR PASS 8 subjects x 2 languages")
	quit()
