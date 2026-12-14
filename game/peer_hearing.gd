extends RefCounted
const School=preload("res://game/school.gd")
const Attitude=preload("res://game/disposition.gd")

# Both statements describe the same incident. No menu opens until the player asks.
const TESTIMONY=[
	[["我先叫了外号，没想让他当真。","I used a nickname. I didn’t mean for it to stick."],["我叫停了三次。旁边的人都听到了。","I asked them to stop three times. People heard me."]],
	[["我在等朋友，没想堵住路。","I was waiting for a friend. I wasn’t blocking the way on purpose."],["我往哪儿走，路就堵到哪儿。","Every time I moved, they got in my way."]],
	[["是我先发火的。我愿意道歉。","I lost my temper first. I’ll apologize."],["我推了回去。那一下是我不对。","I shoved back. That part was on me."]],
	[["我只让对方把扔掉的书捡起来。","I only asked them to pick up the book they dropped."],["我以为又有人在挖苦我。没听完就推了人。","I thought I was being mocked again. I shoved before I listened."]]
]
var peers:Array
var voters:Array=[]
var count=0
var incident:int
var outcome:String
var short_result:String

func hear(a:int,b:int):
	peers=[a,b]
	voters.clear()
	count=0
	var pool=School.roster(School.group(b))
	for id in peers:pool.erase(id)
	pool.shuffle()
	incident=randi_range(0,1) if a in Attitude.TROUBLE else randi_range(1,3)
	for judge in pool.slice(0,5):
		var familiar=clampi(Book.Feelings.points(judge,a)-Book.Feelings.points(judge,b),-24,24)
		var score=[-25,-15,0,25][incident]+familiar+randi_range(-18,18)
		var vote=a if score>0 else b
		if vote==a:count+=1
		voters.append([judge,vote])
	var winner=a if count>=3 else b
	var owes=b if winner==a else a
	short_result="%s  %d ∶ %d  %s"%[Book.person(a),count,5-count,Book.person(b)]
	outcome=Book.pick("里德老师请%s先向%s道歉。","Coach Reed asks %s to apologize to %s first.")%[Book.person(owes),Book.person(winner)]
	for i in peers:
		Book.remember(i,"%d/%d  "%[Book.today.month,Book.today.num]+Book.pick("评理时我说「%s」","At the hearing I said “%s” ")%Book.word(TESTIMONY[incident][int(i==b)])+short_result+"  "+outcome)

func listen(app):
	var body=app.panel(Book.pick("里德老师  ·  让我听听两边怎么说","Coach Reed  ·  Both sides"),app.hud,960,573)
	for i in 2:
		var row=app.town.row(body,15)
		app.photo(row,app.hearts_view._portrait(peers[i],true),Vector2(93,93))
		var copy=app.column(row)
		app.text(copy,Book.person(peers[i]),22,app.RED)
		app.text(copy,Book.word(TESTIMONY[incident][i]),21,app.INK,true)
	var ballot=app.town.row(body,20)
	for vote in voters:
		var tile=app.column(ballot)
		var label=Book.person(vote[0])+"  →  "+Book.person(vote[1])
		var mark=app.text(tile,label,17,app.TEAL if vote[1]==peers[0] else app.RED,true)
		mark.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	app.text(body,short_result,25,app.TEAL)
	app.text(body,outcome,21,app.INK,true)
