extends Node3D

var player: CharacterBody3D
var camera: Camera3D
var move_vector := Vector2.ZERO
var touch_origin := Vector2.ZERO
var active_touch := -1
var speed := 7.0

func _ready() -> void:
    _make_city()
    _make_player()
    _make_ui()

func _make_city() -> void:
    var ground := _box("Ground", Vector3(0, -0.5, 0), Vector3(100, 1, 100), Color(0.16, 0.18, 0.17))
    add_child(ground)
    for x in range(-4, 5):
        for z in range(-4, 5):
            if abs(x) < 2 and abs(z) < 2:
                continue
            var h := randf_range(5.0, 15.0)
            var b := _box("Building", Vector3(x * 12.0, h * 0.5, z * 12.0), Vector3(randf_range(6, 9), h, randf_range(6, 9)), Color(randf_range(0.25,0.55), randf_range(0.28,0.5), randf_range(0.3,0.58)))
            add_child(b)

func _box(n: String, p: Vector3, s: Vector3, c: Color) -> StaticBody3D:
    var body := StaticBody3D.new()
    body.name = n
    body.position = p
    var mesh := MeshInstance3D.new()
    var shape_mesh := BoxMesh.new()
    shape_mesh.size = s
    mesh.mesh = shape_mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = c
    mesh.material_override = mat
    body.add_child(mesh)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = s
    collision.shape = shape
    body.add_child(collision)
    return body

func _make_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.position = Vector3(0, 1, 0)
    add_child(player)
    var mesh := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.45
    capsule.height = 1.8
    mesh.mesh = capsule
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.1, 0.35, 0.9)
    mesh.material_override = mat
    player.add_child(mesh)
    var col := CollisionShape3D.new()
    var cs := CapsuleShape3D.new()
    cs.radius = 0.45
    cs.height = 1.8
    col.shape = cs
    player.add_child(col)
    camera = Camera3D.new()
    camera.position = Vector3(0, 5, 8)
    camera.rotation_degrees = Vector3(-25, 0, 0)
    player.add_child(camera)
    camera.current = true

func _make_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var title := Label.new()
    title.text = "ГОРОДСКОЙ БЕСПРЕДЕЛ"
    title.position = Vector2(24, 18)
    title.add_theme_font_size_override("font_size", 28)
    layer.add_child(title)
    var hint := Label.new()
    hint.text = "Управление: WASD / стрелки или левый участок экрана"
    hint.position = Vector2(24, 58)
    layer.add_child(hint)
    var jump := Button.new()
    jump.text = "ПРЫЖОК"
    jump.size = Vector2(150, 70)
    jump.position = Vector2(1080, 600)
    jump.pressed.connect(_jump)
    layer.add_child(jump)

func _jump() -> void:
    if is_on_floor():
        player.velocity.y = 7.0

func is_on_floor() -> bool:
    return player != null and player.is_on_floor()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and event.position.x < get_viewport().size.x * 0.55 and active_touch == -1:
            active_touch = event.index
            touch_origin = event.position
        elif not event.pressed and event.index == active_touch:
            active_touch = -1
            move_vector = Vector2.ZERO
    elif event is InputEventScreenDrag and event.index == active_touch:
        var drag_delta: Vector2 = (event.position - touch_origin) / 75.0
        move_vector = Vector2(clampf(drag_delta.x, -1.0, 1.0), clampf(drag_delta.y, -1.0, 1.0))

func _physics_process(delta: float) -> void:
    if player == null:
        return
    var input := Vector2(
        Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
        Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
    )
    if move_vector.length() > 0.1:
        input = move_vector
    var direction := Vector3(input.x, 0, input.y).normalized()
    player.velocity.x = direction.x * speed
    player.velocity.z = direction.z * speed
    if not player.is_on_floor():
        player.velocity.y -= 20.0 * delta
    player.move_and_slide()
