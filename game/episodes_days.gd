extends RefCounted

const Stories = preload("res://game/episodes_stories.gd")
const COUNT = 25
const ORIGINAL = 10

static func _old_id(day:int, date:Dictionary) -> int:
	return (day + date.grade * 3 + date.season * 2) % ORIGINAL

# 每轮 25 个游戏日每人出现一次。用轮末的学年和季节统一排整轮，
# 避免跨开学日或换季时中途跳号。首轮从莉莉开始。
# 新旧存档都只存 [事件号, 选择]。第二轮起对原来的十篇按 0/1、2/3 等配对。
# 任一篇与旧日程撞号就交换这一对，让旧记录总能无歧义地重放首篇。
static func scheduled(day:int) -> int:
	if day < COUNT: return day
	var block = floori(day / float(COUNT))
	var term = Book.calendar((block + 1) * COUNT - 1)
	var shift = ((term.grade * 4 + term.season) * 6) % COUNT
	var slot = (day + shift) % COUNT
	if slot >= ORIGINAL: return slot
	var partner = slot ^ 1
	var other_day = block * COUNT + posmod(partner - shift,COUNT)
	if _old_id(day,Book.calendar(day)) == slot or _old_id(other_day,Book.calendar(other_day)) == partner:
		return partner
	return slot

# 只读本条之前最近一次实际作答。缺席的日子不推进，旧轮次没有虚构的回忆。
static func page(day:int, event:int, previous:Dictionary, choice:int = -1) -> Dictionary:
	var date = Book.calendar(day)
	var part = 0
	var echo = []
	var seen = 0
	var legacy = event < ORIGINAL and event == _old_id(day,date)
	if not previous.is_empty() and not legacy:
		var arc = Stories.ARCS[event]
		if previous.part == 0:
			echo = arc[0][previous.choice]
			part = 1 if previous.choice == 0 else 3
		else:
			echo = arc[previous.part][5 + previous.choice]
			# 本轮四篇都读完才重新轮换。即使一年只遇到一次，也不连续重讲。
			var count = arc.size() - 1
			seen = previous.seen
			if seen == (1 << count) - 1: seen = 0
			var direction = 1 if (date.grade + event + previous.choice) % 2 == 0 else -1
			for step in range(1,count + 1):
				var slot = posmod(previous.part - 1 + step * direction,count)
				if (seen & (1 << slot)) == 0:
					part = slot + 1
					break
		seen |= 1 << (part - 1)
	return {"day":day,"event":event,"part":part,"echo":echo,"choice":choice,"seen":seen}

# JSON 读回后的键顺序不作为时间依据。实时故事和手账走同一条重建路径。
static func timeline(entries:Dictionary, until:int, event:int = -1) -> Array:
	var days = []
	for key in entries:
		var day = int(key)
		if day < 0 or day > until or str(day) != key: continue
		if event < 0 or entries[key][0] == event:
			days.append(day)
	days.sort()
	var last = {}
	var pages = []
	for day in days:
		var saved = entries[str(day)]
		var id = saved[0]
		var item = page(day,id,last.get(id,{}),saved[1])
		last[id] = item
		pages.append(item)
	return pages

static func today(entries:Dictionary, day:int, event:int) -> Dictionary:
	var earlier = timeline(entries,day - 1,event)
	return page(day,event,earlier.back() if earlier else {})

static func story(original:Array, item:Dictionary) -> Array:
	if item.part == 0: return original
	var scene = Stories.ARCS[item.event][item.part]
	return original.slice(0,2) + scene.slice(0,5)
