extends Node

const Encounters=preload("res://game/encounters.gd")
const CornerShop=preload("res://game/corner_shop.gd")
const ClubBoard=preload("res://game/club_board.gd")
const Dispute=preload("res://game/dispute.gd")
const Goals=preload("res://game/goals.gd")
const Letters=preload("res://game/term_letters.gd")
const Rumors=preload("res://game/rumors.gd")
const Feelings=preload("res://game/feelings.gd")
const Daily=preload("res://game/daily.gd")
const Together=preload("res://game/together_data.gd")
const Home=preload("res://game/home.gd")
const Bonds=preload("res://game/bonds.gd")
const Voices=preload("res://game/voices.gd")
const Chapters=preload("res://game/chapters.gd")
const Visits=preload("res://game/visits.gd")
const Decor=preload("res://game/decor.gd")
const Years=preload("res://game/years.gd")
const Network=preload("res://game/network.gd")
const Places=preload("res://game/places.gd")
const Town=preload("res://game/town_life.gd")
const Festivals=preload("res://game/festivals.gd")
const Kinship=preload("res://game/kinship.gd")

const START = 1788739200
var db: Dictionary
var hero: Dictionary
var locale := 0
var area := 17
var inside := false
var pos := Vector2(635,436)
var today: Dictionary
var settings := ConfigFile.new()
var milestones := [[1,1],[2,4],[5,9],[10,15]]
var save_error := ""
var typeface:Font

func body_font() -> Font:
	if typeface==null:
		if OS.has_feature("macos"):
			var family=SystemFont.new()
			family.font_names=["PingFang SC","Hiragino Sans GB","Noto Sans CJK SC","Arial"]
			family.font_weight=650
			typeface=family
		else:
			typeface=load("res://art/NotoSansCJKsc-Medium.otf")
	return typeface

func _ready():
	Engine.max_fps = 60
	db = JSON.parse_string(FileAccess.get_file_as_string("res://data/town.json"))
	normalize(db)
	if "--demo-test" not in OS.get_cmdline_user_args():settings.load("user://settings.cfg")
	if settings.has_section_key("options","ai_dialogue"):
		settings.erase_section_key("options","ai_dialogue")
	locale = clampi(int(settings.get_value("options","locale",0)),0,1)
	reset()

func normalize(value):
	if value is Array or value is Dictionary:
		var keys=value.keys() if value is Dictionary else range(value.size())
		for key in keys:
			var item=value[key]
			if item is float and item==floor(item):value[key]=int(item)
			elif item is Array or item is Dictionary:normalize(item)

func option(key:String, value):
	settings.set_value("options",key,value)
	if "--demo-test" not in OS.get_cmdline_user_args():settings.save("user://settings.cfg")

func pick(zh:String,en:String) -> String:
	return [zh,en][locale]

func word(pair:Array) -> String:
	return pair[locale]

func place(index:int) -> String:
	if index==22:return pick("居民街","Maple Lane")
	return word(db.names[index])

func person(index:int) -> String:
	return db.people[index][locale] if index<25 else db.townsfolk[index-25]

const STARTING_CLOTHES={"garment":[0,1,2,3],"pack":[0],"shoes":[0]}
const CLOTHING_COUNTS={"garment":preload("res://game/avatar_collection.gd").COUNT,"pack":4,"shoes":4}

func valid_clothing(value:Dictionary) -> bool:
	var closet=value.get("wardrobe",STARTING_CLOTHES)
	if not closet is Dictionary or closet.size()!=STARTING_CLOTHES.size():return false
	for key in STARTING_CLOTHES:
		var owned=closet.get(key)
		if not owned is Array or owned.size()>CLOTHING_COUNTS[key]:return false
		var equipped=value.look.get(key,0)
		if not equipped is int or equipped not in owned:return false
		for id in STARTING_CLOTHES[key]:
			if id not in owned:return false
		var seen={}
		for id in owned:
			if not id is int or id<0 or id>=CLOTHING_COUNTS[key] or seen.has(id):return false
			seen[id]=true
	return true

func reset():
	hero = db.initial.duplicate(true)
	hero.version=2
	hero.gender=0
	hero.look.long=true
	hero.look.merge({"style":0,"extra":0,"eyes":0,"build":0,"garment":0,"pack":0,"shoes":0})
	hero.look.merge({"brows":0,"lashes":0,"cheeks":0,"mouth":0})
	hero.wardrobe=STARTING_CLOTHES.duplicate(true)
	hero.clues=[]
	hero.notes={}
	hero.family=[0,0,0]
	hero.pets_day=-1
	hero.welcome=false
	hero.decor=0
	hero.last_family=[-1,-1,-1]
	hero.props={}
	hero.house=Home.fresh()
	hero.trails=[0,0,0,0,0]
	hero.fish=[0,0,0,0,0,0]
	hero.orchard=-1
	hero.board=false
	hero.invitations={}
	hero.calls={}
	hero.circle=Bonds.fresh()
	hero.voices=Voices.fresh()
	hero.chapters=Chapters.fresh()
	hero.visits=Visits.fresh()
	hero.interiors=Decor.fresh()
	hero.years=Years.fresh()
	hero.network=Network.fresh()
	hero.places=Places.fresh()
	hero.town=Town.fresh()
	hero.goals=Goals.fresh()
	hero.letters=Letters.fresh()
	hero.rumors=Rumors.fresh()
	hero.encounters=Encounters.fresh()
	hero.corner=CornerShop.fresh()
	hero.club_board=ClubBoard.fresh()
	hero.dispute=Dispute.fresh()
	hero.feelings={}
	hero.peer_pairs=[]
	hero.peer_pairs.resize(25)
	hero.peer_pairs.fill(-1)
	hero.daily=Daily.fresh()
	hero.together=Together.fresh(0)
	hero.festivals=Festivals.fresh()
	hero.kinship=Kinship.fresh()
	hero.favors=db.initial.familiarity.duplicate()
	hero.field={"lessons":[-1,-1,-1,-1,-1,-1,-1,-1],"invites":[],"done":db.initial.talked.duplicate(),"total":0}
	hero.classroom=-1
	hero.agenda={"entries":{},"reflections":[],"homework":-1,"appointment":[],"tutored":-1,"kept":0,"broken":0,"last_bell":-1}
	area=17
	inside=false
	pos=Vector2(635,436)
	today=calendar(0)

# Only a new enrolment or a new cycle starts at the moving boxes.
# Loading an existing file always keeps its own day, position and friendships.
func move_in():
	hero.transfer_day=0
	hero.time=420
	hero.visited=[23]
	hero.welcome=false
	enter(23,true,Vector2(446,469))

func calendar(day:int) -> Dictionary:
	var date=Time.get_date_dict_from_unix_time(START+86400*day)
	var month=int(date.month)
	var num=int(date.day)
	var grade=4 if day>=db.graduation else int(date.year)-2026-int(month<9 or (month==9 and num<7))
	var season=(floori((month%12)/3.0)+1)%4
	var roll=(day*37+day*day*13+floori(day/3.0)*17)%101
	var weather=0 if roll<49 else 1 if roll<66 else 4 if roll<75 else 5 if season==1 else 2 if roll<94 else 3
	if month==1 and num==16: weather=5
	var event=-1
	for index in db.events.size():
		var entry=db.events[index]
		if entry[0]==month and (entry[1]==num if month!=11 else (num>=22 and num<=28 and date.weekday==4)):
			event=index
	var holiday=(month==12 and num>=22) or (month==1 and num<4) or (month==3 and num>=15 and num<22) or (month==6 and num>=8) or month in [7,8] or (month==9 and num<7) or event==4
	return {"month":month,"num":num,"grade":grade,"year":date.year,"season":season,"weather":weather,"event":event,"school":grade<4 and day%7<5 and not holiday}

func clock(minute:int) -> String:
	return "%02d:%02d"%[floori(minute/60.0),minute%60]

func dateline() -> String:
	return "%s · %s  %d/%d  %s   %s"%[word(db.grades[today.grade]),word(db.seasons[today.season]),today.month,today.num,clock(hero.time),word(db.skies[today.weather])]

func tier(index:int) -> int:
	if index in [0,6,34]: return 3
	if index<7 or index in [14,27,28]:return 2
	if index in [7,8,13,20,21,29]:return 1
	return 0

func opened(index:int) -> bool:
	if index<0 or index>34:return false
	var gate=milestones[tier(index)]
	return hero.day+1>=gate[0] and hero.visited.size()>=gate[1]

func enter(index:int,room:bool,arrival:Vector2):
	if index!=area or room!=inside:hero.circle.walk=[]
	hero.classroom=-1
	hero.house.floor=0
	area=index
	inside=room
	pos=arrival
	if not hero.visited.has(index):hero.visited.append(index)

func rest(target:int):
	if target>hero.day:
		Daily.settle(hero.time,1440)
		Together.sync()
		Letters.sync()
		Goals.sync()
		hero.daily=Daily.fresh()
	Bonds.update_clock(mini(target,db.graduation) if hero.day<db.graduation else target,420)
	if target!=hero.day:hero.calls.clear()
	hero.day=mini(target,db.graduation) if hero.day<db.graduation else target
	today=calendar(hero.day)
	hero.time=420
	hero.energy=100
	Together.sync()
	Letters.sync()
	Goals.sync()
	hero.mood=mini(100,hero.mood+12)
	enter(23,true,Vector2(636,565))

func advance(minutes:float):
	var before=hero.time
	hero.time=minf(1439.0,hero.time+minutes)
	if int(before)!=int(hero.time) and hero.time>=900:Daily.settle(before,hero.time)
	if before<900 and hero.time>=900:Letters.sync()
	if before<Together.CLOSE and hero.time>=Together.CLOSE:Together.sync()
	if hero.circle.walk or hero.circle.meeting:Bonds.update_clock(hero.day,hero.time)

func path(slot:int) -> String:
	if "--demo-test" in OS.get_cmdline_user_args():return "user://qa_maplewood_%d.json"%slot
	return "user://maplewood_%d.json"%slot

func snapshot() -> String:
	if hero.daily.ready and hero.daily.day!=hero.day:hero.daily=Daily.fresh()
	Together.sync()
	Letters.sync()
	Goals.sync()
	hero.area=area
	hero.inside=inside
	# The regular room coordinates stay valid for earlier save readers.
	hero.px=clampf(pos.x,0,1280)
	hero.py=clampf(pos.y,0,720)
	if not inside and (pos.x!=hero.px or pos.y!=hero.py):
		hero.avenue=[pos.x-hero.px,pos.y-hero.py]
	else:hero.erase("avenue")
	return JSON.stringify(hero)

func save(slot:int=0,dest:String="") -> bool:
	if dest=="":dest=path(slot)
	var temp=dest+".tmp"
	var file=FileAccess.open(temp,FileAccess.WRITE)
	if not file:return false
	file.store_string(snapshot())
	file.flush()
	var result=file.get_error()
	file.close()
	if result!=OK:return false
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(dest))==OK

func read_save(source:String) -> Dictionary:
	if not FileAccess.file_exists(source):return {}
	var file=FileAccess.open(source,FileAccess.READ)
	if not file or file.get_length()>6000000:return {}
	return parse_save(file.get_as_text())

func parse_save(raw:String) -> Dictionary:
	if raw.length()>6000000:return {}
	var parser=JSON.new()
	if parser.parse(raw)!=OK:return {}
	var value=parser.data
	normalize(value)
	if not value is Dictionary or value.get("version") not in [1,2]:return {}
	if not value.get("name") is String or not value.get("look") is Dictionary:return {}
	if not valid_clothing(value):return {}
	if value.name.length()>14 or value.name.strip_edges().is_empty():return {}
	for flag in ["friendOnly","guideHidden","welcome","inside"]:
		if value.has(flag) and not value[flag] is bool:return {}
	for flag in ["long","glasses"]:
		if value.look.has(flag) and not value.look[flag] is bool:return {}
	for key in ["day","club","gifts","missed","matches","wins","pets_day","last_bell","work","study","tradition","alumniDay","lesson","dateDay","decor"]:
		if value.has(key) and not value[key] is int:return {}
	if value.get("gender",0) not in [0,1,2] or value.get("pet",0) not in [0,1]:return {}
	if value.get("future",-1) not in range(-1,db.pathways.size()):return {}
	if value.get("ride",0) not in [0,1,2]:return {}
	if not value.get("memory","") is String:return {}
	var limits={"hair":6,"coat":5,"skin":4,"style":3,"extra":3,"eyes":5,"build":2,
		"brows":3,"lashes":3,"cheeks":4,"mouth":3}
	for key in limits:
		var choice=value.look.get(key,0)
		if not choice is int or choice<0 or choice>limits[key]:return {}
	for key in ["day","time","x","y","energy","money","study","club","mood"]:
		if typeof(value.get(key)) not in [TYPE_FLOAT,TYPE_INT]:return {}
		if not is_finite(value[key]):return {}
	if value.day<0 or value.day>100000 or value.time<0 or value.time>1440:return {}
	if value.club< -1 or value.club>4:return {}
	if value.get("group",0) not in [0,1,2,3,4] or value.get("guide",0) not in [0,1,2,3]:return {}
	if value.get("partner",-1) not in range(-1,25):return {}
	if value.get("controlSize",1) not in [0,1,2]:return {}
	if value.has("house") and not Home.valid(value.house):return {}
	if value.has("circle") and not Bonds.validate(value.circle):return {}
	if value.has("voices") and not Voices.valid(value.voices):return {}
	if value.has("chapters") and not Chapters.valid(value.chapters):return {}
	if value.has("visits") and not Visits.valid(value.visits):return {}
	if value.has("interiors") and not Decor.valid(value.interiors):return {}
	if value.has("years") and not Years.valid(value.years):return {}
	if value.has("network") and not Network.valid(value.network):return {}
	if value.has("places") and not Places.valid(value.places):return {}
	if value.has("town") and not Town.valid(value.town):return {}
	if value.has("festivals") and not Festivals.valid(value.festivals):return {}
	if value.has("kinship") and not Kinship.valid(value.kinship):return {}
	if value.has("board") and not value.board is bool:return {}
	if value.has("favors"):
		if not value.favors is Array or value.favors.size()!=60:return {}
		for step in value.favors:
			if step not in [0,1,2]:return {}
	if value.has("field"):
		var field=value.field
		if not field is Dictionary or not field.get("total") is int:return {}
		for key in ["lessons","invites","done"]:
			if not field.get(key) is Array:return {}
			for number in field[key]:
				if not number is int or key=="invites" and number not in range(25):return {}
		if field.lessons.size()!=8 or field.done.size()!=25 or field.invites.size()>25:return {}
	if not value.get("invitations",{}) is Dictionary:return {}
	if not value.get("calls",{}) is Dictionary:return {}
	for key in value.get("calls",{}):
		var entry=value.calls[key]
		if not key.is_valid_int() or int(key) not in range(85):return {}
		if not entry is Array or entry.size()!=3 or not entry[0] is int or entry[1] not in range(35):return {}
		if not entry[2] is String or not preload("res://game/greetings.gd").TOPICS.has(entry[2]):return {}
		if (int(key)>=25)!=(entry[2] in ["local","news"]):return {}
		if entry[2] in ["won","lost"] and int(key) not in range(1,16):return {}
	for key in value.get("invitations",{}):
		if not key.is_valid_int() or int(key) not in range(88) or not value.invitations[key] is int:return {}
	if value.has("orchard") and not value.orchard is int:return {}
	for key in ["trails","fish"]:
		if not value.has(key):continue
		if not value[key] is Array or value[key].size()!=(5 if key=="trails" else 6):return {}
		for count in value[key]:
			if not count is int or count<0 or key=="trails" and count>3:return {}
	if value.get("classroom",-1) not in range(-1,5):return {}
	if value.has("agenda"):
		var agenda=value.agenda
		if not agenda is Dictionary or not agenda.get("entries") is Dictionary or not agenda.get("reflections") is Array:return {}
		for day in agenda.entries:
			var entry=agenda.entries[day]
			if not day.is_valid_int() or not entry is Array or entry.size()!=2 or entry[0] not in range(25) or entry[1] not in range(2):return {}
		if not agenda.get("appointment") is Array or agenda.appointment.size() not in [0,3]:return {}
		if agenda.appointment.size() and (not agenda.appointment[0] is int or agenda.appointment[1] not in range(8) or agenda.appointment[2] not in range(6)):return {}
		for key in ["homework","tutored","kept","broken","last_bell"]:
			if not agenda.get(key) is int:return {}
	if value.has("school"):
		var record=value.school
		if not record is Dictionary:return {}
		if record.has("arcade") or record.has("arcade_day"):
			for k in ["arcade","arcade_day"]:
				if not record.get(k) is Array or record[k].size()!=8:return {}
				for n in record[k]:
					if not n is int or n<(-1 if k=="arcade_day" else 0) or n>(100000 if k=="arcade_day" else 10):return {}
		if record.has("bonus_log"):
			if not record.bonus_log is Dictionary or record.bonus_log.size()>16:return {}
			for n in record.bonus_log.values():
				if not n is int or n not in range(11):return {}
		if not record.get("marked") is Array or record.marked.size() not in [2,6]:return {}
		var slots=record.marked.size()
		if value.has("agenda") and value.agenda.appointment.size() and value.agenda.appointment[2]>=slots:return {}
		if not record.get("grades") is Dictionary or not record.get("checks") is Array:return {}
		for check in record.checks:
			if check not in range(slots):return {}
		for mark in record.marked:
			if mark not in [-1,0,1,2]:return {}
		for key in ["subjects","participation","misses","recovered"]:
			if record.has(key):
				if not record[key] is Array or record[key].size()!=8:return {}
				for count in record[key]:
					if not count is int or count<0:return {}
		if not record.get("reports",{}) is Dictionary:return {}
		for code in record.grades:
			if not code is String or str(int(code))!=code or int(code) not in range(16) or record.grades[code] not in range(101):return {}
		if not record.get("retakes",{}) is Dictionary:return {}
		for code in record.get("retakes",{}):
			if not record.grades.has(code) or int(code)%2!=1 or record.grades[code]!=60 or record.retakes[code] not in range(60):return {}
		for code in record.get("reports",{}):
			if not record.grades.has(code) or not record.reports[code] is Array or record.reports[code].size()!=8:return {}
			for marks in record.reports[code]:
				if not marks is Array or marks.size()!=5:return {}
				for amount in marks:
					if not amount is int:return {}
		for key in ["pending","date","term","periods","effort","advice","meetings"]:
			if not record.get(key) is int:return {}
		if record.pending not in range(-1,slots) or record.get("pending_course",0) not in range(8):return {}
		if slots==6:preload("res://game/school.gd").migrate_six(value)
	for key in db.initial:
		var base=db.initial[key]
		if not value.has(key):continue
		if base is Array:
			if not value[key] is Array:return {}
			if key!="visited" and base.size() and base.size()!=value[key].size():return {}
			for item in value[key]:
				if base.size() and base[0] is String:
					if not item is String or item.length()>2400:return {}
				elif base.size() and base[0] is bool:
					if not item is bool:return {}
				elif typeof(item) not in [TYPE_FLOAT,TYPE_INT] or item!=int(item):return {}
	for key in ["found","visited"]:
		for index in value.get(key,[]):
			if index<0 or index>34:return {}
	for key in ["clues","family","last_family"]:
		if value.has(key) and not value[key] is Array:return {}
	for key in ["family","last_family"]:
		if value.has(key) and value[key].size()!=3:return {}
		for score in value.get(key,[]):
			if not score is int:return {}
	for who in value.get("clues",[]):
		if who not in range(25):return {}
	for stage in value.get("chapter",[]):
		if stage not in range(7):return {}
	if value.get("coupleStep",0) not in range(6) or not value.get("datingSince",-1) is int:return {}
	for tactic in value.get("tactic",[]):
		if tactic not in range(3):return {}
	for key in ["drills","specialty","teamChoice","position","league","medals"]:
		for rank in value.get(key,[]):
			if rank<0 or rank>(3 if key in ["position","league","medals"] else 2):return {}
	for slot in value.get("medals",[]).size():
		if value.medals[slot]>value.get("league",db.initial.league)[slot]:return {}
	for key in ["props","notes"]:
		if value.has(key) and not value[key] is Dictionary:return {}
	for key in value.get("props",{}):
		if not value.props[key] is int:return {}
	for key in value.get("notes",{}):
		var entries=value.notes[key]
		if not entries is Array:return {}
		for entry in entries:
			if not entry is String:return {}
	if value.has("encounters") and not Encounters.valid(value.encounters,value.get("day")):return {}
	if value.has("corner") and not CornerShop.valid(value.corner):return {}
	if value.has("club_board") and not ClubBoard.valid(value.club_board):return {}
	if value.has("dispute") and not Dispute.valid(value.dispute):return {}
	if value.has("goals") and not Goals.valid(value.goals):return {}
	if value.has("letters") and not Letters.valid(value.letters):return {}
	if value.has("rumors") and not Rumors.valid(value.rumors):return {}
	if value.has("feelings") and not Feelings.valid(value.feelings,value.get("day")):return {}
	if value.has("peer_pairs") and not Feelings.pairs_valid(value.peer_pairs,value.get("partner",-1)):return {}
	if value.has("daily") and not Daily.valid(value.daily,value.get("day")):return {}
	if value.has("together") and not Together.valid(value.together,value.get("day")):return {}
	if value.has("transfer_day") and (not value.transfer_day is int or value.transfer_day!=0):return {}
	if value.has("avenue"):
		var span=value.avenue
		if value.get("inside",false) or not span is Array or span.size()!=2:return {}
		for offset in span:
			if typeof(offset) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(offset) or absf(offset)>1080:return {}
		if absf(span[0])>640 or span[1]<-360 or (span[1]<0 and value.get("py")!=0):return {}
		if (span[0]<0 and value.get("px")!=0) or (span[0]>0 and value.get("px")!=1280) or (span[1]>0 and value.get("py")!=720):return {}
	if value.version==2:
		if value.get("area",-1) not in range(35):return {}
		for key in ["px","py"]:
			var coordinate=value.get(key,0)
			if typeof(coordinate) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(coordinate):return {}
			if coordinate<0 or coordinate>(1280 if key=="px" else 720):return {}
	return value

func restore(value:Dictionary):
	reset()
	var defaults=hero.look
	# Early saves without a length used the original short cut. Keep legacy gender 2 intact.
	defaults.long=db.initial.look.get("long",false)
	hero.merge(value,true)
	if not value.has("encounters"):
		# Reloading a legacy save must not reroll the day's opportunity.
		hero.encounters.seed=1+posmod(hash([hero.get("name",""),hero.get("pet",0),int(hero.day)]),2147483645)
	hero.look.merge(defaults)
	hero.day=int(hero.day)
	if not value.has("feelings"):Feelings.migrate()
	if not value.has("together"):hero.together=Together.fresh(hero.day)
	Together.sync()
	for key in hero:
		if hero[key] is Array:
			for index in hero[key].size():
				if hero[key][index] is float:hero[key][index]=int(hero[key][index])
	if value.version==1:
		area=clampi(floori(value.x/1024)+7*floori(value.y/576),0,34)
		pos=Vector2(640,410)
	else:
		area=int(value.area)
		inside=value.get("inside",false)
		pos=Vector2(value.get("px",640),value.get("py",434))
		if value.has("avenue"):pos+=Vector2(value.avenue[0],value.avenue[1])
	hero.version=2
	today=calendar(hero.day)
	Bonds.update_clock(hero.day,hero.time)

func remember(index:int,detail:String):
	var key=str(index)
	var list=hero.notes.get(key,[])
	if detail not in list:list.append(detail)
	if list.size()>18:list.pop_front()
	hero.notes[key]=list

func atlas(sheet:Texture2D,column:int,row:int,columns:int,rows:int,trim:int=0) -> AtlasTexture:
	var tex=AtlasTexture.new()
	tex.atlas=sheet
	var span=sheet.get_size()/Vector2(columns,rows)
	tex.region=Rect2((Vector2(column,row)*span).round(),span.floor()).grow(-trim)
	tex.filter_clip=true
	return tex
