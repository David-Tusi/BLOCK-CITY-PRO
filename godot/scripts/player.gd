extends CharacterBody3D
var walk_speed=7.5
var run_speed=12.5
var camera:Camera3D
var visual:MeshInstance3D
func _ready():
 var capsule=CapsuleMesh.new()
 capsule.radius=0.42
 capsule.height=1.85
 visual=MeshInstance3D.new()
 visual.mesh=capsule
 var skin=StandardMaterial3D.new()
 skin.albedo_color=Color("#18b9e8")
 visual.material_override=skin
 visual.position.y=0.93
 add_child(visual)
 var head=MeshInstance3D.new()
 var sphere=SphereMesh.new()
 sphere.radius=0.32
 sphere.height=0.64
 head.mesh=sphere
 var hm=StandardMaterial3D.new()
 hm.albedo_color=Color("#e7b995")
 head.material_override=hm
 head.position=Vector3(0,1.95,0)
 add_child(head)
 var cs=CollisionShape3D.new()
 var shape=CapsuleShape3D.new()
 shape.radius=0.42
 shape.height=1.85
 cs.shape=shape
 add_child(cs)
 camera=Camera3D.new()
 camera.position=Vector3(0,4.5,8)
 camera.rotation_degrees=Vector3(-23,0,0)
 camera.current=true
 add_child(camera)
func _physics_process(delta):
 var x=float(Input.is_action_pressed("move_right"))-float(Input.is_action_pressed("move_left"))
 var z=float(Input.is_action_pressed("move_back"))-float(Input.is_action_pressed("move_forward"))
 var dir=Vector3(x,0,z).normalized()
 var speed=run_speed if Input.is_action_pressed("run") else walk_speed
 velocity.x=dir.x*speed
 velocity.z=dir.z*speed
 if not is_on_floor(): velocity.y-=24*delta
 elif Input.is_action_just_pressed("jump"): velocity.y=8.5
 move_and_slide()
 if dir.length()>0.05: visual.rotation.y=atan2(-dir.x,-dir.z)
func _unhandled_input(event):
 if event is InputEventScreenDrag and camera:
  rotate_y(-event.relative.x*0.004)
  camera.rotation.x=clamp(camera.rotation.x-event.relative.y*0.003,-0.65,-0.15)
