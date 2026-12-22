extends CanvasLayer

var player: SuperPisposPlayer
var health_bar: ProgressBar
var energy_bar: ProgressBar
var speech_label: Label
var boss_bar: ProgressBar
var boss_title: Label
var boss_pattern: Label

func _ready() -> void:
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_PASS
    add_child(root)
    _build_status(root)
    _build_boss_status(root)
    _build_speech(root)
    if OS.has_feature("mobile"):
        _build_touch_controls(root)

    await get_tree().process_frame
    player = get_tree().get_first_node_in_group("player") as SuperPisposPlayer
    if is_instance_valid(player):
        player.power_activated.connect(_on_power_activated)

func configure_boss(boss: Node) -> void:
    if not is_instance_valid(boss):
        return
    boss_bar.max_value = boss.max_health
    boss_bar.value = boss.health
    boss.stats_changed.connect(_on_boss_stats_changed)
    boss.defeated.connect(_on_boss_defeated)

func _process(_delta: float) -> void:
    if is_instance_valid(player):
        health_bar.value = player.health
        energy_bar.value = player.energy


func _style_progress_bar(bar: ProgressBar, fill_color: Color, background_color: Color) -> void:
    var track := StyleBoxFlat.new()
    track.bg_color = background_color
    track.corner_radius_top_left = 7
    track.corner_radius_top_right = 7
    track.corner_radius_bottom_left = 7
    track.corner_radius_bottom_right = 7
    track.content_margin_left = 2
    track.content_margin_right = 2
    track.content_margin_top = 2
    track.content_margin_bottom = 2
    var fill := StyleBoxFlat.new()
    fill.bg_color = fill_color
    fill.corner_radius_top_left = 6
    fill.corner_radius_top_right = 6
    fill.corner_radius_bottom_left = 6
    fill.corner_radius_bottom_right = 6
    bar.add_theme_stylebox_override("background", track)
    bar.add_theme_stylebox_override("fill", fill)

func _build_status(root: Control) -> void:
    var panel := PanelContainer.new()
    panel.position = Vector2(16, 14)
    panel.custom_minimum_size = Vector2(300, 0)
    panel.size = Vector2(300, 142)
    root.add_child(panel)
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 5)
    panel.add_child(column)

    var title := Label.new()
    title.text = "SUPER PISPÓS  •  MISIÓN 01"
    title.add_theme_font_size_override("font_size", 17)
    title.add_theme_color_override("font_color", Color(1.0,0.78,0.22))
    column.add_child(title)

    var objective := Label.new()
    objective.text = "Limpia la azotea de matones"
    objective.add_theme_font_size_override("font_size", 14)
    objective.add_theme_color_override("font_color", Color(0.94,0.95,1.0))
    column.add_child(objective)

    health_bar = ProgressBar.new()
    health_bar.max_value = 100
    health_bar.value = 100
    health_bar.show_percentage = false
    _style_progress_bar(health_bar, Color(0.18, 0.88, 0.38), Color(0.12, 0.15, 0.22))
    health_bar.custom_minimum_size.y = 13
    column.add_child(_labelled_bar("VIDA", health_bar))

    energy_bar = ProgressBar.new()
    energy_bar.max_value = 100
    energy_bar.value = 100
    energy_bar.show_percentage = false
    _style_progress_bar(energy_bar, Color(0.12, 0.72, 1.0), Color(0.12, 0.15, 0.22))
    energy_bar.custom_minimum_size.y = 13
    column.add_child(_labelled_bar("ENERGÍA", energy_bar))

func _labelled_bar(caption: String, bar: ProgressBar) -> Control:
    var row := HBoxContainer.new()
    var label := Label.new()
    label.text = caption
    label.custom_minimum_size.x = 62
    label.add_theme_font_size_override("font_size", 11)
    row.add_child(label)
    bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    row.add_child(bar)
    return row

func _build_boss_status(root: Control) -> void:
    var panel := PanelContainer.new()
    panel.anchor_left = 0.5
    panel.anchor_right = 0.5
    panel.position = Vector2(-190, 14)
    panel.size = Vector2(380, 92)
    root.add_child(panel)
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 3)
    panel.add_child(column)

    boss_title = Label.new()
    boss_title.text = "CAPITÁN EXCUSA"
    boss_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    boss_title.add_theme_font_size_override("font_size", 17)
    boss_title.add_theme_color_override("font_color", Color(1.0,0.42,0.28))
    column.add_child(boss_title)

    boss_bar = ProgressBar.new()
    boss_bar.max_value = 320
    boss_bar.value = 320
    boss_bar.custom_minimum_size.y = 17
    boss_bar.show_percentage = false
    _style_progress_bar(boss_bar, Color(0.92, 0.20, 0.22), Color(0.12, 0.15, 0.22))
    column.add_child(boss_bar)

    boss_pattern = Label.new()
    boss_pattern.text = "Preparando sus excusas..."
    boss_pattern.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    boss_pattern.add_theme_font_size_override("font_size", 12)
    boss_pattern.add_theme_color_override("font_color", Color(1.0,0.9,0.65))
    column.add_child(boss_pattern)

func _on_boss_stats_changed(current: float, maximum: float, line: String) -> void:
    boss_bar.max_value = maximum
    boss_bar.value = current
    boss_pattern.text = line

func _on_boss_defeated() -> void:
    boss_title.text = "¡CAPITÁN EXCUSA DERROTADO!"
    boss_pattern.text = "¡Se quedó sin argumentos!"
    boss_bar.value = 0.0

func _build_speech(root: Control) -> void:
    var panel := PanelContainer.new()
    panel.anchor_left = 0.5
    panel.anchor_right = 0.5
    panel.anchor_top = 1.0
    panel.anchor_bottom = 1.0
    panel.position = Vector2(-210, -112)
    panel.size = Vector2(420, 42)
    root.add_child(panel)
    speech_label = Label.new()
    speech_label.text = "¡A ver quién necesita una excusa ahora!"
    speech_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    speech_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    speech_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    speech_label.add_theme_font_size_override("font_size", 15)
    speech_label.add_theme_color_override("font_color", Color(1.0,0.9,0.3))
    panel.add_child(speech_label)

func _on_power_activated(power_name: String, quip: String) -> void:
    speech_label.text = power_name + "  •  " + quip

func _build_touch_controls(root: Control) -> void:
    # Cruceta compacta a la izquierda, con margen inferior para distintas pantallas.
    _add_hold_button(root, "◀", Vector2(14, -116), "move_left", false)
    _add_hold_button(root, "▶", Vector2(142, -116), "move_right", false)
    _add_hold_button(root, "▲", Vector2(78, -178), "move_forward", false)
    _add_hold_button(root, "▼", Vector2(78, -54), "move_back", false)
    # Acciones agrupadas a la derecha y completamente dentro del área visible.
    _add_hold_button(root, "SALTAR", Vector2(-174, -178), "jump", true)
    _add_hold_button(root, "VOLAR", Vector2(-88, -178), "fly", true)
    _add_hold_button(root, "PISPÓS", Vector2(-174, -116), "pispos", true)
    _add_hold_button(root, "MANOS", Vector2(-88, -116), "hands", true)
    _add_hold_button(root, "COLA", Vector2(-131, -54), "tail", true)

func _add_hold_button(root: Control, caption: String, offset: Vector2, action: String, right_side: bool) -> void:
    var button := Button.new()
    button.text = caption
    button.size = Vector2(76, 52)
    button.add_theme_font_size_override("font_size", 12)
    button.anchor_left = 1.0 if right_side else 0.0
    button.anchor_right = 1.0 if right_side else 0.0
    button.anchor_top = 1.0
    button.anchor_bottom = 1.0
    button.position = offset
    button.focus_mode = Control.FOCUS_NONE
    root.add_child(button)
    button.button_down.connect(func(): Input.action_press(action))
    button.button_up.connect(func(): Input.action_release(action))
    button.tree_exiting.connect(func(): Input.action_release(action))
