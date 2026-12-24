extends Node

signal speed_changed(speed: float)
signal minute_advanced(day: int, minute: int)

var accumulator := 0.0
var last_ui_minute := -1

func _process(delta: float) -> void:
    var speed: float = float(GameState.simulation_speed)
    if speed <= 0.0 or not GameState.initialized:
        return
    accumulator += delta * speed
    var iterations := 0
    while accumulator >= 1.0 and iterations < 12:
        GameState.advance_minute()
        accumulator -= 1.0
        iterations += 1
        minute_advanced.emit(int(GameState.company.day), int(GameState.company.minute))

func set_speed(speed: float) -> void:
    GameState.simulation_speed = speed
    speed_changed.emit(speed)
