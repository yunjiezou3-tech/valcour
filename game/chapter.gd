@abstract
extends Node3D

signal navigate(destination)
const Chapters=preload("res://chapters.gd")
var chapter_id
var hall
var hud
var save_dir
var profile
var photo_dir
var protected_run=false
var next_caption="下一章"
var tests=false
var leaving=false
var saved=false
var complete=false
var vol=75
var sensitivity=3
var overlay=true
var mode="title"
var phone=false
var post=ShaderMaterial.new()
var toast_time=0.0
var target=-1
var capturing=false
var photos={}
var legacy={}
var inherited=false

func _init(id,environment_script,interface_script):
 chapter_id=id
 hall=environment_script.new()
 hud=interface_script.new()
 configure("user://",false,false)

func configure(folder,readonly,testing):
 save_dir=folder
 profile=Chapters.profile(folder,chapter_id)
 photo_dir=Chapters.photo_prefix(folder,chapter_id)
 protected_run=readonly
 tests=testing

func build_scene():
 get_tree().auto_accept_quit=false
 add_child(hall)
 hall.build()
 var layer=CanvasLayer.new()
 add_child(layer)
 var filter=ColorRect.new()
 filter.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 filter.mouse_filter=Control.MOUSE_FILTER_IGNORE
 post.shader=preload("res://optic.gdshader")
 if chapter_id==3:post.set_shader_parameter("title_ramp",Vector2(.206,.565))
 filter.material=post
 layer.add_child(filter)
 layer.add_child(hud)
 hud.g=self
 saved=FileAccess.file_exists(profile)

func return_to_collection(destination=0):
 if leaving:return
 leaving=true
 stop_audio()
 navigate.emit(destination)

func advance_chapter():
 return_to_collection(Chapters.following(chapter_id))

# Each chapter supplies its own valid subjects and puzzle conditions.
@abstract func pick_target()
@abstract func is_read_only()

func set_phone(on):
 phone=on
 toast_time=0.0
 hall.spectral(on)
 post.set_shader_parameter("scan",1.0 if on else 0.0)
 target=pick_target()

func capture_photo(ix):
 if DisplayServer.get_name()=="headless":return null
 capturing=true
 hud.visible=false
 await RenderingServer.frame_post_draw
 var image=get_viewport().get_texture().get_image()
 hud.visible=true
 capturing=false
 var a=image.get_width()
 var b=image.get_height()
 var side=int(minf(a/1440.0,b/900.0)*.5*836)
 if side<=0:return null
 image=image.get_region(Rect2i(int(a*.5-side*1.35),int(b*.5-side*.78),int(side*2.70),int(side*1.56)))
 image.resize(810,468,Image.INTERPOLATE_LANCZOS)
 if not protected_run and not is_read_only():
  image.save_png(photo_dir+"%d.png"%ix)
 return ImageTexture.create_from_image(image)

func load_photo(path):
 if not FileAccess.file_exists(path) or DisplayServer.get_name()=="headless":return null
 var im=Image.load_from_file(path)
 if not im or im.is_empty():return null
 return ImageTexture.create_from_image(im)

func restore_photos(cfg):
 photos.clear()
 for ix in cfg.get_value("case","photos",[]):
  # Preserve the evidence and its transcription if the screenshot is missing.
  photos[int(ix)]=load_photo(photo_dir+"%d.png"%ix)

func inherit_evidence(id,offset):
 var prev=Chapters.read_case(save_dir,id)
 if not prev or not prev.get_value("case","complete",false):return null
 for key in ["overlay","vol","sensitivity"]:set(key,prev.get_value("case",key,get(key)))
 for ix in prev.get_value("case","photos",[]):
  var im=load_photo(Chapters.photo_prefix(save_dir,id)+"%d.png"%ix)
  if im:legacy[ix+offset]=im
 return prev

func case_record(fields):
 var cfg=ConfigFile.new()
 for key in fields:cfg.set_value("case",key,get(key))
 cfg.set_value("case","schema",chapter_id)
 cfg.set_value("case","photos",photos.keys())
 return cfg

func write_case(cfg):
 if protected_run or is_read_only():return
 # Write beside the old file and replace it only after the write succeeds.
 var err=cfg.save(profile+".new")
 if err==OK:
  err=DirAccess.rename_absolute(ProjectSettings.globalize_path(profile+".new"),ProjectSettings.globalize_path(profile))
 saved=err==OK
 if not saved:notice("存档失败，请检查磁盘空间。")

func setup_audio():
 var master=AudioServer.get_bus_index("Master")
 if AudioServer.get_bus_effect_count(master)==0:
  var room=AudioEffectReverb.new()
  room.room_size=.88
  room.damping=.53
  room.wet=.187
  room.dry=1
  AudioServer.add_bus_effect(master,room)
  AudioServer.add_bus_effect(master,AudioEffectLimiter.new())
 set_volume()

func set_volume():
 AudioServer.set_bus_volume_db(0,linear_to_db(maxf(vol*.01,.00001)))
 AudioServer.set_bus_mute(0,vol==0)

func sound(n,db=-6.0,speed=1.0,pos=null,loop=false):
 var a
 if pos==null:
  a=AudioStreamPlayer.new()
 else:
  a=AudioStreamPlayer3D.new()
  a.unit_size=3.0
  a.max_distance=23.0
 var ext=".wav" if n in ["toll","shutter","motor","reel","tension"] or n.begins_with("pipe") else ".ogg"
 a.stream=load("res://audio/"+n+ext)
 if loop:a.stream.loop=true
 a.volume_db=db
 a.pitch_scale=speed
 add_child(a)
 if pos!=null:a.position=pos
 if not loop:a.finished.connect(a.queue_free)
 a.play()
 return a

func stop_audio():
 for node in get_children():
  if node is AudioStreamPlayer or node is AudioStreamPlayer3D:
   node.stop()
   node.queue_free()

@abstract func notice(t,d=4.2)
