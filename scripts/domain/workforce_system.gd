extends RefCounted

const FIRST_NAMES := ["Lia", "Caio", "Marina", "Rafael", "Breno", "Joana", "Davi", "Nina", "Theo", "Bianca", "Ivo", "Maya", "Enzo", "Clara", "Otávio", "Luna", "Pedro", "Cecília"]
const LAST_NAMES := ["Martins", "Nunes", "Reis", "Azevedo", "Costa", "Ramos", "Moura", "Lima", "Pires", "Faria", "Barros", "Campos", "Duarte", "Freitas", "Alves", "Prado"]

func hire(state: Node, role_id: String) -> bool:
    var role: Dictionary = ContentDB.get_item("staff_roles", role_id)
    if role.is_empty():
        return false
    var hire_cost: int = int(role.get("hire_cost", 0))
    if float(state.company.cash) < hire_cost:
        state.notify("Contratação não realizada", "O caixa não cobre o custo de admissão.", "warning")
        return false
    state.company.cash = float(state.company.cash) - hire_cost
    var rng: RandomNumberGenerator = state.rng
    var employee := {
        "id": "emp_%05d" % int(state.next_id()),
        "name": FIRST_NAMES[rng.randi_range(0, FIRST_NAMES.size() - 1)] + " " + LAST_NAMES[rng.randi_range(0, LAST_NAMES.size() - 1)],
        "role": role_id,
        "skill": rng.randi_range(int(role.get("skill_min", 45)), int(role.get("skill_max", 80))),
        "morale": rng.randi_range(70, 92),
        "stamina": 100.0,
        "wage": int(role.get("wage", 200)),
        "experience": 0,
        "trait": ["Metódico", "Ágil", "Cuidadoso", "Versátil", "Focado"][rng.randi_range(0, 4)],
        "days_employed": 0
    }
    state.staff.append(employee)
    state.add_transaction("Admissão", "Contratação: %s" % employee.name, -hire_cost)
    state.notify("Nova contratação", "%s entrou para a equipe como %s." % [employee.name, role.get("name", role_id)], "success")
    AudioManager.play_sfx("purchase")
    state.achievement_system.check(state)
    state.changed()
    return true

func dismiss(state: Node, employee_id: String) -> bool:
    for index: int in range(state.staff.size()):
        if str(state.staff[index].get("id", "")) == employee_id:
            var employee: Dictionary = state.staff[index]
            state.staff.remove_at(index)
            state.notify("Desligamento", "%s saiu da empresa." % employee.get("name", "Colaborador"), "info")
            state.changed()
            return true
    return false

func train(state: Node, employee_id: String) -> bool:
    var cost := 900
    if float(state.company.cash) < cost:
        state.notify("Treinamento indisponível", "Caixa insuficiente para esse treinamento.", "warning")
        return false
    for employee: Dictionary in state.staff:
        if str(employee.get("id", "")) == employee_id:
            if int(employee.get("skill", 0)) >= 98:
                state.notify("Treinamento concluído", "Esse colaborador já está no nível máximo.", "info")
                return false
            state.company.cash = float(state.company.cash) - cost
            employee.skill = min(100, int(employee.skill) + 8)
            employee.morale = min(100, int(employee.morale) + 4)
            state.add_transaction("Treinamento", "Capacitação de %s" % employee.name, -cost)
            state.notify("Capacitação concluída", "%s ganhou +8 de habilidade." % employee.name, "success")
            state.changed()
            return true
    return false

func productivity_bonus(state: Node, role_id: String) -> float:
    var best_skill: float = 0.0
    var best_morale: float = 70.0
    for employee: Dictionary in state.staff:
        if str(employee.get("role", "")) == role_id:
            var energy_factor: float = float(employee.get("stamina", 100.0)) / 100.0
            var effective: float = float(employee.get("skill", 50)) * (0.45 + float(employee.get("morale", 70)) / 400.0 + energy_factor * 0.40)
            if effective > best_skill:
                best_skill = effective
                best_morale = float(employee.get("morale", 70))
    if best_skill <= 0.0:
        return -0.12
    return clampf(best_skill / 100.0 * 0.34 + (best_morale - 70.0) / 500.0, -0.12, 0.42)

func tick_minute(state: Node) -> void:
    if int(state.company.minute) < 1080:
        for employee: Dictionary in state.staff:
            employee.stamina = maxf(35.0, float(employee.get("stamina", 100.0)) - 0.055)

func close_shift(state: Node) -> void:
    for employee: Dictionary in state.staff:
        employee.days_employed = int(employee.get("days_employed", 0)) + 1
        var stamina: float = float(employee.get("stamina", 100.0))
        var morale: float = float(employee.get("morale", 80.0))
        if stamina < 55.0:
            morale = maxf(20.0, morale - 3.0)
        else:
            morale = minf(100.0, morale + 1.0)
        employee.morale = morale
        employee.stamina = 100.0
