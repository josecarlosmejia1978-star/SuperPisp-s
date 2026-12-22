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
var player: Node3D
var material: StandardMaterial3D

func _ready() -> void:
    add_to_group("enemies")
    health = max_health
    player = get_tree().get_first_node_in_group("player")
    var mesh_node := get_node_or_null("MeshInstance3D") as MeshInstance3D
    if mesh_node:
        material = mesh_node.material_override as StandardMaterial3D

func _physics_process(delta: float) -> void:
    attack_timer = maxf(0.0, attack_timer - delta)
    hit_flash = maxf(0.0, hit_flash - delta)
    if material:
        material.albedo_color = Color(1.0,0.8,0.8) if hit_flash > 0.0 else Color(0.38,0.12,0.72)

    if not is_instance_valid(player):
        player = get_tree().get_first_node_in_group("player")
        return

    var offset := player.global_position - global_position
    offset.y = 0.0
    if offset.length() > attack_distance:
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
    health -= amount
    hit_flash = 0.16
    print("Matón: %s — ¡Eso no estaba en el trámite!" % power_name)
    if health <= 0.0:
        defeated.emit(self)
        queue_free()
