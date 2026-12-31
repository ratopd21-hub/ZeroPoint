extends Node3D

# ZERO POINT — mobile 3D action prototype, rebuilt for readable gameplay.
const BLUE := Color(0.035, 0.48, 0.95)
const CYAN := Color(0.05, 0.85, 1.0)
const RED := Color(1.0, 0.075, 0.045)

var rng := RandomNumberGenerator.new()
var camera: Camera3D
var player: CharacterBody3D
var ship: Node3D
var hud: CanvasLayer
var caption: Label
var mission: Label
var health_ui: ProgressBar
var skip_button: Button
var controls: Array[Button] = []
var intro := true
var intro_t := 0.0
var hp := 100.0
var fire_timer := 0.0
var enemies: Array[Node3D] = []
var keys := {"left":false,"right":false,"forward":false,"back":false,"fire":false}
var mission_won := false
var failed := false

func _ready() -> void:
 rng.randomize()
 _world()
 _city()
 _make_ship()
 _make_player()
 _camera()
 _ui()
 _enemies()

func _world() -> void:
 var we := WorldEnvironment.new()
 var env := Environment.new()
 env.background_mode = Environment.BG_SKY
 var sky := Sky.new()
 var sky_mat := ProceduralSkyMaterial.new()
 sky_mat.sky_top_color = Color(0.16,0.31,0.49)
 sky_mat.sky_horizon_color = Color(0.72,0.61,0.48)
 sky_mat.ground_bottom_color = Color(0.12,0.15,0.18)
 sky_mat.ground_horizon_color = Color(0.42,0.39,0.34)
 sky_mat.sun_angle_max = 18.0
 sky.sky_material = sky_mat
 env.sky = sky
 env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
 env.ambient_light_energy = 0.9
 env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
 env.tonemap_exposure = 1.15
 env.glow_enabled = true
 env.glow_intensity = 0.24
 env.glow_bloom = 0.04
 env.fog_enabled = true
 env.fog_light_color = Color(0.48,0.53,0.58)
 env.fog_density = 0.00055
 we.environment = env
 add_child(we)

 var sun := DirectionalLight3D.new()
 sun.rotation_degrees = Vector3(-38,-28,0)
 sun.light_color = Color(1.0,0.83,0.68)
 sun.light_energy = 2.0
 sun.shadow_enabled = true
 sun.directional_shadow_max_distance = 90.0
 add_child(sun)

 var fill := DirectionalLight3D.new()
 fill.rotation_degrees = Vector3(-18,145,0)
 fill.light_color = Color(0.35,0.55,0.85)
 fill.light_energy = 0.38
 add_child(fill)

 var floor_body := StaticBody3D.new()
 floor_body.name = "GroundCollision"
 add_child(floor_body)
 var floor_mesh := MeshInstance3D.new()
 var ground := BoxMesh.new()
 ground.size = Vector3(220,1,220)
 floor_mesh.mesh = ground
 floor_mesh.position.y = -0.5
 var ground_mat := StandardMaterial3D.new()
 ground_mat.albedo_color = Color(0.24,0.25,0.24)
 ground_mat.metallic = 0.08
 ground_mat.roughness = 0.92
 floor_mesh.material_override = ground_mat
 floor_body.add_child(floor_mesh)
 var floor_shape := CollisionShape3D.new()
 var floor_box := BoxShape3D.new()
 floor_box.size = Vector3(220,1,220)
 floor_shape.shape = floor_box
 floor_shape.position.y = -0.5
 floor_body.add_child(floor_shape)

func _city() -> void:
 # Wide asphalt avenues, sidewalks and painted lane markings.
 var asphalt := Color(0.105,0.115,0.12)
 var concrete := Color(0.38,0.39,0.37)
 for lane in range(-4,5):
  var p := float(lane)*24.0
  _box(self,Vector3(p,0.012,0),Vector3(10.5,0.06,210),asphalt)
  _box(self,Vector3(0,0.014,p),Vector3(210,0.06,10.5),asphalt)
  _box(self,Vector3(p+6.1,0.10,0),Vector3(1.7,0.2,210),concrete)
  _box(self,Vector3(p-6.1,0.10,0),Vector3(1.7,0.2,210),concrete)
  _box(self,Vector3(0,0.10,p+6.1),Vector3(210,0.2,1.7),concrete)
  _box(self,Vector3(0,0.10,p-6.1),Vector3(210,0.2,1.7),concrete)
  for mark in range(-9,10):
   _box(self,Vector3(p,0.055,mark*10.0),Vector3(0.12,0.025,4.0),Color(0.72,0.72,0.65))
   _box(self,Vector3(mark*10.0,0.055,p),Vector3(4.0,0.025,0.12),Color(0.72,0.72,0.65))

 # Dense blocks with layered facades, glass, ledges and rooftop equipment.
 for x in range(-3,4):
  for z in range(-3,4):
   if abs(x) <= 1 and abs(z) <= 1:
    continue
   var h := rng.randf_range(15.0,39.0)
   var w := rng.randf_range(8.5,10.2)
   var d := rng.randf_range(8.5,10.2)
   var center := Vector3(x*24.0+12.0,h*0.5+0.12,z*24.0+12.0)
   var shade := rng.randf_range(0.0,0.045)
   var facade := Color(0.28+shade,0.31+shade,0.33+shade)
   var building := Node3D.new()
   building.position = center
   add_child(building)
   _box(building,Vector3.ZERO,Vector3(w,h,d),facade,true)
   _box(building,Vector3(0,h*0.5+0.18,0),Vector3(w+0.35,0.36,d+0.35),Color(0.18,0.21,0.23),true)
   _box(building,Vector3(0,-h*0.5+1.9,-d*0.5-0.09),Vector3(w*0.86,3.2,0.12),Color(0.055,0.09,0.12))
   _facade_windows(building,w,h,d)
   if rng.randf() < 0.72:
    _box(building,Vector3(rng.randf_range(-w*0.3,w*0.3),h*0.5+1.0,rng.randf_range(-d*0.25,d*0.25)),Vector3(rng.randf_range(1.5,3.0),1.8,rng.randf_range(1.5,3.0)),Color(0.19,0.22,0.24),true)
   if rng.randf() < 0.4:
    var sign_color := Color(0.04,0.55,0.75) if rng.randf()<0.5 else Color(0.8,0.34,0.12)
    _box(building,Vector3(0,-h*0.5+4.0,-d*0.5-0.18),Vector3(w*0.55,0.7,0.18),sign_color)

 # Street furniture, trees and parked cars around the playable plaza.
 for i in range(-3,4):
  if i == 0:
   continue
  _street_lamp(Vector3(8.0,0, float(i)*24.0+8.0))
  _street_lamp(Vector3(-8.0,0, float(i)*24.0-8.0))
  _tree(Vector3(8.0,0,float(i)*24.0-4.0))
  _tree(Vector3(-8.0,0,float(i)*24.0+4.0))
 _car(Vector3(3.2,0,18.0),Color(0.12,0.25,0.42))
 _car(Vector3(-3.2,0,-18.0),Color(0.42,0.18,0.12))
 _car(Vector3(18.0,0,3.0),Color(0.55,0.55,0.5),true)
 _box(self,Vector3(0,0.13,0),Vector3(17,0.2,17),Color(0.23,0.27,0.29),true)
 for i in range(8):
  var a := TAU*float(i)/8.0
  _box(self,Vector3(cos(a)*7,0.26,sin(a)*7),Vector3(1.6,0.1,0.18),CYAN)

func _facade_windows(parent: Node3D,w: float,h: float,d: float) -> void:
 var floors := int(h/3.2)
 var columns := maxi(2,int(w/2.5))
 for floor in range(1,floors):
  for col in range(columns):
   var x := -w*0.5+1.2+float(col)*(w-2.4)/float(maxi(1,columns-1))
   var y := -h*0.5+float(floor)*3.1
   var lit := rng.randf() < 0.58
   var glass := Color(0.16,0.32,0.4) if lit else Color(0.045,0.075,0.095)
   var pane := _box(parent,Vector3(x,y,-d*0.5-0.035),Vector3(1.05,1.55,0.07),glass)
   var mat := pane.material_override as StandardMaterial3D
   if lit:
    mat.emission_enabled = true
    mat.emission = Color(0.38,0.48,0.52)
    mat.emission_energy_multiplier = 0.35
   _box(parent,Vector3(x,y-0.86,-d*0.5-0.09),Vector3(1.18,0.12,0.16),Color(0.19,0.22,0.24))
   if col%2 == 0:
    _box(parent,Vector3(x,y,d*0.5+0.035),Vector3(1.05,1.55,0.07),glass)
   if floor%2 == 0 and col%2 == 0:
    _box(parent,Vector3(w*0.5+0.035,y, x*0.25),Vector3(0.07,1.5,1.05),glass)

func _street_lamp(pos: Vector3) -> void:
 var lamp := Node3D.new()
 lamp.position = pos
 add_child(lamp)
 _cylinder(lamp,Vector3(0,2.4,0),0.09,4.8,Color(0.12,0.14,0.16))
 _box(lamp,Vector3(0.65,4.65,0),Vector3(1.35,0.12,0.22),Color(0.13,0.16,0.18),true)
 var glow := OmniLight3D.new()
 glow.position = Vector3(1.15,4.55,0)
 glow.light_color = Color(1.0,0.76,0.48)
 glow.light_energy = 1.2
 glow.omni_range = 8.0
 lamp.add_child(glow)

func _tree(pos: Vector3) -> void:
 var tree := Node3D.new()
 tree.position = pos
 add_child(tree)
 _cylinder(tree,Vector3(0,1.0,0),0.18,2.0,Color(0.22,0.15,0.1))
 var crown := MeshInstance3D.new()
 var sphere := SphereMesh.new()
 sphere.radius = 1.25
 sphere.height = 2.8
 crown.mesh = sphere
 crown.position.y = 2.65
 var material := StandardMaterial3D.new()
 material.albedo_color = Color(0.12,0.27,0.19)
 material.roughness = 0.95
 crown.material_override = material
 tree.add_child(crown)

func _car(pos: Vector3,paint: Color, taxi := false) -> void:
 var car := Node3D.new()
 car.position = pos
 add_child(car)
 _box(car,Vector3(0,0.72,0),Vector3(2.1,0.85,4.2),paint,true)
 _box(car,Vector3(0,1.34,-0.15),Vector3(1.65,0.58,2.0),Color(0.07,0.13,0.18),true)
 for side in [-1,1]:
  for z in [-1.25,1.25]:
   _cylinder(car,Vector3(side*1.02,0.42,z),0.38,0.22,Color(0.025,0.03,0.035))
  _box(car,Vector3(side*0.72,0.78,-2.13),Vector3(0.35,0.2,0.08),Color(1.0,0.78,0.5))
  _box(car,Vector3(side*0.72,0.78,2.13),Vector3(0.35,0.2,0.08),RED)
 if taxi:
  _box(car,Vector3(0,1.72,0),Vector3(0.65,0.12,0.35),Color(0.92,0.72,0.12))

func _make_ship() -> void:
 ship = Node3D.new()
 ship.position = Vector3(0,13,38)
 add_child(ship)
 _box(ship,Vector3.ZERO,Vector3(3.8,1.0,7.8),Color(0.19,0.25,0.33),true)
 _box(ship,Vector3(0,0.65,-0.9),Vector3(2.4,0.75,3.2),Color(0.28,0.38,0.48),true)
 _box(ship,Vector3(0,0.7,-2.35),Vector3(1.8,0.18,1.1),Color(0.04,0.35,0.52))
 for side in [-1,1]:
  _box(ship,Vector3(side*3.0,-0.12,0.1),Vector3(2.5,0.32,3.9),Color(0.12,0.19,0.28),true)
  _box(ship,Vector3(side*3.0,-0.1,2.05),Vector3(0.55,0.3,0.65),CYAN)
  _cylinder(ship,Vector3(side*3.0,-0.2,-1.2),0.72,0.28,Color(0.04,0.22,0.34))
  _cylinder(ship,Vector3(side*3.0,-0.2,-1.2),0.38,0.32,CYAN)
 for side in [-1,1]:
  _box(ship,Vector3(side*1.25,0.1,3.9),Vector3(0.2,0.25,0.35),RED)

func _make_player() -> void:
 player = CharacterBody3D.new()
 player.name = "Player"
 player.position = Vector3(0,0.05,8)
 add_child(player)
 _box(player,Vector3(0,1.05,0),Vector3(0.72,1.28,0.48),Color(0.2,0.29,0.4),true)
 _box(player,Vector3(0,1.17,-0.27),Vector3(0.46,0.52,0.07),BLUE)
 _box(player,Vector3(0,1.96,0),Vector3(0.42,0.4,0.42),Color(0.3,0.38,0.48),true)
 _box(player,Vector3(0,1.98,-0.23),Vector3(0.32,0.1,0.045),CYAN)
 for side in [-1,1]:
  _box(player,Vector3(side*0.5,1.12,0),Vector3(0.2,0.85,0.24),Color(0.14,0.2,0.29),true)
  _box(player,Vector3(side*0.23,0.28,0),Vector3(0.25,0.55,0.3),Color(0.11,0.16,0.23),true)
 var col := CollisionShape3D.new()
 var shape := CapsuleShape3D.new()
 shape.radius = 0.42
 shape.height = 2.1
 col.shape = shape
 col.position.y = 1.05
 player.add_child(col)

func _camera() -> void:
 camera = Camera3D.new()
 camera.fov = 68.0
 camera.current = true
 add_child(camera)
 camera.position = Vector3(0,9,21)
 camera.look_at(Vector3(0,1,0))

func _ui() -> void:
 hud = CanvasLayer.new()
 add_child(hud)
 var panel := ColorRect.new()
 panel.position = Vector2(26,22)
 panel.size = Vector2(440,142)
 panel.color = Color(0.015,0.045,0.075,0.9)
 hud.add_child(panel)
 var brand := _label("ZERO POINT  /  FIELD OPERATIONS",Vector2(48,38),24,CYAN)
 hud.add_child(brand)
 mission = _label("PROLOGUE  •  UNKNOWN SIGNAL",Vector2(48,80),18,Color(0.9,0.95,1))
 hud.add_child(mission)
 health_ui = ProgressBar.new()
 health_ui.position = Vector2(48,122)
 health_ui.size = Vector2(340,14)
 health_ui.max_value = 100
 health_ui.value = 100
 health_ui.show_percentage = false
 hud.add_child(health_ui)

 caption = _label("",Vector2(180,330),38,Color.WHITE)
 caption.size = Vector2(1560,260)
 caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
 caption.add_theme_color_override("font_shadow_color",Color.BLACK)
 caption.add_theme_constant_override("shadow_offset_x",3)
 caption.add_theme_constant_override("shadow_offset_y",3)
 hud.add_child(caption)

 var left := _button("◀",Vector2(42,850),Vector2(92,78),func():keys.left=true,func():keys.left=false)
 var right := _button("▶",Vector2(150,850),Vector2(92,78),func():keys.right=true,func():keys.right=false)
 var forward := _button("▲",Vector2(96,760),Vector2(92,78),func():keys.forward=true,func():keys.forward=false)
 var back := _button("▼",Vector2(96,940),Vector2(92,78),func():keys.back=true,func():keys.back=false)
 var fire := _button("FIRE",Vector2(1740,850),Vector2(130,100),func():keys.fire=true,func():keys.fire=false)
 controls = [left,right,forward,back,fire]
 for b in controls:
  b.visible = false
 skip_button = Button.new()
 skip_button.text = "SKIP INTRO"
 skip_button.position = Vector2(1690,30)
 skip_button.size = Vector2(180,64)
 _style_button(skip_button)
 skip_button.pressed.connect(_end_intro)
 hud.add_child(skip_button)

func _enemies() -> void:
 for i in range(8):
  var enemy := Node3D.new()
  enemy.name = "Sentinel_%02d" % (i+1)
  enemy.position = Vector3(rng.randf_range(-22,22),0,rng.randf_range(-28,-12))
  add_child(enemy)
  _box(enemy,Vector3(0,1.1,0),Vector3(0.85,1.8,0.7),Color(0.19,0.24,0.31),true)
  _box(enemy,Vector3(0,1.38,-0.38),Vector3(0.48,0.13,0.06),RED)
  for side in [-1,1]:
   _box(enemy,Vector3(side*0.52,0.9,0),Vector3(0.18,1.1,0.2),Color(0.22,0.28,0.36),true)
  enemies.append(enemy)

func _process(dt: float) -> void:
 if intro:
  intro_t += dt
  _cinematic()
 else:
  _game(dt)
 health_ui.value = hp

func _cinematic() -> void:
 var t := intro_t
 ship.position.z = lerpf(38.0,10.0,clampf(t/40.0,0.0,1.0))
 ship.position.y = 13.0+sin(t*0.7)*0.45
 if t < 8.0:
  camera.position = Vector3(42-t*2.5,25-t*0.5,46-t*2.2)
  camera.look_at(Vector3(0,2,0))
  caption.text = "2097  /  EARTH\n\nTHE CITY THAT NEVER SLEPT... WENT DARK."
 elif t < 16.0:
  camera.position = Vector3(20-(t-8.0)*1.5,19,25-(t-8.0)*1.4)
  camera.look_at(Vector3(0,3,0))
  caption.text = "POWER GRID FAILURE\n\nUNKNOWN SIGNAL DETECTED."
 elif t < 23.0:
  camera.position = Vector3(12-(t-16.0)*1.2,12,16-(t-16.0)*0.8)
  camera.look_at(Vector3(0,5,0))
  caption.text = "NO RESPONSE FROM THE CITY.\nNO RESPONSE FROM THE FIRST PATROL."
 elif t < 31.0:
  camera.position = Vector3(10,9,20-(t-23.0))
  camera.look_at(Vector3(0,2,8))
  caption.text = "RESCUE UNIT  /  DROP ZONE 04\n\nCOMMAND: \"We're approaching the zone. Prepare for landing.\""
 elif t < 37.0:
  camera.position = Vector3(5,6,16-(t-31.0)*0.6)
  camera.look_at(Vector3(0,1,8))
  caption.text = "ONE SIGNAL.\nNO WAY BACK."
 else:
  caption.text = "ZERO POINT"
  caption.add_theme_font_size_override("font_size",82)
  caption.add_theme_color_override("font_color",CYAN)
 if t >= 40.0:
  _end_intro()

func _end_intro() -> void:
 if not intro:
  return
 intro = false
 caption.text = ""
 mission.text = "MISSION 01  •  CLEAR THE LANDING ZONE"
 skip_button.visible = false
 for b in controls:
  b.visible = true
 camera.position = player.global_position + Vector3(0,9,17)
 camera.look_at(player.global_position+Vector3(0,1,0))

func _game(dt: float) -> void:
 if failed or mission_won:
  return
 fire_timer = maxf(0.0,fire_timer-dt)
 var x := Input.get_action_strength("ui_right")-Input.get_action_strength("ui_left")
 var z := Input.get_action_strength("ui_down")-Input.get_action_strength("ui_up")
 if keys.left: x -= 1.0
 if keys.right: x += 1.0
 if keys.forward: z -= 1.0
 if keys.back: z += 1.0
 var direction := Vector3(x,0,z).normalized()
 player.velocity.x = direction.x*7.0
 player.velocity.z = direction.z*7.0
 if not player.is_on_floor():
  player.velocity.y -= 24.0*dt
 else:
  player.velocity.y = 0.0
 player.move_and_slide()
 player.position.x = clampf(player.position.x,-65.0,65.0)
 player.position.z = clampf(player.position.z,-65.0,65.0)
 if direction.length() > 0.1:
  player.rotation.y = atan2(direction.x,direction.z)

 camera.position = camera.position.lerp(player.global_position+Vector3(0,9,17),minf(1.0,dt*4.5))
 camera.look_at(player.global_position+Vector3(0,1.0,0))

 if keys.fire or Input.is_key_pressed(KEY_SPACE):
  if fire_timer <= 0.0:
   _shoot()

 for enemy in enemies.duplicate():
  if not is_instance_valid(enemy):
   enemies.erase(enemy)
   continue
  var to_player := player.global_position-enemy.global_position
  var distance := to_player.length()
  if distance > 2.5:
   enemy.global_position += to_player.normalized()*dt*1.0
   enemy.look_at(player.global_position,Vector3.UP)
  else:
   hp = maxf(0.0,hp-dt*5.0)

 if enemies.is_empty() and not mission_won:
  mission_won = true
  mission.text = "MISSION COMPLETE  •  SIGNAL LOCATED"
  caption.text = "SIGNAL LOCATED\n\nBUT SOMETHING IS ANSWERING..."
  caption.add_theme_color_override("font_color",CYAN)
 if hp <= 0.0:
  failed = true
  mission.text = "MISSION FAILED"
  caption.text = "SIGNAL LOST\n\nRESTART THE MISSION"
  var restart := Button.new()
  restart.text = "RESTART"
  restart.position = Vector2(860,760)
  restart.size = Vector2(200,76)
  _style_button(restart)
  restart.pressed.connect(func():get_tree().reload_current_scene())
  hud.add_child(restart)

func _shoot() -> void:
 fire_timer = 0.28
 var target: Node3D = null
 var best := 42.0
 for enemy in enemies:
  if is_instance_valid(enemy):
   var distance := player.global_position.distance_to(enemy.global_position)
   if distance < best:
    best = distance
    target = enemy
 if target != null:
  target.queue_free()
  enemies.erase(target)
  mission.text = "HOSTILE DOWN  •  REMAINING %02d" % enemies.size()
 else:
  mission.text = "NO HOSTILE IN RANGE  •  MOVE CLOSER"

func _box(parent: Node3D,pos: Vector3,size: Vector3,color: Color,metal := false) -> MeshInstance3D:
 var mesh_instance := MeshInstance3D.new()
 var mesh := BoxMesh.new()
 mesh.size = size
 mesh_instance.mesh = mesh
 mesh_instance.position = pos
 var mat := StandardMaterial3D.new()
 mat.albedo_color = color
 mat.metallic = 0.62 if metal else 0.18
 mat.roughness = 0.42
 if color == CYAN or color == BLUE or color == RED:
  mat.emission_enabled = true
  mat.emission = color
  mat.emission_energy_multiplier = 1.5
 mesh_instance.material_override = mat
 parent.add_child(mesh_instance)
 return mesh_instance

func _cylinder(parent: Node3D,pos: Vector3,radius: float,height: float,color: Color) -> void:
 var mesh_instance := MeshInstance3D.new()
 var mesh := CylinderMesh.new()
 mesh.top_radius = radius
 mesh.bottom_radius = radius
 mesh.height = height
 mesh_instance.mesh = mesh
 mesh_instance.position = pos
 var mat := StandardMaterial3D.new()
 mat.albedo_color = color
 mat.emission_enabled = true
 mat.emission = color
 mat.emission_energy_multiplier = 1.5
 mesh_instance.material_override = mat
 parent.add_child(mesh_instance)

func _label(value: String,pos: Vector2,font_size: int,color: Color) -> Label:
 var label := Label.new()
 label.text = value
 label.position = pos
 label.add_theme_font_size_override("font_size",font_size)
 label.add_theme_color_override("font_color",color)
 return label

func _button(value: String,pos: Vector2,button_size: Vector2,down: Callable,up: Callable) -> Button:
 var button := Button.new()
 button.text = value
 button.position = pos
 button.size = button_size
 _style_button(button)
 button.button_down.connect(down)
 button.button_up.connect(up)
 hud.add_child(button)
 return button

func _style_button(button: Button) -> void:
 button.add_theme_font_size_override("font_size",24)
 button.add_theme_color_override("font_color",Color.WHITE)
 var style := StyleBoxFlat.new()
 style.bg_color = Color(0.025,0.16,0.27,0.94)
 style.border_color = CYAN
 style.set_border_width_all(2)
 style.set_corner_radius_all(16)
 button.add_theme_stylebox_override("normal",style)
 button.add_theme_stylebox_override("hover",style)
 button.add_theme_stylebox_override("pressed",style)
