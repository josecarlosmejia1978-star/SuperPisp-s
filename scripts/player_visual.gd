extends Node3D
class_name PisposVisual

var wing_left: Node3D
var wing_right: Node3D
var tail: Node3D
var arm_left: Node3D
var arm_right: Node3D
var leg_left: Node3D
var leg_right: Node3D
var torso: MeshInstance3D
var wing_phase := 0.0
var body_phase := 0.0
var arm_attack_offset := Vector2.ZERO
var leg_attack_offset := Vector2.ZERO
var tail_attack_offset := 0.0
var attack_tween: Tween

func _ready() -> void:
    _build_character()

func _process(delta: float) -> void:
    var flying := Input.is_action_pressed("fly")
    var moving := Input.get_vector("move_left", "move_right", "move_forward", "move_back").length() > 0.12
    var player_body := get_parent() as CharacterBody3D
    var airborne := player_body != null and not player_body.is_on_floor()
    wing_phase += delta * (11.5 if flying else 1.8)
    body_phase += delta * (10.5 if moving else 2.0)
    var flap := sin(wing_phase)
    var flap_amount := 0.38 if flying else 0.035
    if is_instance_valid(wing_left):
        wing_left.rotation.y = lerpf(wing_left.rotation.y, flap * flap_amount, minf(1.0, delta * 13.0))
        wing_left.rotation.z = lerpf(wing_left.rotation.z, 0.28 + flap * (0.06 if flying else 0.015), minf(1.0, delta * 9.0))
    if is_instance_valid(wing_right):
        wing_right.rotation.y = lerpf(wing_right.rotation.y, -flap * flap_amount, minf(1.0, delta * 13.0))
        wing_right.rotation.z = lerpf(wing_right.rotation.z, -0.28 - flap * (0.06 if flying else 0.015), minf(1.0, delta * 9.0))

    if is_instance_valid(torso):
        var breath := sin(body_phase * 0.45) * 0.012
        torso.scale = Vector3(0.74 + breath, 0.88 + breath * 1.5, 0.42 + breath)

    var arm_swing := sin(body_phase) * (0.62 if moving else 0.035)
    var leg_swing := sin(body_phase + PI) * (0.68 if moving else 0.025)
    # Carrera: brazos y piernas alternan con amplitud moderada; vuelo: postura extendida.
    var run_arm := sin(body_phase) * (0.48 if moving else 0.025)
    var run_leg := sin(body_phase + PI) * (0.54 if moving else 0.02)
    var arm_target := -0.92 if flying else (-0.38 if airborne else run_arm)
    var leg_target := 0.22 if flying else (0.42 if airborne else run_leg)
    if is_instance_valid(arm_left):
        arm_left.rotation.x = lerpf(arm_left.rotation.x, arm_target + (run_arm * 0.16) + arm_attack_offset.x, minf(1.0, delta * 8.5))
    if is_instance_valid(arm_right):
        arm_right.rotation.x = lerpf(arm_right.rotation.x, arm_target - (run_arm * 0.16) + arm_attack_offset.y, minf(1.0, delta * 8.5))
    if is_instance_valid(leg_left):
        leg_left.rotation.x = lerpf(leg_left.rotation.x, leg_target + run_leg * (0.30 if not airborne else 0.10) + leg_attack_offset.x, minf(1.0, delta * 8.0))
    if is_instance_valid(leg_right):
        leg_right.rotation.x = lerpf(leg_right.rotation.x, leg_target - run_leg * (0.30 if not airborne else 0.10) + leg_attack_offset.y, minf(1.0, delta * 8.0))
    if is_instance_valid(tail):
        tail.rotation.x = lerpf(tail.rotation.x, sin(wing_phase * 0.65) * (0.20 if flying else 0.06) + tail_attack_offset, minf(1.0, delta * 5.0))
        tail.rotation.z = lerpf(tail.rotation.z, sin(wing_phase * 0.42) * 0.08, minf(1.0, delta * 4.0))


func play_attack(power_name: String) -> void:
    if attack_tween and attack_tween.is_running():
        attack_tween.kill()
    arm_attack_offset = Vector2.ZERO
    leg_attack_offset = Vector2.ZERO
    tail_attack_offset = 0.0
    attack_tween = create_tween()
    attack_tween.set_trans(Tween.TRANS_BACK)
    attack_tween.set_ease(Tween.EASE_OUT)
    if power_name == "Manos que cortan":
        # Golpe cruzado: un puño sale hacia delante y el otro acompaña.
        attack_tween.tween_property(self, "arm_attack_offset", Vector2(-1.55, -0.48), 0.10)
        attack_tween.parallel().tween_property(self, "leg_attack_offset", Vector2(0.18, -0.12), 0.10)
    elif power_name == "Cola que desmaya":
        # Latigazo de cola: brazos abiertos y cadera girando.
        attack_tween.tween_property(self, "arm_attack_offset", Vector2(-0.72, -0.72), 0.10)
        attack_tween.parallel().tween_property(self, "tail_attack_offset", 1.25, 0.10)
        attack_tween.parallel().tween_property(self, "leg_attack_offset", Vector2(0.12, -0.12), 0.10)
    else:
        # Descarga de Pispós: postura amplia para liberar el anillo de energía.
        attack_tween.tween_property(self, "arm_attack_offset", Vector2(-0.95, -0.95), 0.12)
        attack_tween.parallel().tween_property(self, "leg_attack_offset", Vector2(0.10, -0.10), 0.12)
    attack_tween.tween_interval(0.06)
    attack_tween.tween_property(self, "arm_attack_offset", Vector2.ZERO, 0.18)
    attack_tween.parallel().tween_property(self, "leg_attack_offset", Vector2.ZERO, 0.18)
    attack_tween.parallel().tween_property(self, "tail_attack_offset", 0.0, 0.18)

func _mat(color: Color, metallic := 0.0) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.metallic = metallic
    m.roughness = 0.82
    m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
    m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
    m.specular_mode = BaseMaterial3D.SPECULAR_TOON
    return m

func _part(parent: Node3D, name: String, mesh: PrimitiveMesh, pos: Vector3, color: Color, rot := Vector3.ZERO) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.name = name
    node.mesh = mesh
    node.position = pos
    node.rotation = rot
    node.material_override = _mat(color)
    parent.add_child(node)
    return node

func _sphere(parent: Node3D, name: String, pos: Vector3, scale: Vector3, color: Color) -> MeshInstance3D:
    var mesh := SphereMesh.new()
    mesh.radius = 0.5
    mesh.height = 1.0
    var node := _part(parent, name, mesh, pos, color)
    node.scale = scale
    return node

func _box(parent: Node3D, name: String, pos: Vector3, size: Vector3, color: Color, rot := Vector3.ZERO) -> MeshInstance3D:
    var mesh := BoxMesh.new()
    mesh.size = size
    return _part(parent, name, mesh, pos, color, rot)

func _build_character() -> void:
    var pink := _mat(Color(0.94, 0.16, 0.48))
    var pale_pink := Color(1.0, 0.58, 0.72)
    var green := Color(0.18, 0.78, 0.53)
    var blue := Color(0.20, 0.48, 0.91)
    var dark := Color(0.10, 0.10, 0.20)
    var skin := Color(0.94, 0.66, 0.62)

    # Torso, belt and head
    torso = _sphere(self, "Torso", Vector3(0, 1.08, 0), Vector3(0.74, 0.88, 0.42), Color(0.94,0.18,0.48))
    _box(self, "Belt", Vector3(0, 0.58, 0), Vector3(0.72,0.16,0.42), blue)
    _sphere(self, "Buckle", Vector3(0,0.59,-0.22), Vector3(0.18,0.18,0.08), Color(1,0.85,0.2))
    _sphere(self, "Neck", Vector3(0, 1.72, -0.015), Vector3(0.25, 0.30, 0.25), skin)
    _sphere(self, "Head", Vector3(0, 2.05, 0), Vector3(0.48,0.55,0.43), skin)
    _sphere(self, "Hair", Vector3(0,2.39,0.02), Vector3(0.5,0.23,0.44), dark)
    _sphere(self, "HairFront", Vector3(0, 2.34, -0.31), Vector3(0.34, 0.13, 0.16), dark)
    _sphere(self, "EyeLeft", Vector3(-0.17,2.12,-0.37), Vector3(0.07,0.11,0.045), Color.WHITE)
    _sphere(self, "EyeRight", Vector3(0.17,2.12,-0.37), Vector3(0.07,0.11,0.045), Color.WHITE)
    _sphere(self, "PupilLeft", Vector3(-0.16,2.11,-0.41), Vector3(0.035,0.06,0.025), dark)
    _sphere(self, "PupilRight", Vector3(0.18,2.11,-0.41), Vector3(0.035,0.06,0.025), dark)
    _box(self, "EyebrowLeft", Vector3(-0.17,2.25,-0.405), Vector3(0.15,0.045,0.035), dark, Vector3(0, 0, -0.12))
    _box(self, "EyebrowRight", Vector3(0.17,2.25,-0.405), Vector3(0.15,0.045,0.035), dark, Vector3(0, 0, 0.12))
    _box(self, "Mask", Vector3(0,2.18,-0.37), Vector3(0.58,0.16,0.055), green)
    _sphere(self, "Nose", Vector3(0,2.00,-0.425), Vector3(0.07,0.07,0.045), Color(0.86, 0.48, 0.48))
    _sphere(self, "Mouth", Vector3(0,1.91,-0.39), Vector3(0.13,0.045,0.035), dark)

    # Anatomía principal definida debajo: se evita duplicar pecho y emblema.

    # Anatomía de superhéroe de cómic: pecho ancho, deltoides y brazos potentes.
    _sphere(self, "PectoralLeft", Vector3(-0.21, 1.38, -0.31), Vector3(0.38, 0.27, 0.20), Color(1.0, 0.30, 0.58))
    _sphere(self, "PectoralRight", Vector3(0.21, 1.38, -0.31), Vector3(0.38, 0.27, 0.20), Color(1.0, 0.30, 0.58))
    _sphere(self, "DeltoidLeft", Vector3(-0.53, 1.48, 0.0), Vector3(0.34, 0.33, 0.31), Color(1.0, 0.40, 0.65))
    _sphere(self, "DeltoidRight", Vector3(0.53, 1.48, 0.0), Vector3(0.34, 0.33, 0.31), Color(1.0, 0.40, 0.65))
    _sphere(self, "BicepLeft", Vector3(-0.58, 1.25, -0.015), Vector3(0.23, 0.34, 0.24), Color(0.96, 0.24, 0.53))
    _sphere(self, "BicepRight", Vector3(0.58, 1.25, -0.015), Vector3(0.23, 0.34, 0.24), Color(0.96, 0.24, 0.53))
    _sphere(self, "TricepLeft", Vector3(-0.59, 1.24, 0.16), Vector3(0.20, 0.30, 0.20), Color(0.79, 0.12, 0.40))
    _sphere(self, "TricepRight", Vector3(0.59, 1.24, 0.16), Vector3(0.20, 0.30, 0.20), Color(0.79, 0.12, 0.40))

    # Abdominales marcados y oblicuos de estilo ilustración de cómic.
    for row in range(3):
        var abdominal_y := 1.12 - float(row) * 0.19
        for side in [-1.0, 1.0]:
            _sphere(self, "Abdominal", Vector3(side * 0.105, abdominal_y, -0.315), Vector3(0.105, 0.105, 0.075), Color(0.82, 0.12, 0.41))
    _sphere(self, "ObliqueLeft", Vector3(-0.27, 0.91, -0.22), Vector3(0.12, 0.25, 0.13), Color(0.84, 0.13, 0.42))
    _sphere(self, "ObliqueRight", Vector3(0.27, 0.91, -0.22), Vector3(0.12, 0.25, 0.13), Color(0.84, 0.13, 0.42))

    # Brazos articulados: pivotes en hombros para animar carrera y vuelo.
    arm_left = Node3D.new()
    arm_left.name = "ArmLeftPivot"
    arm_left.position = Vector3(-0.53, 1.48, 0)
    add_child(arm_left)
    arm_right = Node3D.new()
    arm_right.name = "ArmRightPivot"
    arm_right.position = Vector3(0.53, 1.48, 0)
    add_child(arm_right)
    for side in [-1.0, 1.0]:
        var arm_pivot: Node3D = arm_left if side < 0 else arm_right
        _sphere(arm_pivot, "Shoulder", Vector3(0, 0, 0), Vector3(0.25, 0.27, 0.27), pale_pink)
        _box(arm_pivot, "Forearm", Vector3(side * 0.18, -0.32, 0), Vector3(0.25, 0.58, 0.25), pale_pink, Vector3(0, 0, side * 0.18))
        _sphere(arm_pivot, "Glove", Vector3(side * 0.22, -0.65, -0.02), Vector3(0.28, 0.25, 0.28), green)

    # Piernas articuladas con botas azules.
    leg_left = Node3D.new()
    leg_left.name = "LegLeftPivot"
    leg_left.position = Vector3(-0.22, 0.58, 0)
    add_child(leg_left)
    leg_right = Node3D.new()
    leg_right.name = "LegRightPivot"
    leg_right.position = Vector3(0.22, 0.58, 0)
    add_child(leg_right)
    for side in [-1.0, 1.0]:
        var leg_pivot: Node3D = leg_left if side < 0 else leg_right
        _box(leg_pivot, "Thigh", Vector3(0, -0.27, 0), Vector3(0.28, 0.55, 0.32), Color(0.94, 0.18, 0.48))
        _sphere(leg_pivot, "Knee", Vector3(0, -0.52, -0.12), Vector3(0.17, 0.16, 0.17), Color(0.96, 0.22, 0.51))
        _box(leg_pivot, "Boot", Vector3(0, -0.61, -0.04), Vector3(0.34, 0.38, 0.48), blue)
        _box(leg_pivot, "BootToe", Vector3(0, -0.74, -0.29), Vector3(0.34, 0.16, 0.30), Color(0.12, 0.34, 0.78))

    # Butterfly wings with four bright panels and dark vein lines
    wing_left = _make_wing(-1.0, green, Color(1.0,0.42,0.62), Color(0.98,0.76,0.24))
    wing_right = _make_wing(1.0, Color(0.24,0.78,0.84), Color(1.0,0.42,0.62), Color(0.98,0.76,0.24))
    # Flexible segmented tail
    tail = Node3D.new()
    tail.name = "DesmayadoraTail"
    tail.position = Vector3(0,0.62,0.28)
    add_child(tail)
    for i in range(4):
        _sphere(tail, "TailSegment", Vector3(0, -float(i)*0.15, 0.16+float(i)*0.13), Vector3(0.13,0.15,0.18), Color(0.94,0.18,0.48))
    _sphere(tail, "TailTip", Vector3(0,-0.62,0.72), Vector3(0.2,0.16,0.24), green)

    # Chest emblem: stylized eye
    _sphere(self, "ChestEmblem", Vector3(0,1.28,-0.365), Vector3(0.2,0.14,0.045), Color(0.12,0.55,0.92))
    _sphere(self, "ChestEye", Vector3(0,1.28,-0.405), Vector3(0.065,0.08,0.025), Color.WHITE)

func _make_wing(side: float, lower_color: Color, tip_color: Color, upper_color: Color) -> Node3D:
    var wing := Node3D.new()
    wing.name = "WingLeft" if side < 0 else "WingRight"
    wing.position = Vector3(side * 0.42, 1.50, 0.24)
    add_child(wing)

    # Membrana continua y puente central: los lóbulos se leen como una sola ala.
    var membrane := _sphere(wing, "WingMembrane", Vector3(side * 0.66, 0.03, 0.005), Vector3(1.48, 1.42, 0.075), Color(0.20, 0.12, 0.34))
    membrane.rotation.z = -side * 0.10
    var bridge := _sphere(wing, "WingColorBridge", Vector3(side * 0.48, 0.02, 0.105), Vector3(0.82, 0.82, 0.055), Color(0.48, 0.16, 0.48))
    bridge.rotation.z = -side * 0.12
    var membrane := _sphere(wing, "WingMembrane", Vector3(side * 0.70, 0.04, 0.005), Vector3(1.22, 1.34, 0.065), Color(0.16, 0.10, 0.28))
    membrane.rotation.z = -side * 0.10

    # Silueta oscura de borde: separa visualmente los cuatro lóbulos.
    _sphere(wing, "UpperInnerEdge", Vector3(side * 0.40, 0.48, -0.07), Vector3(0.59, 0.82, 0.075), Color(0.12, 0.10, 0.25))
    _sphere(wing, "UpperOuterEdge", Vector3(side * 1.02, 0.57, -0.07), Vector3(0.53, 0.70, 0.07), Color(0.12, 0.10, 0.25))
    _sphere(wing, "LowerInnerEdge", Vector3(side * 0.40, -0.40, -0.07), Vector3(0.53, 0.66, 0.075), Color(0.12, 0.10, 0.25))
    _sphere(wing, "LowerOuterEdge", Vector3(side * 0.96, -0.44, -0.07), Vector3(0.47, 0.59, 0.07), Color(0.12, 0.10, 0.25))

    # Cuatro paneles de color, ligeramente separados para que se lea la forma de mariposa.
    var upper_inner := _sphere(wing, "UpperInner", Vector3(side * 0.40, 0.48, 0.12), Vector3(0.53, 0.75, 0.055), upper_color)
    upper_inner.rotation.z = -side * 0.30
    var upper_outer := _sphere(wing, "UpperOuter", Vector3(side * 1.02, 0.57, 0.12), Vector3(0.47, 0.63, 0.05), tip_color)
    upper_outer.rotation.z = -side * 0.52
    var lower_inner := _sphere(wing, "LowerInner", Vector3(side * 0.40, -0.40, 0.12), Vector3(0.47, 0.59, 0.055), lower_color)
    lower_inner.rotation.z = side * 0.28
    var lower_outer := _sphere(wing, "LowerOuter", Vector3(side * 0.96, -0.44, 0.12), Vector3(0.41, 0.52, 0.05), upper_color)
    lower_outer.rotation.z = side * 0.48

    # Nervaduras finas que recorren cada panel y unifican la lectura de las alas.
    var vein_color := Color(0.16, 0.10, 0.27)
    _box(wing, "VeinUpperInner", Vector3(side * 0.38, 0.48, 0.205), Vector3(0.025, 0.62, 0.018), vein_color, Vector3(0, 0, -side * 0.24))
    _box(wing, "VeinUpperOuter", Vector3(side * 1.02, 0.56, 0.195), Vector3(0.022, 0.50, 0.018), vein_color, Vector3(0, 0, -side * 0.38))
    _box(wing, "VeinLowerInner", Vector3(side * 0.39, -0.39, 0.205), Vector3(0.022, 0.46, 0.018), vein_color, Vector3(0, 0, side * 0.22))
    _box(wing, "VeinLowerOuter", Vector3(side * 0.96, -0.43, 0.195), Vector3(0.020, 0.40, 0.018), vein_color, Vector3(0, 0, side * 0.34))

    # Ocelos dorados visibles desde la cámara trasera.
    _sphere(wing, "UpperEye", Vector3(side * 0.78, 0.60, 0.22), Vector3(0.13, 0.17, 0.025), Color(1.0, 0.91, 0.58))
    _sphere(wing, "LowerEye", Vector3(side * 0.78, -0.43, 0.22), Vector3(0.11, 0.14, 0.025), Color(0.98, 0.88, 0.52))
    return wing
