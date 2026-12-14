extends RefCounted

# 每小节第一位是和弦级数，余下每格一个八分音符。1 是主音，8 是高八度，
# 9 A B C 继续上行，点留白。6 格是复拍子，8 格是四拍子。
# 伴奏谱中的数字指向和弦声部；x 是双音。旋律、低音、和声和鼓各自发声。
const SCALE := "123456789ABC"
const STEPS := [0, 2, 4, 5, 7, 9, 11, 12, 14, 16, 17, 19]
# 根音、三音、五音、色彩音。属和弦的七音向下解决到主和弦的三音。
const CHORD := [
	[], [0,4,7,14], [2,5,9,12], [4,7,11,14], [5,9,12,16],
	[7,11,14,17], [9,12,16,19]
]
enum { GATE, CAMPUS, TEAM, LAKE, TOWN, HOME, RECORD, CLASS, WOODS, COAST, FAIR, LIBRARY, ARCADE, RIDDLE, NIGHT, RAIN, CINEMA, PLAZA, RUSH, REUNION }
const SONGS := [
	{ # 旧车票 / The Ticket Stub
		"bpm":112, "key":0, "swing":0.04, "lead":&"square", "reply":&"chime8", "comp":&"plink",
		"a":["13..568.9","6A.8..56.","46.5.3.2.","51..27..5","13..568.9","3A.C.A9..","4.8654.32","52...5..."],
		"b":["6.35.68.A","3.79.A.9.","486.5..34","189..5...","2.46.89.A","4B.A.86..","52..345.7","18....5.."],
		"turn":["2.46.8.9A","4B.86..54","5.25.7.95","18....5.."],
		"hands":["..1.2.3.",".12..13."], "kit":"k.h.s.kh"
	},
	{ # 先去十七号柜 / Seventeen
		"bpm":119, "key":2, "swing":0.10, "lead":&"duty", "reply":&"square", "comp":&"arp8",
		"a":["15.35.6.8","4.6.5.43.","23.2.46..","55...23..","15.35.6.8","6.A.986.5","46.438..6","55..2..3."],
		"b":["4.68.6.54","39..7.53.","6A.9.86..","19.8..5..","2.24.689.","4A.8.654.","5.23.5.79","18....3.."],
		"turn":["6.35.6.8A","4B.A86..4","2.46.8.64","55..7..9."],
		"hands":[".12..1.3","..x..23."], "kit":"k.hhsk.h"
	},
	{ # 木地板上的快攻 / Fast Break
		"bpm":153, "key":-2, "swing":0.0, "lead":&"hero8", "reply":&"square", "comp":&"plink",
		"a":["66.8.6.35","4.68..6.5","18.35.8.9","5.795..35","66.8.6.A9","48.6..435","2.4.629.8","57..5..35"],
		"b":["19.8..589","3A.9.7..5","46.8.6.A.","5.9.758..","6A.8.6.35","4.68..A8.","5.97.5.23","18..5.3.."],
		"turn":["2.4.6.829","48.64..68","5.975..23","18..5..35"],
		"hands":[".x..1.x.",".12x..1."], "kit":"khshkksh"
	},
	{ # 折船的水纹 / Paper Wake
		"bpm":111, "key":-3, "swing":0.0, "lead":&"reed8", "reply":&"chime8", "comp":&"echo8",
		"a":["18..653","42..4.6","68.9A..","59....5","28..642","46.585.","53.2.75","11....."],
		"b":["6.35A.9","38..753","4.468.A","1C..9..","2B.A968","4.65.43","52..579","18....."],
		"turn":["2.469.8","46.5.43","5.25.79","18....5"],
		"hands":[".12.31",".1.2.3"], "kit":"k..h.."
	},
	{ # 刚出炉 / Warm From the Oven
		"bpm":123, "key":-5, "swing":0.17, "lead":&"duty", "reply":&"chime8", "comp":&"plink",
		"a":["13.56..35","4.6.8.6..","3.597.53.","66..35...","2.42.4.68","5.9.7.5.2","13.56.8..","58..7..5."],
		"b":["46..8.A.8","39.57..53","6.6.8.A..","1C..A9...","2.68.9.BA","48.64..3.","5.25.7.95","18..5..3."],
		"turn":["6A..86.35","4.68.A.86","2.46..8.9","57..5..23"],
		"hands":["..x..1.x",".13...x."], "kit":"k.hsk.hs"
	},
	{ # 留着一盏灯 / Porch Light
		"bpm":86, "key":-1, "swing":0.05, "lead":&"reed8", "reply":&"square", "comp":&"echo8",
		"a":["13...5.3.","42..16...","68...6.5.","53.2....1","24...6.4.","4.35.68..","57..52...","11......."],
		"b":["68..9A..8","37.5...3.","46..8.65.","13.....5.","2.24.6.8.","46..5.43.","52...5.7.","18......."],
		"turn":["6.35.6..8","4A...8.65","2.46.4.2.","55.....7."],
		"hands":["..1..2..",".12...3."], "kit":"........"
	},
	{ # B 面，星期日 / Sunday, Side B
		"bpm":103, "key":-4, "swing":0.22, "lead":&"square", "reply":&"duty", "comp":&"plink",
		"a":["4.36.8..6","3.59.7.53","2.46..24.","5.7.5..32","13..58.9.","6A..65.3.","2.46.8.6.","59..75..."],
		"b":["3.59A.97.","68.6..53.","4.36.8.A.","19..85...","2.4.6.9B.","5.A.975.2","1.35..698","18......."],
		"turn":["2.46.8.BA","5.97.5.32","13..5.8.9","1A..8..53"],
		"hands":["..x.3..1",".12..x.3"], "kit":"k.hsk.sh"
	},
	{ # 课本边缘的小人 / Margins
		"bpm":100, "key":0, "swing":0.07, "lead":&"chime8", "reply":&"reed8", "comp":&"plink",
		"a":["13.2.3..5","46..54...","2.24.6.4.","55....2..","13.2.3..5","68..96...","4.64.3.1.","52......."],
		"b":["48.6..4.5","37.5..3..","6.68.A.98","15....3..","2.24..689","48..6..54","53.2..57.","18......."],
		"turn":["68..6.53.","46..54.3.","2.42.6.8.","55.....2."],
		"hands":[".1..2...","..2..1.3"], "kit":"k...h..."
	},
	{ # 林间邮路 / Pine Post
		"bpm":141, "key":-2, "swing":0.0, "lead":&"duty", "reply":&"reed8", "comp":&"arp8",
		"a":["46.5468","15..3..","24.6246","55..2.3","46.5468","6A..865","2.426.8","57..5.."],
		"b":["18..9.A","3C.97.5","6A.8653","48..6..","2.24.68","46.5431","52.579.","18....."],
		"turn":["2.246.8","4B..A86","5.25.79","18..5.."],
		"hands":[".12.1.",".1.2.3"], "kit":"k.hsh."
	},
	{ # 灯塔守夜人 / The Keeper
		"bpm":90, "key":-4, "swing":0.0, "lead":&"reed8", "reply":&"chime8", "comp":&"plink",
		"a":["66...3.5.","48..96...","1.58.9.A.","57....5..","2.46.9.8.","46..54...","55.2..7..","18......."],
		"b":["49.A..86.","38.7...5.","68..A..C.","19....5..","2B..96.4.","48..65.3.","52...5.79","18......."],
		"turn":["4.68.A..8","37...9.75","2.46.9..8","57....5.."],
		"hands":["..2.1..3",".12..3.."], "kit":"k...h..."
	},
	{ # 最后一枚代币 / One More Token
		"bpm":140, "key":1, "swing":0.03, "lead":&"square", "reply":&"hero8", "comp":&"arp8",
		"a":["18.58.965","36.57..35","46.48.6.5","52...5.79","1A.8.5985","68.6..53.","2.426.8.6","57..95..."],
		"b":["4.46.8.A8","3.35.7.97","6A.86.53.","18..95...","2.24.6.98","4.46.8.A8","59.75.23.","18...3.5."],
		"turn":["6.68.A.CA","48.64.856","2.426.8.9","5.75..2.3"],
		"hands":[".12.31.2","..x.31.x"], "kit":"khshkksh"
	},
	{ # 借书卡 / Due Back
		"bpm":93, "key":-2, "swing":0.0, "lead":&"chime8", "reply":&"reed8", "comp":&"echo8",
		"a":["15..3.2","41..6..","22.46..","55.....","13.58..","69..6.3","44..3.1","52....."],
		"b":["6A..9.8","37.5...","48..6.4","13..2.3","26.48..","46..5.3","52..5.7","18....."],
		"turn":["4.68.65","23.246.","55..7.9","18....."],
		"hands":["..1.2.",".2..3."], "kit":"......"
	},
	{ # 硬币弹起 / Coin Flip
		"bpm":148, "key":-2, "swing":0, "lead":&"hero8", "reply":&"duty", "comp":&"arp8",
		"a":["18.535.89","4A.86.543","62.3568.A","579.57..5","183.5859A","4B.A86.54","243.268.9","57.95.72."],
		"b":["66.868.9A","3C.A97.5.","4.68A8.64","18.9653..","2.4689.AB","48.64.3.2","5.5797.52","18...535."],
		"turn":["46.8A.8.6","39.75.3.5","2B.A96.42","57.952.75"],
		"hands":[".12.31.2",".x.1.2.x"], "kit":"khshkksh"
	},
	{ # 木屑旋风 / Sawdust Shuffle
		"bpm":128, "key":1, "swing":0.12, "lead":&"duty", "reply":&"square", "comp":&"plink",
		"a":["13.58.3.2","4.46.8.6.","25.42.46.","5.57.9..2","13.58.9.A","6.8.65..3","4.46.53.2","55..27.5."],
		"b":["28.69.8.6","5.79.5.2.","1A.95.89.","6.86.35.6","4B.A86.4.","39.75.3..","2.42.46.8","57..52.7."],
		"turn":["69.A8..65","45.64.2.4","2.689.6.4","57.5.2..5"],
		"hands":["..x..1.2",".12..x.."], "kit":"k.hsk.hh"
	},
	{ # 路灯接力 / Street Lamps
		"bpm":84, "key":-4, "swing":0.08, "lead":&"reed8", "reply":&"chime8", "comp":&"echo8",
		"a":["63...68.9","4A.86...4","1.53.25..","55...7..5","68.9A.8..","4.6..4.32","25...4.2.","5.7..5..."],
		"b":["4B..A8..6","3.9..753.","2.46..8.9","1A...5...","4.8.65..4","3.57.93..","28..69.8.","57...2.5."],
		"turn":["46.5..4.2","1.3..58..","25..42.4.","5.7..9..5"],
		"hands":["..1...3.",".2...1.."], "kit":"....h..."
	},
	{ # 伞沿滴答 / Rain on Tin
		"bpm":107, "key":-2, "swing":0.02, "lead":&"chime8", "reply":&"reed8", "comp":&"plink",
		"a":["68.6.35","46..4.3","23.42..","5.57.9.","6A.8.96","4.65.4.","38.7.53","66....."],
		"b":["28.9.64","5.7.59.","1A.9.85","6.8A.C.","4B.A.86","3.57.93","2.64.2.","57....5"],
		"turn":["63..5.8","46.54..","24.26.8","5.9.75."],
		"hands":[".1.23.",".2..1."], "kit":"k..h.."
	},
	{ # 散场字幕 / Credits
		"bpm":96, "key":-1, "swing":0.0, "lead":&"square", "reply":&"reed8", "comp":&"echo8",
		"a":["6A..86..5","4.6..8.43","1.5.8..93","57...5...","68.9A..C.","4B..A86..","2.46..8.9","57.5..2.."],
		"b":["1C.A9..85","3.79..A.9","48..6..54","1.5.3.2..","4.68.6.54","3.57.9A..","2B..A.86.","59.7..5.."],
		"turn":["23.4..62.","5.57..9.7","68.6.53..","55...2.7."],
		"hands":["..x.2...",".1..32.."], "kit":"k...s..."
	},
	{ # 电车转角 / Half Fare
		"bpm":126, "key":-3, "swing":0.16, "lead":&"duty", "reply":&"square", "comp":&"plink",
		"a":["45.6..8.6","39.7.53..","2.42.68..","5.795..32","13.5.8..9","6A.8.56..","246..42.6","57...52.7"],
		"b":["18..5.389","4B.A.86..","3.5..79.A","68.6.3.5.","4.6..A86.","14835..6.","29.864.2.","57..9.7.."],
		"turn":["6.35A.98.","3.75..359","48.65..46","59.7.52.."],
		"hands":[".12..x.1","..x.3..2"], "kit":"k.hs.hsh"
	},
	{ # 最后十秒 / Final Ten
		"bpm":164, "key":0, "swing":0.0, "lead":&"hero8", "reply":&"duty", "comp":&"arp8",
		"a":["66.6.8356","48.6.48.A","13.5.8598","57.9.75.3","66.6835.A","4B.A868.6","25.424689","575.79..5"],
		"b":["18.985.AC","39.A.9753","46.86.5.4","5.579.75.","6A.C.A986","4.68AB.A8","2.46.89.B","579.5.7.5"],
		"turn":["46.8A.6.4","3.57.953.","2.4689.AB","597.5.235"],
		"hands":[".1.2.13.",".x.23.x1"], "kit":"khshkhsh"
	},
	{ # 窗台八音盒 / Starsill
		"bpm":98, "key":2, "swing":0.04, "lead":&"chime8", "reply":&"square", "comp":&"plink",
		"a":["13..5.8","4A.68..","39.75.3","66....5","2.468.9","4B.A68.","57..5.2","18....."],
		"b":["48.6.45","19..8.3","2.468.6","55.7.9.","68.AC.A","4B.86.4","59.7.52","13..5.8"],
		"turn":["23.4.68","48.6.5.","2.42.46","57.9..5"],
		"hands":[".1.2.3","..1.2."], "kit":"...h.."
	},
]

# 每首独立的四小节插段，第二次出现改为另一种脉冲音色接句。
const MIDDLE:=[
	["48..A.86.","3.57.9..A","2B..A8.64","5.9..75.."],
	["23.46.89.","5.79..57.","18.A9.853","66.8..6.."],
	["4.68.6AB.","58.97.5.9","6A.8A.C.A","3.97.53.."],
	["13.2358","48.6.46","29..8.6","57.5..."],
	["4.46.8.65","2.46..89A","5.97.52.7","18.3.5..."],
	["4.6...8.6","3.5.3...2","2.4..2.46","57...5..."],
	["2.46.8.A.","59..7.59.","18.5..8.3","6.6..5.3."],
	["24..6..4.","5.2..57..","13...5.8.","4.6..4..."],
	["6A.89.A","4B..86.","2.46.89","59.752."],
	["4.65..4.6","3.57.A..9","2.86..4.2","55...9.7."],
	["24.68.9AB","5.9.75.79","18..35.68","6A.8.63.."],
	["2.4..68","5.7..95","18..53.","46....."],
	["6A.6.8.9A","3C.A979.A","4B.A86.48","57.5.79.5"],
	["4.68.6.54","3.57.9.75","2.46.8.64","55..2..7."],
	["1.3..5.8.","4.6..5.4.","2.42..4..","57...9..."],
	["13.5.8.","49..86.","2.42.46","55..7.."],
	["4.68..A.B","3C..A.9.7","28.6..4..","55..27..5"],
	["4.6.8A..8","3.9.75.3.","2.46..8.9","5.97..52."],
	["18.3.58.9","5.79.752.","66.8A.CA8","4B.8.64.6"],
	["46.5.43","13.58..","29..86.","57..5.2"],
]

const HOT:=[TEAM,FAIR,ARCADE,RUSH]
const LIGHT:=[LAKE,HOME,COAST,LIBRARY,NIGHT,RAIN,CINEMA,REUNION]
const ARP:=[0,1,2,1,3,2,1,2]

static func route(theme:int,area:int,evening:bool,wet:=false,indoors:=false) -> int:
	# 外层沿用原场景编号，特殊天气只替换户外曲，室内和剧情选曲优先。
	if theme==TOWN and area==33:return ARCADE
	if theme==TOWN and area==26:return CINEMA
	if theme in [CAMPUS,HOME]:
		if area==15:return LIBRARY
		if area==14:return TEAM
		if area==22:return REUNION
		if area==23:return HOME
		if area==27:return FAIR
		if area in [0,5,6]:return COAST
		if wet and not indoors:return RAIN
		if evening:return NIGHT
		if area in [1,2,3,4,7,8,21,28]:return WOODS
		if area in [24,31]:return PLAZA
		# 傍晚进校园后跨过清晨，恢复日间曲。
		if area==17:return CAMPUS
	if theme==LAKE and area in [20,34]:return COAST
	if theme==TOWN and not indoors:
		if wet:return RAIN
		if evening:return NIGHT
		if area==25:return PLAZA
	return theme

static func interval(song:int,beat:int) -> float:
	var score:Dictionary=SONGS[song]
	var swing:float=score.swing if beat%2==0 else -score.swing
	return 30.0*(1.0+swing)/score.bpm

static func meter(song:int) -> int:
	return SONGS[song].kit.length()

static func _bass(root:int) -> int:
	return posmod(root+6,12)-6

# 8 × 8 小节。首段、变奏、主副声部对答、插段、减法间奏、重建、副歌、尾奏。
static func phrase(song:int,bar:int) -> String:
	var s:Dictionary=SONGS[song]
	var line:=bar%8
	match (bar>>3)%8:
		1:return s.a[line] if line<4 else s.turn[line-4]
		2,6:return s.b[line]
		3:return MIDDLE[song][line] if line<4 else s.turn[line-4]
		4:return s.b[line] if line<4 else s.a[line]
		5:return MIDDLE[song][line] if line<4 else s.b[line]
		_:return s.a[line]

# 第一层沿用八分音符 API，第二层只处理切分、短琶音和过门。
static func play(song:int,beat:int,alumni:bool,festive:bool,emit:Callable,offbeat:=false,heat:=0):
	var s:Dictionary=SONGS[song]
	var width:=meter(song)
	var step:=beat%width
	var half:=width>>1
	var bar:=floori(float(beat)/width)%64
	var line:=bar%8
	var part:=bar>>3
	var notes:=phrase(song,bar)
	var end:=bar==63
	var drop:=part==4 and line<4
	var hot:=song in HOT
	var soft:=song in LIGHT
	var drive:=hot or song in [RECORD,TOWN,RIDDLE,PLAZA]
	var full:=part in [2,5,6] or festive or heat>=4
	var key:int=s.key
	var resolve:=6 if song in [NIGHT,RAIN,RUSH,CINEMA] else 1
	var chord:Array=CHORD[resolve if end else int(notes[0])]
	var accent:=step%half==0
	var gain:=(-1.7 if soft else -.5 if not hot else 0.0)+(-2.0 if drop else 0.0)
	var run_up:=line%4==3 and step>=width-2 and not end
	if offbeat:
		if end or drop:return
		if run_up and (hot or full and not soft):
			if step==width-1:
				var upcoming:=phrase(song,(bar+1)%64)
				var following:Array=CHORD[int(upcoming[0])]
				emit.call(&"pick8",_bass(key+following[0]-1),-23.0+gain)
				emit.call(&"tom8",1 if line==7 else 5,-24.0+gain)
			else:
				emit.call(&"snare8",2,-28.0+gain)
		elif (hot and (step%2==0 or full)) or (full and not soft and step%2==1):
			var index:int=ARP[(step+part+line)%8]
			emit.call(&"arp8",key+chord[index]-(12 if index>1 else 0),-26.0+gain)
		elif soft and full and step==width-2 and line%2==0:
			emit.call(&"chime8",key+chord[2],-30.0)
		if hot and not run_up and step%2==1 and (full or heat>=2):
			emit.call(&"hat8",line%3,-32.0)
		return

	var voice:StringName=s.reply if part in [2,4,5] else s.lead
	if alumni and song in [CAMPUS,CLASS] and part%2==0:voice=&"reed8"
	if drop:voice=&"chime8" if not soft else &"reed8"
	var degree:=SCALE.find(notes[step+1])
	if end:degree=(5 if resolve==6 else 7) if step==0 else -1
	if degree>=0:
		var pitch:int=key+STEPS[degree]
		# 高八度收 2–3 dB，减少长时间戴耳机时高音区的突出感。
		var top:float=maxf(0.0,pitch-10)*.23
		emit.call(voice,pitch,(-16.4 if accent else -18.1)+gain-top)
		if full and accent and degree>=2 and not end:
			emit.call(&"echo8",key+STEPS[degree-2],-25.5+gain)
	elif not end and step==width-2 and line%2==1 and part in [1,3,5,7]:
		emit.call(&"chime8" if soft else &"duty",key+chord[2],-24.8+gain)
	elif drop and step==half:
		emit.call(&"echo8",key+chord[2],-24.5+gain)

	# 根音与五度交替，快歌加八度反拍。低音采样的基准比旋律低一个八度。
	if step==0:
		emit.call(&"triangle",_bass(key+chord[0]),-16.8+gain)
	elif step==half and not end and (not soft or line%2==0):
		emit.call(&"pick8" if drive else &"triangle",_bass(key+chord[2]),-19.3+gain)
	elif hot and not drop and not end and step in [2,6]:
		emit.call(&"pick8",_bass(key+chord[0])+12,-21.5)
	if not end:
		var hand:String=s.hands[(part+line+int(festive))%2][step]
		if hand=="x":
			emit.call(s.comp,key+chord[1]-12,-25.7+gain)
			emit.call(s.comp,key+chord[2]-12,-26.2+gain)
		elif hand!="." and (not drop or step%2==1):
			emit.call(s.comp,key+chord[int(hand)]-12,-23.5+gain)
		if full and not hot and step==0 and line%2==0:
			emit.call(&"reed8",key+chord[1]-12,-27.5+gain)
	elif step==half:
		emit.call(&"chime8",key+chord[2],-22+gain)

	if end or drop:return
	if soft and not full and part!=1:return
	var drum:String=s.kit[step]
	if hot and step==width-1 and line%4==3:drum="t"
	if not soft and full and drum=="." and step%2!=0:drum="h"
	if part==7 and line==6 and step>=half:drum="t" if drive else "."
	match drum:
		"k":emit.call(&"kick8",0,(-17.8 if drive else -22.5)+gain)
		"s":emit.call(&"snare8",line%2,(-21.0 if drive else -25.0)+gain)
		"t":emit.call(&"tom8",4-(step%4)*2,-21.3+gain)
		"h":
			var open:=step==width-1 and line%2==1
			emit.call(&"open8" if open else &"hat8",step%3-1,(-28.8 if drive else -32.4)+gain)
