extends CanvasLayer

func _ready() -> void:
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_PASS
    add_child(root)
    if not OS.has_feature("mobile"):
        return

    _add_hold_button(root, "◀", Vector2(24, -112), "move_left", false)
    _add_hold_button(root, "▶", Vector2(164, -112), "move_right", false)
    _add_hold_button(root, "▲", Vector2(94, -182), "move_forward", false)
    _add_hold_button(root, "▼", Vector2(94, -42), "move_back", false)

    _add_hold_button(root, "SALTAR", Vector2(-210, -190), "jump", true)
    _add_hold_button(root, "VOLAR", Vector2(-105, -190), "fly", true)
    _add_hold_button(root, "PISPÓS", Vector2(-210, -112), "pispos", true)
    _add_hold_button(root, "MANOS", Vector2(-105, -112), "hands", true)
    _add_hold_button(root, "COLA", Vector2(-158, -42), "tail", true)

func _add_hold_button(root: Control, caption: String, offset: Vector2, action: String, right_side: bool) -> void:
    var button := Button.new()
    button.text = caption
    button.size = Vector2(82, 62)
    button.add_theme_font_size_override("font_size", 14)
    if right_side:
        button.anchor_left = 1.0
        button.anchor_right = 1.0
    else:
        button.anchor_left = 0.0
        button.anchor_right = 0.0
    button.anchor_top = 1.0
    button.anchor_bottom = 1.0
    button.position = offset
    root.add_child(button)
    button.button_down.connect(func(): Input.action_press(action))
    button.button_up.connect(func(): Input.action_release(action))
    button.tree_exiting.connect(func(): Input.action_release(action))
