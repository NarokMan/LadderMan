extends Node2D

@onready var summit = $Platforms/Platform14
const CUES := {
	"bell": preload("res://ascent/audio/beacon.wav"),
	"hurt": preload("res://ascent/audio/hit.wav"),
	"steel": preload("res://ascent/audio/steel.wav"),
	"clear": preload("res://ascent/audio/clear.wav"),
	"swing": preload("res://ascent/audio/rung.wav")
}
@onready var miner = $Miner
@onready var boss = $IronOveralls
@onready var gate = $ArenaGate
@onready var lift = $SurfaceLift
var tags := 0
var voices := {}
var defeated_count := 0
var total_foes := 0
var engaged := false
var boss_down := false
var won := false
var _boss_home:Vector2
var _last_state := ""
var elapsed := 0.0

func _ready() -> void:
	for token in $ClaimTags.get_children():
		token.claimed.connect(_found_tag)
	if DisplayServer.get_name() != "headless":
		for cue in CUES:
			var voice:=AudioStreamPlayer.new()
			voice.stream=CUES[cue]
			voice.volume_db=-13 if cue!="swing" else -21
			add_child(voice)
			voices[cue]=voice
	_boss_home = boss.position
	boss.defeated.connect(_boss_defeated)
	miner.rescued.connect(_rescued)
	miner.hurt_flash.connect(func(): sound("hurt"))
	miner.struck.connect(func(): sound("swing"))
	total_foes = $Enemies.get_child_count()
	for foe in $Enemies.get_children():
		foe.defeated.connect(_foe_defeated)

func _physics_process(delta:float) -> void:
	if won: return
	elapsed += delta
	var feet:float = miner.global_position.y+miner.get_half_size().y
	var x:float = miner.global_position.x
	var summit_y:float = summit.global_position.y
	var on_summit:bool = miner.is_on_floor() and absf(feet-summit_y)<5 and x>=summit.global_position.x and x<=summit.global_position.x+summit.width
	if on_summit:
		if not boss_down and not engaged and x > gate.global_position.x+65:
			engaged = true
			gate.sealed = true
			boss.awaken(miner)
			sound("steel")
		elif boss_down and absf(x-lift.global_position.x)<35:
			won=true
			miner.finished=true
			miner.stop_climbing()
			miner.clear_controller()
			miner.velocity=Vector2.ZERO
			sound("clear")
	if engaged and not boss_down:
		if x<gate.global_position.x-17 or feet>summit_y+100:
			_disengage()
		elif boss.state != _last_state:
			_last_state=boss.state
			if _last_state in ["aim","brace"]: sound("steel")

func _disengage() -> void:
	engaged=false
	gate.sealed=false
	boss.reset_fight()
	boss.state="idle"
	boss.brief="PRESS OFFLINE"
	boss.target=null
	boss.remove_from_group("enemies")
	boss.position=_boss_home
	boss.velocity=Vector2.ZERO
	_last_state=""

func _rescued() -> void:
	if engaged and not boss_down: _disengage()
	sound("hurt")

func _foe_defeated(_reward:int) -> void:
	defeated_count+=1

func _boss_defeated() -> void:
	engaged=false
	boss_down=true
	gate.sealed=false
	lift.lit=true
	sound("bell")

func _found_tag() -> void:
	tags+=1
	sound("bell")

func sound(cue:String) -> void:
	if voices.has(cue):
		voices[cue].play()

func _exit_tree() -> void:
	for voice in voices.values():
		if is_instance_valid(voice):
			voice.stop()
