extends RefCounted

const Home = preload("res://game/home.gd")
# Role order follows db.jobs. A florist checks a list, a drummer keeps
# time, a runner stretches and the photographer stops to frame a view.
const ROUTINES = [
	[7,5,1,6],[7,2,5,6],[0,1,7,0],[6,7,2,11],[7,9,5,1],[7,11,6,1],
	[3,9,3,2],[1,5,2,0],[10,9,4,10],[9,2,3,5],[5,1,5,7],[7,10,1,2]
]
const HOME_ACTS = [[6,5,0,3],[7,1,6,11],[11,3,5,9]]
const HOME_FOCUS = [[12,13,14,15],[11,18,10,12],[12,15,16,14]]
const REST = [1.12,1.04,1.32,.94,1.02,.92,.87,1.16,.74,.93,1.23,.89]

static func photographer(index:int) -> bool:
	return index==17 or (index>=25 and index<85 and (index-25)%12==10)

static func activity(index:int,task:int,step:int,seed:int,default_act:int) -> int:
	if index>=85: return HOME_ACTS[index-85][step]
	if task==1:return [7,5,2,5][(step+floori(index/4.0))%4]
	if task==7 and photographer(index):return [5,1,9,5][step]
	if task==7 and index==23:return [1,2,7,5][step]
	if task==2: return [1,0,1,7][(step+seed)%4]
	if task==14: return [0,0,1,0][(step+seed)%4]
	if index>=25 and task in [0,5,6,7,10]:
		return ROUTINES[(index-25)%12][(step+seed)%4]
	return default_act

static func dwell(index:int,act:int) -> float:
	if index>=85:return [1.22,.98,.78][index-85]
	if index>=25:return REST[(index-25)%12]*(.96+floori((index-25)/12.0)*.02)
	if act in [0,1,5,7]:return 1.10+float(index%5)*.035
	if act in [4,9,10]:return .75+float(index%4)*.04
	return .91+float(index%7)*.03

# A small dead zone prevents flipping sides when two people are nearly
# coincident. On diagonal boundaries prefer the axis already in use.
static func direction(offset:Vector2,previous:int) -> int:
	if offset.length_squared()<64:return previous
	var dx = absf(offset.x)
	var dy = absf(offset.y)
	var horizontal = dx>dy if absf(dx-dy)>maxf(dx,dy)*.13 else previous>=2
	if horizontal:return 2 if offset.x>0 else 3
	return 0 if offset.y>0 else 1

# Only a current, reciprocal appointment counts as a conversation. Never
# turn toward somebody just because their sprite crosses a neighbour's.
static func partner(schedule,index:int) -> int:
	if index>=85 or schedule.current[index].task not in [3,5,7,10,11,13]:return -1
	var entry = schedule._stops[index][schedule._cursors[index]]
	var other = entry[5]
	if other<0 or other>=85 or other==index:return -1
	var back = schedule._stops[other][schedule._cursors[other]]
	if back[5]!=index or back[0]!=entry[0]:return -1
	if schedule.current[other].task!=entry[2] or schedule.current[index].task!=entry[2]:return -1
	return other

# Sample the nearby group once when settling. A greeting can face the
# next row, but only a real conversation tracks a particular person.
static func _company(world,index:int,pos:Vector2,previous:int) -> int:
	var nearest:=260.0
	var face:=-1
	for other in world.neighbors:
		if other==index:continue
		var peer=world.life.actors.get(other)
		if not peer or peer.walk or peer.task==12:continue
		var offset:Vector2=peer.pos-pos
		if absf(offset.y)>125 or offset.length_squared()<48*48:continue
		var side:=direction(offset,previous)
		if side==1:continue
		var distance:=offset.length()+absf(offset.y)*.5
		if distance<nearest:
			face=side
			nearest=distance
	return face

static func _indoors(world,index:int,actor,act:int,initial:bool) -> int:
	var pos:Vector2=actor.pos
	var previous:int=actor.gait.facing
	# At the door some errands are already in progress. Start with the
	# actual heading, before the first movement delta reaches the gait.
	if initial and actor.get("until",0)<0 and actor.has("spot") and actor.task in [5,6,7,10]:
		var heading:Vector2=actor.spot-pos
		if heading.length_squared()>=64:return direction(heading,previous)
	# Consecutive IDs also start on consecutive activity steps. Stagger
	# their habits independently so neighbours do not all turn as a row.
	var phase:int=(floori(index/4.0)+actor.step+Book.hero.day)%4
	# Only use a short, already scheduled pause to check a fixture.
	# Leave the duration and the next walking target entirely to Life.
	var pause:float=actor.get("until",-1.0)-world.life.clock
	if act==7 and phase%2==0 and Book.hero.classroom<0 and pause>=1.25 and pause<=3.2:
		# Only someone close enough to compare their list with a nearby
		# fixture looks up. A hand-held book or snack needs no wall target.
		var reach:=310.0
		var fixture:=-1
		for mark in world.objects:
			var offset:Vector2=mark-pos
			if absf(offset.x)>145 or offset.y>=0:continue
			if offset.length()<reach:
				reach=offset.length()
				fixture=direction(offset,previous)
		if fixture>=0:return fixture
	if act==2 or actor.task in [3,11,13]:
		var company:=_company(world,index,pos,previous)
		if company>=0:return company
	# Hold a book/cup out in front or at one side. At the end of an
	# aisle turn back into the room instead of facing a blank side wall.
	var holding:=act in [0,1,6,7,11]
	if phase==0 or (holding and phase==2):return 0
	if pos.x<250:return 2
	if pos.x>1030:return 3
	if not initial and previous>=2 and act in [3,5,9,10]:return -1
	var right:=pos.x<640
	if phase==3 and pos.x>410 and pos.x<870:right=not right
	return 2 if right else 3

# Evaluate only on arrival or a change of activity. No RNG and no player
# position in the ambient choice. -1 means keep the last walking direction.
static func focus(world,index:int,actor,act:int,initial:bool) -> int:
	var pos:Vector2 = actor.pos
	var task:int = actor.task
	var previous:int = actor.gait.facing
	var variation:int = index*7+actor.step+Book.hero.day
	if index>=85:
		# One personal stop at home exposes the mug, recipe or paper boat.
		if actor.step==[0,1,2][index-85]:return 0
		var mark = Home.MARKS[HOME_FOCUS[index-85][actor.step]]
		return direction(mark-pos,previous)
	if task==2 and Book.hero.classroom>=0:return 1
	if task==9:return 1
	if task==12 or actor.following:
		if not initial:return -1
		if actor.following:return world.direction
		var next:int = world.schedule.current[index].next
		var delta = Vector2(next%7-Book.area%7,next/7-Book.area/7)
		return direction(delta*100,2 if index%2 else 3)
	if Book.hero.classroom<0:
		if task==1 and (act==7 or (act==5 and actor.step==0)):return 0
		if task in [5,6,7,10] and photographer(index) and act==5:return 0
		if task==7 and index==23 and act==1:return 0
		if task==15 and act==1:return 0
		if task==16 and act==3 and (index==19 or (index>=25 and (index-25)%12==6)):return 0
		if task==6 and index>=25 and (index-25)%12 in [0,1,3,5] and act==7:return 0
	if task==4 or (act==4 and (not Book.inside or Book.area==18)):
		return direction(Vector2(640,435)-pos,previous)
	if task==1:
		return 2 if pos.x<640 else 3
	if Book.inside:return _indoors(world,index,actor,act,initial)
	if task in [7,12] or act in [3,9,10]:
		if not initial:return -1
		return 2 if variation%2 else 3
	if Book.area in [3,5,6,12,13,19,20,34] and act in [0,1,5,6]:
		return direction(Vector2(620,210)-pos,previous)
	if Book.area==17 and world.objects.size() and act in [0,1,7]:
		return direction(world.objects[0]-pos,previous)
	return direction(Vector2(640,455)-pos,previous)
