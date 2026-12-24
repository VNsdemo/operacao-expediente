extends Node

signal state_changed
signal notification_added(title: String, message: String, kind: String)

const EconomySystem = preload("res://scripts/domain/economy_system.gd")
const WorkforceSystem = preload("res://scripts/domain/workforce_system.gd")
const ProductionSystem = preload("res://scripts/domain/production_system.gd")
const ResearchSystem = preload("res://scripts/domain/research_system.gd")
const FacilitySystem = preload("res://scripts/domain/facility_system.gd")
const MarketSystem = preload("res://scripts/domain/market_system.gd")
const EventSystem = preload("res://scripts/domain/event_system.gd")
const ProgressionSystem = preload("res://scripts/domain/progression_system.gd")
const AchievementSystem = preload("res://scripts/domain/achievement_system.gd")

var economy_system: RefCounted
var workforce_system: RefCounted
var production_system: RefCounted
var research_system: RefCounted
var facility_system: RefCounted
var market_system: RefCounted
var event_system: RefCounted
var progression_system: RefCounted
var achievement_system: RefCounted

var company: Dictionary = {}
var facility: Dictionary = {}
var machines: Array = []
var staff: Array = []
var orders: Array = []
var inventory: Dictionary = {}
var market: Dictionary = {}
var completed_research: Array = []
var unlocked_achievements: Array = []
var contract_offers: Array = []
var active_contracts: Array = []
var daily_goals: Array = []
var transactions: Array = []
var operation_log: Array = []
var current_event: Dictionary = {}
var notifications: Array = []
var pending_machine_id: String = ""
var factory_revision: int = 0
var id_counter: int = 100
var simulation_speed: float = 1.0
var rng := RandomNumberGenerator.new()
var initialized := false

func _ready() -> void:
    economy_system = EconomySystem.new()
    workforce_system = WorkforceSystem.new()
    production_system = ProductionSystem.new()
    research_system = ResearchSystem.new()
    facility_system = FacilitySystem.new()
    market_system = MarketSystem.new()
    event_system = EventSystem.new()
    progression_system = ProgressionSystem.new()
    achievement_system = AchievementSystem.new()
    rng.randomize()
    new_company()
    initialized = true
    call_deferred("_load_saved_company")

func _load_saved_company() -> void:
    SaveManager.load_game()

func new_company() -> void:
    id_counter = 100
    company = {
        "name": "Expediente Gráfico",
        "cash": 24500.0,
        "revenue_total": 0,
        "expenses_total": 0,
        "daily_revenue": 0,
        "daily_expenses": 0,
        "last_day_revenue": 0,
        "last_day_expenses": 0,
        "last_day_deliveries": 0,
        "day": 1,
        "minute": 480,
        "level": 1,
        "xp": 0,
        "reputation": 24,
        "research_points": 18,
        "orders_received": 0,
        "orders_completed": 0,
        "contracts_completed": 0,
        "daily_deliveries": 0,
        "days_operated": 0,
        "last_day_score": 0,
        "week_score": 0,
        "daily_perfect": false,
        "campaign_milestone": 0
    }
    facility = {"width": 8, "height": 6, "expansions": 0, "name": "Unidade Central", "district": "Distrito Industrial"}
    machines = [
        _machine_instance("prepress_desk", 2, 2),
        _machine_instance("digital_press", 4, 2),
        _machine_instance("finishing_table", 2, 4),
        _machine_instance("packing_station", 4, 4)
    ]
    staff = [
        _employee("Lia Martins", "designer", 72, 86, 225, "Metódica"),
        _employee("Caio Reis", "operator", 68, 82, 270, "Ágil"),
        _employee("Marina Nunes", "finisher", 66, 88, 210, "Cuidadosa"),
        _employee("Breno Costa", "logistics", 61, 80, 185, "Versátil")
    ]
    orders = []
    inventory = {"paper": 360, "ink": 300, "film": 180, "adhesive": 120}
    market = {"price_index": 1.0, "demand_index": 1.0, "sentiment": 52, "last_update_day": 1}
    completed_research = []
    unlocked_achievements = []
    contract_offers = []
    active_contracts = []
    daily_goals = []
    transactions = []
    operation_log = []
    current_event = {}
    notifications = []
    pending_machine_id = ""
    factory_revision += 1
    company.research_points = 18
    for i: int in range(4):
        market_system.generate_order(self, "" if i != 0 else "labels_standard")
    market_system.create_contract_offers(self)
    progression_system.start_daily_goals(self)
    achievement_system.check(self)
    add_log("Unidade inaugurada. Primeiro turno iniciado às 08:00.")
    changed()

func _machine_instance(machine_id: String, x: int, y: int) -> Dictionary:
    return {"id": "mac_%05d" % int(next_id()), "machine_id": machine_id, "x": x, "y": y, "level": 1, "condition": 100.0, "assigned_order": "", "current_product": "", "installed_day": 1}

func _employee(employee_name: String, role_id: String, skill: int, morale: int, wage: int, employee_trait: String) -> Dictionary:
    return {"id": "emp_%05d" % int(next_id()), "name": employee_name, "role": role_id, "skill": skill, "morale": morale, "stamina": 100.0, "wage": wage, "experience": 0, "trait": employee_trait, "days_employed": 0}

func next_id() -> int:
    id_counter += 1
    return id_counter

func changed() -> void:
    state_changed.emit()

func notify(title: String, message: String, kind: String = "info") -> void:
    var item := {"title": title, "message": message, "kind": kind, "day": int(company.get("day", 1)), "minute": int(company.get("minute", 480))}
    notifications.push_front(item)
    while notifications.size() > 12:
        notifications.pop_back()
    notification_added.emit(title, message, kind)
    if kind != "info":
        AudioManager.play_sfx("notification", -10.0)

func add_log(message: String) -> void:
    operation_log.push_front({"message": message, "day": int(company.get("day", 1)), "minute": int(company.get("minute", 480))})
    while operation_log.size() > 35:
        operation_log.pop_back()

func add_transaction(category: String, description: String, amount: int) -> void:
    transactions.push_front({"day": int(company.get("day", 1)), "category": category, "description": description, "amount": amount})
    while transactions.size() > 80:
        transactions.pop_back()

func format_money(value: float) -> String:
    var negative := value < 0.0
    var raw: String = str(int(round(absf(value))))
    var formatted := ""
    var count := 0
    for index: int in range(raw.length() - 1, -1, -1):
        formatted = raw.substr(index, 1) + formatted
        count += 1
        if count == 3 and index > 0:
            formatted = "." + formatted
            count = 0
    return ("-" if negative else "") + "R$ " + formatted

func format_clock() -> String:
    var minute: int = int(company.get("minute", 480))
    return "%02d:%02d" % [int(minute / 60), minute % 60]

func get_research_bonus(effect_id: String) -> float:
    return research_system.bonus(self, effect_id)

func event_is_active(effect_id: String) -> bool:
    return event_system.event_is_active(self, effect_id)

func set_speed(value: float) -> void:
    simulation_speed = value
    changed()

func begin_machine_placement(machine_id: String) -> void:
    pending_machine_id = machine_id
    notify("Modo construção", "Clique em uma área livre da fábrica para posicionar o equipamento.", "info")
    changed()

func place_machine_at(x: int, y: int) -> bool:
    if pending_machine_id.is_empty():
        return false
    return facility_system.place_machine(self, pending_machine_id, x, y)

func hire(role_id: String) -> bool:
    return workforce_system.hire(self, role_id)

func buy_material(material_id: String, packs: int = 1) -> bool:
    return economy_system.buy_supplies(self, material_id, packs)

func advance_minute() -> void:
    if not initialized:
        return
    company.minute = int(company.minute) + 1
    workforce_system.tick_minute(self)
    production_system.tick_minute(self)
    market_system.tick_minute(self)
    event_system.tick_minute(self)
    if int(company.minute) >= 1080:
        close_day()

func close_day() -> void:
    var summary: Dictionary = economy_system.close_day(self)
    market_system.close_day(self)
    workforce_system.close_shift(self)
    progression_system.finish_day(self)
    var delivered: int = int(company.daily_deliveries)
    var revenue: int = int(company.daily_revenue)
    company.last_day_revenue = revenue
    company.last_day_expenses = int(summary.total)
    company.last_day_deliveries = delivered
    company.day = int(company.day) + 1
    company.minute = 480
    company.daily_deliveries = 0
    company.daily_revenue = 0
    company.daily_expenses = 0
    company.daily_perfect = false
    market.price_index = clampf(float(market.get("price_index", 1.0)) + rng.randf_range(-0.035, 0.035), 0.88, 1.18)
    market.demand_index = clampf(float(market.get("demand_index", 1.0)) + rng.randf_range(-0.06, 0.06), 0.78, 1.28)
    market.sentiment = clampi(int(market.get("sentiment", 50)) + (1 if delivered >= 4 else -1), 0, 100)
    market.last_update_day = int(company.day)
    progression_system.start_daily_goals(self)
    event_system.start_day(self)
    market_system.create_contract_offers(self)
    achievement_system.check(self)
    add_log("Turno fechado · %d entregas · %s de faturamento · despesas %s" % [delivered, format_money(revenue), format_money(int(summary.total))])
    notify("Dia %d iniciado" % int(company.day), "Ontem: %d entregas, %s em receita e %s em despesas." % [delivered, format_money(revenue), format_money(int(summary.total))], "success")
    AudioManager.play_sfx("day_close")
    SaveManager.save_game()
    changed()

func save_data() -> Dictionary:
    return {
        "save_version": 1,
        "company": company,
        "facility": facility,
        "machines": machines,
        "staff": staff,
        "orders": orders,
        "inventory": inventory,
        "market": market,
        "completed_research": completed_research,
        "unlocked_achievements": unlocked_achievements,
        "contract_offers": contract_offers,
        "active_contracts": active_contracts,
        "daily_goals": daily_goals,
        "transactions": transactions,
        "operation_log": operation_log,
        "current_event": current_event,
        "id_counter": id_counter
    }

func apply_save_data(data: Dictionary) -> bool:
    if int(data.get("save_version", 0)) != 1:
        return false
    for key: String in ["company", "facility", "machines", "staff", "orders", "inventory", "market", "completed_research", "unlocked_achievements", "contract_offers", "active_contracts", "daily_goals", "transactions", "operation_log", "current_event"]:
        if data.has(key):
            set(key, data[key])
    id_counter = int(data.get("id_counter", 100))
    pending_machine_id = ""
    factory_revision += 1
    changed()
    return true
