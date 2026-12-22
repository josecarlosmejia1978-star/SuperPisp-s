extends CanvasLayer

var player: SuperPisposPlayer
var health_bar: ProgressBar
var energy_bar: ProgressBar
var speech_label: Label
var mission_label: Label

func _ready() -> void:
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_PASS
    add_child(root)
    _build_status(root)
    _build_speech(root)
    if OS.has_feature("mobile"):
        _build_touch_controls(root)

    await get_tree().process_frame
    player = get_tree().get_first_node_in_group("player") as SuperPisposPlayer
    if is_instance_valid(player):
        player.power_activated.connect(_on_power_activated)

func _process(_delta: float) -> void:
    if is_instance_valid(player):
        health_bar.value = player.health
        energy_bar.value = player.energy

func _build_status(root: Control) -> void:
    var panel := PanelContainer.new()
    panel.position = Vector2(18, 16)
    panel.custom_minimum_size = Vector2(270, 92)
    root.add_child(panel)
    var column := VBoxContainer.new()
    panel.add_child(column)

    var title := Label.new()
    title.text = "SUPER PISPÓS  •  MISIÓN 01"
    title.add_theme_font_size_override("font_size", 16)
    title.add_theme_color_override("font_color", Color(1.0,0.78,0.22))
    column.add_child(title)

    health_bar = ProgressBar.new()
    health_bar.max_value = 100
    health_bar.value = 100
    health_bar.show_percentage = false
    health_bar.custom_minimum_size.y = 15
    column.add_child(_labelled_bar(column, "VIDA", health_bar))

    energy_bar = ProgressBar.new()
    energy_bar.max_value = 100
    energy_bar.value = 100
    energy_bar.show_percentage = false
    energy_bar.custom_minimum_size.y = 15
    column.add_child(_labelled_bar(column, "ENERGÍA", energy_bar))

    mission_label = Label.new()
    mission_label.text = "Derrota a los matones del Capitán Excusa"
    mission_label.position = Vector2(18, 116)
    mission_label.add_theme_font_size_override("font_size", 15)
    mission_label.add_theme_color_override("font_color", Color.WHITE)
    root.add_child(mission_label)

func _labelled_bar(parent: VBoxContainer, caption: String, bar: ProgressBar) -> Control:
    var row := HBoxContainer.new()
    var label := Label.new()
    label.text = caption
    label.custom_minimum_size.x = 68
    label.add_theme_font_size_override("font_size", 11)
    row.add_child(label)
    bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    row.add_child(bar)
    return row

func _build_speech(root: Control) -> void:
    speech_label = Label.new()
    speech_label.text = "¡A ver quién necesita una excusa ahora!"
    speech_label.anchor_left = 0.5
    speech_label.anchor_right = 0.5
    speech_label.anchor_top = 0.0
    speech_label.anchor_bottom = 0.0
    speech_label.position = Vector2(-210, 20)
    speech_label.size = Vector2(420, 42)
    speech_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    speech_label.add_theme_font_size_override("font_size", 18)
    speech_label.add_theme_color_override("font_color", Color(1.0,0.9,0.3))
    root.add_child(speech_label)

func _on_power_activated(power_name: String, quip: String) -> void:
    speech_label.text = power_name + "  •  " + quip

func _build_touch_controls(root: Control) -> void:
    _add_hold_button(root, "◀", Vector2(20, -112), "move_left", false)
    _add_hold_button(root, "▶", Vector2(160, -112), "move_right", false)
    _add_hold_button(root, "▲", Vector2(90, -182), "move_forward", false)
    _add_hold_button(root, "▼", Vector2(90, -42), "move_back", false)
    _add_hold_button(root, "SALTAR", Vector2(-210, -190), "jump", true)
    _add_hold_button(root, "VOLAR", Vector2(-105, -190), "fly", true)
    _add_hold_button(root, "PISPÓS", Vector2(-210, -112), "pispos", true)
    _add_hold_button(root, "MANOS", Vector2(-105, -112), "hands", true)
    _add_hold_button(root, "COLA", Vector2(-158, -42), "tail", true)

func _add_hold_button(root: Control, caption: String, offset: Vector2, action: String, right_side: bool) -> void:
    var button := Button.new()
    button.text = caption
    button.size = Vector2(82, 62)
    button.add_theme_font_size_override("font_size", 14)
    button.anchor_left = 1.0 if right_side else 0.0
    button.anchor_right = 1.0 if right_side else 0.0
    button.anchor_top = 1.0
    button.anchor_bottom = 1.0
    button.position = offset
    root.add_child(button)
    button.button_down.connect(func(): Input.action_press(action))
    button.button_up.connect(func(): Input.action_release(action))
    button.tree_exiting.connect(func(): Input.action_release(action))
