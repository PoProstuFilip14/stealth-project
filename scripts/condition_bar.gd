extends TextureProgressBar


@onready var player = $".."
@onready var timer = $Timer
var lastCondition = 0.0
var timerStarted = false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if player and "maxCondition" in player:
		max_value = player.maxCondition
	if player and "condition" in player:
		value = player.condition
		lastCondition = player.condition
	visible = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not player:
		return
	
	if player and "condition" in player:
		if lastCondition != value and lastCondition == max_value:
			timerStarted = false
			timer.stop()
			visible = true
		if not timerStarted and value == max_value and lastCondition != max_value:
			timerStarted = true
			timer.start()
		
		lastCondition = value
		value = player.condition


func _on_timer_timeout() -> void:
	timer.stop()
	visible = false
	timerStarted = false
