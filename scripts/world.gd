extends Node3D

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const ENEMY_SCENE := preload("res://scenes/enemy.tscn")
const BOSS_SCENE := preload("res://scenes/captain_excusa.tscn")
const HUD_SCRIPT := preload("res://scripts/mobile_hud.gd")

var mission_started_at := 0
var defeated_enemies := 0
var remaining_enemies := 4
var mission_finished := false
var mission_hud: CanvasLayer

func _ready() -> void:
    mission_started_at = Time.get_ticks_msec()
    _build_environment()
    _build_rooftop()
    var player := PLAYER_SCENE.instantiate()
    player.position = Vector3(0, 0.12, 5)
    add_child(player)
    for spawn in [Vector3(-5, 0.1, -4), Vector3(0, 0.1, -7), Vector3(5, 0.1, -4)]:
        var enemy := ENEMY_SCENE.instantiate()
        enemy.position = spawn
        enemy.defeated.connect(_on_enemy_defeated)
        add_child(enemy)
    var boss := BOSS_SCENE.instantiate()
    boss.position = Vector3(0, 0.1, -12)
    boss.defeated.connect(_on_boss_defeated)
    add_child(boss)
    mission_hud = CanvasLayer.new()
    mission_hud.set_script(HUD_SCRIPT)
    add_child(mission_hud)
    _add_mission_label(mission_hud)
    _add_boss_bar(mission_hud, boss)

func _on_enemy_defeated(_enemy: Node3D) -> void:
    if mission_finished:
        return
    defeated_enemies += 1
    remaining_enemies -= 1
    _check_mission_complete()

func _on_boss_defeated() -> void:
    if mission_finished:
        return
    defeated_enemies += 1
    remaining_enemies -= 1
    _check_mission_complete()

func _check_mission_complete() -> void:
    if remaining_enemies <= 0 and not mission_finished:
        mission_finished = true
        _show_mission_complete()

func _show_mission_complete() -> void:
    var elapsed := int((Time.get_ticks_msec() - mission_started_at) / 1000)
    var minutes := int(elapsed / 60)
    var seconds := elapsed % 60
    var time_text := "%02d:%02d" % [minutes, seconds]
    var time_bonus := maxi(0, 300 - elapsed)
    var score := 1000 + defeated_enemies * 100 + time_bonus

    var progress := ConfigFile.new()
    progress.load("user://super_pispos_progress.cfg")
    progress.set_value("missions", "unlocked_mission", maxi(2, int(progress.get_value("missions", "unlocked_mission", 1))))
    progress.set_value("missions", "mission_1_completed", true)
    progress.save("user://super_pispos_progress.cfg")

    var overlay := Control.new()
    overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    overlay.mouse_filter = Control.MOUSE_FILTER_STOP
    mission_hud.add_child(overlay)

    var shade := ColorRect.new()
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.color = Color(0.025, 0.02, 0.07, 0.88)
    overlay.add_child(shade)

    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    overlay.add_child(center)

    var panel := PanelContainer.new()
    panel.custom_minimum_size = Vector2( minf(520.0, get_viewport().get_visible_rect().size.x - 32.0), 330.0)
    center.add_child(panel)
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 14)
    panel.add_child(column)

    var title := Label.new()
    title.text = "¡MISIÓN COMPLETADA!"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 30)
    title.add_theme_color_override("font_color", Color(1.0, 0.82, 0.18))
    column.add_child(title)

    var subtitle := Label.new()
    subtitle.text = "El Capitán Excusa se quedó sin argumentos."
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    subtitle.add_theme_font_size_override("font_size", 17)
    column.add_child(subtitle)

    _add_result_line(column, "TIEMPO", time_text)
    _add_result_line(column, "ENEMIGOS DERROTADOS", str(defeated_enemies))
    _add_result_line(column, "PUNTUACIÓN", str(score))

    var unlocked := Label.new()
    unlocked.text = "¡MISIÓN 2 DESBLOQUEADA!"
    unlocked.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    unlocked.add_theme_font_size_override("font_size", 21)
    unlocked.add_theme_color_override("font_color", Color(0.35, 1.0, 0.55))
    column.add_child(unlocked)

    var next_button := Button.new()
    next_button.text = "CONTINUAR"
    next_button.custom_minimum_size.y = 52
    next_button.add_theme_font_size_override("font_size", 19)
    next_button.pressed.connect(func() -> void:
        unlocked.text = "MISIÓN 2: PRÓXIMAMENTE"
        next_button.text = "MISIÓN DESBLOQUEADA"
        next_button.disabled = true
    )
    column.add_child(next_button)

func _add_result_line(parent: VBoxContainer, caption: String, value: String) -> void:
    var line := Label.new()
    line.text = caption + "   •   " + value
    line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    line.add_theme_font_size_override("font_size", 20)
    line.add_theme_color_override("font_color", Color.WHITE)
    parent.add_child(line)

func _flat_material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    return material

func _build_environment() -> void:
    var environment := WorldEnvironment.new()
    var settings := Environment.new()
    settings.background_mode = Environment.BG_COLOR
    settings.background_color = Color(0.22, 0.18, 0.42)
    settings.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    settings.ambient_light_color = Color(0.72, 0.68, 0.95)
    settings.ambient_light_energy = 0.8
    environment.environment = settings
    add_child(environment)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -25, 0)
    sun.light_color = Color(1.0, 0.72, 0.58)
    sun.light_energy = 1.35
    add_child(sun)

func _build_rooftop() -> void:
    var floor_body := StaticBody3D.new()
    floor_body.name = "Azotea"
    add_child(floor_body)
    var floor_mesh := MeshInstance3D.new()
    var slab := BoxMesh.new()
    slab.size = Vector3(32, 0.5, 32)
    floor_mesh.mesh = slab
    floor_mesh.material_override = _flat_material(Color(0.28, 0.32, 0.43))
    floor_mesh.position.y = -0.25
    floor_body.add_child(floor_mesh)
    var floor_collision := CollisionShape3D.new()
    var floor_shape := BoxShape3D.new()
    floor_shape.size = slab.size
    floor_collision.shape = floor_shape
    floor_collision.position.y = -0.25
    floor_body.add_child(floor_collision)

    for i in range(9):
        var building := MeshInstance3D.new()
        var block := BoxMesh.new()
        block.size = Vector3(2.0 + float(i % 3), 5.0 + float(i % 4) * 1.6, 2.0)
        building.mesh = block
        building.material_override = _flat_material([Color(0.12,0.18,0.34), Color(0.2,0.24,0.42), Color(0.3,0.2,0.38)][i % 3])
        building.position = Vector3(-14.0 + float(i) * 3.5, block.size.y * 0.5 - 0.1, -14.0)
        add_child(building)

    _add_roof_crates()

func _add_roof_crates() -> void:
    for point in [Vector3(-8,0.7,-2), Vector3(8,0.7,1), Vector3(9,0.7,-8)]:
        var crate := MeshInstance3D.new()
        var mesh := BoxMesh.new()
        mesh.size = Vector3(1.4, 1.4, 1.4)
        crate.mesh = mesh
        crate.material_override = _flat_material(Color(0.62, 0.32, 0.12))
        crate.position = point
        add_child(crate)

func _add_mission_label(hud: CanvasLayer) -> void:
    var label := Label.new()
    label.text = "MISIÓN 1  |  Limpia la azotea de matones del Capitán Excusa"
    label.position = Vector2(22, 18)
    label.add_theme_font_size_override("font_size", 22)
    label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.2))
    hud.add_child(label)

func _add_boss_bar(hud: CanvasLayer, boss: Node) -> void:
    var title := Label.new()
    title.text = "CAPITÁN EXCUSA"
    title.position = Vector2(22, 52)
    title.add_theme_font_size_override("font_size", 20)
    title.add_theme_color_override("font_color", Color(1.0, 0.42, 0.28))
    hud.add_child(title)
    var bar := ProgressBar.new()
    bar.position = Vector2(22, 80)
    bar.size = Vector2(360, 22)
    bar.min_value = 0.0
    bar.max_value = boss.max_health
    bar.value = boss.health
    bar.show_percentage = false
    hud.add_child(bar)
    var pattern := Label.new()
    pattern.position = Vector2(22, 106)
    pattern.add_theme_font_size_override("font_size", 16)
    pattern.add_theme_color_override("font_color", Color(1.0, 0.9, 0.65))
    hud.add_child(pattern)
    boss.stats_changed.connect(func(current: float, maximum: float, line: String) -> void:
        bar.max_value = maximum
        bar.value = current
        pattern.text = line
    )
    boss.defeated.connect(func() -> void:
        title.text = "¡CAPITÁN EXCUSA DERROTADO!"
        pattern.text = "¡Se quedó sin argumentos!"
        bar.value = 0.0
    )
