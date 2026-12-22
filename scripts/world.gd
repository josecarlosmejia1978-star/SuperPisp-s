extends Node3D

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const ENEMY_SCENE := preload("res://scenes/enemy.tscn")
const BOSS_SCENE := preload("res://scenes/captain_excusa.tscn")
const HUD_SCRIPT := preload("res://scripts/mobile_hud.gd")

func _ready() -> void:
    _build_environment()
    _build_rooftop()
    var player := PLAYER_SCENE.instantiate()
    player.position = Vector3(0, 0.12, 5)
    add_child(player)
    for spawn in [Vector3(-5, 0.1, -4), Vector3(0, 0.1, -7), Vector3(5, 0.1, -4)]:
        var enemy := ENEMY_SCENE.instantiate()
        enemy.position = spawn
        add_child(enemy)
    var boss := BOSS_SCENE.instantiate()
    boss.position = Vector3(0, 0.1, -12)
    add_child(boss)
    var hud := CanvasLayer.new()
    hud.set_script(HUD_SCRIPT)
    add_child(hud)
    _add_mission_label(hud)
    _add_boss_bar(hud, boss)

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
