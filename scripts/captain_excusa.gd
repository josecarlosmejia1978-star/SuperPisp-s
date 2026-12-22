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
var hit_knockback := Vector3.ZERO
var body_material: StandardMaterial3D
var visual: Node3D
var defeated_state := false
var attack_tween: Tween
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
    shape.radius = 0.74
    shape.height = 2.55
    collision.shape = shape
    collision.position.y = 1.28
    add_child(collision)
    visual = Node3D.new()
    visual.position.y = 1.28
    visual.scale = Vector3(0.70, 0.70, 0.70)
    add_child(visual)
    var torso := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.68
    mesh.height = 2.35
    torso.mesh = mesh
    body_material = StandardMaterial3D.new()
    body_material.albedo_color = Color(0.22, 0.10, 0.16)
    body_material.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
    body_material.roughness = 0.82
    torso.material_override = body_material
    visual.add_child(torso)
    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.44
    head_mesh.height = 0.88
    head.mesh = head_mesh
    head.position.y = 1.48
    head.material_override = _mat(Color(0.88, 0.62, 0.48))
    visual.add_child(head)
    var tie := MeshInstance3D.new()
    var tie_mesh := BoxMesh.new()
    tie_mesh.size = Vector3(0.17, 0.66, 0.10)
    tie.mesh = tie_mesh
    tie.position = Vector3(0, 0.52, -0.65)
    tie.material_override = _mat(Color(0.95, 0.72, 0.08))
    visual.add_child(tie)
    var badge := MeshInstance3D.new()
    var badge_mesh := BoxMesh.new()
    badge_mesh.size = Vector3(0.52, 0.30, 0.09)
    badge.mesh = badge_mesh
    badge.position = Vector3(0, 0.10, -0.67)
    badge.material_override = _mat(Color(0.65, 0.08, 0.12))
    visual.add_child(badge)

    # Rostro de jefe: cejas, ojos y boca para evitar una cabeza sin expresión.
    for side in [-1.0, 1.0]:
        var eye := MeshInstance3D.new()
        var eye_mesh := SphereMesh.new()
        eye_mesh.radius = 0.055
        eye_mesh.height = 0.11
        eye.mesh = eye_mesh
        eye.position = Vector3(side * 0.16, 1.58, -0.405)
        eye.material_override = _mat(Color(0.08, 0.06, 0.10))
        visual.add_child(eye)
        var brow := MeshInstance3D.new()
        var brow_mesh := BoxMesh.new()
        brow_mesh.size = Vector3(0.15, 0.045, 0.05)
        brow.mesh = brow_mesh
        brow.position = Vector3(side * 0.16, 1.68, -0.40)
        brow.rotation.z = -side * 0.18
        brow.material_override = _mat(Color(0.12, 0.07, 0.10))
        visual.add_child(brow)
    var mouth := MeshInstance3D.new()
    var mouth_mesh := BoxMesh.new()
    mouth_mesh.size = Vector3(0.16, 0.035, 0.04)
    mouth.mesh = mouth_mesh
    mouth.position = Vector3(0, 1.37, -0.425)
    mouth.material_override = _mat(Color(0.16, 0.04, 0.08))
    visual.add_child(mouth)

    # Brazos y puños para que el jefe tenga una silueta humana de villano.
    for side in [-1.0, 1.0]:
        var arm := MeshInstance3D.new()
        var arm_mesh := CapsuleMesh.new()
        arm_mesh.radius = 0.20
        arm_mesh.height = 0.92
        arm.mesh = arm_mesh
        arm.position = Vector3(side * 0.72, 0.28, -0.02)
        arm.rotation.z = -side * 0.20
        arm.material_override = _mat(Color(0.30, 0.12, 0.23))
        visual.add_child(arm)

        var fist := MeshInstance3D.new()
        var fist_mesh := SphereMesh.new()
        fist_mesh.radius = 0.19
        fist_mesh.height = 0.38
        fist.mesh = fist_mesh
        fist.position = Vector3(side * 0.79, -0.22, -0.06)
        fist.material_override = _mat(Color(0.88, 0.62, 0.48))
        visual.add_child(fist)

    # Piernas y zapatos: completan la silueta del jefe y evitan el aspecto de bloque flotante.
    for side in [-1.0, 1.0]:
        var leg := MeshInstance3D.new()
        var leg_mesh := CapsuleMesh.new()
        leg_mesh.radius = 0.22
        leg_mesh.height = 0.78
        leg.mesh = leg_mesh
        leg.position = Vector3(side * 0.30, -0.92, 0.0)
        leg.material_override = _mat(Color(0.16, 0.12, 0.24))
        visual.add_child(leg)

        var shoe := MeshInstance3D.new()
        var shoe_mesh := BoxMesh.new()
        shoe_mesh.size = Vector3(0.42, 0.22, 0.58)
        shoe.mesh = shoe_mesh
        shoe.position = Vector3(side * 0.30, -1.28, -0.12)
        shoe.material_override = _mat(Color(0.92, 0.52, 0.12))
        visual.add_child(shoe)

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
    if distance > 0.1 and not attacking:
        look_at(Vector3(player.global_position.x, global_position.y, player.global_position.z), Vector3.UP)
    if hit_knockback.length() > 0.15:
        velocity.x = hit_knockback.x
        velocity.z = hit_knockback.z
        hit_knockback = hit_knockback.move_toward(Vector3.ZERO, 20.0 * delta)
    elif attacking:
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
    if is_instance_valid(attack_tween):
        attack_tween.kill()
    attack_tween = create_tween()
    if body_material:
        var warning_color := Color(1.0, 0.28, 0.12) if pattern_index != 1 else Color(1.0, 0.72, 0.12)
        body_material.albedo_color = warning_color
        attack_tween.tween_property(body_material, "albedo_color", Color(0.22, 0.10, 0.16), tell_clock)
    if pattern_index == 0:
        attack_tween.tween_property(visual, "rotation:x", deg_to_rad(-24.0), 0.22)
        attack_tween.tween_property(visual, "rotation:x", 0.0, 0.18)
    elif pattern_index == 1:
        attack_tween.tween_property(visual, "scale", Vector3(0.82, 0.57, 0.82), 0.3)
        attack_tween.tween_property(visual, "scale", Vector3(0.70, 0.70, 0.70), 0.25)
    else:
        attack_tween.tween_property(visual, "position:z", 0.45, 0.2)
        attack_tween.tween_property(visual, "position:z", 0.0, 0.2)

func _execute_pattern() -> void:
    attacking = false
    if not is_instance_valid(player):
        return
    var offset := player.global_position - global_position
    offset.y = 0.0
    var distance := offset.length()
    match pattern_index:
        0:
            _spawn_impact(global_position + attack_direction * 1.8, Color(1.0, 0.35, 0.12), 2.0)
            if distance <= 3.4 and player.has_method("receive_damage"):
                player.receive_damage(18.0)
        1:
            _spawn_shockwave()
            if distance <= 5.2 and player.has_method("receive_damage"):
                player.receive_damage(14.0)
        2:
            velocity.x = attack_direction.x * 12.0
            velocity.z = attack_direction.z * 12.0
            _spawn_impact(global_position, Color(1.0, 0.75, 0.12), 2.8)
            if distance <= 4.4 and player.has_method("receive_damage"):
                player.receive_damage(22.0)
    attack_clock = 2.0
    stats_changed.emit(health, max_health, "¡Ahora te toca, mariposón!")

func _spawn_impact(at_position: Vector3, tint: Color, radius: float) -> void:
    var flash := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 0.5
    sphere.height = 1.0
    flash.mesh = sphere
    var mat := _mat(tint)
    flash.material_override = mat
    get_tree().current_scene.add_child(flash)
    flash.global_position = at_position + Vector3.UP * 0.7
    flash.scale = Vector3.ONE * 0.15
    var tw := create_tween()
    tw.tween_property(flash, "scale", Vector3.ONE * radius, 0.22)
    tw.parallel().tween_property(mat, "albedo_color:a", 0.0, 0.22)
    tw.tween_callback(flash.queue_free)

func _spawn_shockwave() -> void:
    var ring := MeshInstance3D.new()
    var torus := TorusMesh.new()
    torus.inner_radius = 0.72
    torus.outer_radius = 1.0
    ring.mesh = torus
    ring.material_override = _mat(Color(1.0, 0.48, 0.12))
    get_tree().current_scene.add_child(ring)
    ring.global_position = global_position + Vector3.UP * 0.12
    ring.scale = Vector3(0.3, 0.3, 0.3)
    var tw := create_tween()
    tw.tween_property(ring, "scale", Vector3(5.2, 0.5, 5.2), 0.48)
    tw.parallel().tween_property(ring, "transparency", 1.0, 0.48)
    tw.tween_callback(ring.queue_free)

func take_damage(amount: float, power_name: String) -> void:
    if defeated_state:
        return
    health = maxf(0.0, health - amount)
    var recoil_direction := global_position - (player.global_position if is_instance_valid(player) else global_position - Vector3.BACK)
    recoil_direction.y = 0.0
    if recoil_direction.length_squared() > 0.001:
        hit_knockback = recoil_direction.normalized() * 4.2
    _spawn_impact(global_position + Vector3.UP * 1.5, Color(1.0, 0.9, 0.25), 1.55)
    _spawn_hit_burst()
    if body_material:
        body_material.albedo_color = Color(1.0, 0.35, 0.25)
    if is_instance_valid(attack_tween):
        attack_tween.kill()
    attack_tween = create_tween()
    attack_tween.tween_property(visual, "position:x", 0.22, 0.045)
    attack_tween.tween_property(visual, "position:x", -0.22, 0.045)
    attack_tween.tween_property(visual, "position:x", 0.0, 0.045)
    attack_tween.parallel().tween_property(visual, "scale", Vector3(0.78, 0.64, 0.78), 0.07)
    attack_tween.tween_property(visual, "scale", Vector3(0.67, 0.74, 0.67), 0.08)
    attack_tween.tween_property(visual, "scale", Vector3(0.70, 0.70, 0.70), 0.10)
    stats_changed.emit(health, max_health, "¡Eso va contra el reglamento!")
    if health <= 0.0:
        _play_defeat_sequence()
    else:
        await get_tree().create_timer(0.16).timeout
        if is_instance_valid(body_material) and not defeated_state:
            body_material.albedo_color = Color(0.22, 0.10, 0.16)


func _spawn_hit_burst() -> void:
    var ring := MeshInstance3D.new()
    var torus := TorusMesh.new()
    torus.inner_radius = 0.28
    torus.outer_radius = 0.42
    ring.mesh = torus
    var mat := _mat(Color(1.0, 0.88, 0.2))
    ring.material_override = mat
    get_tree().current_scene.add_child(ring)
    ring.global_position = global_position + Vector3.UP * 1.45
    ring.scale = Vector3(0.18, 0.18, 0.18)
    var tw := create_tween()
    tw.tween_property(ring, "scale", Vector3(2.4, 2.4, 2.4), 0.20)
    tw.parallel().tween_property(mat, "albedo_color:a", 0.0, 0.20)
    tw.tween_callback(ring.queue_free)

func _play_defeat_sequence() -> void:
    defeated_state = true
    attacking = false
    var collision := get_node_or_null("CollisionShape3D") as CollisionShape3D
    if collision:
        collision.set_deferred("disabled", true)
    velocity = Vector3.ZERO
    stats_changed.emit(0.0, max_health, "¡Se quedó sin argumentos!")
    defeated.emit()
    print("CAPITÁN EXCUSA: ¡Presentaré un recurso!")
    _spawn_shockwave()
    var tw := create_tween()
    tw.tween_property(visual, "rotation:z", deg_to_rad(82.0), 0.65).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
    tw.parallel().tween_property(visual, "position:y", 0.55, 0.65)
    tw.tween_interval(0.65)
    tw.tween_property(visual, "scale", Vector3(0.05, 0.05, 0.05), 0.35)
    await tw.finished
    queue_free()
