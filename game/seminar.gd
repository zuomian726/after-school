extends RefCounted

# A page is rebuilt from the school day and the player's pencil marks.
# No global RNG, school clock, attendance or challenge rewards here.
const TITLES = [
	["信封里的伏笔","A letter's last line"], ["义卖找零","Bake sale change"],
	["窗台实验","Windowsill lab"], ["镇报勘误","Correct the gazette"],
	["配速接力","Pace the relay"], ["彩窗灯光","Window lights"],
	["课桌变奏","Desk variations"], ["山路测绘","Map a trail"]
]
const PLACES = [15,30,19,15,18,31,24,19]
const CLUES = [
	["翻到借书卡背面","Turn over the library card","有人用铅笔续了一句，笔迹跟我的一模一样。","Someone finished the line in pencil. It looks just like my writing."],
	["核对零钱盒","Check the till","盒底还有一枚纽扣。难怪我数了三遍都多一枚！","A button in the till! No wonder I kept counting one extra coin."],
	["掀开树下的旧木牌","Lift the garden sign","背阴面也长着苔藓。我在本子上补了湿度这一栏。","Moss on the shady side too. I added a column for moisture."],
	["查阅旧报合订本","Open the bound gazettes","有张照片印反了。看，校车上的字都是倒的。","They printed a photo backwards. Look at the letters on the bus."],
	["找跑道边的粉笔线","Find the chalk line","我把接力区又描亮了一点。明天换我来接你。","I traced our handoff line in chalk. Tomorrow I'll run the last leg."],
	["透过彩窗看广场","Look through the glass","把两块彩玻璃叠起来，我的白球鞋也染上了颜色。","Stack two panes and even my white sneakers change color."],
	["听雨棚下的回声","Listen under the shelter","末班车关门的两声，刚好能接在我们那段后面。","The last bus doors close on two notes. A perfect ending to our tune."],
	["沿湖找旧木桩","Find the old trail posts","木桩后面藏着一道缓坡。下回带爷爷也能走了。","There's a gentle slope behind the posts. Grandpa can come next time."]
]
const REPLIES = [
	["我把第一行又读了一遍。原来那时候你就想好结尾了！","I reread line one. You knew the ending all along!"],
	["三枚刚好！下次义卖你管钱，我管把饼干看住。","Three coins exactly! You handle cash. I'll guard the cookies."],
	["还好你提醒我只改一个条件，不然又要重新种了。","Good call changing just one thing. You saved us a week of replanting."],
	["我把标题里的『全镇』划掉了。证人只看见校门口。","I crossed out ‘the whole town’. Our witness only saw the gate."],
	["你留的那点力气，刚够我们肩并肩跑过终点。","You saved just enough for us to finish side by side."],
	["这个颜色先别洗掉。借我给画里的路灯添一点光。","Save that color. I need it for a streetlamp in my sketch."],
	["刚才连老师都在用鞋尖打拍子。","Even the teacher was tapping a toe."],
	["我把你的路线描在了袖口上，免得又绕远。","I traced your route on my cuff so I won't get lost again."]
]

var lang:int
var course:int
var day:int
var moves:Array
var title:String
var prompt:String
var hint:String
var miss:String
var board:String
var labels:Array = []
var valid:Array = []
var steps:int
var colors:Array = []
var melody:Array = []

func t(zh:String,en:String) -> String:
	return zh if lang == 0 else en

func _init(subject:int,date:int,locale:int,picks:Array):
	lang = locale
	course = subject
	day = date
	moves = picks
	title = TITLES[course][lang]
	steps = 3
	match course:
		0: letter()
		1: change()
		2: experiment()
		3: sources()
		4: relay()
		5: glass()
		6: variation()
		7: trail()

# Rotate the answer on each page. The distractors also change between days.
func cards(question:String,answers:Array,tip:String):
	prompt = question
	hint = tip
	miss = tip
	var offset = (day + moves.size() * 2 + day / 3) % answers.size()
	for i in answers.size():
		labels.append(answers[(i + offset) % answers.size()])
		if (i + offset) % answers.size() == 0: valid.append(i)

func letter():
	var props = t("车票/钥匙/邮票/琴谱/相片/书签","ticket/key/stamp/score/photo/bookmark").split("/")
	var actions = t("登上末班车/打开阁楼/寄出信件/弹完小调/认出旧友/翻回那页","Catch the bus/Open the attic/Mail the letter/Finish the tune/Spot a friend/Find the page").split("/")
	var slot = day % props.size()
	var when = t("清晨/午后/傍晚/深夜","dawn/noon/dusk/midnight").split("/")[day / 3 % 4]
	board = t("%s，信封里滑出一张纸，上面画着%s。","At %s, a drawing falls out of an envelope. It's a %s.") % [when,props[slot]]
	if moves.is_empty():
		prompt = t("选一个讲故事的人。下一句要沿用这个视角。","Choose the narrator. Keep that point of view in the next line.")
		labels = [t("我来讲","First person"),t("让旁观者讲","Third person")]
		valid = [0,1]
		hint = t("两种写法都行。我想听你讲。","Either works. I want to hear your version.")
		return
	var pronoun = [t("我","I"),t("她","She")][moves[0]]
	board += "   /   " + pronoun
	if moves.size() == 1:
		cards(t("让叙述人称保持不变。","Stay in the same narrative voice."),[pronoun+t("藏起纸条"," hid it"),t("你藏起纸条","You hid it"),t("他们藏起纸条","They hid it")],t("看主语。谁藏起了纸条？","Check the subject. Who hid the paper?"))
	else:
		cards(t("挑一个能呼应开头物件的结尾。","Pay off the object in the opening line."),[actions[slot],actions[(slot+2)%6],actions[(slot+4)%6]],t("想想信里的东西能派什么用场。","What could the drawing help you do?"))

func change():
	var target = 8 + day * 5 % 11
	var total = 0
	var line = PackedStringArray()
	for pick in moves:
		total += pick + 1
		line.append(str(pick+1))
	board = "%s   =   %d / %d ¢" % [" + ".join(line) if total else "…",total,target]
	prompt = t("找零 %d 分。恰好用三枚不同的代币，点选下一枚。","Give %d¢ in exactly three different tokens. Pick the next one.") % target
	for i in 8:
		labels.append("%d¢" % (i+1))
		if i in moves: continue
		var rest = target - total - i - 1
		if moves.size() == 2 and rest == 0: valid.append(i)
		if moves.size() == 1 and rest in range(1,9) and rest-1 != i and rest-1 not in moves: valid.append(i)
		if moves.is_empty():
			for j in range(1,9):
				if j != i+1 and rest-j in range(1,9) and rest-j not in [j,i+1]:
					valid.append(i)
					break
	miss = t("这枚重复，或余下的空位凑不出零钱。换个面值。","Duplicate or impossible balance. Try a different value.")
	if valid: hint = t("还差 %d 分，试试先放 %d 分。","%d¢ left. Try a %d¢ token.") % [target-total,valid[0]+1]

func experiment():
	var light = day % 2 == 0
	var factor = t("光照","light") if light else t("水量","water")
	var other = t("水量","water") if light else t("光照","light")
	var plant = t("豆苗/薄荷/豌豆/向日葵/罗勒","Beans/Mint/Peas/Sunflowers/Basil").split("/")[day % 5]
	var a = 3 + day % 7
	var b = a + (2 if day % 4 in [1,2] else -2)
	board = plant + "   /   " + factor + t("  A 少 · B 多","  A low · B high")
	if moves.is_empty():
		cards(t("研究%s对生长的影响。两盆还要怎样安排？","Test the effect of %s. How should we set up the pots?") % factor,[other+t("相同"," equal"),other+t("加倍"," doubled"),t("不同品种","Different species")],t("只改变要测试的那一项。","Only change the variable under test."))
		return
	board += t("   /   一周增高","   /   Weekly growth") + "   A %d  ·  B %d cm" % [a,b]
	if moves.size() == 1:
		cards(t("哪盆长得更多？","Which grew more?"),["A" if a>b else "B","B" if a>b else "A",t("一样","Equal")],t("比较增高的厘米数。","Compare the growth in cm."))
	else:
		cards(t("怎样检验这次结果是否稳定？","How could we check the result?"),[t("多组重复","Repeat in pairs"),t("只留高的","Keep tallest"),t("换掉土壤","Change soil")],t("再做几组条件相同的对照。","Repeat the same comparison."))

func sources():
	var year = 1902 + day * 7 % 84
	var n = 3 + day % 9
	var scene = t("停课/提早放学/推迟上课/取消校庆","Closed/Early dismissal/Late start/Fair canceled").split("/")[day%4]
	board = t("%d 年镇报 · %s   /   %d 年回忆录","%d gazette · %s   /   %d memoir") % [year,scene,year+22]
	if moves.is_empty():
		cards(t("要还原当日公告，先查哪份？","Which record would you check for that day's announcement?"),[t("当日镇报","Gazette"),t("回忆录","Memoir"),t("改编小说","Novel")],t("找当天刊出的消息。","Look for a same-day publication."))
		return
	board += t("   /   门卫日记 · %d 人到校","   /   Gate log · %d arrivals") % n
	if moves.size() == 1:
		cards(t("要核实入校人数，哪份是现场记录？","Which eyewitness source gives the arrivals?"),[t("门卫日记","Gate log"),t("公告","Notice"),t("小说","Novel")],t("谁亲眼看见了校门？","Who could see the gate?"))
	else:
		cards(t("写下两份资料能支持的说明。","Write a caption supported by the sources."),[t("至少 %d 人到校","At least %d came")%n,t("没人到校","Nobody came"),t("全镇停工","Town shut down")],t("公告说的是安排。日记记下实际到场的人。","A notice describes plans. The log records arrivals."))

func relay():
	steps = 4
	var goal = 7 + day % 4
	var slow = day / 2 % 4
	var distance = 0
	for pick in moves: distance += pick+1
	board = t("已跑 %d / %d 格   ·   第 %d 棒弯道限速 2","Distance %d / %d   ·   Leg %d bend, max 2") % [distance,goal,slow+1]
	labels = [t("慢跑 1","Jog 1"),t("稳跑 2","Stride 2"),t("冲刺 3","Sprint 3")]
	prompt = t("四棒刚好到线。相邻两棒不能都冲刺。","Finish exactly in four legs. Never sprint twice in a row.")
	for speed in range(1,4):
		if can_finish(goal-distance,moves.size(),speed,slow,not moves.is_empty() and moves.back()==2):
			valid.append(speed-1)
	miss = t("检查弯道、连冲和剩余距离。给最后一棒留出空间。","Check the bend, consecutive sprints and remaining distance.")
	if valid: hint = t("第 %d 棒可以选","For leg %d try ") % (moves.size()+1) + labels[valid[0]]

func can_finish(left:int,leg:int,speed:int,bend:int,sprinted:bool) -> bool:
	if leg>=4 or (speed==3 and (leg==bend or sprinted)): return false
	if leg==3: return left==speed
	for next in range(1,4):
		if can_finish(left-speed,leg+1,next,bend,speed==3):return true
	return false

func glass():
	steps = 4
	var target = [0,0,0]
	var got = [0,0,0]
	for i in steps: target[(day % 3 + (1 if i < 1 + (day / 3) % 3 else 0)) % 3] += 1
	for pick in moves: got[pick]+=1
	labels = [t("红光","Red"),t("绿光","Green"),t("蓝光","Blue")]
	colors = [Color("ff7974"),Color("84db8c"),Color("78baff")]
	board = t("目标 RGB  %s     /     已亮  %s","Target RGB  %s     /     Lit  %s") % [str(target),str(got)]
	prompt = t("四束光合成窗景。按红、绿、蓝的顺序读数，每点一次加一束。","Light the window with four beams. Read red, green, blue in order. Tap to add one.")
	for i in 3:
		if target[i]>got[i]:valid.append(i)
	hint = t("只补还没达到目标的颜色。","Add only colors still below target.")
	miss = t("这盏灯已经够亮了，试试另一种颜色。","That lamp is bright enough. Try another color.")

func variation():
	steps = 4 + day % 2
	labels = ["Do","Mi","Sol","La"]
	var tune = []
	var notes = PackedStringArray()
	for i in steps:
		var note = (day + i * (1 + day/4%3) + i*(i-1)/2 + day/7*i)%4
		tune.append(note)
		notes.append(labels[note])
	board = "    ·    ".join(notes)
	melody = tune.duplicate()
	if day%3==0:
		prompt = t("倒着弹，从最右边开始。","Play backwards, starting on the right.")
		tune.reverse()
	elif day%3==1:
		prompt = t("前两拍移到末尾，再从左到右弹。","Move the first two beats to the end, then play left to right.")
		tune = tune.slice(2)+tune.slice(0,2)
	else:
		prompt = t("每个音向右移一键。La 回到 Do。","Shift each note one key right. Wrap La to Do.")
		for i in steps:tune[i]=(tune[i]+1)%4
	if moves.size()<steps:
		valid=[tune[moves.size()]]
		hint=t("下一拍是 ","Next beat is ")+labels[valid[0]]
	miss=t("这一拍不太合，前面的音还在。","That beat sounded off. Your earlier notes are safe.")

func trail():
	steps = 5
	var east = 1 + day%4
	var x = moves.count(0)
	var y = moves.size()-x
	var cliff = Vector2i(1+day/4%east,0) if day%2==0 else Vector2i(0,1+day/4%(steps-east))
	board = t("脚下 (%d,%d)   /   终点 (%d,%d)   /   陡崖 (%d,%d)","Here (%d,%d)   /   Goal (%d,%d)   /   Cliff (%d,%d)") % [x,y,east,steps-east,cliff.x,cliff.y]
	labels = [t("向东 →","East →"),t("向北 ↑","North ↑")]
	prompt = t("走五步避开陡崖。东增加第一个数，北增加第二个数。","Avoid the cliff in five steps. East adds to the first number, north to the second.")
	if x<east and Vector2i(x+1,y)!=cliff:valid.append(0)
	if y<steps-east and Vector2i(x,y+1)!=cliff:valid.append(1)
	hint = t("先偏离陡崖所在的轴，再补足另一个方向。","Step off the cliff's axis first, then make up the other coordinate.")
	miss = t("那里是陡崖，或已经超出终点坐标。","That step hits the cliff or overshoots the goal.")

# Reflect the route the player actually took, including alternate solutions.
func reflection() -> String:
	match course:
		0:
			return t("用「我」读出来，就像你真的收到过那封信。","Hearing ‘I’ made it sound like that letter was really yours.") if moves[0]==0 else t("你写「她」的时候，我好像从窗外看见了她。","When you wrote ‘she’, I could see her through the window.")
		1:
			return t("最后这枚 %d 分的我来放，正好凑齐 %d 分！","I'll drop in the last %d¢. That's exactly %d¢!") % [moves.back()+1,8+day*5%11]
		2:
			return t("A 盆多长了 2 厘米。再做一次，看看还会不会这样。","A grew 2 cm more. Let's repeat this and see.") if day%4 in [0,3] else t("B 盆多长了 2 厘米。下周我也带两盆来。","B grew 2 cm more. Next week I'll bring two pots too.")
		4:
			return t("你把冲刺留给了最后一棒。我在终点接住你啦！","You saved a sprint for the finish. I caught you at the line!") if moves.back()==2 else t("最后一棒不用冲了，我们能一起过线！","No sprint on the last leg. We can cross together!")
		7:
			return t("先朝东走就绕过去了！我还以为要爬上去呢。","East first and we're clear! I thought we'd have to climb.") if moves[0]==0 else t("往北绕的那一段，刚好能看见湖。","You can see the lake on that northern detour.")
	return REPLIES[course][lang]
