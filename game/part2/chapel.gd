extends Node3D

const PALETTE = preload("res://part2/palette.gd").MATERIALS
const CHAIR_HOME = Vector3(-1.62,.011,3.25)
var handle=Node3D.new()
var receipt=Node3D.new()
var gates=[Node3D.new(),Node3D.new()]
var barrier
var chair := Node3D.new()
var seal := Node3D.new()
var letter := Node3D.new()
var traces := Node3D.new()
var player := CharacterBody3D.new()
var camera := Camera3D.new()
var lens := CameraAttributesPractical.new()
var env := Environment.new()
var torch := SpotLight3D.new()
var materials := {}
var flames := []
var cold := []
var elapsed := 0.0

var lamp := true
var phone := false
var focus := 11.5
var steel := Color("87c8fb")
var honey := Color("ffab59")
var ghost := Color("9ef9d7")
var quality := true
var drives={}
var stacks_node=Node3D.new()
var history_node=Node3D.new()
var rainlight
var lampdesk
var plume
var wing_lights=[]
var drive_lamp
var afterglow=1.0

var probe := ReflectionProbe.new()

func physical(n: String) -> StandardMaterial3D:
 if materials.has(n): return materials[n]
 var a := StandardMaterial3D.new()
 var v = PALETTE[n]
 a.albedo_color=Color(v[1])
 if n=="Velvet":a.albedo_color=Color("5c1c21")
 if n=="Indigo":a.albedo_color=Color("123aaf")
 if n=="Carpet":a.albedo_color=Color("b1a6a2")
 a.metallic=v[3]
 a.roughness=v[4]
 a.cull_mode=BaseMaterial3D.CULL_DISABLED
 a.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
 if v[0]!="":
  var path="res://pbr/"+v[0]
  if n==v[0]:
   a.albedo_texture=load(path+".jpg")
   if n=="Carpet":
    a.normal_enabled=true
    a.normal_scale=.27
    a.normal_texture=load("res://pbr/quatrefoil_jacquard_fabric_nor_gl.jpg")
  else:
   a.albedo_texture=load(path+"_diff.jpg")
   a.normal_enabled=true
   a.normal_scale=v[5]
   a.normal_texture=load(path+"_nor_gl.jpg")
   a.roughness_texture=load(path+"_rough.jpg")
   a.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_RED
 if v[6]>0:
  a.emission_enabled=true
  a.emission=a.albedo_color
  a.emission_energy_multiplier=v[6]
  if n=="Rose" or n=="Pane":
   a.emission_operator=BaseMaterial3D.EMISSION_OP_MULTIPLY
   a.emission_texture=a.albedo_texture
   a.albedo_color=Color("282d37")
 materials[n]=a
 return a

func block(pos:Vector3,sz:Vector3,yaw:=0.0,which:Node3D=self) -> StaticBody3D:
 var body=StaticBody3D.new()
 which.add_child(body)
 body.position=pos
 body.rotation.y=yaw
 var shape=CollisionShape3D.new()
 var cube=BoxShape3D.new()
 cube.size=sz
 shape.shape=cube
 body.add_child(shape)
 return body

func build():
 for n in [seal,chair,traces,player,gates[0],gates[1],handle,receipt]:add_child(n)
 handle.position=Vector3(3.27,.962,.27)
 chair.add_child(letter)
 letter.visible=false
 traces.visible=false
 add_child(stacks_node)
 add_child(history_node)
 for key in ["Index","Panel","Cart","Car","Bypass","Pull"]:
  var node=Node3D.new()
  add_child(node)
  drives[key]=node
 drives.Pull.position=Vector3(-10.221,1.236,6.826)
 var model=preload("res://part2/Valcour.glb").instantiate()
 add_child(model)
 for ob in model.find_children("*","MeshInstance3D",true,false):
  var parts=ob.name.split("_")
  ob.material_override=physical(parts[1])
  if parts[1] in ["Fire","Pane","Rose"]:ob.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  if parts[0] in drives:ob.reparent(drives[parts[0]])
  elif parts[0]=="Reading":ob.reparent(stacks_node)
  elif parts[0] not in ["Depot","Court","Returnway","GateE","GateW","Chair","Letter","Handle","Receipt","Seal","Portico"]:ob.reparent(history_node)
  if parts[0]=="Handle":ob.reparent(handle)
  if parts[0]=="Receipt":ob.reparent(receipt)
  if parts[0]=="Chair":ob.reparent(chair)
  if parts[0]=="Letter":ob.reparent(letter)
  if parts[0]=="Seal":ob.reparent(seal)
  if parts[0]=="GateW":ob.reparent(gates[0])
  if parts[0]=="GateE":ob.reparent(gates[1])
 chair.position=CHAIR_HOME
 chair.rotation.y=-2.52
 block(Vector3(0,.62,0),Vector3(.556,1.24,.55),0,chair)
 block(Vector3(0,1.7,-6.86),Vector3(2.38,3.4,.54),0,seal)
 block(Vector3(0,-.151,-2.5),Vector3(9,.3,20))
 block(Vector3(0,-.153,11.265),Vector3(7.15,.3,7.58))
 barrier=block(Vector3(0,1.5,7.24),Vector3(2.89,3,.53))
 block(Vector3(0,1.5,15.05),Vector3(7.41,3,.62))
 for s in [-1,1]:
  block(Vector3(2.765*s,1.5,7.24),Vector3(2.87,3,.55))
  if s>0:block(Vector3(3.624*s,1.5,11.14),Vector3(.734,3,8.12))
  else:
   block(Vector3(-3.624,1.5,7.815),Vector3(.79,3,1.58))
   block(Vector3(-3.624,1.5,12.793),Vector3(.79,3,4.848))
  for z in [7.86,11.1,14.61]:block(Vector3(s*3.16,1.5,z),Vector3(.79,3,.786))
  block(Vector3(s*1.722,1.33,7.25),Vector3(.876,2.66,1.48))
 for a in [[-2.168,8.318],[2.27,8.135],[2.319,14.13]]:
  block(Vector3(a[0],.85,a[1]),Vector3(.494,1.7,.494))
 block(Vector3(-2.691,.64,12.669),Vector3(1.11,1.28,2.315))
 block(Vector3(2.823,1.113,12.735),Vector3(.625,2.226,2.45))
 block(Vector3(-1.939,.56,6.212),Vector3(1.028,1.12,.637))
 block(Vector3(.752,.73,-9.118),Vector3(.674,1.46,.39))
 block(Vector3(0,1.5,-11.98),Vector3(5.78,3,.42))
 for s in [-1,1]:
  block(Vector3(4.24*s,1.5,0),Vector3(.56,3,14.6))
  block(Vector3(2.688*s,1.5,-7.15),Vector3(3.18,3,1.16))
  block(Vector3(2.69*s,1.5,-9.53),Vector3(.51,3,5))
  for z in [-6.63,-2.25,2.25,6.63]:block(Vector3(3.86*s,1.5,z),Vector3(.727,3,.734))
 block(Vector3(-2.37,.47,2.09),Vector3(2.055,.944,.925),.19)
 block(Vector3(3.53,1.25,-.24),Vector3(.746,2.5,.977))
 block(Vector3(-3.456,.51,-4.24),Vector3(.91,1.04,2.04))
 for p in [[2.44,2.19,-.06,2.06],[2.32,3.64,.143,1.93],[-2.49,-1.09,.27,1.89],[2.56,-3.45,-.171,2.16]]:
  block(Vector3(p[0],.54,p[1]+.027),Vector3(p[3],1.08,.57),p[2])
 for p in [[-1.887,-6.09],[1.94,-5.97],[2.89,5.69],[-3.466,4.07]]:
  block(Vector3(p[0],.83,p[1]),Vector3(.43,1.66,.43))
 block(Vector3(0,1.25,-9.944),Vector3(3.073,2.5,1.8))
 block(Vector3(1.982,.441,-9.85),Vector3(.96,.896,2))
 var shape=CollisionShape3D.new()
 shape.shape=CapsuleShape3D.new()
 shape.shape.height=1.76
 shape.shape.radius=.252
 shape.position=Vector3(0,.885,0)
 player.add_child(shape)
 player.position=Vector3(.335,.008,14.066)
 player.add_child(camera)
 camera.position.y=1.623
 camera.fov=68
 camera.near=.044
 camera.far=46.0
 camera.current=true
 setup_lighting()
 player.floor_snap_length=.35
 player.floor_max_angle=.97
 doors(1.0)
 release_weight(1.0)
 dispense(1.0)
 west()

func omni(pos:Vector3,col:Color,power:float,dist:float,shadow:=false,fiery:=false):
 var l=OmniLight3D.new()
 add_child(l)
 l.position=pos
 l.light_color=col
 l.light_energy=power
 l.omni_range=dist
 l.omni_attenuation=1.38
 l.shadow_enabled=shadow
 l.shadow_bias=.053
 l.shadow_normal_bias=.72
 l.light_size=.083
 l.light_volumetric_fog_energy=.35
 if fiery:flames.append([l,power,shadow])
 else:cold.append([l,power])
 return l

func beam(pos:Vector3,target:Vector3,power:float,angle:float):
 var s=SpotLight3D.new()
 add_child(s)
 s.position=pos
 s.look_at(target)
 s.spot_range=12.0
 s.spot_angle=angle
 s.spot_attenuation=.95
 s.spot_angle_attenuation=1.45
 s.light_color=steel
 s.light_energy=power
 s.light_volumetric_fog_energy=3.4
 s.shadow_enabled=true
 s.shadow_bias=.057
 s.shadow_normal_bias=.85
 s.light_size=.082
 cold.append([s,power])

func setup_lighting():
 var we=WorldEnvironment.new()
 add_child(we)
 we.environment=env
 env.background_mode=Environment.BG_COLOR
 env.background_color=Color("0e1827")
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("92a7c5")
 env.ambient_light_energy=.235
 env.tonemap_mode=Environment.TONE_MAPPER_ACES
 env.tonemap_exposure=1.06
 env.tonemap_white=4.9
 env.ssao_enabled=true
 env.ssao_radius=.78
 env.ssao_intensity=2.4
 env.ssao_detail=.55
 env.ssr_enabled=true
 env.ssr_max_steps=40
 env.ssr_fade_out=2.4
 env.glow_enabled=true
 env.glow_intensity=.42
 env.glow_bloom=.047
 env.glow_hdr_threshold=1.06
 env.fog_enabled=true
 env.fog_density=.0095
 env.fog_light_color=Color("7393ad")
 env.fog_light_energy=.28
 env.volumetric_fog_enabled=true
 env.volumetric_fog_density=.027
 env.volumetric_fog_albedo=Color("aec4df")
 env.volumetric_fog_length=19.0
 env.volumetric_fog_detail_spread=2.7
 env.volumetric_fog_ambient_inject=.36
 env.volumetric_fog_temporal_reprojection_enabled=true
 env.volumetric_fog_temporal_reprojection_amount=.78
 camera.attributes=lens
 lens.dof_blur_far_enabled=true
 lens.dof_blur_far_distance=11.5
 lens.dof_blur_far_transition=6
 lens.dof_blur_near_enabled=true
 lens.dof_blur_near_distance=.43
 lens.dof_blur_near_transition=.24
 lens.dof_blur_amount=.016
 beam(Vector3(-3.71,3.84,.21),Vector3(2.96,0,1.81),8.7,28)
 beam(Vector3(3.72,4.08,-4.49),Vector3(-2.42,0,-2.87),6.5,25)
 beam(Vector3(0,5.21,-6.51),Vector3(.06,.1,-.9),6,18)
 omni(Vector3(-3.69,2.43,4.48),steel,1.1,4.5)
 omni(Vector3(3.73,2.52,4.49),steel,1.3,5)
 omni(Vector3(-3.6,3.33,-4.47),steel,1.05,4.6)
 omni(Vector3(0,3.01,-11.34),Color("89e2ee"),3.85,5.6,true)
 omni(Vector3(-2.85,1.358,2.297),honey,1.64,4.6,true,true)
 omni(Vector3(-3.04,1.48,-4.24),honey,1.76,4.4,true,true)
 omni(Vector3(-1.78,1.987,-5.91),honey,2.04,4.1,true,true)
 omni(Vector3(1.86,1.85,-5.82),honey,1.96,4.23,false,true)
 omni(Vector3(2.91,1.69,5.51),honey,2,4.09,false,true)
 omni(Vector3(-3.12,1.76,4.04),honey,1.7,3.3,false,true)
 omni(Vector3(-1.34,.63,-8.846),honey,1.6,4.4,true,true)
 omni(Vector3(.17,4.487,.64),honey,4.86,7.6,true,true)
 omni(Vector3(1.62,2.78,-8.29),steel,1.45,4.85)
 omni(Vector3(2.613,1.714,-.564),Color("fbbf78"),.675,2.87)
 omni(Vector3(-2.139,1.587,12.051),honey,1.8,4.2,true,true)
 omni(Vector3(2.12,1.81,14.08),honey,1.8,4.37,false,true)
 omni(Vector3(-2.161,1.956,8.424),honey,2.3,4.76,true,true)
 omni(Vector3(2.27,1.607,8.27),honey,1.92,4.09,false,true)
 omni(Vector3(-1.89,1.38,5.852),honey,1.14,3.33,false,true)
 omni(Vector3(0,2.96,8.61),steel,1.06,3.7)
 beam(Vector3(3.064,3.313,12.791),Vector3(-1.28,.03,11.698),5.73,23)
 camera.add_child(torch)
 torch.position=Vector3(.09,-.13,.052)
 torch.spot_angle=36.0
 torch.spot_range=8.7
 torch.spot_attenuation=1.5
 torch.spot_angle_attenuation=2.58
 torch.light_energy=.91
 torch.light_color=Color("ffeac7")
 torch.light_volumetric_fog_energy=.08
 torch.shadow_enabled=true
 torch.shadow_bias=.018
 torch.shadow_normal_bias=.38
 probe.size=Vector3(8.36,7.4,13.83)
 probe.position=Vector3(0,3.51,0)
 probe.origin_offset=Vector3(0,-1.44,-.65)
 probe.interior=true
 probe.box_projection=true
 probe.intensity=.73
 probe.max_distance=17
 add_child(probe)
 var dust=CPUParticles3D.new()
 add_child(dust)
 dust.amount=1100
 dust.lifetime=19.0
 dust.preprocess=16.0
 dust.position=Vector3(0,3.23,-1.51)
 dust.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
 dust.emission_box_extents=Vector3(3.9,3.36,8.9)
 dust.gravity=Vector3(.0007,-.003,.001)
 dust.direction=Vector3(.6,-.18,.23)
 dust.spread=68
 dust.initial_velocity_min=.023
 dust.initial_velocity_max=.071
 dust.scale_amount_min=.31
 dust.scale_amount_max=1.32
 var speck=QuadMesh.new()
 speck.size=Vector2(.006,.006)
 var da=StandardMaterial3D.new()
 da.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
 da.albedo_color=Color(.91,.83,.74,.51)
 da.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 speck.material=da
 dust.mesh=speck

func doors(f:float):
 gates[0].position.x=-f*1.498
 gates[1].position.x=f*1.498
 barrier.collision_layer=0 if f>.88 else 1

func release_weight(t:float):
 handle.rotation.x=1.97*smoothstep(0.0,.225,t)
 wall(smoothstep(.125,1.0,t))

func dispense(t:float):
 receipt.position.z=.21*smoothstep(0.0,1.0,t)

func wall(f:float):
 seal.position.y=-3.625*f
 for n in seal.get_children():
  if n is StaticBody3D:n.collision_layer=0 if f>.955 else 1

func spectral(on:bool):
 phone=on
 traces.visible=on
 torch.visible=lamp or on
 torch.light_color=ghost if on else Color("ffeac7")
 torch.light_energy=1.63 if on else .91
 env.ambient_light_energy=.41 if on else .235

func set_quality(high:bool):
 quality=high
 env.ssr_enabled=high
 env.ssao_enabled=high
 lens.dof_blur_far_enabled=high
 lens.dof_blur_near_enabled=high
 get_viewport().scaling_3d_scale=1.0 if high else .71
 for a in flames:a[0].shadow_enabled=high and a[2]

func advance(dt:float):
 elapsed+=dt
 var cur=player.position
 stacks_node.visible=cur.x< -8.0 or (cur.z>7.3 and cur.x< -10.0)
 history_node.visible=cur.x> -7.97 or (cur.z>7.42 and cur.z<11.49 and cur.x> -13.68)
 if rainlight:rainlight.light_energy=1.95+sin(elapsed*.44)*.27
 for i in flames.size():
  var f=flames[i]
  var wave=sin(elapsed*4.37+i*8.35)*.039+sin(elapsed*7.3+i*1.43)*.026
  f[0].light_energy=f[1]*(1+wave)*(afterglow if f[0].position.x< -10.0 and f[0].position.z<7.99 else 1.0)

 var d=lerpf(lens.dof_blur_far_distance,focus,minf(dt*5,1))
 lens.dof_blur_far_distance=d
 var panorama=cur.x> -7.8 and cur.x< -4.7 and cur.z<7.89
 camera.fov=lerpf(camera.fov,(91.0 if panorama else 54.0) if phone else 68.0,minf(dt*12,1))

func fence(x1,z1,x2,z2):
 block(Vector3((x1+x2)*.5,1.77,(z1+z2)*.5),Vector3(maxf(.155,x2-x1),3.99,maxf(.155,z2-z1)))

func move_case(q):
 drives.Index.position.z=smoothstep(.0,1.0,q)*2.617

func release_case(q):
 drives.Cart.position.x=2.907*smoothstep(.05,.72,q)
 drives.Car.position.y=-1.821*smoothstep(.0,.525,q)
 drives.Panel.position.z=-1.788*smoothstep(.33,1.0,q)
 drives.Pull.rotation.x=smoothstep(0,.28,q)*4.394

func shortcut(q):
 drives.Bypass.position.y=2.79*smoothstep(.0,1,q)

func west():
 block(Vector3(-10.292,-.151,11.053),Vector3(13.77,.3,6.342))
 block(Vector3(-6.202,-.151,.533),Vector3(3.498,.3,15.426))
 block(Vector3(-10.998,-.151,.014),Vector3(12.206,.3,16.218))
 fence(-17.25,-8.17,-16.956,14.05)
 fence(-17,-8.241,-8.0,-7.903)
 fence(-17,13.893,-3.837,14.204)
 fence(-17.12,11.538,-13.31,14.149)
 fence(-12.062,10.755,-11.681,14.102)
 fence(-12.062,7.8,-11.685,8.476)
 for r in [[-17.02,-14.548],[-12.707,-9.45],[-8.207,-7.164],[-5.142,-3.932]]:
  fence(r[0],7.762,r[1],8.254)
 for x in [-5.075,-10.98,-16.661]:
  for z in [8.335,13.687]:block(Vector3(x,1.6,z),Vector3(.747,3.25,.769))
 fence(-9.737,12.486,-6.025,13.832)
 fence(-10.947,13.319,-9.701,13.98)
 fence(-6.312,13.274,-4.873,13.98)
 fence(-4.603,10.876,-3.795,13.577)
 fence(-10.822,8.5,-10.384,8.973)
 fence(-16.629,10.494,-16.203,11.055)
 fence(-16.109,6.733,-14.396,7.952)
 fence(-8.232,-7.635,-7.547,7.917)
 fence(-5.062,-7.517,-4.534,7.829)
 fence(-8.127,-7.554,-4.402,-7.185)
 fence(-9.965,-8.04,-9.603,-2.783)
 fence(-9.965,-1.053,-9.612,7.807)
 fence(-9.762,-2.992,-8.023,-1.917)
 fence(-9.663,2.181,-9.122,3.461)
 fence(-9.636,6.354,-9.011,7.215)
 fence(-10.348,6.139,-9.761,7.489)
 fence(-17.034,-7.983,-16.346,7.876)
 fence(-16.55,.973,-15.488,2.422)
 fence(-14.721,-7.956,-12.201,-6.009)
 fence(-16.323,-7.495,-15.282,-6.125)
 for x in [-15.291,-11.321]:block(Vector3(x,1,-3.434),Vector3(.529,2,.539))
 var ramp=block(Vector3(-13.417,.079,-4.573),Vector3(7.348,.188,1.089))
 ramp.rotation.x=.371
 block(Vector3(-13.417,.178,-6.52),Vector3(7.348,.346,3.147))
 block(Vector3(-11.888,1.5,9.601),Vector3(.588,3,2.41),0,drives.Index)
 block(Vector3(-10.177,1.49,-1.903),Vector3(.764,2.98,1.701),0,drives.Panel)
 block(Vector3(-8.847,1.28,8.0),Vector3(1.461,2.56,.253),0,drives.Bypass)
 block(Vector3(-15.628,.54,4.401),Vector3(.934,1.06,.554),0,drives.Cart)
 # Three independent cool skylights and the reading room's rose
 for z in [-5.5,-.1,5.3]:
  beam(Vector3(-7.712,3.193,z),Vector3(-4.971,.128,z+.72),4.1,34)
  omni(Vector3(-6.49,3.154,z),Color("98c7ec"),1.92,5.6)
  omni(Vector3(-5.138,2.294,z),honey,.755,2.96)
 rainlight=omni(Vector3(-6.15,4.319,-1.651),steel,2.37,7.74)
 for z in [-5.479,-.091,3.558,5.332]:
  omni(Vector3(-10.632,2.607,z),steel,1.224,4.94)
  beam(Vector3(-10.398,2.65,z),Vector3(-15.171,.003,z+.972),4.569,22)
 beam(Vector3(-13.62,2.943,-7.41),Vector3(-13.739,.046,-1.552),4.886,31)
 omni(Vector3(-13.561,2.583,-7.282),Color("8dd7ef"),2.451,4.713)
 omni(Vector3(-12.574,1.952,-6.312),honey,1.795,3.782,true,true)
 for z in [-2.991,1.479,5.862]:omni(Vector3(-13.52,2.632,z),Color("ffc582"),2.346,5.348,z!=1.479,true)
 for x in [-15.291,-11.321]:omni(Vector3(x,1.836,-3.434),honey,1.815,3.725,false,true)
 for i in 3:omni(Vector3([-9.957,-5.38,-8.067][i],2.453,10.353+i%2*.34),honey,1.418,4.749,i==2,true)
 omni(Vector3(-6.491,1.483,12.909),honey,1.43,3.621,true,true)
 omni(Vector3(-10.587,1.934,8.814),honey,1.224,3.225,false,true)
 omni(Vector3(-6.121,2.454,7.342),steel,1.553,4.231)
 omni(Vector3(-15.153,2.419,12.683),Color("88bacc"),2.294,4.314,true)
 omni(Vector3(-16.29,1.783,10.641),honey,1.416,3.392,false,true)
 omni(Vector3(-8.812,2.107,4.203),Color("eb8947"),1.606,4.537,true,true)
 lampdesk=omni(Vector3(-8.86,1.521,-2.153),Color("baf5df"),.83,2.194,true)
 omni(Vector3(-8.926,1.91,.119),Color("799fac"),.51,3.97)
 drive_lamp=omni(Vector3(-10.845,1.459,6.917),honey,.827,3.012)
 for item in cold:
  var lamp_node=item[0]
  if lamp_node.position.x< -10.2 and lamp_node.position.z<7.96 and lamp_node!=drive_lamp:wing_lights.append(item)
 build_traces()
 for cfg in [[Vector3(-13.43,1.907,.071),Vector3(7.124,3.782,15.871)],[Vector3(-6.319,2.32,.381),Vector3(3.128,4.834,14.976)]]:
  var r=ReflectionProbe.new()
  r.position=cfg[0]
  r.size=cfg[1]
  r.interior=true
  r.box_projection=true
  r.intensity=.555
  add_child(r)
 # Windblown drizzle and airborne paper dust
 for i in 3:
  var p=CPUParticles3D.new()
  add_child(p)
  p.position=[Vector3(-6.38,6.4,.106),Vector3(-13.377,1.89,-.426),Vector3(-10.913,1.404,-1.788)][i]
  p.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
  p.emission_box_extents=[Vector3(1.46,.247,7.416),Vector3(3.29,1.621,7.58),Vector3(.32,1.403,.695)][i]
  p.lifetime=[1.08,14.,3.2][i]
  p.amount=[1475,975,363][i]
  p.direction=[Vector3(.055,-1,.03),Vector3(.1,.3,0),Vector3(-1,.25,.28)][i]
  p.gravity=Vector3(0,-3.6,0) if i==0 else Vector3(0,-.039 if i==2 else .0002,0)
  p.initial_velocity_min=[5.339,.013,.322][i]
  p.initial_velocity_max=[6.675,.058,.926][i]
  p.preprocess=[1.2,12.,0.][i]
  p.spread=[3.,72.,42.][i]
  var mesh=QuadMesh.new()
  mesh.size=[Vector2(.0036,.131),Vector2(.005,.005),Vector2(.018,.021)][i]
  var mat=StandardMaterial3D.new()
  mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  mat.billboard_mode=BaseMaterial3D.BILLBOARD_FIXED_Y if i==0 else BaseMaterial3D.BILLBOARD_ENABLED
  mat.albedo_color=[Color(.66,.81,.91,.335),Color(.966,.798,.565,.55),Color(.726,.564,.432,.319)][i]
  mat.no_depth_test=false
  mesh.material=mat
  p.mesh=mesh
  if i==2:
   p.emitting=false
   p.one_shot=true
   p.explosiveness=.81
   plume=p

func build_traces():
 # Raking-light annotations follow the physical plate positions. Saved in the camera exposure.
 for i in 4:
  var p=Vector3(-7.513,.768,5.3-5.4*i) if i!=3 else Vector3(-13.444,1.523,-6.432)
  var l=Label3D.new()
  traces.add_child(l)
  l.position=p
  l.text=["III    /    S","II    /    E","I    /    N","02  XI      •      0"][i]
  l.font=preload("res://ui/Serif.ttf")
  l.font_size=60
  l.outline_size=13
  l.pixel_size=.00217 if i<3 else .00146
  l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
  l.visibility_range_end=4.72
  l.visibility_range_end_margin=.54
  l.modulate=Color("f8f8c9")
  l.outline_modulate=Color("081919")

func lamp_dip(t):
 # Sliding shutters move over the lancets as the counterweight passes. Slow, single fade.
 var cover=smoothstep(.28,1.54,t)*(1.0-smoothstep(2.91,5.27,t))
 afterglow=1.0-.90*cover
 for item in wing_lights:item[0].light_energy=item[1]*(1.0-.85*cover)
 drive_lamp.light_energy=.827-.59*cover
