extends RefCounted

func add_xp(state: Node, amount: int) -> void:
    state.company.xp = int(state.company.xp) + amount
    while int(state.company.xp) >= xp_to_next_level(int(state.company.level)):
        state.company.xp = int(state.company.xp) - xp_to_next_level(int(state.company.level))
        state.company.level = int(state.company.level) + 1
        state.company.cash = float(state.company.cash) + 2200 + int(state.company.level) * 450
        state.company.research_points = int(state.company.research_points) + 15
        state.notify("Nível da empresa aumentado!", "Nível %d · bônus de caixa e pesquisa liberados." % int(state.company.level), "success")
        state.add_log("Empresa alcançou o nível %d" % int(state.company.level))

func xp_to_next_level(level: int) -> int:
    return 240 + (level - 1) * 155 + int(pow(maxi(0, level - 1), 1.35) * 28.0)

func start_daily_goals(state: Node) -> void:
    var goal_pool: Array = [
        {"id":"deliver_4","title":"Ritmo de produção","description":"Entregue 4 pedidos durante o turno.","type":"deliveries","target":4,"progress":0,"reward_cash":1250,"reward_xp":35},
        {"id":"revenue_8k","title":"Meta comercial","description":"Fature R$ 8.000 em entregas.","type":"revenue","target":8000,"progress":0,"reward_cash":1400,"reward_xp":40},
        {"id":"quality_3","title":"Padrão de excelência","description":"Conclua 3 pedidos com qualidade de 95% ou mais.","type":"quality","target":3,"progress":0,"reward_cash":1700,"reward_xp":45},
        {"id":"research_12","title":"Aprender fazendo","description":"Acumule 12 pontos de pesquisa com entregas.","type":"research","target":12,"progress":0,"reward_cash":1100,"reward_xp":35},
        {"id":"contract_1","title":"Relacionamento B2B","description":"Conclua um contrato especial.","type":"contracts","target":1,"progress":0,"reward_cash":2000,"reward_xp":60},
        {"id":"repair_1","title":"Manutenção em dia","description":"Repare um equipamento abaixo de 80%.","type":"repairs","target":1,"progress":0,"reward_cash":900,"reward_xp":25}
    ]
    var guaranteed: Dictionary = goal_pool[0].duplicate(true)
    var optional: Array = goal_pool.slice(1)
    var can_repair := false
    for machine: Dictionary in state.machines:
        if float(machine.get("condition", 100.0)) < 82.0:
            can_repair = true
            break
    if not can_repair:
        for i: int in range(optional.size() - 1, -1, -1):
            if str(optional[i].get("type", "")) == "repairs":
                optional.remove_at(i)
    optional.shuffle()
    state.daily_goals = [guaranteed]
    for i: int in range(mini(2, optional.size())):
        state.daily_goals.append(optional[i].duplicate(true))

func record_delivery(state: Node, order: Dictionary, payout: int) -> void:
    update_goal(state, "deliveries", 1)
    update_goal(state, "revenue", payout)
    if float(order.get("quality", 1.0)) >= 0.95:
        update_goal(state, "quality", 1)
    var product: Dictionary = ContentDB.get_item("products", str(order.get("product_id", "")))
    update_goal(state, "research", 4 + int(product.get("complexity", 1)) * 2)
    check_daily_milestones(state)

func update_goal(state: Node, goal_type: String, amount: int) -> void:
    for goal: Dictionary in state.daily_goals:
        if str(goal.get("type", "")) != goal_type or bool(goal.get("completed", false)):
            continue
        goal.progress = min(int(goal.get("target", 0)), int(goal.get("progress", 0)) + amount)
        if int(goal.progress) >= int(goal.target):
            goal.completed = true
            var cash: int = int(goal.get("reward_cash", 0))
            state.company.cash = float(state.company.cash) + cash
            add_xp(state, int(goal.get("reward_xp", 0)))
            state.add_transaction("Meta diária", str(goal.get("title", "Meta")), cash)
            state.notify("Meta diária concluída", "%s · bônus de %s" % [goal.get("title", "Objetivo"), state.format_money(cash)], "success")
            check_daily_milestones(state)

func check_daily_milestones(state: Node) -> void:
    var all_complete := true
    for goal: Dictionary in state.daily_goals:
        if not bool(goal.get("completed", false)):
            all_complete = false
            break
    if all_complete and not bool(state.company.get("daily_perfect", false)):
        state.company.daily_perfect = true
        state.company.cash = float(state.company.cash) + 4500
        state.company.research_points = int(state.company.research_points) + 25
        state.notify("Turno perfeito!", "Todas as metas diárias foram concluídas. Bônus extra de R$ 4.500 + 25 RP.", "success")

func finish_day(state: Node) -> void:
    var completed := 0
    for goal: Dictionary in state.daily_goals:
        if bool(goal.get("completed", false)):
            completed += 1
    state.company.days_operated = int(state.company.days_operated) + 1
    state.company.last_day_score = completed
    state.company.week_score = int(state.company.week_score) + completed
    if int(state.company.day) % 7 == 0:
        if int(state.company.week_score) >= 14:
            state.company.cash = float(state.company.cash) + 12000
            state.company.reputation = clampi(int(state.company.reputation) + 5, 0, 100)
            state.notify("Bônus semanal", "A empresa bateu a meta de consistência semanal! +R$ 12.000 e +5 reputação.", "success")
        state.company.week_score = 0
