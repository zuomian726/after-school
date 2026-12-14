extends RefCounted

# The population IDs alternate groups of six residents and classmates, while
# sheet cells are contiguous. Map once for both the side and the rear views.
const Sprites=preload("res://game/sprites.gd")
const Cuts=preload("res://game/direction_crops.gd")
const FRAMES=[
	[Cuts.CAST_RIGHT,Cuts.PEERS_RIGHT,Cuts.LOCALS_RIGHT,Cuts.FAMILY_RIGHT],
	[Cuts.CAST_BACK,Cuts.PEERS_BACK,Cuts.LOCALS_BACK,Cuts.FAMILY_BACK]]
const FILES=["cast","peers","locals","family"]
var textures:Dictionary={}

static func group(index:int) -> int:
	if index<25:return 0
	if index>=85:return 3
	return 1 if Sprites.student(index) else 2

static func get_pose(index:int,facing:int) -> Array:
	var cell:=index if index<25 else index-85 if index>=85 else Sprites.slot(index)
	return FRAMES[int(facing==1)][group(index)][cell]

func sheet(index:int,facing:int) -> Texture2D:
	var category:=group(index)
	var key:=category+(4 if facing==1 else 0)
	if not textures.has(key):
		textures[key]=load("res://art/"+FILES[category]+("_back.png" if facing==1 else "_right.png"))
	return textures[key]
