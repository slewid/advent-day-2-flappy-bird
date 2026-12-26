extends Node

const SAVE_PATH = "user://highscore.save"
const icicles_scene = preload("res://scenes/icicles.tscn")

const SPACING = 350.0
const SPAWN_AHEAD = 1500.0
const GAP_Y_MIN = 205.0
const GAP_Y_MAX = 435.0

var next_icicle_x = 900.0
var icicle_list = []

var high_score = 0
var score = 0 #NEW
var game_over = false #NEW
var can_restart = false #NEW

@onready var player = $Player
@onready var borders = $Borders
@onready var score_label = $UI/ScoreLabel #NEW
@onready var message_label = $UI/MessageLabel #NEW

func _ready() -> void: #NEW
	load_high_score()
	player.died.connect(_on_player_died)
	#whenever the player emits "died", run the function at the bottom of this script

func _process(_delta: float) -> void:
	borders.position.x = player.position.x

	#hide the "press space" message as soon as santa takes off (NEW)
	if player.started and not game_over:
		message_label.hide()

	while next_icicle_x < player.position.x + SPAWN_AHEAD:
		spawn_icicles(next_icicle_x)
		next_icicle_x += SPACING

	if icicle_list.size() > 0 and icicle_list[0].position.x < player.position.x - 1000.0:
		icicle_list.pop_front().queue_free()

	#press space to try again once we've crashed (NEW)
	if can_restart and Input.is_action_just_pressed("jump"):
		get_tree().reload_current_scene()

func spawn_icicles(x: float) -> void:
	var icicles = icicles_scene.instantiate()
	icicles.position = Vector2(x, randf_range(GAP_Y_MIN, GAP_Y_MAX))
	icicles.scored.connect(_on_scored) #NEW
	# connect each pair's "scored" signal to our function below, just like we did with the coins!
	add_child(icicles)
	icicle_list.append(icicles)

func _on_scored() -> void: #NEW
	score += 1
	score_label.text = str(score)

func load_high_score():
	if not FileAccess.file_exists(SAVE_PATH):
		high_score = 0
		return
	
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		high_score = file.get_32()

func save_high_score():
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_32(high_score)

func _on_player_died() -> void: #NEW
	load_high_score()
	high_score = max(score, high_score)
	save_high_score()
	game_over = true
	message_label.text = "oh no, the reindeer are not impressed :(\npress space to try again\n High score: " + str(high_score)
	message_label.show()
	await get_tree().create_timer(0.5).timeout
	#"await" pauses this function for half a second so you can't instantly restart
	#by accident while you're still spamming the jump button
	can_restart = true
