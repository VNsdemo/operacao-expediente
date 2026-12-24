extends Control

signal machine_selected(instance_id: String)

const TILE_W := 88.0
const TILE_H := 44.0
var hover_cell := Vector2i(-1, -1)
var selected_instance_id := ""
var redraw_timer := 0.0
var animation_time := 0.0
var live_view := false

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_STOP
    custom_minimum_size = Vector2(0, 520)
    GameState.state_changed.connect(_on_state_changed)
    resized.connect(_on_resized)
    queue_redraw()

func _process(delta: float) -> void:
    redraw_timer += delta
    animation_time += delta
    if redraw_timer >= 0.033:
        redraw_timer = 0.0
        if not GameState.machines.is_empty() or not GameState.staff.is_empty() or hover_cell.x >= 0:
            queue_redraw()

func _on_state_changed() -> void:
    queue_redraw()

func _on_resized() -> void:
    queue_redraw()

func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO, size), Color("#0d1725"), true)
    var width: int = int(GameState.facility.get("width", 8))
    var height: int = int(GameState.facility.get("height", 6))
    var tile_size := _tile_dimensions()
    for y: int in range(height):
        for x: int in range(width):
            var center := _grid_to_screen(x, y)
            var diamond := _diamond(center, tile_size.x, tile_size.y)
            var tint := Color("#25374a") if (x + y) % 2 == 0 else Color("#213246")
            draw_colored_polygon(diamond, tint)
            var outline := PackedVector2Array(diamond)
            outline.append(diamond[0])
            draw_polyline(outline, Color("#40566d"), 1.0, true)
            if hover_cell == Vector2i(x, y):
                draw_colored_polygon(diamond, Color(0.30, 0.58, 0.84, 0.22))
                draw_polyline(outline, Color("#72b5ec"), 2.2, true)
    for machine: Dictionary in GameState.machines:
        _draw_machine(machine)
    if not GameState.staff.is_empty():
        _draw_employees()
    if not GameState.pending_machine_id.is_empty() and hover_cell.x >= 0:
        var preview_definition: Dictionary = ContentDB.get_item("machines", GameState.pending_machine_id)
        var preview_size: Array = preview_definition.get("size", [1, 1])
        var preview_w: int = maxi(1, int(preview_size[0]))
        var preview_h: int = maxi(1, int(preview_size[1]))
        var fits := _can_preview_placement(hover_cell.x, hover_cell.y, preview_w, preview_h)
        var preview_pulse := 0.18 + (sin(animation_time * 4.0) + 1.0) * 0.07
        var preview_color := Color(0.26, 0.73, 0.53, preview_pulse) if fits else Color(0.88, 0.30, 0.30, preview_pulse + 0.04)
        for py: int in range(preview_h):
            for px: int in range(preview_w):
                var preview_center := _grid_to_screen(hover_cell.x + px, hover_cell.y + py)
                draw_colored_polygon(_diamond(preview_center, tile_size.x, tile_size.y), preview_color)
        var hover_center := _grid_to_screen(hover_cell.x, hover_cell.y)
        var message := "CLIQUE PARA INSTALAR" if fits else "ÁREA INDISPONÍVEL"
        var message_color := Color("#b8f5d9") if fits else Color("#ffc0c0")
        var scale_factor := tile_size.y / TILE_H
        draw_string(ThemeDB.fallback_font, hover_center + Vector2(-78 * scale_factor, 54 * scale_factor), message, HORIZONTAL_ALIGNMENT_CENTER, 156 * scale_factor, 10, message_color)
    var board_title := "CHÃO DE FÁBRICA" if live_view else "PLANTA INDUSTRIAL"
    var board_hint := "Funcionários aparecem junto ao posto da sua especialidade · selecione uma máquina para inspecionar" if live_view else "Clique em um equipamento para inspecionar · escolha uma máquina ao lado para construir"
    draw_string(ThemeDB.fallback_font, Vector2(24, 28), "%s · %s" % [board_title, GameState.facility.get("name", "Unidade")], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#b4c9df"))
    draw_string(ThemeDB.fallback_font, Vector2(24, size.y - 22), board_hint, HORIZONTAL_ALIGNMENT_LEFT, size.x - 48, 10, Color("#71879f"))

func _draw_machine(machine: Dictionary) -> void:
    var definition: Dictionary = ContentDB.get_item("machines", str(machine.get("machine_id", "")))
    if definition.is_empty():
        return
    var tile_size := _tile_dimensions()
    var scale_factor := tile_size.y / TILE_H
    var x: int = int(machine.get("x", 0))
    var y: int = int(machine.get("y", 0))
    var footprint: Array = definition.get("size", [1, 1])
    var fw: int = maxi(1, int(footprint[0]))
    var fh: int = maxi(1, int(footprint[1]))
    var bob := sin(animation_time * 2.1 + float(x * 3 + y)) * 1.6 * scale_factor
    var float_offset := Vector2(0, -bob)
    var top_point := _grid_to_screen(x, y) + Vector2(0, -tile_size.y * 0.5 - 7.0 * scale_factor) + float_offset
    var right_point := _grid_to_screen(x + fw - 1, y) + Vector2(tile_size.x * 0.5, -7.0 * scale_factor) + float_offset
    var bottom_point := _grid_to_screen(x + fw - 1, y + fh - 1) + Vector2(0, tile_size.y * 0.5 - 7.0 * scale_factor) + float_offset
    var left_point := _grid_to_screen(x, y + fh - 1) + Vector2(-tile_size.x * 0.5, -7.0 * scale_factor) + float_offset
    var depth := 25.0 * scale_factor
    var top := PackedVector2Array([top_point, right_point, bottom_point, left_point])
    var left_face := PackedVector2Array([left_point, bottom_point, bottom_point + Vector2(0, depth), left_point + Vector2(0, depth)])
    var right_face := PackedVector2Array([bottom_point, right_point, right_point + Vector2(0, depth), bottom_point + Vector2(0, depth)])
    var tint := Color(str(definition.get("color", "#5C82C7")))
    var shadow := PackedVector2Array([
        top_point + Vector2(5, depth + 8 * scale_factor),
        right_point + Vector2(5, depth + 8 * scale_factor),
        bottom_point + Vector2(5, depth + 8 * scale_factor),
        left_point + Vector2(5, depth + 8 * scale_factor)
    ])
    var center := (top_point + right_point + bottom_point + left_point) * 0.25
    var glow_alpha := 0.035 + (sin(animation_time * 2.6 + float(x + y)) + 1.0) * 0.025
    draw_circle(center + Vector2(0, depth * 0.35), 23.0 * scale_factor, Color(tint.r, tint.g, tint.b, glow_alpha))
    draw_colored_polygon(shadow, Color(0.0, 0.0, 0.0, 0.23))
    draw_colored_polygon(left_face, tint.darkened(0.34))
    draw_colored_polygon(right_face, tint.darkened(0.17))
    draw_colored_polygon(top, tint.lightened(0.10))
    draw_polyline(PackedVector2Array([top_point, right_point, bottom_point, left_point, top_point]), tint.lightened(0.48), 1.3 * scale_factor, true)
    var glyph: String = str(definition.get("glyph", "EQ"))
    var glyph_width := maxf(30.0, float(fw + fh) * 24.0 * scale_factor)
    var font_size := 10 if fw + fh <= 3 else 12
    draw_string(ThemeDB.fallback_font, center + Vector2(-glyph_width * 0.5, 4 * scale_factor), glyph, HORIZONTAL_ALIGNMENT_CENTER, glyph_width, font_size, Color("#f4f7fb"))
    var condition: float = float(machine.get("condition", 100.0))
    var status_color := Color("#68d6a1") if condition >= 55 else Color("#e8b65f") if condition >= 25 else Color("#ed7373")
    draw_circle(center + Vector2(glyph_width * 0.38, -13 * scale_factor), 4 * scale_factor, status_color)
    var level_text := "N%d" % int(machine.get("level", 1))
    draw_string(ThemeDB.fallback_font, center + Vector2(-14 * scale_factor, depth + 19 * scale_factor), level_text, HORIZONTAL_ALIGNMENT_CENTER, 28 * scale_factor, 9, Color("#aabbd0"))
    if str(machine.get("assigned_order", "")) != "":
        var signal_alpha := 0.55 + (sin(animation_time * 4.0 + float(x)) + 1.0) * 0.2
        draw_circle(center + Vector2(0, -22 * scale_factor), (4.0 + sin(animation_time * 4.0) * 0.8) * scale_factor, Color(0.45, 0.91, 0.73, signal_alpha))
        for spark_index: int in range(3):
            var phase := animation_time * 2.4 + float(spark_index) * TAU / 3.0 + float(x + y)
            var spark_position := center + Vector2(cos(phase) * 19.0, sin(phase * 1.35) * 8.0 - 17.0) * scale_factor
            var spark_alpha := 0.25 + (sin(phase * 1.7) + 1.0) * 0.32
            draw_circle(spark_position, (1.2 + spark_alpha) * scale_factor, Color(0.62, 0.94, 0.82, spark_alpha))
    if str(machine.get("id", "")) == selected_instance_id:
        var selection_alpha := 0.72 + (sin(animation_time * 4.5) + 1.0) * 0.12
        draw_polyline(PackedVector2Array([top_point + Vector2(0, -3 * scale_factor), right_point + Vector2(0, -3 * scale_factor), bottom_point + Vector2(0, -3 * scale_factor), left_point + Vector2(0, -3 * scale_factor), top_point + Vector2(0, -3 * scale_factor)]), Color(0.94, 0.80, 0.46, selection_alpha), 2.5 * scale_factor, true)


func _draw_employees() -> void:
    var role_slots: Dictionary = {}
    var tile_size := _tile_dimensions()
    var scale_factor := tile_size.y / TILE_H
    for employee: Dictionary in GameState.staff:
        var role_id := str(employee.get("role", ""))
        var matching_machines: Array = []
        for machine: Dictionary in GameState.machines:
            var definition: Dictionary = ContentDB.get_item("machines", str(machine.get("machine_id", "")))
            if str(definition.get("staff_role", "")) == role_id:
                matching_machines.append(machine)
        if matching_machines.is_empty():
            continue

        var slot := int(role_slots.get(role_id, 0))
        role_slots[role_id] = slot + 1
        var station: Dictionary = matching_machines[slot % matching_machines.size()]
        var x: int = int(station.get("x", 0))
        var y: int = int(station.get("y", 0))
        var active := not str(station.get("assigned_order", "")).is_empty()
        var phase := animation_time * (3.2 if active else 1.25) + float(slot) * 1.7 + float(x + y)
        var bob := sin(phase) * (2.2 if active else 0.8) * scale_factor
        var position := _grid_to_screen(x, y) + Vector2(tile_size.x * 0.38, tile_size.y * 0.72 - bob)
        position += Vector2(float(slot) * 12.0 * scale_factor, 0.0)

        var uniform := Color("#7faee2")
        match role_id:
            "operator": uniform = Color("#61b7c4")
            "finisher": uniform = Color("#b18cdb")
            "logistics": uniform = Color("#7fbd91")
            "cutter": uniform = Color("#d69b69")
            "quality": uniform = Color("#d58ba7")
            "maintenance": uniform = Color("#d1b66f")
            "sales": uniform = Color("#8da4c9")

        draw_circle(position + Vector2(0, 12.0 * scale_factor), 6.0 * scale_factor, Color(0.0, 0.0, 0.0, 0.26))
        var body := PackedVector2Array([
            position + Vector2(-4.5, 1.0) * scale_factor,
            position + Vector2(4.5, 1.0) * scale_factor,
            position + Vector2(5.5, 11.5) * scale_factor,
            position + Vector2(-5.5, 11.5) * scale_factor
        ])
        draw_colored_polygon(body, uniform.darkened(0.12))
        draw_circle(position + Vector2(0, -3.0) * scale_factor, 4.0 * scale_factor, Color("#e7c6a6"))
        draw_arc(position + Vector2(0, -3.0) * scale_factor, 4.0 * scale_factor, PI, TAU, 10, uniform.darkened(0.35), 1.8 * scale_factor)
        draw_line(position + Vector2(-3.5, 5.0) * scale_factor, position + Vector2(-7.0, 9.0) * scale_factor, uniform, 2.0 * scale_factor, true)
        draw_line(position + Vector2(3.5, 5.0) * scale_factor, position + Vector2(7.0, 9.0) * scale_factor, uniform, 2.0 * scale_factor, true)
        if active:
            var pulse := 0.6 + (sin(phase * 1.8) + 1.0) * 0.18
            draw_circle(position + Vector2(8.0, -10.0) * scale_factor, 2.5 * scale_factor, Color(0.48, 0.91, 0.72, pulse))

func _tile_dimensions() -> Vector2:
    var width: float = float(GameState.facility.get("width", 8))
    var height: float = float(GameState.facility.get("height", 6))
    var base_footprint_width: float = (width + height) * TILE_W * 0.5
    var usable_width := maxf(280.0, size.x - 64.0)
    var scale_factor := clampf(usable_width / maxf(1.0, base_footprint_width), 0.52, 1.0)
    return Vector2(TILE_W * scale_factor, TILE_H * scale_factor)

func _grid_to_screen(x: int, y: int) -> Vector2:
    var width: int = int(GameState.facility.get("width", 8))
    var height: int = int(GameState.facility.get("height", 6))
    var tile_size := _tile_dimensions()
    var footprint_width: float = float(width + height) * tile_size.x * 0.5
    var scale_factor := tile_size.y / TILE_H
    var origin_y := maxf(84.0, 120.0 * scale_factor)
    var origin := Vector2((size.x - footprint_width) * 0.5 + float(height) * tile_size.x * 0.5, origin_y)
    return origin + Vector2(float(x - y) * tile_size.x * 0.5, float(x + y) * tile_size.y * 0.5)

func _diamond(center: Vector2, width: float, height: float) -> PackedVector2Array:
    return PackedVector2Array([
        center + Vector2(0, -height * 0.5),
        center + Vector2(width * 0.5, 0),
        center + Vector2(0, height * 0.5),
        center + Vector2(-width * 0.5, 0)
    ])

func _input_event_grid(event: InputEventMouseMotion) -> void:
    var nearest := _screen_to_grid(event.position)
    if nearest != hover_cell:
        hover_cell = nearest
        queue_redraw()

func _screen_to_grid(position: Vector2) -> Vector2i:
    var width: int = int(GameState.facility.get("width", 8))
    var height: int = int(GameState.facility.get("height", 6))
    var tile_size := _tile_dimensions()
    var best := Vector2i(-1, -1)
    var best_distance := 999999.0
    for y: int in range(height):
        for x: int in range(width):
            var center := _grid_to_screen(x, y)
            var dx: float = absf(position.x - center.x) / (tile_size.x * 0.5)
            var dy: float = absf(position.y - center.y) / (tile_size.y * 0.5)
            var distance: float = dx + dy
            if distance < best_distance and distance <= 1.0:
                best_distance = distance
                best = Vector2i(x, y)
    return best

func _gui_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion:
        _input_event_grid(event)
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
        var cell := _screen_to_grid(event.position)
        if cell.x < 0:
            return
        hover_cell = cell
        if not GameState.pending_machine_id.is_empty() and not live_view:
            GameState.place_machine_at(cell.x, cell.y)
        else:
            var selected := _find_machine_at(cell.x, cell.y)
            if not selected.is_empty():
                selected_instance_id = str(selected.get("id", ""))
                machine_selected.emit(selected_instance_id)
        queue_redraw()

func _find_machine_at(x: int, y: int) -> Dictionary:
    for machine: Dictionary in GameState.machines:
        var definition: Dictionary = ContentDB.get_item("machines", str(machine.get("machine_id", "")))
        var footprint: Array = definition.get("size", [1, 1])
        var mx: int = int(machine.get("x", -1))
        var my: int = int(machine.get("y", -1))
        var mw: int = maxi(1, int(footprint[0]))
        var mh: int = maxi(1, int(footprint[1]))
        if x >= mx and x < mx + mw and y >= my and y < my + mh:
            return machine
    return {}

func _can_preview_placement(x: int, y: int, width: int, height: int) -> bool:
    var grid_width: int = int(GameState.facility.get("width", 8))
    var grid_height: int = int(GameState.facility.get("height", 6))
    if x < 0 or y < 0 or x + width > grid_width or y + height > grid_height:
        return false
    for machine: Dictionary in GameState.machines:
        var definition: Dictionary = ContentDB.get_item("machines", str(machine.get("machine_id", "")))
        var footprint: Array = definition.get("size", [1, 1])
        var mx: int = int(machine.get("x", 0))
        var my: int = int(machine.get("y", 0))
        var mw: int = maxi(1, int(footprint[0]))
        var mh: int = maxi(1, int(footprint[1]))
        if x < mx + mw and x + width > mx and y < my + mh and y + height > my:
            return false
    var pending_definition: Dictionary = ContentDB.get_item("machines", GameState.pending_machine_id)
    return float(GameState.company.get("cash", 0.0)) >= float(pending_definition.get("price", 0))
