extends Node3D

var player: CharacterBody3D
var camera: Camera3D
var speed := 6.5
var buttons := {}
var playing := false
var hud_layer: CanvasLayer
var menu_root: Control
var touch_panel: Control
var status_label: Label

func _ready() -> void:
    _build_world()
    _build_player()
    _build_interface()
    player.set_physics_process(false)

func _build_world() -> void:
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_SKY
    e.sky = Sky.new()
    e.sky.sky_material = ProceduralSkyMaterial.new()
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.56, 0.64, 0.76)
    e.ambient_light_energy = 0.85
    e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.environment = e
    add_child(env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.25
    sun.shadow_enabled = true
    add_child(sun)

    _box(Vector3(0,-0.5,0), Vector3(180,1,180), Color(0.19,0.25,0.23))
    # Broad asphalt roads, sidewalks and lane markings.
    for i in range(-5,6):
        var p := float(i) * 16.0
        _box(Vector3(p,0.015,0), Vector3(6,0.04,180), Color(0.075,0.085,0.105))
        _box(Vector3(0,0.015,p), Vector3(180,0.04,6), Color(0.075,0.085,0.105))
        _box(Vector3(p-3.5,0.09,0), Vector3(0.8,0.16,180), Color(0.48,0.50,0.48))
        _box(Vector3(p+3.5,0.09,0), Vector3(0.8,0.16,180), Color(0.48,0.50,0.48))
        _box(Vector3(0,0.09,p-3.5), Vector3(180,0.16,0.8), Color(0.48,0.50,0.48))
        _box(Vector3(0,0.09,p+3.5), Vector3(180,0.16,0.8), Color(0.48,0.50,0.48))
        for k in range(-5,6):
            _visual_box(Vector3(p,0.055,k*16.0+7),Vector3(0.16,0.025,2.1),Color(0.88,0.83,0.55))
            _visual_box(Vector3(k*16.0+7,0.055,p),Vector3(2.1,0.025,0.16),Color(0.88,0.83,0.55))

    # Buildings use varied heights, colors, ledges and facade window bands.
    var palette := [Color(0.28,0.36,0.47),Color(0.40,0.43,0.48),Color(0.31,0.42,0.44),Color(0.48,0.39,0.32),Color(0.25,0.34,0.42)]
    for x in range(-5,6):
        for z in range(-5,6):
            if abs(x) <= 1 and abs(z) <= 1:
                continue
            var bx := x*16.0+8.0
            var bz := z*16.0+8.0
            var h := 9.0 + float(abs((x*13+z*7)%6))*3.2
            var w := 7.0 + float(abs((x+z)%2))*1.0
            var c: Color = palette[abs(x*3+z*5)%palette.size()]
            _box(Vector3(bx,h/2+0.2,bz),Vector3(w,h,w),c)
            _visual_box(Vector3(bx,h+0.32,bz),Vector3(w+0.35,0.35,w+0.35),Color(0.12,0.72,0.91))
            # Recessed-looking glowing window strips on the street-facing walls.
            for floor in range(1,int(h/3.0)):
                var yy := floor*2.7+1.0
                for win in range(-2,3):
                    var xx := bx+win*1.25
                    _visual_box(Vector3(xx,yy,bz-w/2-0.025),Vector3(0.72,1.05,0.06),Color(0.13,0.48,0.66))
                    _visual_box(Vector3(bx-w/2-0.025,yy,bz+win*1.25),Vector3(0.06,1.05,0.72),Color(0.13,0.48,0.66))
            _visual_box(Vector3(bx,h*0.72,bz-w/2-0.05),Vector3(w*0.7,0.18,0.12),Color(0.1,0.7,0.9))

    # Central park/plaza with trees, paths, benches and a landmark.
    _box(Vector3(0,0.08,0),Vector3(25,0.16,25),Color(0.12,0.34,0.27))
    _box(Vector3(0,0.16,0),Vector3(2,0.08,23),Color(0.55,0.55,0.48))
    _box(Vector3(0,0.16,0),Vector3(23,0.08,2),Color(0.55,0.55,0.48))
    for t in [Vector3(-8,0, -8),Vector3(8,0,-8),Vector3(-8,0,8),Vector3(8,0,8),Vector3(-10,0,0),Vector3(10,0,0)]:
        _tree(t)
    _box(Vector3(0,0.7,0),Vector3(1.1,1.2,1.1),Color(0.08,0.55,0.85))
    _visual_box(Vector3(0,1.36,0),Vector3(1.5,0.12,1.5),Color(0.1,0.82,1.0))
    _street_lamps()

func _tree(p: Vector3) -> void:
    _visual_box(p+Vector3(0,1.2,0),Vector3(0.45,2.4,0.45),Color(0.28,0.19,0.12))
    var crown := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = 1.45
    mesh.height = 2.9
    crown.mesh = mesh
    crown.position = p+Vector3(0,3.0,0)
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.10,0.38,0.22)
    mat.roughness = 0.9
    crown.material_override = mat
    add_child(crown)

func _street_lamps() -> void:
    for i in range(-4,5):
        for z in [-10.0,10.0]:
            var x := i*16.0+4.0
            _visual_box(Vector3(x,2.0,z),Vector3(0.12,4,0.12),Color(0.18,0.2,0.22))
            _visual_box(Vector3(x+0.55,4.0,z),Vector3(1.1,0.15,0.22),Color(0.85,0.85,0.68))

func _visual_box(pos: Vector3, size: Vector3, color: Color) -> void:
    var mesh := MeshInstance3D.new()
    var b := BoxMesh.new()
    b.size = size
    mesh.mesh = b
    mesh.position = pos
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.68
    mesh.material_override = mat
    add_child(mesh)

func _box(pos: Vector3, size: Vector3, color: Color) -> void:
    var body := StaticBody3D.new()
    body.position = pos
    var mesh := MeshInstance3D.new()
    var b := BoxMesh.new()
    b.size = size
    mesh.mesh = b
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.78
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
    player.position = Vector3(0,1.2,17)
    var mesh := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.38
    capsule.height = 1.75
    mesh.mesh = capsule
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.12,0.68,0.95)
    mat.roughness = 0.4
    mesh.material_override = mat
    player.add_child(mesh)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.38
    shape.height = 1.75
    collision.shape = shape
    player.add_child(collision)
    add_child(player)
    camera = Camera3D.new()
    camera.position = Vector3(0,4.8,8.5)
    camera.current = true
    player.add_child(camera)

func _build_interface() -> void:
    hud_layer = CanvasLayer.new()
    add_child(hud_layer)
    menu_root = Control.new()
    menu_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    hud_layer.add_child(menu_root)
    var shade := ColorRect.new()
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.color = Color(0.025,0.045,0.075,0.88)
    menu_root.add_child(shade)
    var center := VBoxContainer.new()
    center.anchor_left = 0.18
    center.anchor_right = 0.82
    center.anchor_top = 0.18
    center.anchor_bottom = 0.82
    center.add_theme_constant_override("separation",18)
    center.alignment = BoxContainer.ALIGNMENT_CENTER
    menu_root.add_child(center)
    var title := Label.new()
    title.text = "BLOCK CITY"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size",54)
    title.add_theme_color_override("font_color",Color(0.1,0.8,1))
    center.add_child(title)
    var subtitle := Label.new()
    subtitle.text = "PRO  •  UNA CIUDAD, TU HISTORIA"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size",20)
    subtitle.add_theme_color_override("font_color",Color(0.82,0.9,0.98))
    center.add_child(subtitle)
    var play_btn := Button.new()
    play_btn.text = "▶  JUGAR"
    play_btn.custom_minimum_size = Vector2(260,70)
    play_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    play_btn.add_theme_font_size_override("font_size",24)
    center.add_child(play_btn)
    play_btn.pressed.connect(_start_game)
    var note := Label.new()
    note.text = "Explora • Camina • Descubre"
    note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    note.add_theme_color_override("font_color",Color(0.65,0.75,0.86))
    center.add_child(note)

    status_label = Label.new()
    status_label.text = "BLOCK CITY PRO  |  EXPLORACIÓN"
    status_label.position = Vector2(24,16)
    status_label.add_theme_font_size_override("font_size",19)
    status_label.add_theme_color_override("font_color",Color(0.2,0.85,1))
    hud_layer.add_child(status_label)
    touch_panel = Control.new()
    touch_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    hud_layer.add_child(touch_panel)
    var directions := HBoxContainer.new()
    directions.position = Vector2(24,520)
    directions.add_theme_constant_override("separation",10)
    touch_panel.add_child(directions)
    for key in ["◀","▲","▼","▶"]:
        var b := Button.new()
        b.text = key
        b.custom_minimum_size = Vector2(68,68)
        b.add_theme_font_size_override("font_size",26)
        directions.add_child(b)
        b.button_down.connect(func(): _set_touch(key,true))
        b.button_up.connect(func(): _set_touch(key,false))
    var jump_btn := Button.new()
    jump_btn.text = "SALTAR"
    jump_btn.position = Vector2(1050,540)
    jump_btn.custom_minimum_size = Vector2(150,82)
    touch_panel.add_child(jump_btn)
    jump_btn.button_down.connect(_jump)
    touch_panel.visible = false
    status_label.visible = false

func _start_game() -> void:
    playing = true
    menu_root.visible = false
    touch_panel.visible = true
    status_label.visible = true
    player.set_physics_process(true)

func _jump() -> void:
    if player.is_on_floor():
        player.velocity.y = 7.0

func _set_touch(key: String, pressed: bool) -> void:
    if pressed:
        buttons[key] = true
    else:
        buttons.erase(key)

func _physics_process(delta: float) -> void:
    if not playing or player == null:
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
    camera.position = Vector3(0,4.8,8.5)
    camera.look_at(player.global_position + Vector3(0,1,0))
