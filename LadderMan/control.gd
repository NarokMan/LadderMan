extends Control
var timer;
var sound1;
var sound2;

@onready var audio_player: AudioStreamPlayer = $AudioStreamPlayer
@onready var audio_player2: AudioStreamPlayer = $AudioStreamPlayer2
@onready var audio_player3: AudioStreamPlayer = $AudioStreamPlayer3

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	timer = 0;
	sound1 = preload("res://lightning-storm-sound-effect.mp3")
	sound2 = preload("res://loud-lightning-strike_4Pl07y3.mp3")
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	timer += 1;
	
	if not audio_player.playing:
		var random_dice = randi_range(1, 2)
		match random_dice:
			1:
				audio_player.stream = sound1
			2:
				audio_player.stream = sound2
				
	if not audio_player2.playing:
		var random_dice = randi_range(1, 2)
		match random_dice:
			1:
				audio_player2.stream = sound1
			2:
				audio_player2.stream = sound2
				
	if not audio_player3.playing:
		var random_dice = randi_range(1, 2)
		match random_dice:
			1:
				audio_player3.stream = sound1
			2:
				audio_player3.stream = sound2
	
	if timer % 400 < 10 :
		$TextureRect.texture = load("res://MainMenu_Lightning1.png")
		if not audio_player.playing:
			audio_player.play()
		
	elif (timer % 400 > 50) && (timer % 400 < 60) :
		$TextureRect.texture = load("res://MainMenu_Lightning2.png")
		if not audio_player2.playing:
			audio_player2.play()
			
	elif (timer % 400 > 200) && (timer % 400 < 210) :
		$TextureRect.texture = load("res://MainMenu_Lightning3.png")
		if not audio_player3.playing:
			audio_player3.play()
			
	else:
		$TextureRect.texture = load("res://MainMenu_NoLightning.png")
		
	pass


func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://level_select_menu.tscn")
	pass # Replace with function body.
