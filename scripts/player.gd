extends CharacterBody3D
class_name SuperPisposPlayer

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

@onready var pivot: Node3D = $CameraPivot
@onready var visual: Node3D = $Visual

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
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    var input_2d := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var basis := Basis(Vector3.UP, camera_yaw)
    var direction := (basis * Vector3(input_2d.x, 0.0, input_2d.y)).normalized()

    if direction.length() > 0.05:
        velocity.x = move_toward(velocity.x, direction.x * move_speed, acceleration * delta)
        velocity.z = move_toward(velocity.z, direction.z * move_speed, acceleration * delta)
        visual.rotation.y = lerp_angle(visual.rotation.y, atan2(direction.x, direction.z), 12.0 * delta)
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

    if Input.is_action_just_pressed("pispos"):
        use_power("Pispós", 18.0, 4.5, 24.0)
    if Input.is_action_just_pressed("hands"):
        use_power("Manos que cortan", 12.0, 3.2, 34.0)
    if Input.is_action_just_pressed("tail"):
        use_power("Cola que desmaya", 15.0, 4.0, 28.0)

    pivot.rotation.y = camera_yaw
    move_and_slide()

func use_power(power_name: String, cost: float, radius: float, damage: float) -> void:
    if attack_cooldown > 0.0 or energy < cost:
        return
    energy -= cost
    attack_cooldown = 0.55
    var hit_count := 0
    for enemy in get_tree().get_nodes_in_group("enemies"):
        if enemy is Node3D and global_position.distance_to(enemy.global_position) <= radius:
            if enemy.has_method("take_damage"):
                enemy.take_damage(damage, power_name)
                hit_count += 1
    if hit_count == 0:
        print("%s: ¡Mucho ruido para tan poco villano!" % power_name)
