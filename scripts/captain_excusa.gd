extends CharacterBody3D
class_name CaptainExcusa

signal stats_changed(current: float, maximum: float, pattern: String)
signal defeated

@export var max_health := 320.0
@export var move_speed := 2.4
var health := 320.0
var player: Node3D
var attack_clock := 2.5
var pattern_index := 0
var tell_clock := 0.0
var attacking := false
var attack_direction := Vector3.FORWARD
var body_material: StandardMaterial3D
var visual: Node3D
var defeated_state := false
const PATTERNS := ["¡PAPELEO! Puñetazo directo", "¡REORGANIZACIÓN! Onda expansiva", "¡RECORTE! Carga sin frenos"]

func _ready() -> void:
    health = max_health
    add_to_group("enemies")
    player = get_tree().get_first_node_in_group("player")
    _build_body()
    stats_changed.emit(health, max_health, PATTERNS[0])

func _build_body() -> void:
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.85
    shape.height = 2.8
    collision.shape = shape
    collision.position.y = 1.4
    add_child(collision)
    visual = Node3D.new()
    visual.position.y = 1.4
    add_child(visual)
    var torso := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.82
    mesh.height = 2.6
    torso.mesh = mesh
    body_material = StandardMaterial3D.new()
    body_material.albedo_color = Color(0.22, 0.10, 0.16)
    body_material.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
    body_material.roughness = 0.82
    torso.material_override = body_material
    visual.add_child(torso)
    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.55
    head_mesh.height = 1.1
    head.mesh = head_mesh
    head.position.y = 1.55
    head.material_override = _mat(Color(0.88, 0.62, 0.48))
    visual.add_child(head)
    var tie := MeshInstance3D.new()
    var tie_mesh := BoxMesh.new()
    tie_mesh.size = Vector3(0.22, 0.85, 0.12)
    tie.mesh = tie_mesh
    tie.position = Vector3(0, 0.55, -0.79)
    tie.material_override = _mat(Color(0.95, 0.72, 0.08))
    visual.add_child(tie)
    var badge := MeshInstance3D.new()
    var badge_mesh := BoxMesh.new()
    badge_mesh.size = Vector3(0.65, 0.38, 0.1)
    badge.mesh = badge_mesh
    badge.position = Vector3(0, 0.1, -0.82)
    badge.material_override = _mat(Color(0.65, 0.08, 0.12))
    visual.add_child(badge)

func _mat(color: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    return m

func _physics_process(delta: float) -> void:
    if defeated_state:
        return
    if not is_instance_valid(player):
        player = get_tree().get_first_node_in_group("player")
        return
    var offset := player.global_position - global_position
    offset.y = 0.0
    var distance := offset.length()
    if distance > 0.1:
        look_at(Vector3(player.global_position.x, global_position.y, player.global_position.z), Vector3.UP)
    if attacking:
        tell_clock -= delta
        if tell_clock <= 0.0:
            _execute_pattern()
        velocity.x = move_toward(velocity.x, 0.0, 14.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 14.0 * delta)
    else:
        attack_clock -= delta
        if distance > 3.2:
            velocity.x = offset.normalized().x * move_speed
            velocity.z = offset.normalized().z * move_speed
        else:
            velocity.x = move_toward(velocity.x, 0.0, 10.0 * delta)
            velocity.z = move_toward(velocity.z, 0.0, 10.0 * delta)
        if attack_clock <= 0.0:
            _begin_pattern(distance)
    if not is_on_floor():
        velocity.y -= 22.0 * delta
    else:
        velocity.y = -0.1
    move_and_slide()

func _begin_pattern(distance: float) -> void:
    pattern_index = (pattern_index + 1) % 3
    attacking = true
    attack_direction = (player.global_position - global_position).normalized()
    attack_direction.y = 0.0
    tell_clock = 0.85 if pattern_index == 1 else 0.6
    stats_changed.emit(health, max_health, PATTERNS[pattern_index])
    if pattern_index == 2 and distance > 0.1:
        attack_direction = (player.global_position - global_position).normalized()

func _execute_pattern() -> void:
    attacking = false
    if not is_instance_valid(player):
        return
    var offset := player.global_position - global_position
    offset.y = 0.0
    var distance := offset.length()
    match pattern_index:
        0:
            if distance <= 3.4 and player.has_method("receive_damage"):
                player.receive_damage(18.0)
        1:
            if distance <= 5.2 and player.has_method("receive_damage"):
                player.receive_damage(14.0)
        2:
            velocity.x = attack_direction.x * 12.0
            velocity.z = attack_direction.z * 12.0
            if distance <= 4.4 and player.has_method("receive_damage"):
                player.receive_damage(22.0)
    attack_clock = 2.0
    stats_changed.emit(health, max_health, "¡Ahora te toca, mariposón!")

func take_damage(amount: float, power_name: String) -> void:
    if defeated_state:
        return
    health = maxf(0.0, health - amount)
    if body_material:
        body_material.albedo_color = Color(1.0, 0.35, 0.25)
    stats_changed.emit(health, max_health, "¡Eso va contra el reglamento!")
    if health <= 0.0:
        defeated_state = true
        defeated.emit()
        print("CAPITÁN EXCUSA: ¡Presentaré un recurso!")
        queue_free()
    else:
        await get_tree().create_timer(0.12).timeout
        if is_instance_valid(body_material):
            body_material.albedo_color = Color(0.22, 0.10, 0.16)
