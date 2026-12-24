extends Control

const UITheme = preload("res://scripts/ui/ui_theme.gd")
const FactoryBoardScene = preload("res://scenes/components/factory_board.tscn")

var current_page := "overview"
var selected_machine_id := ""
var page_root: VBoxContainer
var top_cash: Label
var top_level_label: Label
var top_research: Label
var top_clock: Label
var toast_label: Label
var nav_buttons: Dictionary = {}
var refresh_accumulator := 0.0
var reset_dialog: ConfirmationDialog
var _layout_signature := -1
var tutorial_layer: Control
var tutorial_index := 0
var tutorial_previous_speed := 1.0
var tutorial_title: Label
var tutorial_body: Label
var tutorial_progress: ProgressBar
var tutorial_next_button: Button
var tutorial_is_open := false

const TUTORIAL_STEPS := [
	{"title":"Sua fábrica já está pronta", "body":"Você começa com máquinas, equipe, materiais e pedidos. A produção acontece automaticamente enquanto o relógio avança. Seu trabalho é acompanhar a operação e resolver problemas — não ligar cada máquina manualmente.", "page":"overview"},
	{"title":"Veja tudo acontecendo", "body":"No Chão de fábrica você acompanha máquinas e funcionários. O brilho verde indica uma máquina trabalhando; clique em uma máquina no mapa para ver sua condição e o pedido em andamento.", "page":"floor"},
	{"title":"Quando algo parar, veja o motivo", "body":"Em Pedidos você acompanha a fila. Se um pedido estiver aguardando material, abra Mercado e reponha o estoque. Se uma máquina estiver desgastada, vá em Instalações para reparar.", "page":"production"},
	{"title":"Você controla o ritmo", "body":"No topo, Ⅱ pausa o turno; 1× é a velocidade normal; 2× e 4× aceleram. Comece em 1×, observe a fábrica e faça ajustes apenas quando aparecer um problema. Boa gestão!", "page":"overview"}
]

const NAV_ITEMS := [
	{"id":"overview", "icon":"⌂", "label":"Início", "group":"CENTRAL"},
	{"id":"floor", "icon":"▦", "label":"Chão de fábrica", "group":"OPERAÇÕES"},
	{"id":"production", "icon":"≋", "label":"Pedidos", "group":"OPERAÇÕES"},
	{"id":"factory", "icon":"⚙", "label":"Instalações", "group":"OPERAÇÕES"},
	{"id":"staff", "icon":"♙", "label":"Equipe", "group":"GESTÃO"},
	{"id":"research", "icon":"⚗", "label":"Pesquisa", "group":"GESTÃO"},
	{"id":"market", "icon":"▣", "label":"Mercado", "group":"GESTÃO"},
	{"id":"finance", "icon":"▤", "label":"Financeiro", "group":"GESTÃO"},
	{"id":"achievements", "icon":"★", "label":"Conquistas", "group":"GESTÃO"}
]

func _ready() -> void:
	theme = UITheme.build()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_shell()
	GameState.state_changed.connect(_on_state_changed)
	GameState.notification_added.connect(_on_notification)
	Simulation.speed_changed.connect(_update_speed_controls)
	Simulation.minute_advanced.connect(_on_minute_advanced)
	resized.connect(_on_root_resized)
	_navigate("overview")
	_update_topbar()
	call_deferred("_on_root_resized")
	call_deferred("_start_tutorial_if_new")

func _process(delta: float) -> void:
	refresh_accumulator += delta
	if refresh_accumulator >= 0.4:
		refresh_accumulator = 0.0
		_update_topbar()

func _build_shell() -> void:
	var background := ColorRect.new()
	background.color = Color("#0b1320")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var horizontal := HBoxContainer.new()
	horizontal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	horizontal.add_theme_constant_override("separation", 0)
	add_child(horizontal)

	var sidebar := PanelContainer.new()
	sidebar.custom_minimum_size = Vector2(238, 0)
	sidebar.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sidebar.add_theme_stylebox_override("panel", _style(Color("#101b2b"), Color("#26364b"), 0))
	horizontal.add_child(sidebar)

	var side_margin := MarginContainer.new()
	side_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side_margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side_margin.add_theme_constant_override("margin_left", 14)
	side_margin.add_theme_constant_override("margin_right", 14)
	side_margin.add_theme_constant_override("margin_top", 20)
	side_margin.add_theme_constant_override("margin_bottom", 14)
	sidebar.add_child(side_margin)
	var side_column := VBoxContainer.new()
	side_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side_column.add_theme_constant_override("separation", 12)
	side_margin.add_child(side_column)

	var brand_row := HBoxContainer.new()
	brand_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brand_row.add_theme_constant_override("separation", 10)
	side_column.add_child(brand_row)
	var logo := TextureRect.new()
	logo.custom_minimum_size = Vector2(42, 42)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.texture = load("res://assets/ui/oe_logo.svg")
	brand_row.add_child(logo)
	var brand_text := VBoxContainer.new()
	brand_text.custom_minimum_size.x = 148
	brand_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brand_text.add_theme_constant_override("separation", 1)
	brand_row.add_child(brand_text)
	brand_text.add_child(_label("OPERAÇÃO", 12, Color("#f2f6fc"), true))
	brand_text.add_child(_label("EXPEDIENTE", 12, Color("#74a9e4"), true))
	brand_text.add_child(_label("GESTÃO DE PRODUÇÃO", 8, Color("#70839c"), true))

	var company_panel := PanelContainer.new()
	company_panel.custom_minimum_size.x = 190
	company_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	company_panel.add_theme_stylebox_override("panel", _style(Color("#17263a"), Color("#30465f"), 9))
	side_column.add_child(company_panel)
	var company_inner := VBoxContainer.new()
	company_inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	company_inner.add_theme_constant_override("separation", 4)
	company_inner.add_theme_constant_override("margin_left", 2)
	company_inner.add_theme_constant_override("margin_right", 2)
	company_inner.add_theme_constant_override("margin_top", 2)
	company_inner.add_theme_constant_override("margin_bottom", 2)
	company_panel.add_child(company_inner)
	company_inner.add_child(_label("UNIDADE CENTRAL", 9, Color("#8fa7c3"), true))
	company_inner.add_child(_label("%s" % GameState.company.get("name", "Expediente Gráfico"), 13, Color("#f4f7fb"), true))

	for nav_group: String in ["CENTRAL", "OPERAÇÕES", "GESTÃO"]:
		var group_label := _label(nav_group, 9, Color("#637890"), true)
		group_label.add_theme_constant_override("margin_left", 4)
		side_column.add_child(group_label)
		for item: Dictionary in NAV_ITEMS:
			if str(item.group) != nav_group:
				continue
			var button := Button.new()
			button.text = "%s    %s" % [item.icon, item.label]
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.custom_minimum_size = Vector2(0, 40)
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			button.add_theme_font_size_override("font_size", 12)
			button.pressed.connect(func(): AudioManager.play_sfx("ui_click", -12.0))
			button.pressed.connect(_navigate.bind(str(item.id)))
			side_column.add_child(button)
			nav_buttons[item.id] = button

	var side_spacer := Control.new()
	side_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side_column.add_child(side_spacer)
	var tip := PanelContainer.new()
	tip.add_theme_stylebox_override("panel", _style(Color("#152840"), Color("#2c4a68"), 9))
	side_column.add_child(tip)
	var tip_box := VBoxContainer.new()
	tip_box.add_theme_constant_override("separation", 5)
	tip.add_child(tip_box)
	tip_box.add_child(_label("DICA DO GERENTE", 9, Color("#7faee4"), true))
	tip_box.add_child(_label("Funcionários experientes aceleram as etapas. Treine a equipe antes de comprar máquinas caras.", 10, Color("#b4c5d9")))
	var tutorial_button := Button.new()
	tutorial_button.text = "▶  Ajuda e tutorial"
	tutorial_button.custom_minimum_size.y = 36
	tutorial_button.pressed.connect(_open_tutorial)
	side_column.add_child(tutorial_button)
	var reset_button := Button.new()
	reset_button.text = "Reiniciar unidade"
	reset_button.custom_minimum_size.y = 34
	reset_button.pressed.connect(_confirm_reset)
	side_column.add_child(reset_button)
	side_column.add_child(_label("CENTRAL OPERACIONAL\nDados locais · unidade ativa", 8, Color("#647990")))

	var right_column := VBoxContainer.new()
	right_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_column.add_theme_constant_override("separation", 0)
	horizontal.add_child(right_column)

	var topbar := PanelContainer.new()
	topbar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topbar.custom_minimum_size.y = 70
	topbar.add_theme_stylebox_override("panel", _style(Color("#111d2d"), Color("#26364b"), 0))
	right_column.add_child(topbar)
	var top_margin := MarginContainer.new()
	top_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_margin.add_theme_constant_override("margin_left", 24)
	top_margin.add_theme_constant_override("margin_right", 22)
	top_margin.add_theme_constant_override("margin_top", 10)
	top_margin.add_theme_constant_override("margin_bottom", 10)
	topbar.add_child(top_margin)
	var top_row := HFlowContainer.new()
	top_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_theme_constant_override("h_separation", 10)
	top_row.add_theme_constant_override("v_separation", 8)
	top_margin.add_child(top_row)
	var crumb_box := VBoxContainer.new()
	crumb_box.custom_minimum_size.x = 180
	crumb_box.add_theme_constant_override("separation", 2)
	top_row.add_child(crumb_box)
	crumb_box.add_child(_label("CENTRAL DE OPERAÇÕES", 8, Color("#6f89a7"), true))
	top_clock = _label("DIA 01 · 08:00", 15, Color("#e8f0fb"), true)
	crumb_box.add_child(top_clock)
	top_cash = _label("R$ 0", 15, Color("#79d6ac"), true)
	top_row.add_child(_top_chip("CAIXA", top_cash))
	top_level_label = _label("NÍVEL 1", 13, Color("#8eb8fa"), true)
	top_row.add_child(_top_chip("EMPRESA", top_level_label))
	top_research = _label("0 RP", 13, Color("#d4b1ff"), true)
	top_row.add_child(_top_chip("PESQUISA", top_research))
	var speed_box := HBoxContainer.new()
	speed_box.custom_minimum_size.x = 160
	speed_box.add_theme_constant_override("separation", 4)
	top_row.add_child(speed_box)
	for speed_option: Dictionary in [{"value":0.0,"text":"Ⅱ"},{"value":1.0,"text":"1×"},{"value":2.0,"text":"2×"},{"value":4.0,"text":"4×"}]:
		var speed_button := Button.new()
		speed_button.text = str(speed_option.text)
		speed_button.custom_minimum_size = Vector2(38, 34)
		speed_button.pressed.connect(_set_speed.bind(float(speed_option.value)))
		speed_box.add_child(speed_button)

	var content_scroll := ScrollContainer.new()
	content_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_column.add_child(content_scroll)
	var content_margin := MarginContainer.new()
	content_margin.add_theme_constant_override("margin_left", 24)
	content_margin.add_theme_constant_override("margin_right", 24)
	content_margin.add_theme_constant_override("margin_top", 22)
	content_margin.add_theme_constant_override("margin_bottom", 26)
	content_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_scroll.add_child(content_margin)
	page_root = VBoxContainer.new()
	page_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page_root.add_theme_constant_override("separation", 16)
	content_margin.add_child(page_root)

	toast_label = _label("", 11, Color("#b8d5f5"), true)
	toast_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	toast_label.position = Vector2(-340, 84)
	toast_label.custom_minimum_size = Vector2(320, 36)
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	toast_label.add_theme_color_override("font_color", Color("#9fd8bd"))
	add_child(toast_label)

	reset_dialog = ConfirmationDialog.new()
	reset_dialog.title = "Reiniciar unidade"
	reset_dialog.dialog_text = "Isso apagará os dados locais desta unidade e criará uma nova operação. Deseja continuar?"
	reset_dialog.confirmed.connect(_reset_company)
	add_child(reset_dialog)

func _top_chip(caption: String, value_label: Label) -> Control:
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = 100
	panel.add_theme_stylebox_override("panel", _style(Color("#17263a"), Color("#2b4058"), 8))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 1)
	panel.add_child(box)
	box.add_child(_label(caption, 8, Color("#8097b3"), true))
	box.add_child(value_label)
	return panel

func _navigate(page_id: String) -> void:
	current_page = page_id
	for id: String in nav_buttons:
		var button: Button = nav_buttons[id]
		if id == current_page:
			button.add_theme_color_override("font_color", Color("#9dc7ff"))
			button.add_theme_stylebox_override("normal", _style(Color("#243b57"), Color("#527cb7"), 8))
		else:
			button.remove_theme_color_override("font_color")
			button.remove_theme_stylebox_override("normal")
	_render_page()
	if is_instance_valid(page_root):
		page_root.modulate.a = 0.0
		var page_tween := create_tween()
		page_tween.tween_property(page_root, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _render_page() -> void:
	if page_root == null:
		return
	for child: Node in page_root.get_children():
		page_root.remove_child(child)
		child.queue_free()
	match current_page:
		"overview": _build_overview()
		"floor": _build_live_floor()
		"factory": _build_factory()
		"production": _build_production()
		"staff": _build_staff()
		"research": _build_research()
		"market": _build_market()
		"finance": _build_finance()
		"achievements": _build_achievements()
		_: _build_overview()

func _build_overview() -> void:
	_page_header("Seu turno, sem complicação.", "A produção roda sozinha enquanto o relógio avança. Você cuida dos pedidos, materiais, equipe e máquinas.", "CENTRAL DO TURNO")
	_build_next_action_panel()
	var quick_links := HBoxContainer.new()
	quick_links.add_theme_constant_override("separation", 8)
	quick_links.add_child(_button("Ver chão de fábrica", _navigate.bind("floor")))
	quick_links.add_child(_button("Abrir pedidos", _navigate.bind("production")))
	quick_links.add_child(_button("Ver equipe", _navigate.bind("staff")))
	page_root.add_child(quick_links)
	var stats := GridContainer.new()
	stats.columns = _content_columns(4, 210.0)
	stats.add_theme_constant_override("h_separation", 12)
	stats.add_theme_constant_override("v_separation", 12)
	page_root.add_child(stats)
	_stat_card(stats, "CAIXA DISPONÍVEL", GameState.format_money(float(GameState.company.cash)), "Saldo atual", Color("#74d5a8"))
	_stat_card(stats, "PEDIDOS ENTREGUES", str(GameState.company.orders_completed), "Desde a inauguração", Color("#8eb8fa"))
	_stat_card(stats, "REPUTAÇÃO", "%d / 100" % int(GameState.company.reputation), "Confiança do mercado", Color("#e4c17d"))
	_stat_card(stats, "PESQUISA", "%d RP" % int(GameState.company.research_points), "Pontos para tecnologias", Color("#c4a6f3"))

	var main_grid := GridContainer.new()
	main_grid.columns = _content_columns(2, 340.0)
	main_grid.add_theme_constant_override("h_separation", 14)
	main_grid.add_theme_constant_override("v_separation", 14)
	page_root.add_child(main_grid)

	var goals_box := _section(main_grid, "OBJETIVOS DO TURNO", "Três metas renovadas a cada novo dia da empresa.")
	for goal: Dictionary in GameState.daily_goals:
		_goal_row(goals_box, goal)
	var event_box := _section(main_grid, "MERCADO & ACONTECIMENTOS", "O ambiente do mercado muda ao longo da campanha.")
	if GameState.current_event.is_empty():
		event_box.add_child(_label("Nenhum evento especial neste momento. Acompanhe o mercado e mantenha a operação eficiente.", 11, Color("#a9b8cb")))
	else:
		event_box.add_child(_label("%s" % GameState.current_event.get("title", "Evento"), 14, Color("#f0cd87"), true))
		event_box.add_child(_label(str(GameState.current_event.get("description", "")), 11, Color("#a9b8cb")))
		event_box.add_child(_label("Tempo restante: %d min" % int(GameState.current_event.get("remaining_minutes", 0)), 10, Color("#7f9ab8")))
	event_box.add_child(HSeparator.new())
	event_box.add_child(_label("Índice de demanda: %.0f%%" % (float(GameState.market.get("demand_index", 1.0)) * 100.0), 11, Color("#b5c7dd")))
	event_box.add_child(_label("Índice de preço: %.0f%%" % (float(GameState.market.get("price_index", 1.0)) * 100.0), 11, Color("#b5c7dd")))

	var factory_box := _section(page_root, "MÁQUINAS INSTALADAS", "Acompanhe pessoas e equipamentos ao vivo na tela Chão de fábrica.")
	var machine_grid := GridContainer.new()
	machine_grid.columns = _content_columns(4, 150.0)
	machine_grid.add_theme_constant_override("h_separation", 10)
	factory_box.add_child(machine_grid)
	for machine: Dictionary in GameState.machines:
		var def: Dictionary = ContentDB.get_item("machines", str(machine.get("machine_id", "")))
		var label_text := "%s\nNível %d · %.0f%%" % [def.get("name", "Equipamento"), int(machine.get("level", 1)), float(machine.get("condition", 100.0))]
		var card := _simple_card(machine_grid, label_text, Color(str(def.get("color", "#5C82C7"))))
		card.custom_minimum_size = Vector2(0, 70)
	factory_box.add_child(_button("Acompanhar operação ao vivo", _navigate.bind("floor")))

	var log_box := _section(page_root, "REGISTRO DA OPERAÇÃO", "Acontecimentos recentes da unidade.")
	for entry: Dictionary in GameState.operation_log.slice(0, mini(7, GameState.operation_log.size())):
		log_box.add_child(_label("•  %s" % entry.get("message", ""), 10, Color("#a4b6cc")))


func _build_live_floor() -> void:
	_page_header("Chão de fábrica", "Veja a equipe nos postos, acompanhe as máquinas e descubra rapidamente onde a produção precisa de atenção.", "OPERAÇÃO AO VIVO")
	var working_machines := 0
	var waiting_orders := 0
	var material_blocked := 0
	for machine: Dictionary in GameState.machines:
		if not str(machine.get("assigned_order", "")).is_empty():
			working_machines += 1
	for order: Dictionary in GameState.orders:
		if str(order.get("status", "")) == "waiting":
			waiting_orders += 1
		elif str(order.get("status", "")) == "waiting_materials":
			material_blocked += 1

	var stats := GridContainer.new()
	stats.columns = _content_columns(4, 175.0)
	stats.add_theme_constant_override("h_separation", 10)
	stats.add_theme_constant_override("v_separation", 10)
	page_root.add_child(stats)
	_stat_card(stats, "MÁQUINAS TRABALHANDO", "%d / %d" % [working_machines, GameState.machines.size()], "Atividade agora", Color("#79d4a8"))
	_stat_card(stats, "EQUIPE", str(GameState.staff.size()), "Pessoas no turno", Color("#8eb8fa"))
	_stat_card(stats, "PEDIDOS NA FILA", str(waiting_orders), "Aguardando uma etapa", Color("#e2bd7b"))
	_stat_card(stats, "SEM MATERIAL", str(material_blocked), "Precisam de reposição", Color("#e49a86"))

	var split: Container = VBoxContainer.new() if _is_compact_layout() else HBoxContainer.new()
	split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 14)
	page_root.add_child(split)

	var board_column := _panel(split)
	board_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_column.add_child(_label("MAPA DA OPERAÇÃO", 10, Color("#8ca5c2"), true))
	board_column.add_child(_label("Pessoas aparecem junto aos postos compatíveis. Clique em uma máquina para inspecionar.", 9, Color("#7388a2")))
	var board = FactoryBoardScene.instantiate()
	board.live_view = true
	board.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board.custom_minimum_size = Vector2(0, 520)
	board.machine_selected.connect(_on_machine_selected)
	board_column.add_child(board)

	var right := VBoxContainer.new()
	right.custom_minimum_size.x = 0 if _is_compact_layout() else 310
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL if _is_compact_layout() else Control.SIZE_FILL
	right.add_theme_constant_override("separation", 10)
	split.add_child(right)

	var selected_box := _section(right, "MÁQUINA SELECIONADA", "Clique em um equipamento no mapa.")
	var selected: Dictionary = _find_machine(selected_machine_id)
	if selected.is_empty():
		selected_box.add_child(_label("Nenhuma máquina selecionada.", 10, Color("#8fa1b7")))
	else:
		var selected_def: Dictionary = ContentDB.get_item("machines", str(selected.get("machine_id", "")))
		var active_order: Dictionary = _find_order(str(selected.get("assigned_order", "")))
		selected_box.add_child(_label(str(selected_def.get("name", "Equipamento")), 13, Color("#eaf2fc"), true))
		selected_box.add_child(_label("Condição: %.0f%% · Nível %d" % [float(selected.get("condition", 100.0)), int(selected.get("level", 1))], 9, Color("#a4b7cc")))
		selected_box.add_child(_label("Em produção: %s" % (str(active_order.get("code", "—")) if not active_order.is_empty() else "Não"), 9, Color("#a4b7cc")))
		selected_box.add_child(_button("Abrir manutenção e melhorias", _navigate.bind("factory")))

	var people_box := _section(right, "EQUIPE NO TURNO", "Cada pessoa contribui na sua especialidade.")
	if GameState.staff.is_empty():
		people_box.add_child(_label("Ainda não há funcionários contratados.", 10, Color("#8fa1b7")))
	for employee: Dictionary in GameState.staff:
		var station: Dictionary = _machine_for_role(str(employee.get("role", "")))
		var role: Dictionary = ContentDB.get_item("staff_roles", str(employee.get("role", "")))
		var employee_status := "SEM POSTO"
		var status_color := Color("#e3a283")
		if not station.is_empty():
			employee_status = "PRODUZINDO" if not str(station.get("assigned_order", "")).is_empty() else "AGUARDANDO"
			status_color = Color("#79d4a8") if employee_status == "PRODUZINDO" else Color("#9bb4d0")
		if float(employee.get("stamina", 100.0)) < 45.0:
			employee_status = "CANSADO"
			status_color = Color("#e2bd7b")
		var person_row := HBoxContainer.new()
		person_row.add_theme_constant_override("separation", 5)
		people_box.add_child(person_row)
		var person_details := VBoxContainer.new()
		person_details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		person_details.add_child(_label(str(employee.get("name", "Colaborador")), 10, Color("#e6eef8"), true))
		person_details.add_child(_label("%s · Energia %.0f%%" % [role.get("name", "Função"), float(employee.get("stamina", 100.0))], 8, Color("#8298b2")))
		person_row.add_child(person_details)
		person_row.add_child(_label(employee_status, 8, status_color, true))

	var stations_box := _section(right, "ESTAÇÕES DE TRABALHO", "Verde = em produção · azul = livre.")
	if GameState.machines.is_empty():
		stations_box.add_child(_label("Nenhuma máquina instalada.", 10, Color("#8fa1b7")))
	for machine: Dictionary in GameState.machines:
		var definition: Dictionary = ContentDB.get_item("machines", str(machine.get("machine_id", "")))
		var assigned_order: Dictionary = _find_order(str(machine.get("assigned_order", "")))
		var machine_status := "PRODUZINDO · %s" % assigned_order.get("code", "pedido") if not assigned_order.is_empty() else "LIVRE"
		var machine_row := HBoxContainer.new()
		machine_row.add_theme_constant_override("separation", 5)
		stations_box.add_child(machine_row)
		machine_row.add_child(_label(str(definition.get("name", "Máquina")), 9, Color("#dce7f5")))
		_add_flex(machine_row)
		var condition := float(machine.get("condition", 100.0))
		var condition_color := Color("#79d4a8") if condition >= 55.0 else Color("#e2bd7b") if condition >= 25.0 else Color("#e58f91")
		machine_row.add_child(_label("%.0f%%" % condition, 8, condition_color, true))
		stations_box.add_child(_label(machine_status, 8, Color("#8fa5be")))

	var action := _recommended_action()
	var action_box := _section(right, "PRÓXIMO PASSO", str(action.get("detail", "")))
	action_box.add_child(_button(str(action.get("button", "Abrir")), _navigate.bind(str(action.get("page", "overview")))))

func _build_next_action_panel() -> void:
	var action := _recommended_action()
	var panel := _section(page_root, "O QUE FAZER AGORA", str(action.get("title", "Acompanhe a operação")))
	panel.add_child(_label(str(action.get("detail", "")), 10, Color("#a8bbd0")))
	panel.add_child(_button(str(action.get("button", "Ver operação")), _navigate.bind(str(action.get("page", "floor")))))

func _recommended_action() -> Dictionary:
	for machine: Dictionary in GameState.machines:
		if float(machine.get("condition", 100.0)) < 30.0:
			return {"title":"Uma máquina precisa de manutenção", "detail":"Há um equipamento com condição abaixo de 30%. Repare antes que ele pare a produção.", "button":"Abrir instalações", "page":"factory"}
	for order: Dictionary in GameState.orders:
		if str(order.get("status", "")) == "waiting_materials":
			return {"title":"Um pedido está parado por falta de material", "detail":"Reponha os insumos no Mercado para liberar a produção.", "button":"Abrir mercado e estoque", "page":"market"}
	var queued := 0
	for order: Dictionary in GameState.orders:
		if str(order.get("status", "")) == "waiting":
			queued += 1
	if queued > 0:
		return {"title":"Há pedidos aguardando uma etapa", "detail":"Confira a fila, veja os prazos e priorize o trabalho mais importante.", "button":"Ver pedidos", "page":"production"}
	return {"title":"Sua operação está rodando", "detail":"Acompanhe as máquinas e a equipe. A produção avança automaticamente enquanto o relógio está ligado.", "button":"Acompanhar ao vivo", "page":"floor"}

func _find_order(order_id: String) -> Dictionary:
	if order_id.is_empty():
		return {}
	for order: Dictionary in GameState.orders:
		if str(order.get("id", "")) == order_id:
			return order
	return {}

func _machine_for_role(role_id: String) -> Dictionary:
	for machine: Dictionary in GameState.machines:
		var definition: Dictionary = ContentDB.get_item("machines", str(machine.get("machine_id", "")))
		if str(definition.get("staff_role", "")) == role_id:
			return machine
	return {}

func _build_factory() -> void:
	_page_header("Instalações e máquinas", "Construa, repare e aprimore equipamentos. Para apenas acompanhar a produção, use Chão de fábrica.", "INFRAESTRUTURA · CONSTRUÇÃO")
	var top_actions := HBoxContainer.new()
	top_actions.add_child(_label("%s · %d × %d módulos" % [GameState.facility.get("name", "Unidade Central"), int(GameState.facility.width), int(GameState.facility.height)], 12, Color("#aabed5"), true))
	_add_flex(top_actions)
	var expand_button := _button("Expandir área · %s" % GameState.format_money(8500 + int(GameState.facility.expansions) * 6200), _expand_facility)
	top_actions.add_child(expand_button)
	page_root.add_child(top_actions)

	if not GameState.pending_machine_id.is_empty():
		var pending_def: Dictionary = ContentDB.get_item("machines", GameState.pending_machine_id)
		_notice(page_root, "MODO CONSTRUÇÃO ATIVO", "Clique em uma célula livre da planta para instalar %s. Aperte Cancelar para sair." % pending_def.get("name", "o equipamento"), Color("#3f8b77"))
		var cancel := _button("Cancelar construção", _cancel_build)
		page_root.add_child(cancel)

	var split: Container = VBoxContainer.new() if _is_compact_layout() else HBoxContainer.new()
	split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 14)
	page_root.add_child(split)
	var board_panel := _panel(split)
	board_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var board_title := _label("LAYOUT DA FÁBRICA", 10, Color("#8ca5c2"), true)
	board_panel.add_child(board_title)
	var board = FactoryBoardScene.instantiate()
	board.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board.custom_minimum_size = Vector2(0, 520)
	board.machine_selected.connect(_on_machine_selected)
	board_panel.add_child(board)

	var right := VBoxContainer.new()
	right.custom_minimum_size.x = 0 if _is_compact_layout() else 300
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL if _is_compact_layout() else Control.SIZE_FILL
	right.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_child(right)
	var selected_box := _section(right, "EQUIPAMENTO SELECIONADO", "Selecione uma máquina na planta para gerenciar.")
	var selected: Dictionary = _find_machine(selected_machine_id)
	if selected.is_empty():
		selected_box.add_child(_label("Nenhum equipamento selecionado.", 11, Color("#8fa1b7")))
	else:
		var selected_def: Dictionary = ContentDB.get_item("machines", str(selected.get("machine_id", "")))
		selected_box.add_child(_label(str(selected_def.get("name", "Equipamento")), 14, Color("#eaf2fc"), true))
		selected_box.add_child(_label("Nível %d · Condição %.0f%%" % [int(selected.get("level", 1)), float(selected.get("condition", 100.0))], 10, Color("#a4b7cc")))
		selected_box.add_child(_button("Aprimorar equipamento", _upgrade_selected))
		selected_box.add_child(_button("Reparar equipamento", _repair_selected))

	var shop := _section(right, "CATÁLOGO DE EQUIPAMENTOS", "Novas máquinas exigem nível e investimento.")
	var catalog_scroll := ScrollContainer.new()
	catalog_scroll.custom_minimum_size = Vector2(0, 280 if _is_compact_layout() else 360)
	catalog_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	shop.add_child(catalog_scroll)
	var catalog := VBoxContainer.new()
	catalog.add_theme_constant_override("separation", 8)
	catalog.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	catalog_scroll.add_child(catalog)
	for definition: Dictionary in ContentDB.get_items("machines"):
		if int(definition.get("price", 0)) <= 0:
			continue
		var row := PanelContainer.new()
		row.add_theme_stylebox_override("panel", _style(Color("#17263a"), Color("#2c4058"), 8))
		catalog.add_child(row)
		var row_box := VBoxContainer.new()
		row_box.add_theme_constant_override("separation", 4)
		row.add_child(row_box)
		row_box.add_child(_label(str(definition.get("name", "Máquina")), 11, Color("#e4edf8"), true))
		row_box.add_child(_label("Nível %d · %s" % [int(definition.get("unlock_level", 1)), GameState.format_money(int(definition.get("price", 0)))], 9, Color("#8fa5be")))
		row_box.add_child(_label(str(definition.get("description", "")), 9, Color("#9cafc4")))
		var build_button := _button("Selecionar para construir", _begin_build.bind(str(definition.get("id", ""))))
		build_button.disabled = int(GameState.company.level) < int(definition.get("unlock_level", 1)) or float(GameState.company.cash) < int(definition.get("price", 0))
		row_box.add_child(build_button)

func _build_production() -> void:
	_page_header("Central de produção", "Pedidos entram no mercado, percorrem as etapas da linha e geram receita quando são entregues.", "OPERAÇÃO · TEMPO SIMULADO")
	var stats := GridContainer.new()
	stats.columns = _content_columns(4, 210.0)
	stats.add_theme_constant_override("h_separation", 12)
	page_root.add_child(stats)
	var waiting := 0
	var active := 0
	var completed_today := int(GameState.company.daily_deliveries)
	for order: Dictionary in GameState.orders:
		if str(order.get("status", "")) in ["waiting", "waiting_materials"]:
			waiting += 1
		elif str(order.get("status", "")) == "processing":
			active += 1
	_stat_card(stats, "AGUARDANDO", str(waiting), "Pedidos na fila", Color("#e3bd78"))
	_stat_card(stats, "EM PRODUÇÃO", str(active), "Etapas em execução", Color("#7fb8ef"))
	_stat_card(stats, "ENTREGUES HOJE", str(completed_today), "Turno atual", Color("#75d2a6"))
	_stat_card(stats, "CAPACIDADE", "%d máquinas" % GameState.machines.size(), "Parque instalado", Color("#c1a5ed"))

	var orders_box := _section(page_root, "FILA DE PEDIDOS", "Priorize trabalhos importantes e acompanhe o estágio de cada lote.")
	var active_orders: Array = []
	for order: Dictionary in GameState.orders:
		if str(order.get("status", "")) not in ["completed", "failed", "cancelled"]:
			active_orders.append(order)
	active_orders.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("priority", 2)) < int(b.get("priority", 2)))
	if active_orders.is_empty():
		orders_box.add_child(_label("Nenhum pedido ativo. Novas oportunidades chegarão automaticamente durante o turno.", 11, Color("#8fa4bc")))
	for order: Dictionary in active_orders:
		_order_card(orders_box, order)

	var archive := _section(page_root, "ÚLTIMAS ENTREGAS", "O histórico recente da operação.")
	var finished := 0
	for i: int in range(GameState.orders.size() - 1, -1, -1):
		var order: Dictionary = GameState.orders[i]
		if str(order.get("status", "")) == "completed":
			archive.add_child(_label("✓  %s · %s · %s" % [order.get("code", "OP"), order.get("title", "Pedido"), GameState.format_money(int(order.get("reward", 0)))], 10, Color("#8bc9a9")))
			finished += 1
			if finished >= 6:
				break

func _build_staff() -> void:
	_page_header("Gestão de pessoas", "Contrate especialistas, acompanhe moral e energia e treine talentos para reduzir gargalos.", "RECURSOS HUMANOS · EQUIPE")
	var total_wage := 0
	for employee: Dictionary in GameState.staff:
		total_wage += int(employee.get("wage", 0))
	var stats := GridContainer.new()
	stats.columns = _content_columns(3, 210.0)
	stats.add_theme_constant_override("h_separation", 12)
	page_root.add_child(stats)
	_stat_card(stats, "COLABORADORES", str(GameState.staff.size()), "Equipe ativa", Color("#8eb8fa"))
	_stat_card(stats, "FOLHA DIÁRIA", GameState.format_money(total_wage), "Custo por turno", Color("#e2c17d"))
	_stat_card(stats, "PRODUTIVIDADE", "%d%%" % _team_productivity(), "Média de habilidade e moral", Color("#77d2a8"))

	var staff_grid := GridContainer.new()
	staff_grid.columns = _content_columns(2, 320.0)
	staff_grid.add_theme_constant_override("h_separation", 12)
	staff_grid.add_theme_constant_override("v_separation", 12)
	page_root.add_child(staff_grid)
	for employee: Dictionary in GameState.staff:
		_employee_card(staff_grid, employee)

	var hiring := _section(page_root, "CENTRAL DE CONTRATAÇÃO", "A admissão custa caixa imediatamente; o salário é pago ao fechar cada turno.")
	var role_grid := GridContainer.new()
	role_grid.columns = _content_columns(4, 225.0)
	role_grid.add_theme_constant_override("h_separation", 10)
	role_grid.add_theme_constant_override("v_separation", 10)
	hiring.add_child(role_grid)
	for role: Dictionary in ContentDB.get_items("staff_roles"):
		var box := _panel(role_grid)
		box.add_child(_label(str(role.get("name", "Função")), 11, Color("#e7eff9"), true))
		box.add_child(_label("Admissão %s" % GameState.format_money(int(role.get("hire_cost", 0))), 9, Color("#9eb0c6")))
		box.add_child(_label("Salário %s / dia" % GameState.format_money(int(role.get("wage", 0))), 9, Color("#9eb0c6")))
		var hire_button := _button("Contratar", _hire_role.bind(str(role.get("id", ""))))
		hire_button.disabled = float(GameState.company.cash) < int(role.get("hire_cost", 0))
		box.add_child(hire_button)

func _build_research() -> void:
	_page_header("Centro de pesquisa", "Invista os pontos de pesquisa gerados pela produção em tecnologias permanentes.", "P&D · TECNOLOGIA")
	var banner := _section(page_root, "PONTOS DE PESQUISA", "Entregas mais complexas rendem mais pontos. Pesquisas podem exigir tecnologias anteriores.")
	banner.add_child(_label("%d RP disponíveis" % int(GameState.company.research_points), 22, Color("#c4a6f3"), true))
	var tech_grid := GridContainer.new()
	tech_grid.columns = _content_columns(2, 340.0)
	tech_grid.add_theme_constant_override("h_separation", 12)
	tech_grid.add_theme_constant_override("v_separation", 12)
	page_root.add_child(tech_grid)
	for tech: Dictionary in ContentDB.get_items("research"):
		_research_card(tech_grid, tech)

func _build_market() -> void:
	_page_header("Mercado e contratos", "Compre suprimentos, aceite compromissos comerciais e aproveite as mudanças de demanda.", "COMERCIAL · SUPRIMENTOS")
	var market_stats := GridContainer.new()
	market_stats.columns = _content_columns(3, 210.0)
	market_stats.add_theme_constant_override("h_separation", 12)
	page_root.add_child(market_stats)
	_stat_card(market_stats, "DEMANDA", "%.0f%%" % (float(GameState.market.get("demand_index", 1.0)) * 100.0), "Volume de novos pedidos", Color("#84b6ef"))
	_stat_card(market_stats, "PREÇO MÉDIO", "%.0f%%" % (float(GameState.market.get("price_index", 1.0)) * 100.0), "Índice de valorização", Color("#77d2a8"))
	_stat_card(market_stats, "SENTIMENTO", "%d / 100" % int(GameState.market.get("sentiment", 50)), "Confiança do mercado", Color("#e1bd7f"))

	var supplies := _section(page_root, "ALMOXARIFADO", "A produção consome materiais automaticamente. Reponha o estoque antes de ficar sem insumos.")
	var material_grid := GridContainer.new()
	material_grid.columns = _content_columns(4, 190.0)
	material_grid.add_theme_constant_override("h_separation", 10)
	supplies.add_child(material_grid)
	for material: Dictionary in ContentDB.get_items("materials"):
		var box := _panel(material_grid)
		box.add_child(_label("%s  %s" % [material.get("icon", "▤"), material.get("name", "Insumo")], 10, Color("#e4edf8"), true))
		box.add_child(_label("Estoque: %d" % int(GameState.inventory.get(str(material.get("id", "")), 0)), 11, Color("#91b2d2")))
		box.add_child(_label("Lote: %s" % GameState.format_money(int(material.get("price", 0))), 9, Color("#9aacc1")))
		box.add_child(_button("Comprar 1 lote", _buy_material.bind(str(material.get("id", "")))))

	var contracts_layout := GridContainer.new()
	contracts_layout.columns = _content_columns(2, 320.0)
	contracts_layout.add_theme_constant_override("h_separation", 12)
	contracts_layout.add_theme_constant_override("v_separation", 12)
	page_root.add_child(contracts_layout)
	var offers := _section(contracts_layout, "OPORTUNIDADES", "Propostas disponíveis para a unidade.")
	for contract: Dictionary in GameState.contract_offers:
		_contract_card(offers, contract, false)
	if GameState.contract_offers.is_empty():
		offers.add_child(_label("Nenhuma proposta disponível. Novos clientes aparecem no começo do próximo dia.", 10, Color("#8ea3ba")))
	var active := _section(contracts_layout, "CARTEIRA ATIVA", "Acompanhe volume, prazo e recompensa.")
	for contract: Dictionary in GameState.active_contracts:
		_contract_card(active, contract, true)
	if GameState.active_contracts.is_empty():
		active.add_child(_label("Sua carteira está livre. Aceite uma oportunidade quando tiver capacidade para cumprir o prazo.", 10, Color("#8ea3ba")))

func _build_finance() -> void:
	_page_header("Financeiro e controladoria", "Acompanhe entradas, despesas e investimentos. Um negócio lucrativo precisa de caixa para sobreviver.", "CONTROLADORIA · CAIXA")
	var total_wage := 0
	var total_maintenance := 0
	for employee: Dictionary in GameState.staff:
		total_wage += int(employee.get("wage", 0))
	for machine: Dictionary in GameState.machines:
		var def: Dictionary = ContentDB.get_item("machines", str(machine.get("machine_id", "")))
		total_maintenance += int(def.get("maintenance", 0))
	var stats := GridContainer.new()
	stats.columns = _content_columns(4, 210.0)
	stats.add_theme_constant_override("h_separation", 12)
	page_root.add_child(stats)
	_stat_card(stats, "SALDO", GameState.format_money(float(GameState.company.cash)), "Caixa disponível", Color("#78d5a9"))
	_stat_card(stats, "RECEITA TOTAL", GameState.format_money(int(GameState.company.revenue_total)), "Acumulado", Color("#86b8f1"))
	_stat_card(stats, "DESPESAS TOTAIS", GameState.format_money(int(GameState.company.expenses_total)), "Acumulado", Color("#e2a17f"))
	_stat_card(stats, "CUSTO FIXO / DIA", GameState.format_money(total_wage + total_maintenance + 420 + GameState.machines.size() * 125), "Folha + manutenção + estrutura", Color("#d7bd86"))

	var summary := _section(page_root, "RESUMO DO ÚLTIMO TURNO", "Despesas são descontadas ao encerrar o expediente às 18:00.")
	summary.add_child(_label("Receita do último turno: %s" % GameState.format_money(int(GameState.company.get("last_day_revenue", GameState.company.daily_revenue))), 12, Color("#83d5ae")))
	summary.add_child(_label("Despesas do último fechamento: %s" % GameState.format_money(int(GameState.company.get("last_day_expenses", GameState.company.daily_expenses))), 12, Color("#e3a283")))
	summary.add_child(_label("Entregas no último turno: %d" % int(GameState.company.get("last_day_deliveries", 0)), 11, Color("#a9bbd0")))
	summary.add_child(_label("Reputação: %d / 100 · Nível da empresa: %d" % [int(GameState.company.reputation), int(GameState.company.level)], 11, Color("#a9bbd0")))

	var ledger := _section(page_root, "LIVRO-RAZÃO", "Últimas movimentações registradas.")
	for tx: Dictionary in GameState.transactions:
		var amount: int = int(tx.get("amount", 0))
		var color := Color("#78d5a9") if amount >= 0 else Color("#e3a283")
		var sign := "+" if amount >= 0 else "−"
		ledger.add_child(_label("DIA %02d  ·  %s  ·  %s %s" % [int(tx.get("day", 1)), str(tx.get("category", "Movimento")), sign, GameState.format_money(absf(amount))], 10, color))
		ledger.add_child(_label("    %s" % tx.get("description", ""), 9, Color("#7f93ab")))
	if GameState.transactions.is_empty():
		ledger.add_child(_label("Nenhuma movimentação registrada ainda.", 10, Color("#8ea3ba")))

func _build_achievements() -> void:
	_page_header("Indicadores e marcos", "Acompanhe metas de longo prazo, resultados acumulados e reconhecimentos da unidade.", "GESTÃO · DESEMPENHO")
	var unlocked := GameState.unlocked_achievements.size()
	var all := ContentDB.get_items("achievements")
	var stats := GridContainer.new()
	stats.columns = _content_columns(2, 260.0)
	stats.add_theme_constant_override("h_separation", 12)
	page_root.add_child(stats)
	_stat_card(stats, "CONQUISTAS", "%d / %d" % [unlocked, all.size()], "Marcos desbloqueados", Color("#e5c57e"))
	_stat_card(stats, "DIAS OPERADOS", str(GameState.company.days_operated), "Dias de história", Color("#8eb9ec"))
	var grid := GridContainer.new()
	grid.columns = _content_columns(3, 250.0)
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	page_root.add_child(grid)
	for achievement: Dictionary in all:
		var box := _panel(grid)
		var is_unlocked: bool = GameState.unlocked_achievements.has(str(achievement.get("id", "")))
		box.add_child(_label(("★  " if is_unlocked else "◇  ") + str(achievement.get("name", "Conquista")), 12, Color("#e4c27e") if is_unlocked else Color("#94a8c0"), true))
		box.add_child(_label(str(achievement.get("description", "")), 10, Color("#98abc0")))
		box.add_child(_label("%s · Recompensa %s + %d RP" % [achievement.get("rarity", "Comum"), GameState.format_money(int(achievement.get("reward_cash", 0))), int(achievement.get("reward_rp", 0))], 9, Color("#7e94ad")))
		if is_unlocked:
			box.add_child(_label("DESBLOQUEADA", 8, Color("#78d5a9"), true))
		else:
			box.add_child(_label("BLOQUEADA", 8, Color("#6f8198"), true))

func _content_columns(preferred: int, minimum_card_width: float = 220.0) -> int:
	var available_width := maxf(280.0, size.x - 238.0 - 64.0)
	var calculated := int(floor((available_width + 12.0) / (minimum_card_width + 12.0)))
	return clampi(calculated, 1, preferred)

func _is_compact_layout() -> bool:
	return size.x < 1120.0

func _on_root_resized() -> void:
	var next_signature := _content_columns(4, 210.0) + (100 if _is_compact_layout() else 0)
	if next_signature == _layout_signature:
		return
	_layout_signature = next_signature
	if is_instance_valid(page_root):
		_render_page()

func _page_header(title: String, subtitle: String, eyebrow: String) -> void:
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 4)
	page_root.add_child(box)
	box.add_child(_label(eyebrow, 9, Color("#6fa5e5"), true))
	box.add_child(_label(title, 25, Color("#f1f5fb"), true))
	box.add_child(_label(subtitle, 11, Color("#8ea2ba")))

func _section(parent: Node, title: String, subtitle: String) -> VBoxContainer:
	var panel := _panel(parent)
	panel.add_child(_label(title, 10, Color("#86a6c8"), true))
	panel.add_child(_label(subtitle, 9, Color("#7388a2")))
	panel.add_child(HSeparator.new())
	return panel

func _panel(parent: Node) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _style(Color("#111d2d"), Color("#27384e"), 12))
	parent.add_child(panel)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 12)
	panel.add_child(margin)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 8)
	margin.add_child(column)
	return column

func _stat_card(parent: Node, caption: String, value: String, foot: String, accent: Color) -> void:
	var box := _panel(parent)
	box.add_child(_label(caption, 9, Color("#8398b2"), true))
	box.add_child(_label(value, 20, accent, true))
	box.add_child(_label(foot, 9, Color("#6f849d")))

func _simple_card(parent: Node, text_value: String, accent: Color) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(Color("#17263a"), accent.darkened(0.35), 8))
	parent.add_child(panel)
	var label := _label(text_value, 10, Color("#dce7f5"), true)
	panel.add_child(label)
	return panel

func _goal_row(parent: Node, goal: Dictionary) -> void:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	parent.add_child(row)
	var line := HBoxContainer.new()
	row.add_child(line)
	var title_color := Color("#78d5a9") if bool(goal.get("completed", false)) else Color("#e6edf6")
	line.add_child(_label(("✓ " if bool(goal.get("completed", false)) else "○ ") + str(goal.get("title", "Objetivo")), 11, title_color, true))
	_add_flex(line)
	line.add_child(_label("%d / %d" % [int(goal.get("progress", 0)), int(goal.get("target", 0))], 10, Color("#8fa5bf")))
	row.add_child(_label(str(goal.get("description", "")), 9, Color("#8397ae")))
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = maxf(1.0, float(goal.get("target", 1)))
	bar.value = float(goal.get("progress", 0))
	bar.custom_minimum_size.y = 7
	bar.show_percentage = false
	row.add_child(bar)

func _order_card(parent: Node, order: Dictionary) -> void:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _style(Color("#17263a"), Color("#30455e"), 8))
	parent.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 5)
	card.add_child(box)
	var header := HBoxContainer.new()
	box.add_child(header)
	header.add_child(_label("%s  ·  %s" % [order.get("code", "OP"), order.get("title", "Pedido")], 11, Color("#e9f1fa"), true))
	_add_flex(header)
	var status_text := "EM PRODUÇÃO" if str(order.get("status", "")) == "processing" else "AGUARDANDO INSUMOS" if str(order.get("status", "")) == "waiting_materials" else "NA FILA"
	header.add_child(_label(status_text, 8, Color("#79cba7") if status_text == "EM PRODUÇÃO" else Color("#e1bd7b"), true))
	box.add_child(_label("Cliente: %s · Lote: %d · Prazo: dia %d" % [order.get("client", "Cliente"), int(order.get("quantity", 1)), int(order.get("due_day", 1))], 9, Color("#8da2ba")))
	var route: Array = order.get("route", [])
	var stage_index: int = int(order.get("step_index", 0))
	var stage_text := "Concluído" if stage_index >= route.size() else str(route[stage_index]).capitalize()
	box.add_child(_label("Etapa atual: %s · Recompensa estimada: %s" % [stage_text, GameState.format_money(int(order.get("reward", 0)))], 9, Color("#a9bbd0")))
	var progress := ProgressBar.new()
	progress.min_value = 0
	progress.max_value = maxf(1.0, float(route.size()))
	progress.value = float(stage_index) + float(order.get("stage_progress", 0.0)) / 20.0
	progress.custom_minimum_size.y = 8
	progress.show_percentage = false
	box.add_child(progress)
	var action := HBoxContainer.new()
	box.add_child(action)
	action.add_child(_label("Prioridade %d" % int(order.get("priority", 2)), 9, Color("#7f94ac")))
	_add_flex(action)
	action.add_child(_button("Priorizar", _prioritize_order.bind(str(order.get("id", "")))))

func _employee_card(parent: Node, employee: Dictionary) -> void:
	var role: Dictionary = ContentDB.get_item("staff_roles", str(employee.get("role", "")))
	var box := _panel(parent)
	box.add_child(_label(str(employee.get("name", "Colaborador")), 13, Color("#ecf2fa"), true))
	box.add_child(_label("%s · %s" % [role.get("name", "Função"), employee.get("trait", "")], 9, Color("#8fa5bf")))
	_meter(box, "Habilidade", float(employee.get("skill", 0)), Color("#80b7ed"))
	_meter(box, "Moral", float(employee.get("morale", 0)), Color("#79d4a8"))
	_meter(box, "Energia", float(employee.get("stamina", 100)), Color("#e1bd7c"))
	box.add_child(_label("Salário: %s / dia" % GameState.format_money(int(employee.get("wage", 0))), 9, Color("#8298b2")))
	var actions := HBoxContainer.new()
	box.add_child(actions)
	actions.add_child(_button("Treinar · R$ 900", _train_employee.bind(str(employee.get("id", "")))))
	actions.add_child(_button("Desligar", _dismiss_employee.bind(str(employee.get("id", "")))))

func _meter(parent: Node, caption: String, value: float, color: Color) -> void:
	var row := HBoxContainer.new()
	parent.add_child(row)
	row.add_child(_label(caption, 9, Color("#7f94ab")))
	_add_flex(row)
	row.add_child(_label("%.0f%%" % value, 9, Color("#b6c8de")))
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = 100
	bar.value = clampf(value, 0, 100)
	bar.custom_minimum_size.y = 6
	bar.show_percentage = false
	bar.add_theme_stylebox_override("fill", _style(color, color, 4))
	parent.add_child(bar)

func _research_card(parent: Node, tech: Dictionary) -> void:
	var box := _panel(parent)
	var unlocked: bool = GameState.completed_research.has(str(tech.get("id", "")))
	var prereqs_ok := true
	for prerequisite: String in tech.get("prerequisites", []):
		if not GameState.completed_research.has(prerequisite):
			prereqs_ok = false
	var color := Color("#78d6ad") if unlocked else Color("#bea4f1")
	box.add_child(_label("%s  ·  %s" % [tech.get("name", "Tecnologia"), tech.get("branch", "P&D")], 12, color, true))
	box.add_child(_label(str(tech.get("description", "")), 10, Color("#9baec4")))
	var req_text := "Concluída" if unlocked else "%d RP · Nível %d" % [int(tech.get("cost", 0)), int(tech.get("level", 1))]
	if not prereqs_ok and not unlocked:
		req_text += " · pré-requisito pendente"
	box.add_child(_label(req_text, 9, Color("#7f95ae")))
	var button := _button("Tecnologia desbloqueada" if unlocked else "Pesquisar tecnologia", _unlock_tech.bind(str(tech.get("id", ""))))
	button.disabled = unlocked or not prereqs_ok or int(GameState.company.research_points) < int(tech.get("cost", 0)) or int(GameState.company.level) < int(tech.get("level", 1))
	box.add_child(button)

func _contract_card(parent: Node, contract: Dictionary, is_active: bool) -> void:
	var box := _panel(parent)
	box.add_child(_label(str(contract.get("title", "Contrato")), 12, Color("#e9f1fa"), true))
	box.add_child(_label(str(contract.get("client", "Cliente")), 9, Color("#80b5ed"), true))
	box.add_child(_label(str(contract.get("description", "")), 9, Color("#9aadc2")))
	if is_active:
		var target: int = int(contract.get("target_quantity", 1))
		var progress: int = int(contract.get("progress", 0))
		box.add_child(_label("Progresso: %d / %d · expira no dia %d" % [progress, target, int(contract.get("expires_day", 0))], 9, Color("#b9c9dc")))
		var bar := ProgressBar.new()
		bar.min_value = 0
		bar.max_value = target
		bar.value = progress
		bar.show_percentage = false
		bar.custom_minimum_size.y = 7
		box.add_child(bar)
	else:
		box.add_child(_label("Meta: %d unidades · Prazo: %d dias" % [int(contract.get("target_quantity", 0)), int(contract.get("deadline_days", 0))], 9, Color("#9aadc2")))
		box.add_child(_label("Recompensa: %s · +%d reputação" % [GameState.format_money(int(contract.get("reward", 0))), int(contract.get("reputation_reward", 0))], 10, Color("#78d5a9"), true))
		var accept := _button("Aceitar contrato", _accept_contract.bind(str(contract.get("id", ""))))
		accept.disabled = GameState.active_contracts.size() >= 3
		box.add_child(accept)

func _notice(parent: Node, title: String, body: String, accent: Color) -> void:
	var box := _panel(parent)
	box.add_child(_label(title, 10, accent, true))
	box.add_child(_label(body, 10, Color("#b9c9dc")))

func _button(text_value: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size.y = 34
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 10)
	button.pressed.connect(func(): AudioManager.play_sfx("ui_click", -12.0))
	button.pressed.connect(callback)
	return button

func _label(text_value: String, font_size: int = 11, color: Color = Color("#dce6f3"), bold: bool = false) -> Label:
	var label := Label.new()
	label.text = text_value
	var measured_width := ThemeDB.fallback_font.get_string_size(text_value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	label.custom_minimum_size.x = clampf(measured_width, 56.0, 180.0)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	if bold:
		label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.18))
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

func _add_flex(parent: Node) -> void:
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(spacer)

func _style(fill: Color, border: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style

func _update_topbar() -> void:
	if not is_instance_valid(top_cash):
		return
	top_cash.text = GameState.format_money(float(GameState.company.get("cash", 0)))
	top_level_label.text = "NÍVEL %d" % int(GameState.company.get("level", 1))
	top_research.text = "%d RP" % int(GameState.company.get("research_points", 0))
	top_clock.text = "DIA %02d · %s" % [int(GameState.company.get("day", 1)), GameState.format_clock()]

func _update_speed_controls(_speed: float) -> void:
	_update_topbar()

func _set_speed(value: float) -> void:
	Simulation.set_speed(value)
	if value == 0.0:
		_show_toast("Simulação pausada", Color("#e5bf7b"))
	else:
		_show_toast("Velocidade %s×" % str(value), Color("#8ec9ed"))

func _on_minute_advanced(day: int, minute: int) -> void:
	_update_topbar()
	if minute % 10 == 0 and current_page in ["overview", "floor", "production", "staff", "finance", "market"]:
		_render_page()

func _on_state_changed() -> void:
	_update_topbar()
	_render_page()

func _on_notification(title: String, message: String, kind: String) -> void:
	var color := Color("#85d4ab")
	if kind == "warning":
		color = Color("#e6c17c")
	elif kind == "danger":
		color = Color("#e58f91")
	elif kind == "info":
		color = Color("#8eb9ec")
	_show_toast("%s · %s" % [title, message], color)
	if kind == "success":
		_celebrate_success()

func _celebrate_success() -> void:
	var flash := ColorRect.new()
	flash.color = Color(0.36, 0.78, 0.63, 0.13)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flash.z_index = 70
	add_child(flash)
	var flash_tween := create_tween()
	flash_tween.tween_property(flash, "color:a", 0.0, 0.42)
	flash_tween.tween_callback(flash.queue_free)

	for index: int in range(14):
		var spark := Label.new()
		spark.text = "✦" if index % 3 == 0 else "·"
		spark.add_theme_font_size_override("font_size", 12 + (index % 3) * 5)
		spark.add_theme_color_override("font_color", Color("#8ce2bd") if index % 2 == 0 else Color("#f2d48c"))
		spark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		spark.z_index = 71
		spark.position = Vector2(size.x * 0.5 + randf_range(-150.0, 150.0), size.y * 0.48 + randf_range(-35.0, 35.0))
		add_child(spark)
		var target := spark.position + Vector2(randf_range(-75.0, 75.0), randf_range(-85.0, -25.0))
		var duration := randf_range(0.48, 0.82)
		var spark_tween := create_tween()
		spark_tween.set_parallel(true)
		spark_tween.tween_property(spark, "position", target, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		spark_tween.tween_property(spark, "modulate:a", 0.0, duration)
		spark_tween.tween_property(spark, "rotation", randf_range(-1.2, 1.2), duration)
		spark_tween.tween_property(spark, "scale", Vector2(0.35, 0.35), duration)
		spark_tween.chain().tween_callback(spark.queue_free)

func _show_toast(message: String, color: Color) -> void:
	if is_instance_valid(toast_label):
		toast_label.text = message
		toast_label.add_theme_color_override("font_color", color)
		toast_label.modulate.a = 0.0
		toast_label.position = Vector2(-340, 72)
		var toast_tween := create_tween()
		toast_tween.set_parallel(true)
		toast_tween.tween_property(toast_label, "modulate:a", 1.0, 0.18)
		toast_tween.tween_property(toast_label, "position", Vector2(-340, 84), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _begin_build(machine_id: String) -> void:
	GameState.begin_machine_placement(machine_id)
	_navigate("factory")

func _cancel_build() -> void:
	GameState.pending_machine_id = ""
	GameState.changed()

func _expand_facility() -> void:
	GameState.facility_system.expand(GameState)

func _on_machine_selected(instance_id: String) -> void:
	selected_machine_id = instance_id
	_render_page()

func _find_machine(instance_id: String) -> Dictionary:
	for machine: Dictionary in GameState.machines:
		if str(machine.get("id", "")) == instance_id:
			return machine
	return {}

func _upgrade_selected() -> void:
	GameState.facility_system.upgrade_machine(GameState, selected_machine_id)

func _repair_selected() -> void:
	if GameState.facility_system.repair_machine(GameState, selected_machine_id):
		GameState.progression_system.update_goal(GameState, "repairs", 1)
		GameState.changed()

func _hire_role(role_id: String) -> void:
	GameState.hire(role_id)

func _train_employee(employee_id: String) -> void:
	GameState.workforce_system.train(GameState, employee_id)

func _dismiss_employee(employee_id: String) -> void:
	GameState.workforce_system.dismiss(GameState, employee_id)

func _unlock_tech(tech_id: String) -> void:
	GameState.research_system.unlock(GameState, tech_id)

func _accept_contract(contract_id: String) -> void:
	GameState.market_system.accept_contract(GameState, contract_id)

func _buy_material(material_id: String) -> void:
	GameState.buy_material(material_id, 1)

func _prioritize_order(order_id: String) -> void:
	for order: Dictionary in GameState.orders:
		if str(order.get("id", "")) == order_id:
			order.priority = maxi(0, int(order.get("priority", 2)) - 1)
			GameState.add_log("Pedido priorizado: %s" % order.get("code", "OP"))
			GameState.changed()
			return

func _team_productivity() -> int:
	if GameState.staff.is_empty():
		return 0
	var total := 0.0
	for employee: Dictionary in GameState.staff:
		total += float(employee.get("skill", 50)) * float(employee.get("morale", 70)) / 100.0
	return int(round(total / GameState.staff.size()))

func _confirm_reset() -> void:
	reset_dialog.popup_centered()

func _reset_company() -> void:
	SaveManager.delete_save()
	GameState.new_company()
	Simulation.set_speed(1.0)
	selected_machine_id = ""
	_navigate("overview")


func _start_tutorial_if_new() -> void:
	var config := ConfigFile.new()
	var load_result := config.load("user://tutorial.cfg")
	if load_result != OK or not bool(config.get_value("tutorial", "completed", false)):
		_open_tutorial()

func _open_tutorial() -> void:
	if tutorial_is_open:
		return
	tutorial_is_open = true
	tutorial_index = 0
	tutorial_previous_speed = float(GameState.simulation_speed)
	Simulation.set_speed(0.0)
	_build_tutorial_overlay()
	_update_tutorial_step()

func _build_tutorial_overlay() -> void:
	tutorial_layer = Control.new()
	tutorial_layer.name = "TutorialOverlay"
	tutorial_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tutorial_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	tutorial_layer.z_index = 100
	add_child(tutorial_layer)

	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.035, 0.065, 0.82)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tutorial_layer.add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.add_theme_constant_override("margin_left", 24)
	center.add_theme_constant_override("margin_right", 24)
	tutorial_layer.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(540, 0)
	card.add_theme_stylebox_override("panel", _style(Color("#14243a"), Color("#5b91c7"), 18))
	center.add_child(card)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 20)
	card.add_child(margin)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	margin.add_child(content)

	content.add_child(_label("GUIA DE OPERAÇÃO  ·  PRIMEIROS PASSOS", 9, Color("#80b7ed"), true))
	tutorial_title = _label("", 23, Color("#f2f6fc"), true)
	tutorial_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(tutorial_title)
	tutorial_body = _label("", 12, Color("#b8c9dc"))
	tutorial_body.custom_minimum_size.y = 100
	tutorial_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(tutorial_body)

	tutorial_progress = ProgressBar.new()
	tutorial_progress.min_value = 0
	tutorial_progress.max_value = TUTORIAL_STEPS.size()
	tutorial_progress.custom_minimum_size.y = 7
	tutorial_progress.show_percentage = false
	tutorial_progress.add_theme_stylebox_override("fill", _style(Color("#70b5ed"), Color("#70b5ed"), 5))
	content.add_child(tutorial_progress)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	content.add_child(actions)
	var skip := Button.new()
	skip.text = "Pular tutorial"
	skip.custom_minimum_size = Vector2(130, 40)
	skip.pressed.connect(_finish_tutorial.bind(false))
	actions.add_child(skip)
	_add_flex(actions)
	tutorial_next_button = Button.new()
	tutorial_next_button.text = "Próximo  →"
	tutorial_next_button.custom_minimum_size = Vector2(150, 42)
	tutorial_next_button.add_theme_color_override("font_color", Color("#f4f8ff"))
	tutorial_next_button.add_theme_stylebox_override("normal", _style(Color("#28527b"), Color("#6ba9e2"), 9))
	tutorial_next_button.pressed.connect(_advance_tutorial)
	actions.add_child(tutorial_next_button)

	card.modulate.a = 0.0
	card.scale = Vector2(0.96, 0.96)
	var intro_tween := create_tween()
	intro_tween.set_parallel(true)
	intro_tween.tween_property(card, "modulate:a", 1.0, 0.24)
	intro_tween.tween_property(card, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _update_tutorial_step() -> void:
	if not is_instance_valid(tutorial_layer):
		return
	var step: Dictionary = TUTORIAL_STEPS[tutorial_index]
	_navigate(str(step.get("page", "overview")))
	tutorial_title.text = str(step.get("title", "Tutorial"))
	tutorial_body.text = str(step.get("body", ""))
	tutorial_progress.value = tutorial_index + 1
	tutorial_next_button.text = "Concluir  ✓" if tutorial_index == TUTORIAL_STEPS.size() - 1 else "Próximo  →"

func _advance_tutorial() -> void:
	if tutorial_index >= TUTORIAL_STEPS.size() - 1:
		_finish_tutorial(true)
		return
	tutorial_index += 1
	_update_tutorial_step()
	var card := tutorial_layer.get_child(1).get_child(0) as Control
	card.modulate.a = 0.75
	var tween := create_tween()
	tween.tween_property(card, "modulate:a", 1.0, 0.18)

func _finish_tutorial(completed: bool) -> void:
	if not tutorial_is_open:
		return
	tutorial_is_open = false
	if completed:
		var config := ConfigFile.new()
		config.set_value("tutorial", "completed", true)
		config.save("user://tutorial.cfg")
	if is_instance_valid(tutorial_layer):
		tutorial_layer.queue_free()
	tutorial_layer = null
	Simulation.set_speed(tutorial_previous_speed if tutorial_previous_speed > 0.0 else 1.0)
	_show_toast("Tutorial concluído. Boa gestão!", Color("#83d8b0")) if completed else _show_toast("Tutorial encerrado. A ajuda continua disponível.", Color("#8eb9ec"))
