extends RefCounted

func reward_order(state: Node, order: Dictionary) -> int:
    var product: Dictionary = ContentDB.get_item("products", str(order.get("product_id", "")))
    var base: float = float(order.get("reward", product.get("base_reward", 0)))
    var quality: float = float(order.get("quality", 1.0))
    var market_index: float = float(state.market.get("price_index", 1.0))
    var research_bonus: float = 1.0 + float(state.get_research_bonus("revenue"))
    var total: int = int(round(base * quality * market_index * research_bonus))
    state.company.cash = float(state.company.cash) + total
    state.company.revenue_total = int(state.company.revenue_total) + total
    state.company.daily_revenue = int(state.company.daily_revenue) + total
    state.add_transaction("Receita", "Entrega de %s" % order.get("title", "pedido"), total)
    return total

func buy_supplies(state: Node, material_id: String, packs: int = 1) -> bool:
    var material: Dictionary = ContentDB.get_item("materials", material_id)
    if material.is_empty() or packs <= 0:
        return false
    var unit_cost: float = float(material.get("price", 0))
    unit_cost *= 1.0 - float(state.get_research_bonus("supply_cost"))
    if state.event_is_active("supply_cost"):
        unit_cost *= float(state.current_event.get("multiplier", 1.0))
    var total: int = int(round(unit_cost * packs))
    var current_stock := 0
    for stock_material: String in state.inventory:
        current_stock += int(state.inventory.get(stock_material, 0))
    var storage_capacity := 1200 + int(state.facility.get("expansions", 0)) * 500
    for installed_machine: Dictionary in state.machines:
        if str(installed_machine.get("machine_id", "")) == "warehouse_rack":
            storage_capacity += 650 * int(installed_machine.get("level", 1))
    var incoming: int = int(material.get("pack_size", 100)) * packs
    if current_stock + incoming > storage_capacity:
        state.notify("Almoxarifado cheio", "Capacidade atual: %d unidades. Amplie o estoque ou instale um almoxarifado." % storage_capacity, "warning")
        return false
    if float(state.company.cash) < total:
        state.notify("Caixa insuficiente", "Faltam %s para comprar esse lote." % state.format_money(total), "warning")
        return false
    state.company.cash = float(state.company.cash) - total
    var inventory: Dictionary = state.inventory
    inventory[material_id] = int(inventory.get(material_id, 0)) + incoming
    state.inventory = inventory
    state.add_transaction("Suprimentos", "Compra de %s (%d lote(s))" % [material.get("name", material_id), packs], -total)
    state.notify("Estoque atualizado", "%s: +%d unidades" % [material.get("name", material_id), int(material.get("pack_size", 100)) * packs], "success")
    return true

func close_day(state: Node) -> Dictionary:
    var payroll: int = 0
    for employee: Dictionary in state.staff:
        payroll += int(employee.get("wage", 0))
    var maintenance: int = 0
    for machine: Dictionary in state.machines:
        var definition: Dictionary = ContentDB.get_item("machines", str(machine.get("machine_id", "")))
        var condition_factor: float = 1.0 + (100.0 - float(machine.get("condition", 100.0))) / 300.0
        maintenance += int(round(float(definition.get("maintenance", 0)) * condition_factor))
    maintenance = int(round(maintenance * (1.0 - float(state.get_research_bonus("maintenance")))))
    var maintenance_staff_bonus: float = maxf(0.0, state.workforce_system.productivity_bonus(state, "maintenance"))
    maintenance = int(round(maintenance * (1.0 - maintenance_staff_bonus * 0.10)))
    if state.event_is_active("maintenance"):
        maintenance = int(round(maintenance * float(state.current_event.get("multiplier", 1.0))))
    var rent: int = 420 + int(state.facility.get("expansions", 0)) * 190
    var energy: int = 260 + state.machines.size() * 125
    if state.event_is_active("energy"):
        energy = int(round(energy * float(state.current_event.get("multiplier", 1.0))))
    var total: int = payroll + maintenance + rent + energy
    state.company.cash = float(state.company.cash) - total
    state.company.daily_expenses = total
    state.company.expenses_total = int(state.company.expenses_total) + total
    state.add_transaction("Folha", "Salários do turno", -payroll)
    state.add_transaction("Manutenção", "Manutenção preventiva", -maintenance)
    state.add_transaction("Infraestrutura", "Aluguel e energia", -(rent + energy))
    if float(state.company.cash) < 0:
        state.company.reputation = max(0, int(state.company.reputation) - 3)
        state.notify("Caixa negativo", "A empresa fechou o turno no vermelho. A reputação caiu.", "danger")
    return {"payroll": payroll, "maintenance": maintenance, "rent": rent, "energy": energy, "total": total}
