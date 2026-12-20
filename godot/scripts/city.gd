extends Node3D
const PLAYER_SCRIPT=preload("res://scripts/player.gd")
var player
func _ready():
 randomize()
 var world=WorldEnvironment.new()
 var env=Environment.new()
 env.background_mode=Environment.BG_SKY
 env.sky=Sky.new()
 env.sky.sky_material=ProceduralSkyMaterial.new()
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("#b7c9dc")
 env.ambient_light_energy=0.8
 world.environment=env
 add_child(world)
 var sun=DirectionalLight3D.new()
 sun.rotation_degrees=Vector3(-50,-25,0)
 sun.shadow_enabled=true
 add_child(sun)
 box(Vector3(0,-0.5,0),Vector3(260,1,260),Color("#427b50"),true)
 for i in range(-5,6):
  box(Vector3(i*22,0,0),Vector3(9,0.08,260),Color("#252b34"),false)
  box(Vector3(0,0,i*22),Vector3(260,0.08,9),Color("#252b34"),false)
  for j in range(-12,13):
   box(Vector3(i*22,0.06,j*10),Vector3(0.22,0.03,3.8),Color("#e9ce69"),false)
 for x in range(-5,6):
  for z in range(-5,6):
   if abs(x)<1 and abs(z)<1:
    box(Vector3(x*22,0.1,z*22),Vector3(17,0.2,17),Color("#4b965b"),false)
    for t in range(5):
     var tree=MeshInstance3D.new()
     var sphere=SphereMesh.new()
     sphere.radius=1.5
     tree.mesh=sphere
     var m=StandardMaterial3D.new()
     m.albedo_color=Color("#287446")
     tree.material_override=m
     tree.position=Vector3(x*22+randf_range(-6,6),3,z*22+randf_range(-6,6))
     add_child(tree)
   else:
    var h=randf_range(8,28)
    var w=randf_range(6,10)
    var d=randf_range(6,10)
    var p=Vector3(x*22+randf_range(-5,5),h/2,z*22+randf_range(-5,5))
    var palette=[Color("#52677e"),Color("#7a6874"),Color("#9a866e"),Color("#455767"),Color("#647c78")]
    box(p,Vector3(w,h,d),palette.pick_random(),true)
    for floor in range(1,int(h/2.7)):
     for col in range(2):
      box(Vector3(p.x+(col-0.5)*w*0.48,floor*2.7+1.1,p.z+d/2+0.04),Vector3(0.9,1.1,0.08),Color("#83d8ef"),false)
 # Decorative car, detailed body/windows/wheels
 var car=Node3D.new()
 car.position=Vector3(4,0.2,9)
 box_child(car,Vector3(0,0.65,0),Vector3(2.2,0.8,4.2),Color("#e43f4f"))
 box_child(car,Vector3(0,1.25,-0.25),Vector3(1.7,0.65,2.1),Color("#283c51"))
 for a in [-1.05,1.05]:
  for b in [-1.35,1.35]:
   box_child(car,Vector3(a,0.35,b),Vector3(0.35,0.65,0.65),Color("#15191d"))
 add_child(car)
 player=CharacterBody3D.new()
 player.name="Player"
 player.set_script(PLAYER_SCRIPT)
 add_child(player)
 player.position=Vector3(0,1.1,4)
 var hud=CanvasLayer.new()
 add_child(hud)
 var title=Label.new()
 title.text="BLOCK CITY PRO  |  OPEN WORLD 3D"
 title.position=Vector2(24,18)
 title.add_theme_font_size_override("font_size",24)
 title.add_theme_color_override("font_color",Color("#e9f5ff"))
 hud.add_child(title)
 var sub=Label.new()
 sub.text="CITY EXPLORER  •  TOUCH CONTROLS"
 sub.position=Vector2(24,52)
 sub.add_theme_font_size_override("font_size",15)
 sub.add_theme_color_override("font_color",Color("#9bdcff"))
 hud.add_child(sub)
 for spec in [["◀",Vector2(45,-145),"move_left"],["▶",Vector2(150,-145),"move_right"],["▲",Vector2(98,-245),"move_forward"],["▼",Vector2(98,-45),"move_back"],["JUMP",Vector2(-160,-145),"jump"],["RUN",Vector2(-160,-245),"run"]]:
  var b=TouchScreenButton.new()
  b.position=Vector2(195,get_viewport().get_visible_rect().size.y-175)+spec[1]
  b.action=spec[2]
  var shape=RectangleShape2D.new()
  shape.size=Vector2(92,78)
  b.shape=shape
  b.visibility_mode=TouchScreenButton.VISIBILITY_ALWAYS
  hud.add_child(b)
  var l=Label.new()
  l.text=spec[0]
  l.position=b.position-Vector2(0,18)
  l.add_theme_font_size_override("font_size",19)
  l.add_theme_color_override("font_color",Color("#dff7ff"))
  hud.add_child(l)
func box(pos,size,color,solid):
 var n:Node3D=StaticBody3D.new() if solid else Node3D.new()
 n.position=pos
 var mesh=MeshInstance3D.new()
 var bm=BoxMesh.new()
 bm.size=size
 mesh.mesh=bm
 var mat=StandardMaterial3D.new()
 mat.albedo_color=color
 mat.roughness=0.82
 mesh.material_override=mat
 n.add_child(mesh)
 if solid:
  var cs=CollisionShape3D.new()
  var bs=BoxShape3D.new()
  bs.size=size
  cs.shape=bs
  n.add_child(cs)
 add_child(n)
func box_child(parent,pos,size,color):
 var mesh=MeshInstance3D.new()
 var bm=BoxMesh.new()
 bm.size=size
 mesh.mesh=bm
 var mat=StandardMaterial3D.new()
 mat.albedo_color=color
 mesh.material_override=mat
 mesh.position=pos
 parent.add_child(mesh)
