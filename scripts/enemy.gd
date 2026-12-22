extends CharacterBody3D
class_name ExcusaEnemy

signal defeated(enemy: Node3D)

@export var max_health := 70.0
@export var move_speed := 2.8
@export var attack_damage := 8.0
@export var attack_distance := 2.0
@export var attack_interval := 1.4

var health := 70.0
var attack_timer := 0.0
var hit_flash := 0.0
var knockback := Vector3.ZERO
var defeat_started := false
var defeat_time := 0.0
var player: Node3D
var material: StandardMaterial3D

func _ready() -> void:
    add_to_group("enemies")
    health = max_health
    player = get_tree().get_first_node_in_group("player")
    var mesh_node := get_node_or_null("MeshInstance3D") as MeshInstance3D
    if mesh_node:
        material = mesh_node.material_override as StandardMaterial3D
    _build_enemy_details()

func _build_enemy_details() -> void:
    # Rasgos simples de cómic para que los matones no sean cápsulas sin identidad.
    var skin := StandardMaterial3D.new()
    skin.albedo_color = Color(0.78, 0.48, 0.35)
    skin.roughness = 0.9
    var dark := StandardMaterial3D.new()
    dark.albedo_color = Color(0.07, 0.06, 0.12)
    var accent := StandardMaterial3D.new()
    accent.albedo_color = Color(0.95, 0.48, 0.12)
    accent.roughness = 0.85

    var head := MeshInstance3D.new()
    head.name = "MatonHead"
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.34
    head_mesh.height = 0.68
    head.mesh = head_mesh
    head.position = Vector3(0, 1.78, 0)
    head.material_override = skin
    add_child(head)

    for side in [-1.0, 1.0]:
        var eye := MeshInstance3D.new()
        var eye_mesh := SphereMesh.new()
        eye_mesh.radius = 0.045
        eye_mesh.height = 0.09
        eye.mesh = eye_mesh
        eye.scale = Vector3(1.0, 1.0, 0.45)
        eye.position = Vector3(side * 0.12, 1.82, -0.295)
        eye.material_override = dark
        add_child(eye)

    var vest := MeshInstance3D.new()
    vest.name = "OrangeVest"
    var vest_mesh := BoxMesh.new()
    vest_mesh.size = Vector3(0.58, 0.38, 0.12)
    vest.mesh = vest_mesh
    vest.position = Vector3(0, 1.02, -0.39)
    vest.material_override = accent
    add_child(vest)

    var belt := MeshInstance3D.new()
    var belt_mesh := BoxMesh.new()
    belt_mesh.size = Vector3(0.48, 0.09, 0.14)
    belt.mesh = belt_mesh
    belt.position = Vector3(0, 0.72, -0.38)
    belt.material_override = dark
    add_child(belt)

    # Brazos, manos, piernas y botas para romper la silueta de cápsula.
    for side in [-1.0, 1.0]:
        var arm := MeshInstance3D.new()
        var arm_mesh := CapsuleMesh.new()
        arm_mesh.radius = 0.14
        arm_mesh.height = 0.72
        arm.mesh = arm_mesh
        arm.position = Vector3(side * 0.43, 1.05, 0.0)
        arm.rotation.z = -side * 0.22
        arm.material_override = skin
        add_child(arm)

        var glove := MeshInstance3D.new()
        var glove_mesh := SphereMesh.new()
        glove_mesh.radius = 0.16
        glove_mesh.height = 0.30
        glove.mesh = glove_mesh
        glove.position = Vector3(side * 0.48, 0.68, -0.02)
        glove.material_override = dark
        add_child(glove)

        var leg := MeshInstance3D.new()
        var leg_mesh := CapsuleMesh.new()
        leg_mesh.radius = 0.16
        leg_mesh.height = 0.62
        leg.mesh = leg_mesh
        leg.position = Vector3(side * 0.19, 0.30, 0.0)
        leg.material_override = dark
        add_child(leg)

        var boot := MeshInstance3D.new()
        var boot_mesh := BoxMesh.new()
        boot_mesh.size = Vector3(0.30, 0.18, 0.42)
        boot.mesh = boot_mesh
        boot.position = Vector3(side * 0.19, 0.10, -0.08)
        boot.material_override = accent
        add_child(boot)

    # Cejas gruesas y una boca de gesto desafiante.
    for side in [-1.0, 1.0]:
        var brow := MeshInstance3D.new()
        var brow_mesh := BoxMesh.new()
        brow_mesh.size = Vector3(0.16, 0.045, 0.07)
        brow.mesh = brow_mesh
        brow.position = Vector3(side * 0.12, 1.91, -0.30)
        brow.rotation.z = -side * 0.18
        brow.material_override = dark
        add_child(brow)

    var mouth := MeshInstance3D.new()
    var mouth_mesh := BoxMesh.new()
    mouth_mesh.size = Vector3(0.16, 0.035, 0.045)
    mouth.mesh = mouth_mesh
    mouth.position = Vector3(0, 1.67, -0.315)
    mouth.material_override = dark
    add_child(mouth)

func _physics_process(delta: float) -> void:
    attack_timer = maxf(0.0, attack_timer - delta)
    hit_flash = maxf(0.0, hit_flash - delta)
    if defeat_started:
        defeat_time += delta
        scale = Vector3.ONE * maxf(0.02, 1.0 - defeat_time * 3.2)
        rotation.z += delta * 8.0
        if defeat_time >= 0.32:
            defeated.emit(self)
            queue_free()
        return
    if material:
        material.albedo_color = Color(1.0,0.8,0.8) if hit_flash > 0.0 else Color(0.38,0.12,0.72)

    if not is_instance_valid(player):
        player = get_tree().get_first_node_in_group("player")
        return

    var offset := player.global_position - global_position
    offset.y = 0.0
    if knockback.length() > 0.12:
        velocity.x = knockback.x
        velocity.z = knockback.z
        knockback = knockback.move_toward(Vector3.ZERO, 18.0 * delta)
    elif offset.length() > attack_distance:
        velocity.x = offset.normalized().x * move_speed
        velocity.z = offset.normalized().z * move_speed
        if offset.length() > 0.1:
            look_at(Vector3(player.global_position.x, global_position.y, player.global_position.z), Vector3.UP)
    else:
        velocity.x = move_toward(velocity.x, 0.0, 12.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 12.0 * delta)
        if attack_timer <= 0.0 and player.has_method("receive_damage"):
            player.receive_damage(attack_damage)
            attack_timer = attack_interval

    if not is_on_floor():
        velocity.y -= 20.0 * delta
    else:
        velocity.y = -0.1
    move_and_slide()

func take_damage(amount: float, power_name: String) -> void:
    if defeat_started:
        return
    health -= amount
    hit_flash = 0.22
    # Pequeño squash-and-stretch para que el impacto se lea también en el cuerpo.
    var hit_tween := create_tween()
    hit_tween.tween_property(self, "scale", Vector3(1.10, 0.88, 1.10), 0.07)
    hit_tween.tween_property(self, "scale", Vector3.ONE, 0.12)
    var away := global_position - player.global_position if is_instance_valid(player) else Vector3.BACK
    away.y = 0.0
    if away.length_squared() > 0.001:
        knockback = away.normalized() * 5.5
    print("Matón: %s — ¡Eso no estaba en el trámite!" % power_name)
    if health <= 0.0:
        defeat_started = true
        defeat_time = 0.0
        velocity = Vector3.ZERO
