extends Node3D
const PLAYER_SCRIPT = preload("res://scripts/player.gd")
var player
var hud
func _ready():
  _build_world()
  player = CharacterBody3D.new()
  player.name = "Player"
  player.set_script(PLAYER_SCRIPT)
  add_child(player)
  player.position = Vector3(0, 1.2, 0)
  _build_hud()
func _build_world():
  var env = WorldEnvironment.new()
  var e = Environment.new()
  e.background_mode = Environment.BG_SKY
  e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
  e.ambient_light_color = Color(0.55,0.62,0.72)
  e.ambient_light_energy = 0.8
  env.environment = e
  add_child(env)
  var sun = DirectionalLight3D.new()
  sun.rotation_degrees = Vector3(-48, -25, 0)
  sun.shadow_enabled = true
  add_child(sun)
  _box(Vector3(0,-0.3,0),Vector3(240,0.5,240),Color(0.18,0.38,0.24),true)
  # Broad asphalt roads in a grid, sidewalks, and colorful procedural buildings.
  for i in range(-5,6):
    _box(Vector3(i*22,0.01,0),Vector3(8,0.06,240),Color(0.13,0.15,0.18),false)
    _box(Vector3(0,0.01,i*22),Vector3(240,0.06,8),Color(0.13,0.15,0.18),false)
    for j in range(-5,6):
      if abs(i)%2==0 and abs(j)%2==0:
        var h=randf_range(5,19)
        var w=randf_range(7,12)
        var d=randf_range(7,12)
        var pos=Vector3(i*22+randf_range(-5,5),h/2,j*22+randf_range(-5,5))
        _box(pos,Vector3(w,h,d),Color.from_hsv(randf(),0.25,randf_range(0.45,0.8)),true)
        for y in range(1,int(h/2)):
          _box(pos+Vector3(0,y*0.9,d/2+0.02),Vector3(w*0.65,0.35,0.08),Color(0.35,0.75,0.95),false)
  # collectible glowing cubes
  for n in 12:
    var item=Area3D.new()
    item.name="Collectible"
    item.position=Vector3(randf_range(-100,100),1,randf_range(-100,100))
    var mesh=MeshInstance3D.new()
    var cube=BoxMesh.new()
    cube.size=Vector3(0.8,0.8,0.8)
    mesh.mesh=cube
    var mat=StandardMaterial3D.new()
    mat.albedo_color=Color(0.1,0.85,1)
    mat.emission_enabled=true
    mat.emission=Color(0.1,0.85,1)
    mesh.material_override=mat
    item.add_child(mesh)
    var shape=CollisionShape3D.new()
    var box=BoxShape3D.new()
    box.size=Vector3(1.4,1.4,1.4)
    shape.shape=box
    item.add_child(shape)
    item.body_entered.connect(func(body): if body==player: item.queue_free(); player.collect())
    add_child(item)
func _box(pos,size,color,collide):
  var body=StaticBody3D.new() if collide else Node3D.new()
  body.position=pos
  var mesh=MeshInstance3D.new()
  var bm=BoxMesh.new()
  bm.size=size
  mesh.mesh=bm
  var mat=StandardMaterial3D.new()
  mat.albedo_color=color
  mesh.material_override=mat
  body.add_child(mesh)
  if collide:
    var shape=CollisionShape3D.new()
    var bs=BoxShape3D.new()
    bs.size=size
    shape.shape=bs
    body.add_child(shape)
  add_child(body)
func _build_hud():
  hud=CanvasLayer.new()
  add_child(hud)
  var label=Label.new()
  label.name="Info"
  label.text="BLOCK CITY PRO 3D  |  WASD / joystick • Paquetes: 0 • Demo offline"
  label.position=Vector2(18,16)
  label.add_theme_font_size_override("font_size",22)
  hud.add_child(label)
  player.set("hud_label",label)
