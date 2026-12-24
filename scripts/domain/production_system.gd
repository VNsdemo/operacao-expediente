extends RefCounted

func tick_minute(state: Node) -> void:
    _assign_idle_machines(state)
    var changed_any := false
    for machine: Dictionary in state.machines:
        var order_id: String = str(machine.get("assigned_order", ""))
        if order_id.is_empty():
            continue
        var order_index: int = _find_order_index(state, order_id)
        if order_index < 0:
            machine.assigned_order = ""
            continue
        var order: Dictionary = state.orders[order_index]
        if str(order.get("status", "")) in ["completed", "failed", "cancelled"]:
            machine.assigned_order = ""
            machine.current_product = ""
            continue
        var definition: Dictionary = ContentDB.get_item("machines", str(machine.get("machine_id", "")))
        var role_id: String = str(definition.get("staff_role", ""))
        var route: Array = order.get("route", [])
        var stage_index: int = int(order.get("step_index", 0))
        var step: String = str(route[stage_index]) if stage_index < route.size() else ""
        var worker_bonus: float = state.workforce_system.productivity_bonus(state, role_id)
        var speed: float = float(definition.get("base_speed", 1.0))
        speed *= 1.0 + float(machine.get("level", 1) - 1) * 0.12
        speed *= 1.0 + float(state.get_research_bonus("speed"))
        speed *= 1.0 + worker_bonus
        speed *= float(machine.get("condition", 100.0)) / 100.0
        if state.event_is_active("production_speed"):
            speed *= float(state.current_event.get("multiplier", 1.0))
        if step in ["packing", "cutting"]:
            speed *= 1.0 + float(state.get_research_bonus("robotics"))
        if state.event_is_active("deadline"):
            speed *= 1.0
        order.stage_progress = float(order.get("stage_progress", 0.0)) + maxf(0.35, speed)
        var maintenance_bonus: float = maxf(0.0, state.workforce_system.productivity_bonus(state, "maintenance"))
        var wear_rate: float = 0.0025 * (1.0 - maintenance_bonus * 0.20)
        machine.condition = maxf(5.0, float(machine.get("condition", 100.0)) - wear_rate)
        changed_any = true
        var product: Dictionary = ContentDB.get_item("products", str(order.get("product_id", "")))
        var duration: float = float(product.get("stage_minutes", {}).get(step, 5))
        if float(order.stage_progress) >= duration:
            order.step_index = int(order.get("step_index", 0)) + 1
            order.stage_progress = 0.0
            machine.assigned_order = ""
            order.processing_machine = ""
            order.status = "waiting"
            order.last_stage = step
            if int(order.step_index) >= route.size():
                _complete_order(state, order)
    if changed_any and int(state.company.minute) % 5 == 0:
        state.factory_revision += 1

func _assign_idle_machines(state: Node) -> void:
    for machine: Dictionary in state.machines:
        if not str(machine.get("assigned_order", "")).is_empty():
            continue
        if float(machine.get("condition", 100.0)) < 8.0:
            continue
        var definition: Dictionary = ContentDB.get_item("machines", str(machine.get("machine_id", "")))
        var supported: Array = definition.get("processes", [])
        if supported.is_empty():
            continue
        var selected_index := -1
        var selected_priority := 999999
        for index: int in range(state.orders.size()):
            var order: Dictionary = state.orders[index]
            if str(order.get("status", "")) not in ["waiting", "waiting_materials", "processing"]:
                continue
            if not str(order.get("processing_machine", "")).is_empty():
                continue
            var route: Array = order.get("route", [])
            var stage_index: int = int(order.get("step_index", 0))
            if stage_index >= route.size():
                continue
            if not supported.has(str(route[stage_index])):
                continue
            var priority: int = int(order.get("priority", 2)) * 100000 + int(order.get("created_minute", 0))
            if priority < selected_priority:
                selected_priority = priority
                selected_index = index
        if selected_index < 0:
            continue
        var target: Dictionary = state.orders[selected_index]
        if not bool(target.get("materials_consumed", false)):
            if not _consume_materials(state, target):
                target.status = "waiting_materials"
                continue
            target.materials_consumed = true
        target.status = "processing"
        target.processing_machine = str(machine.get("id", ""))
        machine.assigned_order = str(target.get("id", ""))
        machine.current_product = str(target.get("product_id", ""))

func _consume_materials(state: Node, order: Dictionary) -> bool:
    var product: Dictionary = ContentDB.get_item("products", str(order.get("product_id", "")))
    var need: Dictionary = product.get("materials", {})
    var quantity: int = int(order.get("quantity", 1))
    var saving: float = float(state.get_research_bonus("material_cost"))
    for material_id: String in need:
        var required: int = int(ceil(float(need[material_id]) * quantity * (1.0 - saving)))
        if int(state.inventory.get(material_id, 0)) < required:
            return false
    for material_id: String in need:
        var required: int = int(ceil(float(need[material_id]) * quantity * (1.0 - saving)))
        state.inventory[material_id] = int(state.inventory.get(material_id, 0)) - required
    return true

func _complete_order(state: Node, order: Dictionary) -> void:
    if str(order.get("status", "")) == "completed":
        return
    var definition: Dictionary = ContentDB.get_item("products", str(order.get("product_id", "")))
    var quality: float = 0.94 + float(state.get_research_bonus("quality"))
    quality += state.workforce_system.productivity_bonus(state, "finisher") * 0.10
    quality += state.workforce_system.productivity_bonus(state, "quality") * 0.08
    for quality_machine: Dictionary in state.machines:
        if str(quality_machine.get("machine_id", "")) == "quality_lab":
            var lab_condition: float = float(quality_machine.get("condition", 100.0)) / 100.0
            quality += 0.05 * clampf(lab_condition, 0.0, 1.0)
            break
    if state.event_is_active("quality"):
        quality *= float(state.current_event.get("multiplier", 1.0))
    quality = clampf(quality, 0.70, 1.18)
    order.quality = quality
    order.status = "completed"
    order.processing_machine = ""
    order.completed_day = int(state.company.day)
    order.completed_minute = int(state.company.minute)
    var payout: int = state.economy_system.reward_order(state, order)
    var xp: int = 18 + int(definition.get("complexity", 1)) * 9 + int(order.get("quantity", 1)) * 3
    state.progression_system.add_xp(state, xp)
    state.company.orders_completed = int(state.company.orders_completed) + 1
    state.company.daily_deliveries = int(state.company.daily_deliveries) + 1
    state.company.reputation = clampi(int(state.company.reputation) + int(definition.get("reputation", 1)), 0, 100)
    state.company.research_points = int(state.company.research_points) + 4 + int(definition.get("complexity", 1)) * 2
    state.progression_system.record_delivery(state, order, payout)
    state.market_system.record_contract_progress(state, order)
    state.achievement_system.check(state)
    state.add_log("Pedido %s entregue · %s · %s" % [order.get("code", "#000"), order.get("title", "Pedido"), state.format_money(payout)])
    state.notify("Pedido concluído", "%s foi entregue com qualidade %.0f%%." % [order.get("title", "Pedido"), quality * 100.0], "success")
    AudioManager.play_sfx("order_complete")
    state.changed()

func _find_order_index(state: Node, order_id: String) -> int:
    for index: int in range(state.orders.size()):
        if str(state.orders[index].get("id", "")) == order_id:
            return index
    return -1
