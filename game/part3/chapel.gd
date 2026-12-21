extends Node3D

const PALETTE = preload("res://part3/palette.gd").MATERIALS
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

var corridor=[]
var shades=[]
var shutters=[]
var swing_time=100.0
var bars
var bedlight
var dark=0.0
var pressure
var seam
var chime
func build():
 add_child(player)
 add_child(traces)
 var model=preload("res://part3/Valcour.glb").instantiate()
 add_child(model)
 for ob in model.find_children("*","MeshInstance3D",true,false):
  var parts=ob.name.split("_")
  var key=parts[0]
  if key not in drives:
   var node=Node3D.new()
   add_child(node)
   if key=="Swing":node.position=Vector3(12.526,8.69,1.981)
   if key=="Looking":node.position=Vector3(-16.412,5.943,.503)
   drives[key]=node
  ob.reparent(drives[key])
  ob.material_override=physical(parts[1])
  if parts[1] in ["Fire","Pane","Rose","Bone"]:ob.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  if key.begins_with("Lamp") and parts[1]=="Bone":
   var skin=ob.material_override.duplicate()
   ob.material_override=skin
   shades.append([skin,int(key.right(1))])
 block(Vector3(0,5.645,9.8),Vector3(14.96,.26,3.8))
 for s in [-1,1]:
  block(Vector3(13.6*s,4.055,9.8),Vector3(7.2,.29,3.8))
  block(Vector3(12.5*s,4.055,0),Vector3(9,.29,16.08))
  var incline=block(Vector3(8.74*s,4.937,9.8),Vector3(2.97,.18,3.7))
  incline.rotation.z=-s*atan(1.575/2.52)
  fence(17.14*s,1.93,.42,20.26)
  fence(7.898*s,0,.554,16.24)
  fence(9.448*s,8,3.346,.61)
  fence(15.58*s,8,3.457,.61)
  fence(12.5*s,-7.978,9.1,.502)
  for z in [-2.34,2.89]:fence(16.341*s,z,.742,.78)
  for x in [1.653,4.02]:fence(s*x,8.127,.797,.799)
 fence(0,7.996,20,.399)
 fence(0,11.671,34.4,.58)
 bars=block(Vector3(-9.95,5.964,9.8),Vector3(.215,3.5,3.6),0,drives.Bars)
 for a in [[-12.96,-5.61,2.967,3.4],[-14.956,-4.604,.474,.474],[-10.848,-5.969,.48,.45],[-16.316,.503,1.039,3.016],[-8.395,3.748,.883,1.61],[-8.492,-4.113,.859,2.213],[-15.968,5.684,1.53,.794,.994],[-9.211,-6.857,2,.71,-.876],[-15.828,-6.78,1.46,.873,.364],[-14.848,7.497,1.315,.682],[-9.447,7.4,1.669,.806],[-9.271,-1.031,1.613,.303],[9.443,-3.396,.955,1.869,.211],[15.071,-2.437,.955,1.869,-.502],[9.54,.881,.955,1.869,1.3],[15.456,2.05,.955,1.869,.244],[12.52,-7.483,4.357,1.097],[9.616,-6.612,.46,.46],[16.413,5.631,.935,1.898],[8.646,5.522,1.067,2.58],[15.782,-6.923,.613,.686,-.71],[12.526,1.981,1.127,1.022],[10.234,-6.864,.854,.189,.496],[9.565,7.356,2,.689],[15.412,7.461,1.992,.769]]:
  fence(a[0],a[1],a[2],a[3],a[4] if a.size()>4 else 0.0)
 set_curtains(false)

 mark(Vector3(-8.837,5.504,3.748),"04 XI     /    19 : 35")
 pressure=mark(Vector3(-16.188,5.974,.506),"VIII    •    XL     /     A. V.")
 mark(Vector3(9.009,5.432,5.527),"VI     +     I")
 seam=mark(Vector3(12.519,5.51,-6.942),"•  •  •     /     •  •  •")
 chime=mark(Vector3(0,6.497,8.402),"I        II        III")
 for j in 5:
  var shutter=drives["Blind"+str(j)]
  shutter.position.y=3.625
  shutters.append(shutter)
 restore_clothes([])
 spectral(false)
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
 beam(Vector3(-16.29,7.56,-5.47),Vector3(-9.21,4.25,-1.704),8.9,28)
 beam(Vector3(-10.02,7.394,-7.414),Vector3(-11.8,4.532,.89),7.3,23)
 beam(Vector3(-16.333,7.023,5.624),Vector3(-9.98,4.33,3.979),5.75,27)
 omni(Vector3(-15.277,5.711,.467),honey,2.26,4.43,true,true)
 bedlight=omni(Vector3(-14.75,5.91,-4.364),honey,2.86,5.2,true,true)
 omni(Vector3(-10.85,6.187,-5.744),honey,2.16,4.43,false,true)
 omni(Vector3(-9.43,5.76,-3.804),honey,1.62,3.88,true,true)
 omni(Vector3(-9.588,6.13,3.68),honey,1.18,3.55,false,true)
 omni(Vector3(-12.618,7.451,1.871),steel,1.54,7.08)
 omni(Vector3(-12.451,5.49,-4.831),Color("e27d54"),.654,2.187)
 beam(Vector3(16.465,7.32,.463),Vector3(9.361,4.2,2.76),8.66,28)
 beam(Vector3(15.225,7.384,-7.243),Vector3(11.118,4.218,-.38),7.24,26)
 beam(Vector3(9.52,7.245,-7.421),Vector3(13.37,4.2,-2.26),5.41,28)
 omni(Vector3(9.784,5.935,5.477),honey,2.46,4.891,true,true)
 omni(Vector3(15.73,5.642,5.839),honey,1.71,3.658,false,true)
 omni(Vector3(9.902,6.32,-6.16),honey,2.68,5.141,true,true)
 omni(Vector3(13.266,6.045,-5.688),Color("ffd199"),1.29,3.63)
 omni(Vector3(15.891,6.008,.608),steel,1.528,5.278)
 for side in [-1,1]:
  omni(Vector3(14.63*side,6.694,9.86),honey,2.655,4.9,true,true)
  omni(Vector3(14.88*side,4.23,12.246),steel,1.27,3.3)
  beam(Vector3(6.329*side,8.569,11.27),Vector3(9.808*side,4.31,8.61),4.73,27)
 for x in [-5.62,0,5.62]:
  corridor.append(omni(Vector3(x,8.351,9.83),honey,3.911,5.142,true))
 omni(Vector3(0,4.465,.77),honey,5.95,7.581,true,true)
 omni(Vector3(-1.82,2.079,-5.83),honey,2.98,4.512,false,true)
 beam(Vector3(-3.71,3.84,.21),Vector3(2.96,0,1.81),8.7,28)
 omni(Vector3(0,7.947,11.219),steel,1.031,4.38)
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
 probe.size=Vector3(8.95,4.7,15.88)
 probe.position=Vector3(-12.5,6.562,0)
 probe.origin_offset=Vector3(-1.92,-.61,.45)
 probe.interior=true
 probe.box_projection=true
 probe.intensity=.73
 probe.max_distance=17
 add_child(probe)
 var dust=CPUParticles3D.new()
 add_child(dust)
 dust.amount=1700
 dust.lifetime=19.0
 dust.preprocess=16.0
 dust.position=Vector3(0,6.22,1.86)
 dust.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
 dust.emission_box_extents=Vector3(16.8,2.21,9.4)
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

func spectral(on:bool):
 phone=on
 traces.visible=on
 torch.visible=lamp or on
 torch.light_specular=.028 if on else .32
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
  f[0].light_energy=f[1]*(1+wave)*(.42 if f[0]==bedlight and drives.Drawn.visible else 1.0)
 lens.dof_blur_far_distance=lerpf(lens.dof_blur_far_distance,focus,minf(dt*5,1))
 camera.fov=lerpf(camera.fov,54.0 if phone else 68.0,minf(dt*12,1))
 swing_time+=dt
 drives.Swing.rotation.x=.119*sin(1.563*swing_time)*exp(-.099*swing_time)
 for i in 3:
  corridor[i].light_energy=3.911*(1.0-smoothstep(float(i),i+.624,dark))
 for j in 5:
  var edge=j*.469
  shutters[j].position.y=3.625*(1.0-smoothstep(edge,edge+.952,dark))
 for item in shades:
  item[0].emission_energy_multiplier=1.25*(1.0-smoothstep(float(item[1]),item[1]+.624,dark))
  item[0].albedo_color=Color("fffbe0").lerp(Color("29221b"),smoothstep(float(item[1]),item[1]+.624,dark))
func mark(at,words):
 var l=Label3D.new()
 traces.add_child(l)
 l.position=at
 l.text=words
 l.font=preload("res://ui/Serif.ttf")
 l.font_size=60
 l.outline_size=17
 l.pixel_size=.00142
 l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 l.visibility_range_end=4.2
 l.modulate=Color("fef7c6")
 l.outline_modulate=Color("051914")
 return l
func set_curtains(closed):
 drives.Drawn.visible=closed
 drives.Parted.visible=not closed
func restore_clothes(slots,signs=[],solved=false):
 # Badge meshes are exported in motif order, with a 562 mm pitch.
 var owners=preload("res://part3/case.gd").OWNER
 for i in 7:
  var b=drives["Badge"+str(i)]
  b.position.x=(signs.find(i)-i)*.562 if signs.size()==7 else 0.
  if owners[i]==-1:continue
  var coat=drives["Coat"+str(i)]
  var loc=slots.find(owners[i])
  coat.visible=loc>=0
  if loc>=0:coat.position.x=(loc-i)*.562
 drives.Lining.visible=solved
 if seam:seam.visible=solved
func gate(t):
 drives.Bars.position.y=3.57*t
func fence(x,z,w,d,a=0.0):
 block(Vector3(x,6.16,z),Vector3(w,4.38,d),a)
