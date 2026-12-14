extends RefCounted

# The logical sheet still selects music, seasonal effects and walkable zones.
# Only the visible region and the adjoining room need resident textures.
const DISTRICTS = [
	[23,30,25,12], [18,26,24,31],
	[0,1,3,4,5,6,7,8,9], [10,11,13,14,15,16,19,20,21],
	[22,27,28,29,32,33,34,2,17]
]
const ROOMS = [8,8,9,7,7,8,6,14,7,5,5,5,6,6,4,2,4,0,4,14,6,9,1,1,0,13,11,12,14,15,3,14,10,12,6]
var warm:Dictionary = {}
var pending:Dictionary = {}
var queued:Array[String]=[]

static func exterior(area:int) -> Array:
	if area==17:return ["campus",0,1]
	for group in DISTRICTS.size():
		var slot:int=DISTRICTS[group].find(area)
		if slot>=0:return ["district_%d"%group,slot,2 if group<2 else 3]
	return []

static func interior(area:int,level:int=1,section:int=-1) -> Array:
	if area==23:return ["family_life" if level else "loft_life",0,1]
	if section>=0:return ["classroom",0,1]
	var room:int=ROOMS[area]
	return ["interior_%d"%floori(room/4.0),room%4,2]

static func rect(asset:Array,span:Vector2) -> Rect2:
	var n:int=asset[2]
	var slot:int=asset[1]
	if n==1:return Rect2(Vector2.ZERO,span)
	var cell=span/n
	var origin=(cell*Vector2(slot%n,floori(float(slot)/n))).round()
	return Rect2(origin,cell.floor()).grow(-4)

func _keep(key:String,texture:Texture2D):
	if not texture:return
	warm.erase(key)
	warm[key]=texture
	if warm.size()>3:warm.erase(warm.keys()[0])

func _preload(key:String):
	if key in warm or key in pending or pending.size()>=2:return
	# Web exports are single-threaded. Let the active frame finish before
	# loading one neighbour per idle turn on that platform.
	if OS.has_feature("web"):
		if key not in queued and queued.size()<2:queued.append(key)
		return
	if ResourceLoader.load_threaded_request("res://art/"+key+".png","Texture2D")==OK:
		pending[key]=true

func finish():
	# Consume every accepted threaded request, including exits from a menu.
	for key in pending:
		ResourceLoader.load_threaded_get("res://art/"+key+".png")
	pending.clear()
	warm.clear()

func poll():
	if queued:
		var next:String=queued.pop_front()
		if next not in warm:_keep(next,load("res://art/"+next+".png"))
	if pending.is_empty():return
	for key in pending.keys():
		var path="res://art/"+key+".png"
		if ResourceLoader.load_threaded_get_status(path)==ResourceLoader.THREAD_LOAD_IN_PROGRESS:continue
		pending.erase(key)
		_keep(key,ResourceLoader.load_threaded_get(path))

func prepare(world):
	queued.clear()
	var outside=exterior(Book.area)
	var inside=interior(Book.area,Book.hero.house.floor,Book.hero.classroom)
	var data=inside if Book.inside else outside
	var key:String=data[0]
	var path="res://art/"+key+".png"
	if key in pending:
		pending.erase(key)
		_keep(key,ResourceLoader.load_threaded_get(path))
	world.backdrop=warm[key] if key in warm else load(path)
	_keep(key,world.backdrop)
	world.source=rect(data,world.backdrop.get_size())
	if not Book.inside:
		_preload(interior(Book.area)[0])
	elif Book.hero.classroom>=0:
		_preload(interior(17)[0])
	else:
		_preload(outside[0])
		if Book.area==23:_preload(interior(23,1-Book.hero.house.floor)[0])
		if Book.area==17:_preload("classroom")
