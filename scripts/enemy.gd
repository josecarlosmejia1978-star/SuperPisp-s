extends CharacterBody3D
class_name ExcusaEnemy

@export var max_health := 70.0
@export var move_speed := 2.8
var health := 70.0
var player: Node3D

func _ready() -> void:
    add_to_group("enemies")
    health = max_health
    player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
    if not is_instance_valid(player):
        player = get_tree().get_first_node_in_group("player")
        return
    var offset := player.global_position - global_position
    offset.y = 0.0
    if offset.length() > 2.0:
        velocity.x = offset.normalized().x * move_speed
        velocity.z = offset.normalized().z * move_speed
        look_at(Vector3(player.global_position.x, global_position.y, player.global_position.z), Vector3.UP)
    else:
        velocity.x = move_toward(velocity.x, 0.0, 12.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 12.0 * delta)
    if not is_on_floor():
        velocity.y -= 20.0 * delta
    else:
        velocity.y = -0.1
    move_and_slide()

func take_damage(amount: float, power_name: String) -> void:
    health -= amount
    print("Matón: %s — ¡Eso no estaba en el trámite!" % power_name)
    if health <= 0.0:
        queue_free()
