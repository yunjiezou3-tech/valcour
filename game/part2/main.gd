extends "res://chapter.gd"

const C=preload("res://part2/case.gd")
var return_to="play"
var read_id=0
var page=0
var subpage=0
var phase=[3,2,0,1]
var cursor=0
var selected=-1
var measured=false
var mirrored=false
var shadow_time=-1.0
var catalog=false
var opened=false
var shortcut_open=false
var optional=false
var proof=false
var matched=false
var turn=3
var band=Vector2i(-4,3)
var motion=""
var seconds=0.0
var help_on=false
var drag=false
var anchor=Vector2.ZERO
var tab_origin=Vector2i.ZERO
var rain
var paper_id=-1
var whisper=-1.0
var feedback=""
var toast=""
var time_played=0.0
var idle=0.0
var flash=0.0
var pace=0.0
var step_distance=0.0
var freeze=0.0
var test_axis=Vector2.ZERO
var tour
var last_foot=0
var revisit=false
var thought_ids=[]
var thought_id=-1
var thought_time=0.0
const THOUGHT_DURATION=6.4
# Set only on entering a newly captured photograph. Normal journal browsing is silent.
var photo_source=-1

func _init():
 super(2,preload("res://part2/chapel.gd"),preload("res://part2/interface.gd"))

func is_read_only():
 return revisit

func _ready():
 build_scene()
 place_at(-12.419,6.459,Vector3(-14.26,2.0,-4.67))
 inherit_case()
 setup_audio()
 sound("wind",-16,.82,null,true)
 sound("storm",-19,.92,null,true)
 rain=sound("rain",-12,.969,Vector3(-6.303,2,-.101),true)
 rain.unit_size=5.64
 rain.max_distance=12.6
 sound("default_furnace_active",-28,.77,Vector3(-7.023,1.39,13.12),true)
 switch("title")

func switch(to):
 if to=="title" and mode!="title":
  return_to_collection()
  return
 mode=to
 if to not in ["play","journal","pause"]:thought_id=-1
 help_on=false
 drag=false
 if not tests:
  Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if mode=="play" else Input.MOUSE_MODE_VISIBLE
 post.set_shader_parameter("title",1.0 if to=="title" else 0.0)
 post.set_shader_parameter("veil",0.0 if to=="play" else (.091 if to=="title" else .72))
 hud.buttons.clear()
 hud.queue_redraw()

func reflect_on(id):
 if id in thought_ids:return false
 thought_id=id
 thought_time=0.0
 thought_ids.append(id)
 idle=0
 toast_time=0.0
 store_case()
 return true

func begin_revisit():
 if not saved and not protected_run:return
 revisit=true
 var prefs=ConfigFile.new()
 if prefs.load(profile)==OK:
  for k in ["vol","sensitivity","overlay"]:set(k,prefs.get_value("case",k,get(k)))
  set_volume()
 begin(false,true)

func notice(t,d=4.2):
 toast=t
 toast_time=d


const FLAGS=["thought_ids","phase","mirrored","measured","catalog","opened","shortcut_open","optional","matched","proof","complete","band","turn","time_played","overlay","vol","sensitivity"]
func inherit_case():
 inherited=inherit_evidence(1,0)!=null

func store_case():
 if protected_run or is_read_only():return
 var record=case_record(FLAGS)
 record.set_value("case","origin_complete",inherited)
 record.set_value("case","destination","西梯" if complete else "西库")
 write_case(record)

func place_at(x,z,aim):
 hall.player.position=Vector3(x,.012,z)
 hall.player.velocity=Vector3.ZERO
 var v=aim-hall.camera.global_position
 hall.player.rotation.y=atan2(-v.x,-v.z)
 hall.camera.rotation.x=atan2(v.y,Vector2(v.x,v.z).length())

func begin(resume=false,confirmed=false):
 thought_id=-1
 photo_source=-1
 if saved and not protected_run and not resume and not confirmed:
  switch("confirm")
  return
 if resume:
  var s=ConfigFile.new()
  if s.load(profile)!=OK:
   saved=false
   switch("title")
   return
  thought_ids=[]
  for k in FLAGS:set(k,s.get_value("case",k,get(k)))
  restore_photos(s)
  set_volume()
 hall.move_case(1.0 if catalog else 0.0)
 hall.release_case(1.0 if opened else 0.0)
 hall.shortcut(1.0 if shortcut_open else 0.0)
 if complete:
  place_at(-14.929,9.586,C.POS[10])
  switch("ending")
  return
 if proof:place_at(-8.72,4.429,C.POS[9])
 elif opened:place_at(-12.317,-1.713,C.POS[7])
 elif measured:place_at(-12.369,5.767,C.POS[6])
 elif catalog and panorama():place_at(-13.623,6.29,C.POS[4])
 elif catalog:place_at(-6.177,9.459,C.POS[1])
 else:place_at(-.44,9.518,Vector3(-8.724,1.501,9.41))
 switch("play" if resume else "intro")
 if resume:notice("已恢复调查。按 Tab 回看现场记录。")

func panorama():
 return photos.has(1) and photos.has(2) and photos.has(3)

func objective():
 if complete:return "自由复查   /   "+("东河运单已归档" if optional else "可继续寻找旁证")
 if motion!="":return "请听墙里的动静"
 if not catalog:return "进入西库，检查左侧长桌上的年册"
 if not panorama():
  return "从西库进入雨廊，拍摄三处窗位    %d / 3"%scans()
 if not photos.has(4):return "到图书馆北端，拍下圆窗前的厨房备餐簿"
 if not measured:return "在图书馆东墙找到铜折尺"
 if not opened:return "回到图书馆入口，降下送书梯"
 if not proof:return "走进书柜后的夹道，检查透光台"
 return "去西梯铁门，查看院董的寄存袋"

func scans():
 return int(photos.has(1))+int(photos.has(2))+int(photos.has(3))

func hint():
 if mode=="bind":return "先按年份分上下层。树枝接树根，弯曲的两岸要和水波相连。"
 if mode=="rule":return "先把外墙图左右翻转，让两排刻线相对。再从北端量到不透光的位置。"
 if mode=="light":return "先转正纸页上的三角，再移动纸张，让两个墨点和折痕各自重合。"
 if mode=="infer":return "先看厨房有没有做饭，再看六份收据是否来自六只不同的手。"
 if mode=="spine":return "封皮装反了。抓住铜圈，朝普通书脊相反的方向拉。"
 if complete and not optional:return "复查夹道。退件簿的封皮下还有一层。"
 var p=hall.player.position
 if p.x> -3.3 and p.z<7.69:return "沿礼拜堂中间的地毯背对大钟走。穿过门楼后，在衣钩前右转。"
 if p.x> -3.3:return "穿过门楼西侧的石拱门。门楣上有三道铜线。"
 if not catalog:return "西库的长桌上方有一幅七扇窗的图。对准桌上的四本年册按 E。"
 if not panorama():
  if p.x< -8.1 and p.z<8:return "背对大圆窗走出图书馆，在铁门前向左转。穿过西库，再左转去雨廊。"
  if p.z>=8:return "穿过年册桌对面通向雨中的拱门，找地上的铜环。"
  return "站在铜环附近，看向带铜牌的窗户，按 Q 再按空格。还缺"+("靠近入口的南段。" if not photos.has(1) else ("中段。" if not photos.has(2) else "走廊尽头的北段。"))
 if p.x> -8.08 and p.z<8:return "沿雨廊回到西库，右转穿过书柜让出的路。铁门前右转进入图书馆。"
 if not photos.has(4):
  if p.x> -9.82 and p.z<8:return "回到透光台旁，从墙上的开口走回图书馆，右转去大圆窗下。"
  if p.z>8:return "从移开的书柜旁穿过去，铁门前右转。走到图书馆尽头，登上三级台阶。"
  return "大圆窗下有一本摊开的册子。站在桌前，低头举起手机拍摄。"
 if not measured:return "面朝大圆窗，沿右侧窗户走。寻找两扇窗之间挂着草图的书柜。"
 if not opened:return "背对大圆窗走，靠近出口的左墙上装着一只黄铜绞盘。"
 if not proof:return "回到铜折尺的位置。走进新露出的通道，调查泛白光的桌子。"
 if complete:return "已完成调查，按 Esc 可返回标题或退出。"
 if p.x> -9.82 and p.z<8:return "沿夹道走到最南端，打开木门，右转回到西库。"
 return "离开图书馆后直走。告示挂在铁门上，铁门后是通往楼上的石梯。"

func pick_target():
 if not motion.is_empty():return -1
 var eye=hall.camera.global_position
 var dir=-hall.camera.global_basis.z
 var id=-1
 var score=-100.
 for i in C.POS.size():
  match i:
   0,11,12:
    if eye.z<7.98 or eye.x< -11.84 or i==11 and catalog:continue
   1,2,3:
    if eye.z>8.12 or eye.x< -7.85 or eye.x> -4.71:continue
   4,5,6,13,14:
    if i==6 and eye.z<5.41:continue
    if eye.x> -9.76 or eye.z>8.02 or i==5 and opened or i==13 and not opened:continue
   7,8:
    if not opened or eye.x> -8 or eye.x< -9.847 or eye.z>7.81:continue
   9:
    if shortcut_open or eye.x> -8 or eye.x< -9.687:continue
   10:
    if eye.x> -12.164 or eye.z<7.657:continue
  var v=C.POS[i]-eye
  var d=v.length()
  var photo=i in [1,2,3]
  if d>(3.16 if photo else (1.976 if i in [7,8,9] else 2.91)):continue
  var axis=dir.dot(v.normalized())
  var tolerance=.905 if photo else .78 if i in [0,4,7,8] else .844
  var val_=axis-d*.034
  if photo and eye.x< -6.744 and absf(v.z)<.928:tolerance=.695
  if axis>tolerance and val_>score:
   score=val_
   id=i
 return id

func interact_hint():
 if target<0:return ""
 if target in [1,2,3,4]:
  if phone:return ("[ 左键 ]  重拍   " if photos.has(target) else "[ 左键 ]  拍摄   ")+C.NAMES[target]
  return "[ E ]  "+C.NAMES[target]+("    已归档" if photos.has(target) else "      [ Q ]  取证")
 return "[ E ]   "+C.NAMES[target]
func _physics_process(dt):
 if mode!="play" or freeze>0 or capturing or motion!="":return
 var p=hall.player
 var move=test_axis
 if not tests:
  move=Vector2(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W)))
 move=move.normalized()
 var v=p.basis*Vector3(move.x,0,move.y)*(1.46 if phone else 2.14)
 p.velocity=p.velocity.move_toward(v,dt*14)
 p.velocity.y=-.45
 var prev=p.position
 p.move_and_slide()
 var d=p.position.distance_to(prev)
 pace+=d
 step_distance+=d
 hall.camera.position.y=lerpf(hall.camera.position.y,1.623+sin(pace*9.3)*.014*move.length(),minf(dt*13,1))
 if step_distance>.68:
  step_distance=0
  var wood=p.position.x< -8 and p.position.z<8 or p.position.z< -7.26
  var soft=absf(p.position.x)<.95 and absf(p.position.z)<5.86
  last_foot=last_foot% (2 if wood else 3) +1
  sound(("default_wood_footstep." if wood else "default_hard_footstep.")+str(last_foot),-19 if soft else -11,randf_range(.78,.96))


func _process(dt):
 hall.advance(dt)
 if mode not in ["title","ending","confirm","pause"] and not complete:time_played+=dt
 freeze=maxf(0,freeze-dt)
 if flash>0:
  flash=maxf(0,flash-dt*2.6)
  post.set_shader_parameter("blink",flash)
 if mode=="play" and not capturing:
  var p=hall.player.position
  if is_instance_valid(rain):
   rain.volume_db=lerpf(rain.volume_db,-6.0 if p.x> -8 and p.x< -4.6 and p.z<7.99 else -21.0,minf(1.0,dt*2.45))
  if shadow_time>=0:
   shadow_time+=dt
   hall.lamp_dip(shadow_time)
   if shadow_time>=5.27:shadow_time=-1.0
  target=pick_target()
  hall.focus=4.7 if target>=0 else 12.5
  toast_time-=dt
  if thought_id>=0 and not phone and toast_time<=0:
   thought_time+=dt
   if thought_time>=THOUGHT_DURATION:thought_id=-1
  idle+=dt
  if idle>84:
   idle=0
   notice("按 H 查看方向，也可以在相册里核对已经取得的线索。")
  if not motion.is_empty():mechanics(dt)
  if whisper>=0:
   var old=whisper
   whisper+=dt
   for j in 3:
    if old<.83+j*.71 and whisper>=.83+j*.71:sound("pipe"+str([1,2,0][j]),-16+j*1.6,.89,Vector3(-9.1,2.974,4.04-j*2.1))
   if old<4.37 and whisper>=4.37:
    sound("default_chest_close",-4,.52,Vector3(-8.61,1.45,7.645))
    notice("第三声之后，夹道尽头响起了撞门声。",4.6)
   if whisper>4.9:whisper=-1
 hud.queue_redraw()

func start_moving(key):
 motion=key
 seconds=0.0
 hall.player.velocity=Vector3.ZERO
 switch("play")
 match key:
  "index":
   sound("doors_steel_door_open",-6,.52,C.POS[11])
   notice("背后传来木轮碾过铁轨的声音。",2.1)
  "case":
   shadow_time=0.0
   sound("doors_fencegate_open",-4,.61,C.POS[6])
   sound("doors_steel_door_close",-4,.46,Vector3(-9.276,2.4,6.836))
   notice("空梯开始往下走。",1.5)
  "door":
   sound("doors_door_open",-5,.62,C.POS[9])
   notice("木门升了起来。",1.4)

func mechanics(dt):
 var t=seconds
 seconds+=dt
 match motion:
  "index":
   hall.move_case(seconds/2.25)
   if seconds>=2.25:
    sound("default_chest_close",-12,.71,Vector3(-11.776,1,12.141))
    catalog=true
    motion=""
    notice("书柜让开了。按 Tab 查看夹页上的索引。")
  "case":
   hall.release_case(seconds/4.275)
   if t<.68 and seconds>=.68:sound("default_metal_footstep.1",-4,.683,Vector3(-15.01,.318,4.44))
   if t<1.49 and seconds>=1.49:
    sound("doors_steel_door_open",-2,.57,C.POS[5])
    hall.plume.restart()
    hall.plume.emitting=true
   if t<2.82 and seconds>=2.82:
    sound("default_break_glass.2",-10,.54,Vector3(-12.688,.304,4.47))
    sound("default_place_node_metal.1",-6,.46,Vector3(-12.611,.155,4.39))
   if seconds>=4.275:
    opened=true
    motion=""
    sound("toll",-23,.683,C.POS[5])
    notice("铁轨安静了。回去看看那把折尺。")
  "door":
   hall.shortcut(seconds/1.49)
   if seconds>=1.49:
    shortcut_open=true
    motion=""
    notice("侧门通往西库。右转便是西梯。")
 if motion=="":store_case()

func photograph():
 if freeze>0:return
 var ix=target
 if ix not in [1,2,3,4]:
  notice("靠近窗前铜环或厨房备餐簿，等镜头里出现拍摄提示。",3)
  return
 freeze=.29
 var tex=await capture_photo(ix)
 var first=not photos.has(ix)
 photo_source=ix if first else -1
 thought_id=-1
 photos[ix]=tex
 store_case()
 sound("shutter",-6)
 flash=.393
 idle=0
 set_phone(false)
 page=2 if ix<4 else 3
 subpage=ix
 return_to="play"
 switch("journal")
 if first and ix==4:sound("default_dig_metal",-12,.63,Vector3(-13.41,1.376,4.05))

func document(num):
 paper_id=num
 switch("document")

func examine():
 if target<0:
  notice("靠近后，把视线对准物件。按 H 获取方向。",2.8)
  return
 read_id=target
 idle=0
 set_phone(false)
 feedback=""
 match read_id:
  0:
   if catalog:document(1)
   else:switch("read")
  1,2,3,4:
   switch("read")
  5:
   if measured:document(4)
   elif not panorama():switch("read")
   else:
    cursor=0
    switch("rule")
  6:
   if opened:notice("空梯已经触底。检修架移开了。")
   elif measured:start_moving("case")
   else:switch("read")
  7:
   if proof:document(5)
   elif not photos.has(4):switch("read")
   elif matched:switch("infer")
   else:switch("light")
  8:
   if optional:document(6)
   else:switch("spine")
  9:
   if opened and hall.player.position.z<7.8:start_moving("door")
   else:switch("read")
  10:
   if proof:
    complete=true
    store_case()
    sound("doors_fencegate_open",-8,.658,C.POS[10])
    switch("ending")
   else:switch("read")
  _:switch("read")

func swap(i):
 cursor=i
 feedback=""
 sound("default_chest_close",-16,1.218)
 if selected==-1:selected=i
 else:
  var b=phase[i]
  phase[i]=phase[selected]
  phase[selected]=b
  selected=-1

func check_bind():
 if phase==[0,1,2,3]:
  selected=-1
  start_moving("index")
 else:
  selected=-1
  feedback="上层有新年册。把旧年放在上面。" if phase[0]>=2 or phase[1]>=2 else "看图案的接缝。树在左，河在右。"
  sound("default_chest_close",-12,.81)

func check_rule():
 if not mirrored:
  feedback="两头的刻线对不上。先把外墙图翻到和室内相同的朝向。"
  sound("default_metal_footstep.1",-16,.81)
  return
 if cursor==2:
  measured=true
  sound("default_dug_metal.1",-7,.81)
  store_case()
  document(4)
 else:
  feedback="尺尖抵住了实墙。先找北端，再看内侧的窗距。"
  sound("default_metal_footstep.1",-16,.81)

func shift_by(v):
 band=(band+v).clamp(Vector2i(-8,-6),Vector2i(8,6))
 feedback=""

func check_light():
 if turn!=0 or band!=Vector2i.ZERO:
  feedback="把尖角转到上方。" if turn!=0 else "仍有重影。对准墨点和左边的折痕。"
  sound("default_dig_metal",-16,.74)
  return
 matched=true
 store_case()
 sound("default_chest_open",-15,1.13)
 feedback=""
 switch("infer")

func conclude(i):
 if i==1:
  proof=true
  whisper=0.
  store_case()
  sound("default_chest_close",-9,.74)
  document(5)
 else:feedback="没有饭吃，证明不了她们已经遇害。" if i==0 else "同一枚指印，连折痕和墨点也完全一致。"

func draw_lining(i):
 if i==0:
  optional=true
  store_case()
  sound("default_chest_open",-9,.67)
  document(6)
 else:
  feedback="纸边绷紧了。试着从另一头拉。"
  sound("default_chest_close",-17,1.366)

func album():
 if mode=="journal":
  close_page()
  return
 if mode not in ["play","bind","light","infer","rule","spine"] or motion!="":return
 return_to=mode
 page=C.QUESTION_TAB if mode=="play" and thought_id>=0 else 0
 subpage=1
 switch("journal")

func close_page(advance=false):
 var b=mode
 feedback=""
 if b=="read" and read_id==0 and not catalog and advance:
  cursor=0
  selected=-1
  switch("bind")
  return
 if b=="journal":
  switch(return_to)
  var source=photo_source
  photo_source=-1
  if source==4:reflect_on(1)
  elif return_to=="play" and thought_id<0:notice(objective(),3.4)
  return
 if b=="intro":
  notice("穿过眼前的拱门。按 Tab 查看人物和前情。",6.0)
  store_case()
 if b=="read" and read_id==12:reflect_on(0)
 if b=="document" and paper_id==5:
  if not reflect_on(2) and not optional:notice("离开前，可以沿夹道翻一翻退回来的书。",5.6)
 if b=="document" and paper_id==6:reflect_on(3)
 if b in ["pause","bind","light","rule"]:store_case()
 switch("play")
 freeze=.091

func action(k):
 if not k or leaving:return
 match k:
  "new":begin()
  "resume":begin(true)
  "revisit":begin_revisit()
  "yes":begin(false,true)
  "cancel":switch("title")
  "hub":return_to_collection()
  "advance":advance_chapter()
  "quit":leave()
  "restart":leave(true)
  "back":close_page(true)
  "out":close_page()
  "screen":fullscreen()
  "guide":overlay=not overlay
  "quality":hall.set_quality(not hall.quality)
  "volume":
   vol=(vol+25)%125
   set_volume()
  "sensitivity":sensitivity=sensitivity%5+1
  "help":
   if mode=="pause":close_page()
   if mode=="play":notice(hint(),8)
   else:help_on=not help_on
  "tab":album()
  "check":check_bind()
  "mark":check_rule()
  "reverse":
   mirrored=not mirrored
   feedback=""
   sound("doors_fencegate_open",-16,1.28)
  "rotate":
   turn=posmod(turn+1,4)
   feedback=""
   sound("default_dug_metal.1",-20,1.46)
  "pair":check_light()
  "review":
   place_at(-14.314,9.617,Vector3(-13.518,1.38,6))
   switch("play")
   notice("可以自由复查。本次重访不存档。" if revisit else "可以自由复查。补充的旁证也会存档。",4.3)
  _:
   var i=int(k.right(1))
   match k.left(3):
    "doc":
     page=i
     subpage=1
    "pic":subpage=i
    "bin":swap(i)
    "win":
     cursor=i
     feedback=""
    "mov":shift_by([Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN,Vector2i.RIGHT][i])
    "ans":conclude(i)
    "lin":draw_lining(i)

func _input(ev):
 if leaving:return
 if not is_node_ready() or capturing or leaving:return
 if tests and not ev.get_meta("walkthrough",false):return
 if ev is InputEventMouseMotion:
  if mode=="play" and (tests or Input.mouse_mode==Input.MOUSE_MODE_CAPTURED):
   var f=(.00068+sensitivity*.00049)*(.664 if phone else 1.0)
   hall.player.rotate_y(-ev.screen_relative.x*f)
   hall.camera.rotation.x=clampf(hall.camera.rotation.x-ev.screen_relative.y*f,-1.393,1.358)
   target=pick_target()
  if mode=="light" and drag:
   band=tab_origin
   shift_by(Vector2i(((hud.pointer()-anchor)/13.).round()))
  return
 if ev is InputEventMouseButton:
  if not ev.pressed:
   drag=false
   return
  if mode=="play":
   if motion!="":return
   if ev.button_index==MOUSE_BUTTON_RIGHT:set_phone(not phone)
   if ev.button_index==MOUSE_BUTTON_LEFT:
    if phone:photograph()
    elif target>=0:examine()
  elif ev.button_index==MOUSE_BUTTON_LEFT:
   if mode=="light" and Rect2(194,238,644,421).has_point(hud.pointer()):
    drag=true
    anchor=hud.pointer()
    tab_origin=band
   else:action(hud.hit())
  elif mode=="light" and ev.button_index==MOUSE_BUTTON_RIGHT:action("rotate")
  return
 if ev is not InputEventKey or not ev.pressed or ev.echo:return
 var k=ev.keycode
 var enter=k in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE,KEY_E]
 var num=k-KEY_0 if k>=KEY_0 and k<=KEY_9 else k-KEY_KP_0 if k>=KEY_KP_0 and k<=KEY_KP_9 else -1
 var x=int(k in [KEY_RIGHT,KEY_D])-int(k in [KEY_LEFT,KEY_A])
 var y=int(k in [KEY_DOWN,KEY_S])-int(k in [KEY_UP,KEY_W])
 if k==KEY_F11:
  fullscreen()
  return
 if mode=="title":
  if enter:action("resume" if saved else "new")
  elif k==KEY_ESCAPE:leave()
  elif k==KEY_R and saved:action("revisit")
  elif num==2:action("new")
  return
 if mode=="confirm":
  if k==KEY_ESCAPE:action("cancel")
  elif enter:action("yes")
  return
 if mode=="ending":
  if k==KEY_R:action("review")
  elif k==KEY_ESCAPE:action("hub")
  elif enter:action("advance")
  return
 if k==KEY_ESCAPE:
  if mode=="play":switch("pause")
  else:close_page()
  return
 if k==KEY_TAB:
  album()
  return
 if k==KEY_H:action("help")
 match mode:
  "play":
   if not motion.is_empty():return
   if k==KEY_Q:set_phone(not phone)
   if k==KEY_E:examine()
   if k==KEY_SPACE:
    if phone:photograph()
    else:examine()
   if k==KEY_F:
    hall.lamp=not hall.lamp
    hall.spectral(phone)
    notice("手电已开启" if hall.lamp else "手电已关闭",1.6)
   if k==KEY_G:action("guide")
  "read","intro","pause","document":
   if enter:close_page(true)
   elif mode=="read" and k==KEY_Q:
    close_page()
    set_phone(true)
  "journal":
   if enter or k==KEY_Q:close_page()
   elif x!=0:page=posmod(page+x,C.QUESTION_TAB+1)
   elif num>=1 and num<=C.QUESTION_TAB+1:page=num-1
   elif y!=0 and page in [2,7]:subpage=1+posmod(subpage-1+y,3 if page==2 else 4)
  "bind":
   if num>=1 and num<=4:swap(num-1)
   elif x or y:cursor=posmod(cursor+x+y*2,4)
   elif k==KEY_SPACE:swap(cursor)
   elif enter:check_bind()
  "rule":
   if k==KEY_R:action("reverse")
   elif x!=0:
    cursor=posmod(cursor+x,7)
    feedback=""
   elif num>=1 and num<=7:cursor=num-1
   elif enter:check_rule()
  "light":
   if x or y:shift_by(Vector2i(x,y))
   elif k==KEY_R:action("rotate")
   elif enter:check_light()
  "infer":
   if num>=1 and num<=3:conclude(num-1)
  "spine":
   if x:draw_lining(0 if x<0 else 1)
func fullscreen():
 var full=DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN,DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
 DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)

func _notification(what):
 if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():leave()
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode=="play" and not tests and is_node_ready() and not capturing:switch("pause")

func leave(restart=false):
 if leaving:return
 if mode not in ["intro","title","confirm"] and profile!="" and not tests:store_case()
 leaving=true
 set_process(false)
 set_physics_process(false)
 stop_audio()
 await get_tree().create_timer(.32).timeout
 if restart:navigate.emit(0)
 else:get_tree().quit()
