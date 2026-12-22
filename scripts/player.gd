extends CharacterBody3D
class_name SuperPisposPlayer

signal power_activated(power_name: String, quip: String)
signal stats_changed(health_value: float, energy_value: float)

@export var move_speed := 7.0
@export var acceleration := 22.0
@export var jump_velocity := 7.0
@export var glide_gravity := 2.0
@export var normal_gravity := 22.0

var energy := 100.0
var health := 100.0
var is_gliding := false
var attack_cooldown := 0.0
var camera_yaw := 0.0
var animation_clock := 0.0
var damage_flash := 0.0

@onready var pivot: Node3D = $CameraPivot
@onready var visual: Node3D = $Visual

const QUIPS := {
    "Pispós": ["¡Un poquito de brillo y a dormir!", "No te muevas... bueno, tampoco ibas muy rápido."],
    "Manos que cortan": ["¡Esto sí que es un recorte de presupuesto!", "Te faltó calle... y ahora te falta equilibrio."],
    "Cola que desmaya": ["¡Te llegó el correo: asunto, siesta!", "No es personal. Es mi cola trabajando."]
}

func _ready() -> void:
    add_to_group("player")
    if not OS.has_feature("mobile"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        camera_yaw -= event.relative.x * 0.003
    elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
    animation_clock += delta
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    damage_flash = maxf(0.0, damage_flash - delta)
    var input_2d := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var basis := Basis(Vector3.UP, camera_yaw)
    var direction := (basis * Vector3(input_2d.x, 0.0, input_2d.y)).normalized()
    var moving := direction.length() > 0.05

    if moving:
        velocity.x = move_toward(velocity.x, direction.x * move_speed, acceleration * delta)
        velocity.z = move_toward(velocity.z, direction.z * move_speed, acceleration * delta)
        # El modelo mira hacia -Z; orientar la cara hacia el sentido real de desplazamiento.
        var facing_yaw := atan2(-direction.x, -direction.z)
        visual.rotation.y = lerp_angle(visual.rotation.y, facing_yaw, 12.0 * delta)
    else:
        velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
        velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)

    is_gliding = Input.is_action_pressed("fly") and energy > 0.0 and not is_on_floor()
    if is_on_floor():
        energy = minf(100.0, energy + 18.0 * delta)
        if Input.is_action_just_pressed("jump"):
            velocity.y = jump_velocity
    else:
        velocity.y -= (glide_gravity if is_gliding else normal_gravity) * delta
        if is_gliding:
            velocity.y = maxf(velocity.y, -1.5)
            energy = maxf(0.0, energy - 22.0 * delta)

    if is_on_floor() and moving:
        visual.position.y = 0.035 + absf(sin(animation_clock * 11.0)) * 0.055
        visual.rotation.z = sin(animation_clock * 5.5) * 0.035
    elif is_gliding:
        visual.position.y = 0.10 + sin(animation_clock * 7.0) * 0.035
        # Inclinación suave hacia delante para que el vuelo no parezca una caída vertical.
        visual.rotation.x = lerp_angle(visual.rotation.x, -0.18, delta * 4.0)
        visual.rotation.z = lerp(visual.rotation.z, -0.08, delta * 4.0)
    else:
        visual.position.y = lerp(visual.position.y, 0.0, delta * 7.0)
        visual.rotation.x = lerp_angle(visual.rotation.x, 0.0, delta * 7.0)
        visual.rotation.z = lerp(visual.rotation.z, 0.0, delta * 7.0)

    if Input.is_action_just_pressed("pispos"):
        use_power("Pispós", 18.0, 4.5, 24.0)
    if Input.is_action_just_pressed("hands"):
        use_power("Manos que cortan", 12.0, 3.2, 34.0)
    if Input.is_action_just_pressed("tail"):
        use_power("Cola que desmaya", 15.0, 4.0, 28.0)

    stats_changed.emit(health, energy)
    pivot.rotation.y = camera_yaw
    move_and_slide()

func use_power(power_name: String, cost: float, radius: float, damage: float) -> void:
    if attack_cooldown > 0.0 or energy < cost:
        return
    energy -= cost
    attack_cooldown = 0.55
    if visual.has_method("play_attack"):
        visual.call("play_attack", power_name)
    _spawn_power_effect(power_name, radius)
    var hit_count := 0
    for enemy in get_tree().get_nodes_in_group("enemies"):
        if enemy is Node3D and global_position.distance_to(enemy.global_position) <= radius:
            if enemy.has_method("take_damage"):
                enemy.take_damage(damage, power_name)
                hit_count += 1
    var lines: Array = QUIPS[power_name]
    var quip: String = lines[randi() % lines.size()]
    if hit_count == 0:
        quip = "¡Qué silencio! ¿Se fueron todos o se escondieron?"
    power_activated.emit(power_name, quip)

func _spawn_power_effect(power_name: String, radius: float) -> void:
    var effect := Node3D.new()
    effect.name = "PowerEffect_" + power_name.replace(" ", "_")
    get_tree().current_scene.add_child(effect)
    effect.global_position = global_position + Vector3(0, 1.0, 0)

    var tint := Color(0.65, 0.95, 0.42)
    if power_name == "Manos que cortan":
        tint = Color(0.25, 0.85, 1.0)
    elif power_name == "Cola que desmaya":
        tint = Color(1.0, 0.72, 0.18)

    var material := StandardMaterial3D.new()
    material.albedo_color = Color(tint.r, tint.g, tint.b, 0.82)
    material.emission_enabled = true
    material.emission = tint
    material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

    var ring_node := MeshInstance3D.new()
    var ring := TorusMesh.new()
    ring.inner_radius = 0.72
    ring.outer_radius = 0.82
    ring_node.mesh = ring
    ring_node.material_override = material
    ring_node.rotation.x = PI * 0.5
    ring_node.scale = Vector3.ONE * 0.25
    effect.add_child(ring_node)

    if power_name == "Manos que cortan":
        ring_node.rotation.z = -0.55
    elif power_name == "Pispós":
        var spark := MeshInstance3D.new()
        var spark_mesh := SphereMesh.new()
        spark_mesh.radius = 0.22
        spark_mesh.height = 0.44
        spark.mesh = spark_mesh
        spark.material_override = material
        spark.position = Vector3(0, 0.45, -0.55)
        effect.add_child(spark)

    # Chispas radiales para que cada poder tenga un impacto más legible en pantalla.
    for i in range(8):
        var angle := TAU * float(i) / 8.0
        var spark := MeshInstance3D.new()
        var spark_mesh := SphereMesh.new()
        spark_mesh.radius = 0.075 if power_name == "Pispós" else 0.055
        spark_mesh.height = spark_mesh.radius * 2.0
        spark.mesh = spark_mesh
        spark.material_override = material
        spark.position = Vector3(cos(angle) * 0.35, 0.12 + sin(angle) * 0.22, -0.18)
        effect.add_child(spark)
        var spark_tween := create_tween()
        spark_tween.tween_property(spark, "position", Vector3(cos(angle) * radius * 0.72, 0.12 + sin(angle) * radius * 0.42, -0.18), 0.34).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
        spark_tween.parallel().tween_property(spark, "scale", Vector3.ZERO, 0.34)
        spark_tween.tween_callback(spark.queue_free)

    var tween := create_tween()
    tween.set_parallel(true)
    tween.tween_property(ring_node, "scale", Vector3.ONE * clampf(radius * 0.42, 1.2, 2.4), 0.38).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
    tween.tween_property(ring_node, "rotation:y", TAU, 0.38)
    tween.tween_property(material, "albedo_color:a", 0.0, 0.38)
    tween.chain().tween_callback(effect.queue_free)

func receive_damage(amount: float) -> void:
    health = maxf(0.0, health - amount)
    damage_flash = 0.2
    if health <= 0.0:
        print("SUPER PISPÓS: ¡Esto no estaba en el guion!")
        get_tree().reload_current_scene()
