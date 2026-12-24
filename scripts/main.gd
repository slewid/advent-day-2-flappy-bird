extends Node

const icicles_scene = preload("res://scenes/icicles.tscn")
#loading our icicles scene so we can make copies of it

const SPACING = 450.0
#how far apart each pair of icicles is

const SPAWN_AHEAD = 1500.0
#how far in front of santa we create icicles

const GAP_Y_MIN = 205.0
const GAP_Y_MAX = 435.0
#the lowest and highest the centre of the gap can be.
#(the playable area is from y=64 to y=576, our gap is 220 tall,
#and i left a 30px margin so the gap never touches the floor or ceiling)

var next_icicle_x = 900.0
#where the very first pair goes

var icicle_list = []
#all the icicles that currently exist, oldest first

@onready var player = $Player
@onready var borders = $Borders

func _process(delta: float) -> void:
	borders.position.x = player.position.x

	#keep creating icicles until we've got enough in front of santa
	while next_icicle_x < player.position.x + SPAWN_AHEAD:
		spawn_icicles(next_icicle_x)
		next_icicle_x += SPACING

	#delete the oldest icicles once they're way behind santa.
	#(they're stored oldest first, so we only ever need to check the first one!)
	if icicle_list.size() > 0 and icicle_list[0].position.x < player.position.x - 1000.0:
		icicle_list.pop_front().queue_free()

func spawn_icicles(x: float) -> void:
	var icicles = icicles_scene.instantiate()
	icicles.position = Vector2(x, randf_range(GAP_Y_MIN, GAP_Y_MAX))
	#randf_range picks a random decimal number between the two we give it
	add_child(icicles)
	icicle_list.append(icicles)
