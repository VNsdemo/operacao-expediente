extends RefCounted

func generate_order(state: Node, product_id: String = "") -> Dictionary:
    var available: Array = ContentDB.get_items("products")
    if available.is_empty():
        return {}
    if product_id.is_empty():
        var compatible: Array = []
        for candidate: Dictionary in available:
            if _product_available(state, str(candidate.get("id", ""))):
                compatible.append(candidate)
        if compatible.is_empty():
            compatible.append(ContentDB.get_item("products", "labels_standard"))
        var index: int = state.rng.randi_range(0, compatible.size() - 1)
        product_id = str(compatible[index].get("id", ""))
    var product: Dictionary = ContentDB.get_item("products", product_id)
    if product.is_empty():
        return {}
    var range_values: Array = product.get("quantity_range", [1, 3])
    var quantity: int = state.rng.randi_range(int(range_values[0]), int(range_values[1]))
    var complexity: int = int(product.get("complexity", 1))
    var sales_bonus: float = maxf(0.0, state.workforce_system.productivity_bonus(state, "sales")) * 0.10
    var reward: int = int(round(float(product.get("base_reward", 1000)) * (0.8 + quantity * 0.28) * (1.0 + sales_bonus)))
    var serial: int = int(state.next_id())
    var deadline_delta: int = 250 + complexity * 150
    if state.event_is_active("deadline"):
        deadline_delta = int(float(deadline_delta) * float(state.current_event.get("multiplier", 1.0)))
    var order := {
        "id": "ord_%06d" % serial,
        "code": "OP-%04d" % (1000 + serial),
        "product_id": product_id,
        "title": str(product.get("name", "Novo pedido")),
        "client": _client_for_segment(str(product.get("segment", "Geral")), state),
        "segment": str(product.get("segment", "Geral")),
        "quantity": quantity,
        "reward": reward,
        "route": product.get("route", []).duplicate(),
        "step_index": 0,
        "stage_progress": 0.0,
        "status": "waiting",
        "processing_machine": "",
        "materials_consumed": false,
        "created_day": int(state.company.day),
        "created_minute": int(state.company.minute),
        "due_day": int(state.company.day) + (1 if deadline_delta + int(state.company.minute) > 1080 else 0),
        "due_minute": int((int(state.company.minute) + deadline_delta) % 1080),
        "priority": complexity,
        "quality": 1.0,
        "last_stage": ""
    }
    state.orders.append(order)
    state.company.orders_received = int(state.company.orders_received) + 1
    state.add_log("Novo pedido recebido: %s (%s)" % [order.code, order.title])
    return order

func tick_minute(state: Node) -> void:
    if int(state.company.minute) % 115 != 0:
        return
    var active_orders := 0
    for order: Dictionary in state.orders:
        if str(order.get("status", "")) not in ["completed", "failed", "cancelled"]:
            active_orders += 1
    var target: int = 5 + int(state.company.level) * 2
    if state.event_is_active("demand"):
        target += 3
    if active_orders < target:
        generate_order(state)
        state.changed()

func create_contract_offers(state: Node) -> void:
    var all: Array = ContentDB.get_items("contracts")
    var offers: Array = []
    var compatible: Array = []
    for contract: Dictionary in all:
        if _product_available(state, str(contract.get("product_id", ""))):
            compatible.append(contract)
    var shuffled: Array = compatible.duplicate()
    shuffled.shuffle()
    var offer_count: int = mini(6 if state.event_is_active("contracts") else 4, shuffled.size())
    for i: int in range(offer_count):
        var template: Dictionary = shuffled[i]
        var offer := template.duplicate(true)
        offer["status"] = "offered"
        offer["progress"] = 0
        offer["expires_day"] = int(state.company.day) + 2
        offers.append(offer)
    state.contract_offers = offers

func accept_contract(state: Node, contract_id: String) -> bool:
    if state.active_contracts.size() >= 3:
        state.notify("Limite de contratos", "Conclua ou abandone um contrato ativo antes de aceitar outro.", "warning")
        return false
    for index: int in range(state.contract_offers.size()):
        var offer: Dictionary = state.contract_offers[index]
        if str(offer.get("id", "")) == contract_id:
            offer.status = "active"
            offer.progress = 0
            offer.accepted_day = int(state.company.day)
            offer.expires_day = int(state.company.day) + int(offer.get("deadline_days", 2))
            state.active_contracts.append(offer.duplicate(true))
            state.contract_offers.remove_at(index)
            state.notify("Contrato aceito", "%s agora faz parte da sua carteira." % offer.get("client", "Cliente"), "success")
            state.changed()
            return true
    return false

func record_contract_progress(state: Node, order: Dictionary) -> void:
    for index: int in range(state.active_contracts.size()):
        var contract: Dictionary = state.active_contracts[index]
        if str(contract.get("product_id", "")) != str(order.get("product_id", "")):
            continue
        contract.progress = int(contract.get("progress", 0)) + int(order.get("quantity", 1))
        var target: int = int(contract.get("target_quantity", 1))
        if int(contract.progress) >= target:
            var reward: int = int(round(float(contract.get("reward", 0)) * (1.0 + float(state.get_research_bonus("contract_value")))))
            state.company.cash = float(state.company.cash) + reward
            state.company.reputation = clampi(int(state.company.reputation) + int(contract.get("reputation_reward", 0)), 0, 100)
            state.company.research_points = int(state.company.research_points) + 20
            state.company.contracts_completed = int(state.company.get("contracts_completed", 0)) + 1
            state.achievement_system.check(state)
            state.progression_system.update_goal(state, "contracts", 1)
            state.add_transaction("Contrato", "Contrato concluído: %s" % contract.get("title", "Contrato"), reward)
            state.add_log("Contrato concluído: %s" % contract.get("title", "Contrato"))
            state.notify("Contrato concluído!", "%s · bônus de %s" % [contract.get("client", "Cliente"), state.format_money(reward)], "success")
            state.active_contracts.remove_at(index)
            break

func close_day(state: Node) -> void:
    for index: int in range(state.orders.size()):
        var order: Dictionary = state.orders[index]
        if str(order.get("status", "")) in ["completed", "failed", "cancelled"]:
            continue
        if int(order.get("due_day", 0)) <= int(state.company.day) and int(order.get("due_minute", 1080)) <= 1080:
            order.status = "failed"
            var processing_machine: String = str(order.get("processing_machine", ""))
            order.processing_machine = ""
            for machine: Dictionary in state.machines:
                if str(machine.get("id", "")) == processing_machine or str(machine.get("assigned_order", "")) == str(order.get("id", "")):
                    machine.assigned_order = ""
                    machine.current_product = ""
            state.company.reputation = max(0, int(state.company.reputation) - 2)
            state.add_log("Prazo perdido: %s" % order.get("code", "Pedido"))
    for index: int in range(state.active_contracts.size() - 1, -1, -1):
        var contract: Dictionary = state.active_contracts[index]
        if int(contract.get("expires_day", state.company.day + 1)) <= int(state.company.day):
            state.active_contracts.remove_at(index)
            state.company.reputation = max(0, int(state.company.reputation) - 4)
            state.notify("Contrato expirado", "%s não foi concluído a tempo." % contract.get("title", "Contrato"), "danger")

func _product_available(state: Node, product_id: String) -> bool:
    var product: Dictionary = ContentDB.get_item("products", product_id)
    if product.is_empty():
        return false
    var installed_processes: Array = []
    for machine: Dictionary in state.machines:
        var definition: Dictionary = ContentDB.get_item("machines", str(machine.get("machine_id", "")))
        for process_id: String in definition.get("processes", []):
            if not installed_processes.has(process_id):
                installed_processes.append(process_id)
    for process_id: String in product.get("route", []):
        if not installed_processes.has(process_id):
            return false
    return true

func _client_for_segment(segment: String, state: Node) -> String:
    var clients: Dictionary = {
        "Varejo": ["Mercado Ponto Certo", "Casa Verde", "Rede Aurora", "Empório do Vale"],
        "Cosméticos": ["Ateliê Botânico", "Essenza Lab", "Flor de Lótus"],
        "Eventos": ["Circuito de Eventos", "Viva Produções", "Arena 360"],
        "Alimentos": ["Sabor da Serra", "Grão Nobre", "Fazenda Bela Vista"],
        "Marketing": ["Estúdio Vértice", "Agência Norte", "Ponto Criativo"],
        "B2B": ["Grupo Horizonte", "Nexum Business", "Orbe Corp"]
    }
    var choices: Array = clients.get(segment, ["Cliente independente", "Grupo Comercial", "Parceiro Local"])
    return str(choices[state.rng.randi_range(0, choices.size() - 1)])
