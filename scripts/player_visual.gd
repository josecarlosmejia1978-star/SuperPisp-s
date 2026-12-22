extends Node3D
class_name PisposVisual

var wing_left: Node3D
var wing_right: Node3D
var tail: Node3D
var wing_phase := 0.0

func _ready() -> void:
    _build_character()

func _process(delta: float) -> void:
    var flying := Input.is_action_pressed("fly")
    wing_phase += delta * (11.5 if flying else 1.8)
    var flap := sin(wing_phase)
    var flap_amount := 0.78 if flying else 0.07
    if is_instance_valid(wing_left):
        # El giro sobre Y simula el batido; el balanceo Z mantiene las alas abiertas.
        wing_left.rotation.y = lerpf(wing_left.rotation.y, flap * flap_amount, minf(1.0, delta * 13.0))
        wing_left.rotation.z = lerpf(wing_left.rotation.z, 0.48 + flap * (0.10 if flying else 0.025), minf(1.0, delta * 9.0))
    if is_instance_valid(wing_right):
        wing_right.rotation.y = lerpf(wing_right.rotation.y, -flap * flap_amount, minf(1.0, delta * 13.0))
        wing_right.rotation.z = lerpf(wing_right.rotation.z, -0.48 - flap * (0.10 if flying else 0.025), minf(1.0, delta * 9.0))
    if is_instance_valid(tail):
        tail.rotation.x = lerpf(tail.rotation.x, sin(wing_phase * 0.65) * (0.20 if flying else 0.06), minf(1.0, delta * 5.0))
        tail.rotation.z = lerpf(tail.rotation.z, sin(wing_phase * 0.42) * 0.08, minf(1.0, delta * 4.0))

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
    _sphere(self, "Torso", Vector3(0, 1.08, 0), Vector3(0.66, 0.86, 0.38), Color(0.94,0.18,0.48))
    _box(self, "Belt", Vector3(0, 0.58, 0), Vector3(0.72,0.16,0.42), blue)
    _sphere(self, "Buckle", Vector3(0,0.59,-0.22), Vector3(0.18,0.18,0.08), Color(1,0.85,0.2))
    _sphere(self, "Head", Vector3(0, 2.05, 0), Vector3(0.48,0.55,0.43), skin)
    _sphere(self, "Hair", Vector3(0,2.39,0.02), Vector3(0.5,0.23,0.44), dark)
    _sphere(self, "EyeLeft", Vector3(-0.17,2.12,-0.37), Vector3(0.07,0.11,0.045), Color.WHITE)
    _sphere(self, "EyeRight", Vector3(0.17,2.12,-0.37), Vector3(0.07,0.11,0.045), Color.WHITE)
    _sphere(self, "PupilLeft", Vector3(-0.16,2.11,-0.41), Vector3(0.035,0.06,0.025), dark)
    _sphere(self, "PupilRight", Vector3(0.18,2.11,-0.41), Vector3(0.035,0.06,0.025), dark)
    _box(self, "Mask", Vector3(0,2.18,-0.37), Vector3(0.58,0.16,0.055), green)
    _sphere(self, "Mouth", Vector3(0,1.91,-0.39), Vector3(0.13,0.045,0.035), dark)

    # Volumen heroico del traje: pecho, abdominales y paneles de color.
    _sphere(self, "PectoralLeft", Vector3(-0.19, 1.34, -0.29), Vector3(0.29, 0.25, 0.16), Color(1.0, 0.30, 0.58))
    _sphere(self, "PectoralRight", Vector3(0.19, 1.34, -0.29), Vector3(0.29, 0.25, 0.16), Color(1.0, 0.30, 0.58))
    for i in range(2):
        _sphere(self, "Abdominal", Vector3(0, 0.99 - float(i) * 0.20, -0.30), Vector3(0.22, 0.12, 0.10), Color(0.80, 0.10, 0.39))
    _box(self, "PanelHombroLeft", Vector3(-0.48, 1.52, -0.10), Vector3(0.18, 0.12, 0.28), Color(0.98, 0.78, 0.24))
    _box(self, "PanelHombroRight", Vector3(0.48, 1.52, -0.10), Vector3(0.18, 0.12, 0.28), Color(0.98, 0.78, 0.24))
    _box(self, "CinturonCentral", Vector3(0, 0.57, -0.235), Vector3(0.34, 0.12, 0.055), Color(0.98, 0.78, 0.24))

    # Emblema ocular más definido y visible sobre el pecho.
    _sphere(self, "EmblemaMarco", Vector3(0, 1.30, -0.425), Vector3(0.26, 0.18, 0.055), Color(0.98, 0.82, 0.20))
    _sphere(self, "EmblemaOjo", Vector3(0, 1.30, -0.475), Vector3(0.17, 0.105, 0.035), Color(0.10, 0.26, 0.52))
    _sphere(self, "EmblemaPupila", Vector3(0, 1.30, -0.505), Vector3(0.045, 0.075, 0.022), Color.WHITE)

    # Anatomía de superhéroe de cómic: pecho ancho, deltoides y brazos potentes.
    _sphere(self, "PectoralLeft", Vector3(-0.19, 1.38, -0.285), Vector3(0.34, 0.25, 0.19), Color(1.0, 0.30, 0.58))
    _sphere(self, "PectoralRight", Vector3(0.19, 1.38, -0.285), Vector3(0.34, 0.25, 0.19), Color(1.0, 0.30, 0.58))
    _sphere(self, "DeltoidLeft", Vector3(-0.49, 1.48, 0.0), Vector3(0.31, 0.31, 0.30), Color(1.0, 0.40, 0.65))
    _sphere(self, "DeltoidRight", Vector3(0.49, 1.48, 0.0), Vector3(0.31, 0.31, 0.30), Color(1.0, 0.40, 0.65))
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

    # Arms and oversized green gloves
    for side in [-1.0, 1.0]:
        _sphere(self, "Shoulder", Vector3(side*0.48,1.48,0), Vector3(0.25,0.27,0.27), pale_pink)
        _box(self, "Forearm", Vector3(side*0.67,1.15,0), Vector3(0.25,0.58,0.25), pale_pink, Vector3(0,0,side*0.18))
        _sphere(self, "Glove", Vector3(side*0.72,0.82,-0.02), Vector3(0.28,0.25,0.28), green)

    # Muslos grandes y definidos, manteniendo las botas azules características.
    _sphere(self, "QuadricepsLeft", Vector3(-0.23, 0.34, -0.035), Vector3(0.19, 0.31, 0.19), Color(1.0, 0.32, 0.58))
    _sphere(self, "QuadricepsRight", Vector3(0.23, 0.34, -0.035), Vector3(0.19, 0.31, 0.19), Color(1.0, 0.32, 0.58))
    _sphere(self, "KneeLeft", Vector3(-0.23, 0.10, -0.12), Vector3(0.17, 0.16, 0.17), Color(0.96, 0.22, 0.51))
    _sphere(self, "KneeRight", Vector3(0.23, 0.10, -0.12), Vector3(0.17, 0.16, 0.17), Color(0.96, 0.22, 0.51))

    # Legs and blue boots
    for side in [-1.0, 1.0]:
        _box(self, "Thigh", Vector3(side*0.22,0.35,0), Vector3(0.28,0.55,0.32), Color(0.94,0.18,0.48))
        _box(self, "Boot", Vector3(side*0.23,-0.03,-0.04), Vector3(0.34,0.38,0.48), blue)
        _box(self, "BootToe", Vector3(side*0.23,-0.16,-0.29), Vector3(0.34,0.16,0.30), Color(0.12,0.34,0.78))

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
    wing.position = Vector3(side * 0.38, 1.48, 0.20)
    add_child(wing)

    # Dos lóbulos principales con forma ovalada alargada, como alas de mariposa.
    var upper := _sphere(wing, "UpperWing", Vector3(side * 0.58, 0.48, 0.0), Vector3(0.68, 0.88, 0.075), upper_color)
    upper.rotation.z = -side * 0.42
    var lower := _sphere(wing, "LowerWing", Vector3(side * 0.56, -0.43, 0.015), Vector3(0.58, 0.76, 0.075), lower_color)
    lower.rotation.z = side * 0.34

    # Punta exterior y mancha decorativa de alto contraste.
    var tip := _sphere(wing, "WingTip", Vector3(side * 1.03, 0.82, -0.012), Vector3(0.36, 0.48, 0.08), tip_color)
    tip.rotation.z = -side * 0.48
    _sphere(wing, "WingEyeSpot", Vector3(side * 0.73, 0.55, -0.075), Vector3(0.16, 0.20, 0.035), Color(1.0, 0.91, 0.58))
    _sphere(wing, "WingLowerSpot", Vector3(side * 0.72, -0.48, -0.072), Vector3(0.14, 0.18, 0.035), Color(0.98, 0.88, 0.52))

    # Nervaduras oscuras sobre ambas alas. Son geometría fina y liviana.
    var vein_color := Color(0.16, 0.12, 0.30)
    _wing_vein(wing, Vector3(side * 0.20, 0.02, -0.105), Vector3(side * 0.98, 1.02, -0.105), vein_color, 0.035)
    _wing_vein(wing, Vector3(side * 0.20, 0.02, -0.108), Vector3(side * 1.12, 0.48, -0.108), vein_color, 0.032)
    _wing_vein(wing, Vector3(side * 0.20, 0.02, -0.11), Vector3(side * 1.00, -0.18, -0.11), vein_color, 0.032)
    _wing_vein(wing, Vector3(side * 0.20, 0.02, -0.11), Vector3(side * 0.82, -0.88, -0.11), vein_color, 0.030)

    # Borde exterior fino para separar visualmente la silueta del fondo.
    _wing_vein(wing, Vector3(side * 0.42, 0.96, -0.09), Vector3(side * 1.25, 0.52, -0.09), Color(0.10, 0.08, 0.22), 0.045)
    return wing

func _wing_vein(parent: Node3D, from: Vector3, to: Vector3, tint: Color, thickness: float) -> void:
    var delta := to - from
    var vein := MeshInstance3D.new()
    var mesh := CylinderMesh.new()
    mesh.top_radius = thickness * 0.5
    mesh.bottom_radius = thickness * 0.5
    mesh.height = delta.length()
    vein.mesh = mesh
    vein.material_override = _mat(tint)
    vein.position = (from + to) * 0.5
    vein.look_at(to, Vector3.UP)
    vein.rotate_object_local(Vector3.RIGHT, PI * 0.5)
    parent.add_child(vein)
