extends CharacterBody2D


@onready var _game = $".."
@onready var _animated_sprite = $AnimatedSprite2D
@onready var _animated_sprite2 = $AnimatedSprite2D/AnimatedSprite2D2
@onready var _sound_shape = $Sound/SoundShape2D
@onready var _sprite = $Sound/Sprite2D
@onready var _interaction_sprite = $InteractionSprite
@onready var _pause_menu = $PauseMenuUI
@onready var _walk_player = $WalkPlayer
@onready var _win_player = $WinPlayer
@onready var _fail_player = $FailPlayer
@onready var _coin_player = $CoinPlayer
@onready var catchTimer = $catchTimer
@onready var stepTimer = $stepTimer
@onready var tiredTimer = $tiredTimer
@onready var Sound = $Sound


@export var SPEED = 25.0
@export var SPRINT_MODIFIER = 2.0
@export var SNEAK_MODIFIER = 0.5


var isTreasure = false
var onEntry = false


var maxCondition = 200.0
var condition = 0.0
var enemyCounter = 0
var previousVelocity = Vector2.ZERO
var soundRadius = 0.0
var modifier = 1.0
var radius = 1.0
var previousModifier = 1.0
var is_tired = false
var sprite_scale = Vector2(2.0,2.0)
var old_sprite_scale = Vector2(2.0,2.0)
var paused = false
var isFinished = false


func _ready() -> void:
	condition = maxCondition
	radius = _sound_shape.shape.radius
	_animated_sprite.play("player_idle")
	_animated_sprite2.play("player_idle")


func _physics_process(delta: float) -> void:
	if paused:
		return
	var conditionModifier = 0.0
	velocity = Vector2.ZERO
	if onEntry and isTreasure and _interaction_sprite.visible == false and _game.chasers == 0:
		_interaction_sprite.visible = true
		_interaction_sprite.play("click")
	elif (not onEntry or not isTreasure or _game.chasers != 0) and _interaction_sprite.visible == true:
		_interaction_sprite.visible = false
		_interaction_sprite.stop()
	if Input.is_action_just_pressed("interaction") and onEntry and isTreasure and _game.chasers == 0 and not isFinished:
		isFinished = true
		_win_player.play()
		await _win_player.finished
		get_parent().finish_level()
		return
	if !_pause_menu.visible:
		if Input.is_action_pressed("pause"):
			get_tree().paused = true
			_pause_menu.visible = true
			set_physics_process(false)
			paused = true
	if Input.is_action_pressed("move_down") && Input.is_action_pressed("move_left"):
		velocity.y += sqrt(2)
		velocity.x -= sqrt(2)
		_animated_sprite.play("run_left")
		_animated_sprite2.play("run_left")
	elif Input.is_action_pressed("move_down") && Input.is_action_pressed("move_right"):
		velocity.y += sqrt(2)
		velocity.x += sqrt(2)
		_animated_sprite.play("run_right")
		_animated_sprite2.play("run_right")
	elif Input.is_action_pressed("move_up") && Input.is_action_pressed("move_right"):
		velocity.y -= sqrt(2)
		velocity.x += sqrt(2)
		_animated_sprite.play("run_right")
		_animated_sprite2.play("run_right")
	elif Input.is_action_pressed("move_up") && Input.is_action_pressed("move_left"):
		velocity.y -= sqrt(2)
		velocity.x -= sqrt(2)
		_animated_sprite.play("run_left")
		_animated_sprite2.play("run_left")
	elif Input.is_action_pressed("move_down") && not Input.is_action_pressed("move_up"):
		velocity.y += 1
		_animated_sprite.play("run_front")
		_animated_sprite2.play("run_front")
	elif Input.is_action_pressed("move_left") && not Input.is_action_pressed("move_right"):
		velocity.x -= 1
		_animated_sprite.play("run_left")
		_animated_sprite2.play("run_left")
	elif Input.is_action_pressed("move_up") && not Input.is_action_pressed("move_down"):
		velocity.y -= 1
		_animated_sprite.play("run_back")
		_animated_sprite2.play("run_back")
	elif Input.is_action_pressed("move_right") && not Input.is_action_pressed("move_left"):
		velocity.x += 1
		_animated_sprite.play("run_right")
		_animated_sprite2.play("run_right")
	elif _animated_sprite.get_animation() == "run_back":
		_animated_sprite.play("player_idle_back")
		_animated_sprite2.play("player_idle_back")
	elif _animated_sprite.get_animation() == "run_left":
		_animated_sprite.play("player_idle_left")
		_animated_sprite2.play("player_idle_left")
	elif _animated_sprite.get_animation() == "run_right":
		_animated_sprite.play("player_idle_right")
		_animated_sprite2.play("player_idle_right")
	elif _animated_sprite.get_animation() == "run_front":
		_animated_sprite.play("player_idle")
		_animated_sprite2.play("player_idle")
	#if Input.is_action_just_pressed("sprint"):
		#is_tired = false
	if Input.is_action_pressed("sprint") && not Input.is_action_pressed("sneak") && condition > 0 && not is_tired:
		modifier = SPRINT_MODIFIER
		conditionModifier = -1.0
		if modifier != previousModifier:
			_sound_shape.shape.radius = radius * 2
			old_sprite_scale = sprite_scale
			sprite_scale = Vector2(4,4)
			previousModifier = modifier
	elif Input.is_action_pressed("sneak") && not Input.is_action_pressed("sprint"):
		modifier = SNEAK_MODIFIER
		conditionModifier = 1.0
		if modifier != previousModifier:
			_sound_shape.shape.radius = radius / 2
			old_sprite_scale = sprite_scale
			sprite_scale = Vector2(1,1)
			previousModifier = modifier
	elif (Input.is_action_pressed("sneak") && Input.is_action_pressed("sprint")) or (not Input.is_action_pressed("sneak") && not Input.is_action_pressed("sprint")):
		modifier = 1.0
		conditionModifier = 0.5
		if modifier != previousModifier:
			_sound_shape.shape.radius = radius
			old_sprite_scale = sprite_scale
			sprite_scale = Vector2(2,2)
			previousModifier = modifier
	elif condition <= 0:
		is_tired = true
		if tiredTimer.is_stopped():
			tiredTimer.start()
		modifier = 1.0
		conditionModifier = 0.5
		if modifier != previousModifier:
			_sound_shape.shape.radius = radius
			old_sprite_scale = sprite_scale
			sprite_scale = Vector2(2,2)
			previousModifier = modifier
	else:
		conditionModifier = 0.5
	
	velocity = velocity.normalized() * SPEED * modifier
	
	if sprite_scale != old_sprite_scale:
		_sprite.scale = sprite_scale
	if velocity != Vector2.ZERO and _sprite.visible == false:
		_sprite.visible = true
	if velocity == Vector2.ZERO and _sprite.visible == true:
		_sprite.visible = false
	
	if modifier == 2 and velocity != Vector2.ZERO:
		_animated_sprite.speed_scale = 2
		_animated_sprite2.speed_scale = 2
		stepTimer.wait_time = 0.25
		_walk_player.volume_db = 1
	elif modifier == 0.5 and velocity != Vector2.ZERO:
		_animated_sprite.speed_scale = 0.5
		_animated_sprite2.speed_scale = 0.5
		stepTimer.wait_time = 1
		_walk_player.volume_db = -1
	else:
		_animated_sprite.speed_scale = 1
		_animated_sprite2.speed_scale = 1
		stepTimer.wait_time = 0.5
		_walk_player.volume_db = 0
	
	if velocity != Vector2.ZERO and previousVelocity == Vector2.ZERO:
		_sound_checker()
		stepTimer.start()
	elif velocity == Vector2.ZERO and previousVelocity != Vector2.ZERO:
		stepTimer.stop()
		
	previousVelocity = velocity
	
	move_and_collide(velocity * delta)
	
	if (conditionModifier > 0 or velocity != Vector2.ZERO) and tiredTimer.is_stopped():
		condition += conditionModifier
	
	if condition > maxCondition:
		condition = maxCondition
	
	set_outline()
	
	
func set_outline():
	var tilemap = get_node("../TileMapLayer")
	var tile_coord = tilemap.local_to_map(tilemap.to_local(global_position))
	var tile_data = tilemap.get_cell_tile_data(tile_coord)
	if tile_data:
		var isObstructed = tile_data.get_custom_data("obstructionLayer")
		if isObstructed:
			_animated_sprite2.visible = true
		else:
			_animated_sprite2.visible = false
	tile_coord = tilemap.local_to_map(tilemap.to_local(global_position + Vector2(0, 4)))
	tile_data = tilemap.get_cell_tile_data(tile_coord)
	if tile_data:
		var isObstructed = tile_data.get_custom_data("obstructionLayer")
		if isObstructed:
			_animated_sprite2.visible = true


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy"):
		if enemyCounter == 0:
			catchTimer.start()
		enemyCounter += 1


func _on_catch_timer_timeout() -> void:
	if not paused:
		paused = true
		_fail_player.play()
		await _fail_player.finished
		get_tree().change_scene_to_file("res://scenes/game_over_menu.tscn")
		queue_free()


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.is_in_group("enemy"):
		enemyCounter -= 1
		if enemyCounter <= 0:
			catchTimer.stop()


func _sound_checker() -> void:
	var tween = get_tree().create_tween()
	tween.tween_property(_sprite, "scale", sprite_scale * 1.1, 0.3 * (1 / modifier)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_sprite, "scale", sprite_scale, 0.1 * (1 / modifier)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	var bodies_list = Sound.get_overlapping_bodies()
	for body in bodies_list:
		if body.is_in_group("enemy"):
			body.heard_sound(global_position)


func _on_step_timer_timeout() -> void:
	_walk_player.pitch_scale = randf_range(0.5, 2)
	_walk_player.play()
	_sound_checker()
	
func treasureTaken() -> void:
	isTreasure = true
	_coin_player.play()

func setOnEntry(isOnEntry: bool) -> void:
	onEntry = isOnEntry


func _on_resume_button_pressed() -> void:
	_pause_menu.visible = false
	get_tree().paused = false
	paused = false
	set_process_input(true)
	set_physics_process(true)


func _on_tired_timer_timeout() -> void:
	tiredTimer.stop()
	is_tired = false


func _on_main_menu_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	queue_free()
