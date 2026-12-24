extends RefCounted

func place_machine(state: Node, machine_id: String, grid_x: int, grid_y: int) -> bool:
    var definition: Dictionary = ContentDB.get_item("machines", machine_id)
    if definition.is_empty():
        return false
    if int(state.company.level) < int(definition.get("unlock_level", 1)):
        state.notify("Equipamento bloqueado", "Disponível no nível %d." % int(definition.get("unlock_level", 1)), "warning")
        return false
    var width: int = int(state.facility.get("width", 8))
    var height: int = int(state.facility.get("height", 6))
    var footprint: Array = definition.get("size", [1, 1])
    var fw: int = int(footprint[0])
    var fh: int = int(footprint[1])
    if grid_x < 0 or grid_y < 0 or grid_x + fw > width or grid_y + fh > height:
        state.notify("Posição inválida", "Essa máquina não cabe nessa área.", "warning")
        return false
    if not _is_area_free(state, grid_x, grid_y, fw, fh):
        state.notify("Área ocupada", "Escolha uma área livre da planta.", "warning")
        return false
    var price: int = int(definition.get("price", 0))
    if float(state.company.cash) < price:
        state.notify("Caixa insuficiente", "A compra custa %s." % state.format_money(price), "warning")
        return false
    state.company.cash = float(state.company.cash) - price
    var instance := {
        "id": "mac_%05d" % int(state.next_id()),
        "machine_id": machine_id,
        "x": grid_x,
        "y": grid_y,
        "level": 1,
        "condition": 100.0,
        "assigned_order": "",
        "current_product": "",
        "installed_day": int(state.company.day)
    }
    state.machines.append(instance)
    state.add_transaction("Investimento", "Instalação: %s" % definition.get("name", machine_id), -price)
    state.add_log("Equipamento instalado: %s" % definition.get("name", machine_id))
    AudioManager.play_sfx("purchase")
    state.achievement_system.check(state)
    state.pending_machine_id = ""
    state.changed()
    return true

func expand(state: Node) -> bool:
    var cost: int = 8500 + int(state.facility.get("expansions", 0)) * 6200
    if float(state.company.cash) < cost:
        state.notify("Expansão indisponível", "A próxima ala custa %s." % state.format_money(cost), "warning")
        return false
    state.company.cash = float(state.company.cash) - cost
    state.facility.width = int(state.facility.get("width", 8)) + 2
    state.facility.height = int(state.facility.get("height", 6)) + 1
    state.facility.expansions = int(state.facility.get("expansions", 0)) + 1
    state.add_transaction("Expansão", "Ampliação do parque industrial", -cost)
    state.notify("Nova área liberada", "A planta ganhou espaço para novas instalações.", "success")
    state.changed()
    return true

func upgrade_machine(state: Node, instance_id: String) -> bool:
    for machine: Dictionary in state.machines:
        if str(machine.get("id", "")) == instance_id:
            var level: int = int(machine.get("level", 1))
            if level >= 5:
                return false
            var cost: int = 1800 * level * level
            if float(state.company.cash) < cost:
                state.notify("Upgrade indisponível", "Custo: %s." % state.format_money(cost), "warning")
                return false
            state.company.cash = float(state.company.cash) - cost
            machine.level = level + 1
            machine.condition = minf(100.0, float(machine.get("condition", 100.0)) + 20.0)
            state.add_transaction("Upgrade", "Melhoria de equipamento", -cost)
            state.notify("Equipamento aprimorado", "Nível %d instalado." % int(machine.level), "success")
            state.changed()
            return true
    return false

func repair_machine(state: Node, instance_id: String) -> bool:
    for machine: Dictionary in state.machines:
        if str(machine.get("id", "")) == instance_id:
            var missing: float = 100.0 - float(machine.get("condition", 100.0))
            var cost: int = int(round(missing * 28.0))
            if cost <= 0:
                state.notify("Manutenção em dia", "O equipamento não precisa de reparo.", "info")
                return false
            if float(state.company.cash) < cost:
                return false
            state.company.cash = float(state.company.cash) - cost
            machine.condition = 100.0
            state.add_transaction("Manutenção", "Reparo de equipamento", -cost)
            state.progression_system.update_goal(state, "repairs", 1)
            state.changed()
            return true
    return false

func _is_area_free(state: Node, x: int, y: int, w: int, h: int) -> bool:
    for machine: Dictionary in state.machines:
        var existing: Dictionary = ContentDB.get_item("machines", str(machine.get("machine_id", "")))
        var footprint: Array = existing.get("size", [1, 1])
        var ex: int = int(machine.get("x", 0))
        var ey: int = int(machine.get("y", 0))
        var ew: int = int(footprint[0])
        var eh: int = int(footprint[1])
        var overlap := x < ex + ew and x + w > ex and y < ey + eh and y + h > ey
        if overlap:
            return false
    return true
