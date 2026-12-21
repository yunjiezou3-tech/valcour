extends Node3D

const PALETTE = preload("res://part1/palette.gd").MATERIALS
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
var after := false
var lamp := true
var phone := false
var focus := 11.5
var steel := Color("87c8fb")
var honey := Color("ffab59")
var ghost := Color("9ef9d7")
var quality := true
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
 var model=preload("res://part1/Valcour.glb").instantiate()
 add_child(model)
 for ob in model.find_children("*","MeshInstance3D",true,false):
  var parts=ob.name.split("_")
  ob.material_override=physical(parts[1])
  if parts[1] in ["Fire","Pane","Rose"]:ob.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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
  block(Vector3(3.624*s,1.5,11.14),Vector3(.734,3,8.12))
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
 build_traces()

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

func build_traces():
 # Registration overlays on the paper and the surfaces under grazing light.
 for i in 4:
  var l=Label3D.new()
  traces.add_child(l)
  l.position=preload("res://part1/case.gd").LENS[i]+Vector3.UP*.098
  if i==1:l.position.y=1.428
  if i==3:l.position+=Vector3(0,.041,.083)
  l.text=["A. VEY     /    400 FR","M.     /     20 : 50","O.     /     21 : 05","E. L.    /    21 : 12"][i]
  l.font=preload("res://ui/Serif.ttf")
  l.font_size=56
  l.pixel_size=.00124
  l.modulate=Color("f4dfb8")
  l.outline_size=8
  l.outline_modulate=Color("163b35")
  l.double_sided=true
  l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
  l.visibility_range_end=4.7
  l.visibility_range_end_margin=.47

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
 for i in flames.size():
  var f=flames[i]
  var wave=sin(elapsed*4.37+i*8.35)*.039+sin(elapsed*7.3+i*1.43)*.026
  f[0].light_energy=f[1]*(1+wave)*(.18 if after else 1.0)
 if after:materials.Fire.emission_energy_multiplier=.36
 var d=lerpf(lens.dof_blur_far_distance,focus,minf(dt*5,1))
 lens.dof_blur_far_distance=d
 camera.fov=lerpf(camera.fov,52.0 if phone else 68.0,minf(dt*12,1))
