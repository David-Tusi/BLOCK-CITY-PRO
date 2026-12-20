extends CharacterBody3D
var speed=7.0
var collected=0
var hud_label
var camera_pivot
func _ready():
  var capsule=CapsuleMesh.new()
  capsule.radius=0.45
  capsule.height=1.8
  var visual=MeshInstance3D.new()
  visual.mesh=capsule
  var mat=StandardMaterial3D.new()
  mat.albedo_color=Color(0.08,0.75,1)
  visual.material_override=mat
  visual.position.y=0.9
  add_child(visual)
  var shape=CollisionShape3D.new()
  var cs=CapsuleShape3D.new()
  cs.radius=0.45
  cs.height=1.8
  shape.shape=cs
  add_child(shape)
  camera_pivot=Node3D.new()
  camera_pivot.position=Vector3(0,1.4,0)
  add_child(camera_pivot)
  var camera=Camera3D.new()
  camera.position=Vector3(0,4,7)
  camera.rotation_degrees=Vector3(-22,0,0)
  camera.current=true
  camera_pivot.add_child(camera)
func _physics_process(delta):
  var input=Vector2.ZERO
  input.x=Input.get_action_strength("ui_right")-Input.get_action_strength("ui_left")
  input.y=Input.get_action_strength("ui_down")-Input.get_action_strength("ui_up")
  if input.length()>1: input=input.normalized()
  var dir=Vector3(input.x,0,input.y)
  velocity.x=dir.x*speed
  velocity.z=dir.z*speed
  if not is_on_floor(): velocity.y-=22*delta
  elif Input.is_action_just_pressed("ui_accept"): velocity.y=7.5
  move_and_slide()
  if dir.length()>0.1: rotation.y=atan2(-dir.x,-dir.z)
func collect():
  collected+=1
  if hud_label: hud_label.text="BLOCK CITY PRO 3D  |  Paquetes: %d  |  Demo offline"%collected
