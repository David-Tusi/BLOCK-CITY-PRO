extends Node3D

var player: CharacterBody3D
var camera: Camera3D
var speed := 7.0
var touch_dir := Vector2.ZERO
var buttons := {}

func _ready() -> void:
    _build_world()
    _build_player()
    _build_hud()

func _build_world() -> void:
    var env := WorldEnvironment.new()
    var world_env := Environment.new()
    world_env.background_mode = Environment.BG_SKY
    world_env.sky = Sky.new()
    world_env.sky.sky_material = ProceduralSkyMaterial.new()
    world_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    world_env.ambient_light_color = Color(0.55, 0.62, 0.72)
    world_env.ambient_light_energy = 0.8
    env.environment = world_env
    add_child(env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.shadow_enabled = true
    add_child(sun)
    _box(Vector3(0,-0.5,0), Vector3(100,1,100), Color(0.16,0.19,0.21))
    # Roads and blocks form a small city grid.
    for i in range(-4,5):
        _box(Vector3(i*12,0.015,0), Vector3(5,0.04,100), Color(0.075,0.085,0.10))
        _box(Vector3(0,0.02,i*12), Vector3(100,0.04,5), Color(0.075,0.085,0.10))
        for j in range(-4,5):
            if abs(i) < 1 and abs(j) < 1:
                continue
            var h := 3.5 + float(abs((i*7+j*3)%9))*1.2
            var col := Color(0.20+float(abs(i)%3)*0.04,0.27+float(abs(j)%3)*0.035,0.36)
            _box(Vector3(i*12+5,h/2,j*12+5),Vector3(6,h,6),col)
            _box(Vector3(i*12+5,h+0.1,j*12+5),Vector3(6.2,0.2,6.2),Color(0.08,0.65,0.95))
    # Plaza
    _box(Vector3(0,0.06,0),Vector3(10,0.1,10),Color(0.12,0.34,0.28))

func _box(pos: Vector3, size: Vector3, color: Color) -> void:
    var body := StaticBody3D.new()
    body.position = pos
    var mesh := MeshInstance3D.new()
    var shape_mesh := BoxMesh.new()
    shape_mesh.size = size
    mesh.mesh = shape_mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.75
    mesh.material_override = mat
    body.add_child(mesh)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
    add_child(body)

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.position = Vector3(0,1.2,8)
    var mesh := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    mesh.mesh = capsule
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.1,0.75,1.0)
    mat.emission_enabled = true
    mat.emission = Color(0.02,0.25,0.5)
    mesh.material_override = mat
    player.add_child(mesh)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.42
    shape.height = 1.8
    collision.shape = shape
    player.add_child(collision)
    add_child(player)
    camera = Camera3D.new()
    camera.position = Vector3(0,5,9)
    camera.rotation_degrees = Vector3(-25,0,0)
    camera.current = true
    player.add_child(camera)

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var label := Label.new()
    label.text = "BLOCK CITY PRO  •  EXPLORA LA CIUDAD"
    label.position = Vector2(24,18)
    label.add_theme_font_size_override("font_size",24)
    label.add_theme_color_override("font_color",Color(0.2,0.85,1))
    layer.add_child(label)
    var panel := HBoxContainer.new()
    panel.position = Vector2(25,520)
    panel.add_theme_constant_override("separation",12)
    layer.add_child(panel)
    for key in ["◀","▲","▼","▶"]:
        var b := Button.new()
        b.text = key
        b.custom_minimum_size = Vector2(72,72)
        b.add_theme_font_size_override("font_size",28)
        panel.add_child(b)
        b.button_down.connect(func(): _set_touch(key,true))
        b.button_up.connect(func(): _set_touch(key,false))
    var jump_btn := Button.new()
    jump_btn.text = "SALTAR"
    jump_btn.position = Vector2(1080,560)
    jump_btn.custom_minimum_size = Vector2(150,80)
    layer.add_child(jump_btn)
    jump_btn.button_down.connect(func(): player.velocity.y = 7.0)

func _set_touch(key: String, pressed: bool) -> void:
    if pressed:
        buttons[key] = true
    else:
        buttons.erase(key)

func _physics_process(delta: float) -> void:
    if player == null:
        return
    var d := Vector2.ZERO
    if Input.is_action_pressed("move_forward") or buttons.has("▲"): d.y -= 1
    if Input.is_action_pressed("move_back") or buttons.has("▼"): d.y += 1
    if Input.is_action_pressed("move_left") or buttons.has("◀"): d.x -= 1
    if Input.is_action_pressed("move_right") or buttons.has("▶"): d.x += 1
    d = d.normalized()
    player.velocity.x = d.x * speed
    player.velocity.z = d.y * speed
    if not player.is_on_floor():
        player.velocity.y -= 20.0 * delta
    else:
        player.velocity.y = -0.1
    player.move_and_slide()
    camera.position = Vector3(0,5,9)
    camera.look_at(player.global_position + Vector3(0,1,0))
