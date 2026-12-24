extends Node

const SOUND_PATHS := {
    "ui_click": "res://assets/audio/ui_click.wav",
    "purchase": "res://assets/audio/purchase.wav",
    "order_complete": "res://assets/audio/order_complete.wav",
    "notification": "res://assets/audio/notification.wav",
    "day_close": "res://assets/audio/day_close.wav"
}

var ambience_player: AudioStreamPlayer
var ambience_enabled := true
var sfx_enabled := true
var master_volume := 1.0

func _ready() -> void:
    ambience_player = AudioStreamPlayer.new()
    ambience_player.name = "FactoryAmbience"
    ambience_player.volume_db = -27.0
    var ambience: AudioStreamWAV = load("res://assets/audio/factory_ambience.wav")
    if ambience != null:
        ambience.loop_mode = AudioStreamWAV.LOOP_FORWARD
        ambience_player.stream = ambience
        add_child(ambience_player)
        ambience_player.play()

func play_sfx(sound_id: String, volume_db: float = -7.0) -> void:
    if not sfx_enabled or not SOUND_PATHS.has(sound_id):
        return
    var stream: AudioStream = load(str(SOUND_PATHS[sound_id]))
    if stream == null:
        return
    var player := AudioStreamPlayer.new()
    player.stream = stream
    player.volume_db = volume_db + linear_to_db(maxf(0.01, master_volume))
    add_child(player)
    player.finished.connect(player.queue_free)
    player.play()

func set_ambience_enabled(value: bool) -> void:
    ambience_enabled = value
    if not is_instance_valid(ambience_player):
        return
    if value and not ambience_player.playing:
        ambience_player.play()
    elif not value:
        ambience_player.stop()

func set_sfx_enabled(value: bool) -> void:
    sfx_enabled = value
