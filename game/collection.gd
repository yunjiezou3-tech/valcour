extends Node

const Chapter=preload("res://chapter.gd")
const Chapters=preload("res://chapters.gd")
var folder="user://"
var selected=1
var progress=[] # 0 new, 1 started, 2 finished, 3 unreadable
var can_rehearse=false
var screen=preload("res://catalog.gd").new()
var current=null
var busy=false
var alert=""
var testing=false
var ambience=AudioStreamPlayer.new()

func _ready():
 get_tree().auto_accept_quit=false
 var layer=CanvasLayer.new()
 layer.layer=90
 add_child(layer)
 screen.controller=self
 layer.add_child(screen)
 add_child(ambience)
 ambience.stream=preload("res://audio/wind.ogg")
 ambience.stream.loop=true
 ambience.volume_db=-24
 ambience.pitch_scale=.81
 scan(true)
 display_index()
 if "--check-startup" in OS.get_cmdline_user_args():
  smoke()

func path_for(id):
 return Chapters.profile(folder,id)

func scan(pick=false):
 progress.resize(Chapters.total()+1)
 progress.fill(0)
 can_rehearse=false
 var recent=0
 var newest=-1
 var prefs=0
 for id in Chapters.ids():
  progress[id]=0
  var path=path_for(id)
  if not FileAccess.file_exists(path):continue
  var cfg=Chapters.read_case(folder,id)
  if not cfg:
   progress[id]=3
   continue
  progress[id]=2 if cfg.get_value("case","complete",false) else 1
  if id==3:can_rehearse=cfg.get_value("case","hung",false)
  var stamp=FileAccess.get_modified_time(path)
  if progress[id]==1 and stamp>=newest:
   recent=id
   newest=stamp
  if stamp>=prefs:
   prefs=stamp
   var volume=cfg.get_value("case","vol",75)
   AudioServer.set_bus_volume_db(0,linear_to_db(maxf(.00001,volume*.01)))
   AudioServer.set_bus_mute(0,volume==0)
 if not pick:return
 selected=Chapters.total()
 if recent>0:selected=recent
 else:
  for i in Chapters.ids():
   if progress[i]==0:
    selected=i
    break

func display_index():
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 busy=false
 screen.show()
 screen.queue_redraw()
 if not ambience.playing:ambience.play()

func primary_title():
 match progress[selected]:
  1:return "继续调查"
  2:return "回看章末"
  3:return "不存档试玩"
 return "从序章开始" if selected==1 else "进入"+Chapters.label(selected)

func next_text(id,readonly):
 var destination=Chapters.following(id)
 if destination==0:return "返回章节目录"
 var chapter=Chapters.label(destination)
 if readonly or progress[destination] in [2,3]:return "重访"+chapter+"  ·  不存档"
 return ("继续" if progress[destination]==1 else "进入")+chapter

func click(code):
 if busy or current!=null:return
 if code.begins_with("row"):
  var choice=int(code.trim_prefix("row"))
  if choice not in Chapters.ids():return
  selected=choice
  alert=""
  screen.queue_redraw()
  return
 match code:
  "quit":get_tree().quit()
  "primary":load_part(selected,"open")
  "revisit":
   if progress[selected]!=0:load_part(selected,"tour")
  "reset":
   if progress[selected] in [1,2]:load_part(selected,"new")
  "skip":
   if selected==1:load_part(1,"skip")
  "hooks":
   if selected==3 and can_rehearse:load_part(3,"hooks")

func _input(ev):
 if current!=null or busy:return
 if ev is InputEventMouseButton and ev.pressed and ev.button_index==MOUSE_BUTTON_LEFT:
  get_viewport().set_input_as_handled()
  click(screen.hit())
 if not ev is InputEventKey or not ev.pressed or ev.echo:return
 var k=ev.keycode
 get_viewport().set_input_as_handled()
 if k in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE,KEY_E]:click("primary")
 elif k in [KEY_UP,KEY_W,KEY_LEFT]:click("row"+str(1+posmod(selected-2,Chapters.total())))
 elif k in [KEY_DOWN,KEY_S,KEY_RIGHT]:click("row"+str(1+selected%Chapters.total()))
 elif k>=KEY_1 and k<=KEY_9 and k-KEY_0<=Chapters.total():click("row"+str(k-KEY_0))
 elif k==KEY_R:click("revisit")
 elif k==KEY_P:click("hooks")
 elif k==KEY_ESCAPE:click("quit")
 elif k==KEY_F11:
  var full=DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN,DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
  DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)

func transit(destination):
 if busy or current==null:return
 var readonly=current.protected_run
 busy=true
 current.process_mode=Node.PROCESS_MODE_DISABLED
 current.stop_audio()
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 current.queue_free()
 await get_tree().process_frame
 current=null
 scan()
 if destination==0:
  display_index()
  return
 # Never replace existing progress during a chapter transition.
 load_part(destination,"tour" if readonly or progress[destination] in [2,3] else "open")

func load_part(id,op):
 busy=true
 selected=id
 alert=""
 ambience.stop()
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 screen.show()
 screen.queue_redraw()
 await get_tree().process_frame
 await get_tree().process_frame
 var scene=load(Chapters.scene_path(id))
 if not scene or not scene.can_instantiate():
  alert="章节载入失败。请检查游戏文件是否完整。"
  display_index()
  return
 var node=scene.instantiate()
 if not node is Chapter or node.chapter_id!=id:
  if node:node.free()
  alert="章节载入失败。请检查游戏文件是否完整。"
  display_index()
  return
 current=node
 var readonly=op=="tour" or (op=="open" and progress[id]==3) or (op=="skip" and progress[id]!=0)
 node.configure(folder,readonly,testing)
 node.next_caption=next_text(id,node.protected_run)
 add_child(node)
 node.navigate.connect(transit)
 busy=false
 screen.hide()
 if op=="hooks":
  node.action("practice")
 elif node.protected_run:
  if id==1:
   node.practice=true
   var prefs=ConfigFile.new()
   if prefs.load(node.profile)==OK:
    for name_ in ["vol","sensitivity","overlay"]:node.set(name_,prefs.get_value("case",name_,node.get(name_)))
    node.set_volume()
   node.begin("practice" if op=="skip" else "start")
  else:node.begin_revisit()
 elif op=="skip":node.begin("chapter")
 elif op=="open" and node.saved:node.action("resume")
 else:node.action("start" if id==1 else "new")

func _notification(what):
 if what==NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree() and (current==null or busy):
  get_tree().quit()

func smoke():
 for i in 55:await get_tree().process_frame
 print("STARTUP VALCOUR ",get_viewport().get_visible_rect().size," chapter selector ",screen.buttons.size())
 ambience.stop()
 await get_tree().create_timer(.38).timeout
 get_tree().quit()
