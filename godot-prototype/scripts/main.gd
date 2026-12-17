extends Control

enum Mode { NONE, SINGLE_PLAYER, LOCAL_TWO_PLAYERS }

var mode: Mode = Mode.NONE
var teams: Array = []
var active_indices := [0, 0]
var current_player := 0
var guarding := [false, false]
var battle_over := false

var title_label: Label
var status_label: Label
var team_labels: Array[Label] = []
var action_box: VBoxContainer

func _ready() -> void:
	_show_mode_menu()

func _clear_ui() -> void:
	for child in get_children():
		child.queue_free()
	team_labels.clear()
	action_box = null

func _make_root() -> VBoxContainer:
	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 18)
	root.add_theme_color_override("font_color", Color(0.94, 0.95, 1.0))
	root.add_theme_stylebox_override("panel", _panel_style())
	add_child(root)
	root.add_theme_constant_override("margin_left", 36)
	root.add_theme_constant_override("margin_right", 36)
	root.add_theme_constant_override("margin_top", 28)
	root.add_theme_constant_override("margin_bottom", 28)
	return root

func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#171d2b")
	style.corner_radius_top_left = 18
	style.corner_radius_top_right = 18
	style.corner_radius_bottom_left = 18
	style.corner_radius_bottom_right = 18
	return style

func _add_label(parent: Control, value: String, size: int = 22) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", size)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(label)
	return label

func _add_button(parent: Control, value: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size = Vector2(0, 54)
	button.add_theme_font_size_override("font_size", 20)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func _show_mode_menu() -> void:
	_clear_ui()
	var root := _make_root()
	_add_label(root, "ELEMENTAL DUEL", 42)
	_add_label(root, "GODOT PROTOTYPE  •  TURN-BASED CREATURE BATTLES", 16)
	root.add_child(Control.new()).size_flags_vertical = Control.SIZE_EXPAND_FILL
	_add_label(root, "Choose your game mode", 28)
	_add_button(root, "SINGLE PLAYER  —  VS COMPUTER", func(): _start_match(Mode.SINGLE_PLAYER))
	_add_button(root, "TWO PLAYERS  —  ONE PHONE", func(): _start_match(Mode.LOCAL_TWO_PLAYERS))
	root.add_child(Control.new()).size_flags_vertical = Control.SIZE_EXPAND_FILL
	_add_label(root, "Prototype build • provisional test stats", 14)

func _start_match(selected_mode: Mode) -> void:
	mode = selected_mode
	teams = [
		PrototypeRoster.fresh_team(PrototypeRoster.TEAM_A),
		PrototypeRoster.fresh_team(PrototypeRoster.TEAM_B)
	]
	active_indices = [0, 0]
	current_player = 0
	guarding = [false, false]
	battle_over = false
	_show_battle()

func _show_battle() -> void:
	_clear_ui()
	var root := _make_root()
	_add_label(root, "ELEMENTAL DUEL", 34)
	status_label = _add_label(root, _turn_text(), 20)

	var battle_row := HBoxContainer.new()
	battle_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	battle_row.add_theme_constant_override("separation", 24)
	root.add_child(battle_row)

	for side in range(2):
		var panel := PanelContainer.new()
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		panel.add_theme_stylebox_override("panel", _panel_style())
		battle_row.add_child(panel)
		var column := VBoxContainer.new()
		column.add_theme_constant_override("separation", 10)
		panel.add_child(column)
		var side_name := "PLAYER 1" if side == 0 else ("CPU" if mode == Mode.SINGLE_PLAYER else "PLAYER 2")
		_add_label(column, side_name, 22)
		var team_label := _add_label(column, "", 17)
		team_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
		team_labels.append(team_label)

	action_box = VBoxContainer.new()
	action_box.add_theme_constant_override("separation", 8)
	root.add_child(action_box)
	_refresh_battle()

func _turn_text() -> String:
	if mode == Mode.SINGLE_PLAYER:
		return "Your turn" if current_player == 0 else "Computer thinking…"
	return "Player %d's turn" % (current_player + 1)

func _refresh_battle() -> void:
	if team_labels.size() != 2:
		return
	for side in range(2):
		team_labels[side].text = _team_summary(side)
	status_label.text = _turn_text()
	for child in action_box.get_children():
		child.queue_free()
	if battle_over:
		var winner := "Player 1" if _team_alive(0) else ("Computer" if mode == Mode.SINGLE_PLAYER else "Player 2")
		_add_label(action_box, "%s wins!" % winner, 26)
		_add_button(action_box, "REMATCH", func(): _start_match(mode))
		_add_button(action_box, "MAIN MENU", _show_mode_menu)
		return
	if mode == Mode.SINGLE_PLAYER and current_player == 1:
		_add_label(action_box, "Computer is choosing an action…", 18)
		_ai_take_turn()
		return
	_add_button(action_box, "ATTACK", _player_attack)
	_add_button(action_box, "DEFEND", _player_defend)
	_add_button(action_box, "SWITCH ACTIVE EDling", _player_switch)

func _team_summary(side: int) -> String:
	var lines: PackedStringArray = []
	for index in range(teams[side].size()):
		var creature: Dictionary = teams[side][index]
		var marker := "▶ " if index == active_indices[side] else "  "
		var state := "DEFEATED" if creature.hp <= 0 else "HP %d" % creature.hp
		lines.append("%s%s  •  %s  •  %s" % [marker, creature.name, creature.element, state])
	var active: Dictionary = teams[side][active_indices[side]]
	lines.insert(0, "ACTIVE: %s  |  %s" % [active.name, active.element])
	return "\n".join(lines)

func _player_attack() -> void:
	_resolve_attack(current_player, 1 - current_player)
	_finish_turn()

func _player_defend() -> void:
	guarding[current_player] = true
	_add_log("%s is guarding." % _active_name(current_player))
	_finish_turn()

func _player_switch() -> void:
	var side := current_player
	for step in range(1, teams[side].size() + 1):
		var candidate := (active_indices[side] + step) % teams[side].size()
		if teams[side][candidate].hp > 0:
			active_indices[side] = candidate
			break
	_add_log("%s switched active EDling." % _side_name(side))
	_finish_turn()

func _ai_take_turn() -> void:
	# Basic deterministic AI for the first playable prototype; improve after
	# the battle rules and canonical EDling data are reconciled.
	var attacker: Dictionary = _active_creature(1)
	var defender: Dictionary = _active_creature(0)
	if CombatRules.has_advantage(attacker.element, defender.element) and attacker.hp > 5:
		_resolve_attack(1, 0)
	else:
		guarding[1] = true
		_add_log("Computer chooses to defend.")
	_finish_turn()

func _resolve_attack(attacker_side: int, defender_side: int) -> void:
	var attacker: Dictionary = _active_creature(attacker_side)
	var defender: Dictionary = _active_creature(defender_side)
	var damage := CombatRules.calculate_damage(attacker.power, attacker.element, defender.element)
	if guarding[defender_side]:
		damage = int(ceil(damage / 2.0))
		guarding[defender_side] = false
	defender.hp = maxi(0, defender.hp - damage)
	_add_log("%s deals %d damage to %s." % [attacker.name, damage, defender.name])
	if defender.hp == 0:
		_add_log("%s has been defeated." % defender.name)
		_select_next_active(defender_side)
	_check_winner()

func _finish_turn() -> void:
	if battle_over:
		_refresh_battle()
		return
	current_player = 1 - current_player
	_refresh_battle()

func _select_next_active(side: int) -> void:
	for index in range(teams[side].size()):
		if teams[side][index].hp > 0:
			active_indices[side] = index
			return

func _check_winner() -> void:
	if not _team_alive(0) or not _team_alive(1):
		battle_over = true

func _team_alive(side: int) -> bool:
	for creature in teams[side]:
		if creature.hp > 0:
			return true
	return false

func _active_creature(side: int) -> Dictionary:
	return teams[side][active_indices[side]]

func _active_name(side: int) -> String:
	return _active_creature(side).name

func _side_name(side: int) -> String:
	return "Player %d" % (side + 1) if mode == Mode.LOCAL_TWO_PLAYERS else ("You" if side == 0 else "Computer")

func _add_log(message: String) -> void:
	if status_label:
		status_label.text = message

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and is_inside_tree():
		queue_redraw()
