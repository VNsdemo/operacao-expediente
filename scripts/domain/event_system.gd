extends RefCounted

func start_day(state: Node) -> void:
    state.current_event = {}
    var candidates: Array = []
    for event: Dictionary in ContentDB.get_items("events"):
        if state.rng.randf() <= float(event.get("chance", 0.1)):
            candidates.append(event)
    if candidates.is_empty():
        return
    var selected: Dictionary = candidates[state.rng.randi_range(0, candidates.size() - 1)].duplicate(true)
    selected["remaining_minutes"] = int(selected.get("duration_minutes", 240))
    state.current_event = selected
    state.add_log("Evento do mercado: %s" % selected.get("title", "Evento"))
    state.notify("Acontecimento do dia", "%s — %s" % [selected.get("title", "Evento"), selected.get("description", "")], "info")

func tick_minute(state: Node) -> void:
    if state.current_event.is_empty():
        return
    state.current_event.remaining_minutes = int(state.current_event.get("remaining_minutes", 0)) - 1
    if int(state.current_event.remaining_minutes) <= 0:
        state.add_log("Evento encerrado: %s" % state.current_event.get("title", "Evento"))
        state.current_event = {}
        state.changed()

func event_is_active(state: Node, effect_id: String) -> bool:
    return not state.current_event.is_empty() and str(state.current_event.get("effect", "")) == effect_id
