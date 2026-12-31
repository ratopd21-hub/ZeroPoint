extends Node3D

# ZERO POINT — cinematic vertical slice. Procedural geometry avoids missing external assets.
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
var intro := true
var intro_t := 0.0
var hp := 100.0
var fire_timer := 0.0
var enemies: Array[Node3D] = []
var keys := {"left":false,"right":false,"forward":false,"back":false,"fire":false}
var mission_won := false

func _ready():
 rng.randomize()
 _world()
 _city()
 _make_ship()
 _make_player()
 _camera()
 _ui()
 _enemies()

func _world():
 var we=WorldEnvironment.new()
 var e=Environment.new()
 e.background_mode=Environment.BG_SKY
 var sky=Sky.new()
 var sm=ProceduralSkyMaterial.new()
 sm.sky_top_color=Color(0.008,0.025,0.075)
 sm.sky_horizon_color=Color(0.08,0.13,0.22)
 sm.ground_bottom_color=Color(0.008,0.012,0.025)
 sm.ground_horizon_color=Color(0.025,0.045,0.08)
 sky.sky_material=sm
 e.sky=sky
 e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 e.ambient_light_color=Color(0.22,0.32,0.48)
 e.ambient_light_energy=0.55
 e.tonemap_mode=Environment.TONE_MAPPER_FILMIC
 e.glow_enabled=true
 e.glow_intensity=0.65
 e.glow_bloom=0.12
 e.fog_enabled=true
 e.fog_light_color=Color(0.025,0.055,0.105)
 e.fog_density=0.008
 we.environment=e
 add_child(we)
 var sun=DirectionalLight3D.new()
 sun.rotation_degrees=Vector3(-42,-28,0)
 sun.light_energy=0.55
 sun.shadow_enabled=true
 add_child(sun)
 var moon=OmniLight3D.new()
 moon.position=Vector3(-12,18,4)
 moon.light_color=Color(0.08,0.28,0.65)
 moon.light_energy=4.0
 moon.omni_range=55
 add_child(moon)
 _box(self,Vector3(0,-0.65,0),Vector3(180,1,180),Color(0.012,0.02,0.038),true)

func _city():
 # layered skyline with varied silhouettes, emissive windows and aerial bridges
 for x in range(-6,7):
  for z in range(-6,7):
   if abs(x)<2 and abs(z)<2: continue
   var h=rng.randf_range(9, thirty())
   var w=rng.randf_range(3.2,6.8)
   var p=Vector3(x*13,h*0.5-0.1,z*13)
   _box(self,p,Vector3(w,h,w),Color(0.018+rng.randf()*0.025,0.035,0.065+rng.randf()*0.04),true)
   for floor in range(1,int(h/2.5)):
    for side in [-1,1]:
     if rng.randf()<0.18: continue
     var wc=Color(0.025,0.32,0.52) if rng.randf()<0.6 else Color(0.18,0.25,0.34)
     _box(self,p+Vector3(side*(w*0.5+0.025),-h*0.5+floor*2.35,0),Vector3(0.045,0.2,w*0.52),wc)
   if rng.randf()<0.32:
    _box(self,p+Vector3(0,h*0.5+1.1,0),Vector3(0.22,2.2,0.22),CYAN)
 # road grid, luminous lane lines and central landing platform
 for i in range(-5,6):
  _box(self,Vector3(i*8,-0.08,0),Vector3(0.055,0.035,150),Color(0.025,0.19,0.31))
  _box(self,Vector3(0,-0.075,i*8),Vector3(150,0.035,0.055),Color(0.025,0.19,0.31))
 _box(self,Vector3(0,0.03,0),Vector3(17,0.16,17),Color(0.02,0.075,0.12),true)
 for i in range(8):
  var a=TAU*i/8
  _box(self,Vector3(cos(a)*7,0.15,sin(a)*7),Vector3(1.6,0.08,0.16),CYAN)

func thirty()->float:
 return rng.randf_range(10.0, thirty_max)
var thirty_max:=27.0

func _make_ship():
 ship=Node3D.new()
 ship.position=Vector3(0,13,38)
 add_child(ship)
 _box(ship,Vector3(0,0,0),Vector3(3.8,1.0,7.8),Color(0.07,0.12,0.19),true)
 _box(ship,Vector3(0,0.65,-0.9),Vector3(2.4,0.75,3.2),Color(0.12,0.2,0.28),true)
 _box(ship,Vector3(0,0.7,-2.35),Vector3(1.8,0.18,1.1),Color(0.035,0.15,0.23))
 for side in [-1,1]:
  _box(ship,Vector3(side*3.0,-0.12,0.1),Vector3(2.5,0.32,3.9),Color(0.045,0.085,0.14),true)
  _box(ship,Vector3(side*3.0,-0.1,2.05),Vector3(0.55,0.3,0.65),CYAN)
  _cylinder(ship,Vector3(side*3.0,-0.2,-1.2),0.72,0.28,Color(0.02,0.11,0.19))
  _cylinder(ship,Vector3(side*3.0,-0.2,-1.2),0.38,0.32,CYAN)
 for side in [-1,1]:
  _box(ship,Vector3(side*1.25,0.1,3.9),Vector3(0.2,0.25,0.35),RED)

func _make_player():
 player=CharacterBody3D.new()
 player.position=Vector3(0,0.1,8)
 add_child(player)
 _box(player,Vector3(0,1.05,0),Vector3(0.72,1.28,0.48),Color(0.075,0.12,0.19),true)
 _box(player,Vector3(0,1.17,-0.27),Vector3(0.46,0.52,0.07),BLUE)
 _box(player,Vector3(0,1.96,0),Vector3(0.42,0.4,0.42),Color(0.13,0.18,0.24),true)
 _box(player,Vector3(0,1.98,-0.23),Vector3(0.32,0.1,0.045),CYAN)
 for side in [-1,1]:
  _box(player,Vector3(side*0.5,1.12,0),Vector3(0.2,0.85,0.24),Color(0.06,0.1,0.16))
  _box(player,Vector3(side*0.23,0.28,0),Vector3(0.25,0.55,0.3),Color(0.035,0.06,0.1))
 var col=CollisionShape3D.new()
 var shape=CapsuleShape3D.new()
 shape.radius=0.42
 shape.height=2.1
 col.shape=shape
 col.position.y=1.05
 player.add_child(col)

func _camera():
 camera=Camera3D.new()
 camera.fov=62
 add_child(camera)
 camera.current=true
 camera.position=Vector3(35,25,42)
 camera.look_at(Vector3.ZERO)

func _ui():
 hud=CanvasLayer.new()
 add_child(hud)
 var plate=ColorRect.new()
 plate.position=Vector2(28,24)
 plate.size=Vector2(390,128)
 plate.color=Color(0.005,0.018,0.04,0.82)
 hud.add_child(plate)
 var brand=_label("ZERO POINT  /  FIELD OPERATIONS",Vector2(48,38),22,CYAN)
 hud.add_child(brand)
 mission=_label("PROLOGUE  •  UNKNOWN SIGNAL",Vector2(48,76),16,Color(0.78,0.88,1))
 hud.add_child(mission)
 health_ui=ProgressBar.new()
 health_ui.position=Vector2(48,112)
 health_ui.size=Vector2(285,12)
 health_ui.max_value=100
 health_ui.value=100
 health_ui.show_percentage=false
 hud.add_child(health_ui)
 caption=_label("",Vector2(150,330),34,Color.WHITE)
 caption.size=Vector2(1620,260)
 caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 caption.add_theme_color_override("font_shadow_color",Color.BLACK)
 caption.add_theme_constant_override("shadow_offset_x",3)
 caption.add_theme_constant_override("shadow_offset_y",3)
 hud.add_child(caption)
 _button("◀",Vector2(35,850),func():keys.left=true,func():keys.left=false)
 _button("▶",Vector2(145,850),func():keys.right=true,func():keys.right=false)
 _button("▲",Vector2(90,775),func():keys.forward=true,func():keys.forward=false)
 _button("▼",Vector2(90,925),func():keys.back=true,func():keys.back=false)
 _button("FIRE",Vector2(1690,850),func():keys.fire=true,func():keys.fire=false,true)
 _button("SKIP",Vector2(1740,30),func():_end_intro(),func():pass)

func _enemies():
 for i in range(8):
  var b=Node3D.new()
  b.position=Vector3(rng.randf_range(-24,24),0,rng.randf_range(-25,-8))
  add_child(b)
  _box(b,Vector3(0,1.1,0),Vector3(0.85,1.8,0.7),Color(0.055,0.075,0.11),true)
  _box(b,Vector3(0,1.38,-0.38),Vector3(0.48,0.13,0.06),RED)
  for side in [-1,1]:
   _box(b,Vector3(side*0.52,0.9,0),Vector3(0.18,1.1,0.2),Color(0.09,0.12,0.17))
  var cs=CollisionShape3D.new()
  var bs=BoxShape3D.new()
  bs.size=Vector3(1,2,0.8)
  cs.shape=bs
  cs.position.y=1
  b.add_child(cs)
  enemies.append(b)

func _process(dt):
 if intro:
  intro_t+=dt
  _cinematic()
 else:
  _game(dt)
 health_ui.value=hp

func _cinematic():
 var t=intro_t
 ship.position.z=lerpf(38,10,clampf(t/40.0,0,1))
 ship.position.y=13+sin(t*0.7)*0.45
 if t<8:
  camera.position=Vector3(42-t*2.5,25-t*0.5,46-t*2.2)
  camera.look_at(Vector3(0,2,0))
  caption.text="2097  /  EARTH\n\nTHE CITY THAT NEVER SLEPT... WENT DARK."
 elif t<16:
  camera.position=Vector3(20-(t-8)*1.5,19,25-(t-8)*1.4)
  camera.look_at(Vector3(0,3,0))
  caption.text="POWER GRID FAILURE\n\nUNKNOWN SIGNAL DETECTED."
 elif t<23:
  camera.position=Vector3(12-(t-16)*1.2,12,16-(t-16)*0.8)
  camera.look_at(Vector3(0,5,0))
  caption.text="NO RESPONSE FROM THE CITY.\nNO RESPONSE FROM THE FIRST PATROL."
 elif t<31:
  camera.position=Vector3(10,9,20-(t-23)*1.0)
  camera.look_at(Vector3(0,2,8))
  caption.text="RESCUE UNIT  /  DROP ZONE 04\n\nCOMMAND: \"We are approaching the zone. Prepare for landing.\""
 elif t<37:
  camera.position=Vector3(5,6,16-(t-31)*0.6)
  camera.look_at(Vector3(0,1,8))
  caption.text="ONE SIGNAL.\nNO WAY BACK."
 else:
  caption.text="ZERO POINT"
  caption.add_theme_font_size_override("font_size",74)
  caption.add_theme_color_override("font_color",CYAN)
 if t>=40:
  _end_intro()

func _end_intro():
 if not intro:return
 intro=false
 caption.text=""
 mission.text="MISSION 01  •  CLEAR THE LANDING ZONE"
 camera.position=Vector3(0,8,15)
 camera.look_at(player.position+Vector3.UP)

func _game(dt):
 fire_timer=maxf(0,fire_timer-dt)
 var x=Input.get_action_strength("ui_right")-Input.get_action_strength("ui_left")
 var z=Input.get_action_strength("ui_down")-Input.get_action_strength("ui_up")
 if keys.left:x-=1
 if keys.right:x+=1
 if keys.forward:z-=1
 if keys.back:z+=1
 var d=Vector3(x,0,z).normalized()
 player.velocity=Vector3(d.x*7,player.velocity.y,d.z*7)
 if not player.is_on_floor():player.velocity.y-=22*dt
 else:player.velocity.y=0
 player.move_and_slide()
 if d.length()>0.1:player.rotation.y=atan2(d.x,d.z)
 if (keys.fire or Input.is_key_pressed(KEY_SPACE)) and fire_timer<=0:_shoot()
 for enemy in enemies.duplicate():
  if not is_instance_valid(enemy):enemies.erase(enemy);continue
  var v=player.global_position-enemy.global_position
  if v.length()>2.4:enemy.global_position+=v.normalized()*dt*1.15
  else:hp=maxf(0,hp-dt*7)
 if enemies.is_empty() and not mission_won:
  mission_won=true
  mission.text="MISSION COMPLETE  •  SIGNAL LOCATED"
  caption.text="SIGNAL LOCATED\n\nBUT SOMETHING IS ANSWERING..."
  caption.add_theme_color_override("font_color",CYAN)
 if hp<=0:
  mission.text="MISSION FAILED"
  caption.text="SIGNAL LOST"

func _shoot():
 fire_timer=0.2
 var target:Node3D
 var best=26.0
 for e in enemies:
  if is_instance_valid(e):
   var dist=player.global_position.distance_to(e.global_position)
   if dist<best:best=dist;target=e
 if target:
  target.queue_free()
  enemies.erase(target)
  mission.text="HOSTILE DOWN  •  REMAINING "+str(enemies.size())

func _box(parent:Node3D,pos:Vector3,size:Vector3,color:Color,metal:=false):
 var m=MeshInstance3D.new()
 var mesh=BoxMesh.new()
 mesh.size=size
 m.mesh=mesh
 m.position=pos
 var mat=StandardMaterial3D.new()
 mat.albedo_color=color
 mat.metallic=0.62 if metal else 0.18
 mat.roughness=0.34
 if color==CYAN or color==BLUE or color==RED:
  mat.emission_enabled=true
  mat.emission=color
  mat.emission_energy_multiplier=2.0
 m.material_override=mat
 parent.add_child(m)
 return m

func _cylinder(parent:Node3D,pos:Vector3,r:float,h:float,color:Color):
 var m=MeshInstance3D.new()
 var mesh=CylinderMesh.new()
 mesh.top_radius=r
 mesh.bottom_radius=r
 mesh.height=h
 m.mesh=mesh
 m.position=pos
 var mat=StandardMaterial3D.new()
 mat.albedo_color=color
 mat.emission_enabled=true
 mat.emission=color
 mat.emission_energy_multiplier=1.4
 m.material_override=mat
 parent.add_child(m)

func _label(text_value:String,pos:Vector2,size:int,color:Color)->Label:
 var l=Label.new()
 l.text=text_value
 l.position=pos
 l.add_theme_font_size_override("font_size",size)
 l.add_theme_color_override("font_color",color)
 return l

func _button(text_value:String,pos:Vector2,down:Callable,up:Callable,large:=false):
 var b=Button.new()
 b.text=text_value
 b.position=pos
 b.size=Vector2(130,92) if large else Vector2(82,72)
 b.add_theme_font_size_override("font_size",22)
 b.add_theme_color_override("font_color",Color.WHITE)
 var style=StyleBoxFlat.new()
 style.bg_color=Color(0.015,0.12,0.22,0.82)
 style.border_color=CYAN
 style.set_border_width_all(2)
 style.set_corner_radius_all(14)
 b.add_theme_stylebox_override("normal",style)
 b.button_down.connect(down)
 b.button_up.connect(up)
 hud.add_child(b)
