extends "res://chapter.gd"

const C=preload("res://part1/case.gd")
var return_to="play"
var read_id=0
var page=4
var letter_read=false
var registered=false
var gate=false
var matched=false
var released=false
var opened=false
var selections=[]
var rolling=-1.0
var revisiting=false
var practice=false
var thought_ids=[]
var thought_id=-1
var thought_time=0.0
var fresh_photo=-1
var links_done=0
var link_selection=[]
var link_from_pipe=false
const THOUGHT_DURATION=6.4
var phase=[5,5,3]
var slot=0
const SHIFT=[2,-3,2]
const MELODY=[1,2,0]
var tune=[]
var beat=-1
var replay=-1.0
var pulse=0.0
var reply=-1.0
var confirm_start=""
var gate_motion=0.0
var wall_motion=0.0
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

func _init():
 super(1,preload("res://part1/chapel.gd"),preload("res://part1/interface.gd"))

func is_read_only():
 return revisiting or practice

func _ready():
 build_scene()
 hall.camera.rotation.x=.036
 setup_audio()
 sound("wind",-16,.82,null,true)
 sound("storm",-19,.92,null,true)
 sound("default_furnace_active",-27,.93,Vector3(-3.18,1.2,-4.24),true)
 switch("title")

func switch(to):
 if to=="title" and mode!="title":
  return_to_collection()
  return
 mode=to
 if to in ["read","photo","lock","links","compare","reveal","ring","account"]:thought_id=-1
 if not tests:
  Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if mode=="play" else Input.MOUSE_MODE_VISIBLE
 post.set_shader_parameter("title",1.0 if to=="title" else 0.0)
 post.set_shader_parameter("veil",0.0 if to=="play" else (.091 if to=="title" else .72))
 hud.buttons.clear()
 hud.queue_redraw()

func reflect_on(i):
 if i in thought_ids or revisiting:return
 thought_ids.append(i)
 thought_id=i
 thought_time=0.0
 toast_time=0.0
 store_case()

func notice(t,d=4.2):
 toast=t
 toast_time=d


const FLAGS=["thought_ids","links_done","letter_read","registered","gate","matched","released","opened","complete","phase","time_played","sensitivity","vol","overlay"]

func store_case():
 if protected_run or is_read_only():return
 var record=case_record(FLAGS)
 record.set_value("case","destination","西库" if complete else "")
 write_case(record)

func begin(which):
 if saved and not protected_run and which not in ["resume","practice"] and not tests and confirm_start!=which:
  confirm_start=which
  switch("confirm")
  return
 if which=="resume":
  var save=ConfigFile.new()
  if save.load(profile)!=OK:
   saved=false
   switch("title")
   return
  thought_ids=[]
  links_done=0
  thought_id=-1
  for field in FLAGS:set(field,save.get_value("case",field,get(field)))
  restore_photos(save)
  set_volume()
 elif which in ["chapter","practice"]:
  practice=protected_run or which=="practice"
  if practice:
   var prefs=ConfigFile.new()
   if prefs.load(profile)==OK:
    for k in ["vol","sensitivity","overlay"]:set(k,prefs.get_value("case",k,get(k)))
    set_volume()
  registered=true
  letter_read=true
  gate=true
 hall.doors(1.0 if gate else 0.0)
 hall.release_weight(1.0 if opened else 0.0)
 hall.dispense(1.0 if complete else 0.0)
 hall.player.position=Vector3(.165,.008,5.49) if gate else Vector3(.335,.008,14.066)
 hall.camera.rotation.x=.028
 if complete:
  switch("ending")
 elif which=="start":switch("intro")
 elif which in ["practice","chapter"]:
  switch("brief")
  store_case()
 else:
  switch("play")
  notice("南门旁的木架上有一份总管的笔录。按 Tab 查看当前任务。" if gate else "按 H 可查阅提示。")
  store_case()

func objective():
 if revisiting:return "第一章  /  自由复查"
 if gate_motion>0:return "门闩已松开"
 if wall_motion>0:return "北墙传来齿轮声"
 if complete:return "第一章  /  调查完成"
 if not letter_read:return "序章  /  找到左侧柜台上的信"
 if not registered:return "序章  /  在铜盘上举起手机，复拍门楼"
 if not gate:return "序章  /  检查右侧门环下的暗闩"
 if photos.has(3) and links_done<2:return "北钟室  /  到三音传讯器旁核对案情"
 if photos.has(3):return "试一试铜钟右下方的三音传讯器"
 if opened:return "进入北钟室，拍下钟舌下的便笺"
 if released:return "寻找落地钟右侧的红色拉柄"
 if matched:return "检查北墙纪念碑，接通铜槽"
 if photos.size()==3:return "回到礼拜堂南端，在案卷架上核对证词"
 return "拍摄账册、落地钟和断绳    %d / 3"%photos.size()

func hint():
 if revisiting:return "本章已经完成。按 Esc 可以回到标题画面或退出游戏。"
 if not letter_read:return "面朝花窗下的木门，左手有几支蜡烛。靠近柜台，低头看信，按 E。"
 if not registered:return "站在地面铜盘中央，按 Q。移动鼠标，让三颗铜钉落入白圈，再按空格。"
 if not gate:return "收起手机，走到木门前，瞄准右侧的铜环按 E。"
 if photos.has(3) and links_done<2:return "看向钟舌右侧的铜管，按 E。也可以按 Tab，点「还原案情」。"
 if photos.has(3):return "看钟舌右边的三根铜管。按 E 试听，等示范结束再弹一遍。"
 if opened:return "穿过纪念碑后的门洞，举起手机，拍下拴在大钟下方的纸条。"
 if released:return "背对玫瑰窗，沿左墙找落地钟。对准钟摆旁的红色拉柄按 E。"
 if matched:return "玫瑰窗下有块石碑。先把外环的入口转到最上方，再把每一层的铜槽接起来。"
 if photos.size()==3:return "背对玫瑰窗，看南门右侧的矮架。核对谁在八点四十之后又见过伊莉丝。"
 if not photos.has(0):return "进礼拜堂后，左手边的书桌上摊着账册。用手机对准账页。"
 if not photos.has(1):return "面朝玫瑰窗，沿右墙找落地钟。靠近钟摆，按 Q，再按空格。"
 return "玫瑰窗左边的祭台上有一排蜡烛。把手机镜头对准中间的绳圈。"

func interact_hint():
 if target<0:return ""
 if target==8 and registered:return "[ E ]    拨开暗闩"
 if target==11:return "[ E ]    拉起配重"
 if target==10 and photos.has(3) and links_done<2:return "[ E ]    核对案情  /  三音传讯器"
 if target==10 and photos.has(3):return "[ E ]    试奏三音传讯器"
 if target==6 and photos.size()>=3 and not matched:return "[ E ]    查阅笔录并对照证词"
 if target==5 and matched and not released:return "[ E ]    调整铜环"
 if target<4:
  if phone:return ("[ 左键 ]    重拍  ·  " if photos.has(target) else "[ 左键 ]    拍摄  ·  ")+C.NAMES[target]
  return "[ E ]  "+C.NAMES[target]+("     [ Q ]  取证" if not photos.has(target) else "    已取证")
 return "[ E ]    "+C.NAMES[target]

func aligning():
 return letter_read and phone and not registered and hall.player.position.z>7.0

func reference(i):
 # Project the historical survey position onto the current view, in HUD coordinates.
 var point=Basis(Vector3.RIGHT,-.104)*(C.STUDS[i]-Vector3(0,1.624,11.38))
 var dim=get_viewport().get_visible_rect().size
 var factor=dim.y/(2*tan(deg_to_rad(26.0))*minf(dim.x/1440.0,dim.y/900.0))
 return Vector2(720,450)+Vector2(point.x,-point.y)*factor/(-point.z)

func mark_point(i):
 var cam=hall.camera
 if cam.is_position_behind(C.STUDS[i]):return Vector2(-500,-500)
 var dim=get_viewport().get_visible_rect().size
 var p=cam.unproject_position(C.STUDS[i])
 return (p-dim*.5)/minf(dim.x/1440.0,dim.y/900.0)+Vector2(720,450)

func aligned(i):
 return mark_point(i).distance_to(reference(i))<49.0

func perfect():
 return aligned(0) and aligned(1) and aligned(2) and abs(hall.camera.fov-52.0)<1.1

func advice():
 var p=hall.player.position
 if perfect():return "三点重合    /    左键或空格拍摄"
 if -hall.camera.global_basis.z.z>-.54:return "转身，面向花窗下的双扇门"
 if p.z>11.83:return "向门走近一点，站在地面铜盘上"
 if p.z<10.99:return "向后退一点，回到铜盘上"
 if abs(p.x)>.31:return "稍向左移" if p.x>0 else "稍向右移"
 var d=Vector2.ZERO
 for i in 3:d+=mark_point(i)-reference(i)
 if abs(d.x)>abs(d.y) and abs(d.x)>34:return "镜头向右转" if d.x>0 else "镜头向左转"
 if abs(d.y)>27:return "镜头向下微调" if d.y>0 else "镜头向上微调"
 return "微调站位，让铜钉落入三个圆圈"

func pick_target():
 if aligning() or wall_motion>0 or gate_motion>0:return -1
 var eye=hall.camera.global_position
 var forward=-hall.camera.global_basis.z
 var best=-1
 var score=-10.0
 for i in C.POS.size():
  if i in [4,8,9]:
   if eye.z<7.29 or (i==8 and gate):continue
  elif not gate or eye.z>7.0:continue
  if i in [3,10] and (not opened or eye.z> -7.02):continue
  if i==5 and opened:continue
  if i==11 and (not released or opened):continue
  if i==10 and phone:continue
  if i==1 and released and not opened and not phone:continue
  if i==10 and not photos.has(3):continue
  var pos=C.LENS[i] if phone and i<4 else C.POS[i]
  var diff=pos-eye
  var dist=diff.length()
  if dist>C.RANGE[i]:continue
  var dot=forward.dot(diff.normalized())
  var angle=atan2(C.WIDTH[i],dist)+(.092 if phone else .165)
  var value=dot-.015*dist
  if i==3 and photos.has(3) and not phone:value-=.09
  if dot>cos(angle) and value>score:
   score=value
   best=i
 return best

func change_room(dt):
 if gate_motion>0:
  gate_motion=maxf(0,gate_motion-dt)
  hall.doors(smoothstep(0,1,1.0-gate_motion/1.8))
  if gate_motion<=0:
   gate=true
   store_case()
   notice("第一章     /     哑钟         ·         先调查礼拜堂里的三处遗物。",5.8)
 if wall_motion>0:
  wall_motion=maxf(0,wall_motion-dt)
  hall.release_weight(1.0-wall_motion/3.1)
  if wall_motion<=0:
   opened=true
   store_case()
   sound("default_chest_close",-4,.52,Vector3(0,.2,-7.1))
   notice("身后的石板落了地。冷风从北边吹来。",4.5)

func _physics_process(dt):
 if mode!="play" or freeze>0 or capturing:return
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
  var wood=p.position.z< -7.26
  var soft=absf(p.position.x)<.95 and absf(p.position.z)<5.86
  last_foot=last_foot% (2 if wood else 3) +1
  sound(("default_wood_footstep." if wood else "default_hard_footstep.")+str(last_foot),-19 if soft else -11,randf_range(.78,.96))

func _process(dt):
 hall.advance(dt)
 if flash>0:
  flash=maxf(flash-3.15*dt,0)
  post.set_shader_parameter("blink",flash)
 if freeze>0:freeze=maxf(0,freeze-dt)
 if mode not in ["pause","title","ending"]:time_played+=dt
 if mode=="play" and not capturing:
  idle+=dt
  if idle>72:
   idle=0
   notice("按 H 查看调查提示。",3.0)
  toast_time-=dt
  if thought_id>=0 and not phone and toast_time<=0:
   thought_time+=dt
   if thought_time>=THOUGHT_DURATION:thought_id=-1
  target=pick_target()
  hall.focus=3.24 if target!=-1 else 11.55
  change_room(dt)
 hud.queue_redraw()


 if rolling>=0 and mode=="lock":
  rolling+=dt
  if rolling>1.32:
   rolling=-1.0
   released=true
   store_case()
   switch("click")
 if mode=="ring":
  pulse=maxf(pulse-dt,0.0)
  if replay>=0:
   var old=replay
   replay+=dt
   for j in 3:
    var at=.37+j*.88
    if old<at and replay>=at:play_note(MELODY[j])
   if replay>2.84:replay=-1.0
  if reply>=0:
   var before=reply
   reply+=dt
   if before<1.45 and reply>=1.45:
    sound("pipe0",-4,.72,Vector3(0,4.26,-7.85))
    beat=0
    pulse=.78
    feedback="楼上传来第四声。"
   if before<2.74 and reply>=2.74:
    sound("default_dug_metal.1",-15,.67,Vector3(.75,.79,-9.17))
   hall.dispense((reply-2.74)/.62)
   if reply>3.85:
    reply=-1.0
    complete=true
    sound("default_chest_close",-9,.68)
    switch("ending")
    store_case()

func photograph():
 if freeze>0:return
 var ix=target
 if aligning():
  if not perfect():
   notice(advice(),1.8)
   return
  registered=true
  flash=.32
  sound("shutter",-5)
  set_phone(false)
  store_case()
  switch("reveal")
  return
 if ix<0 or ix>3:
  notice("请靠近遗物，等取景框里出现拍摄提示。",2.75)
  return
 freeze=.29
 var tex=await capture_photo(ix)
 var fresh=not photos.has(ix)
 fresh_photo=ix if fresh else -1
 photos[ix]=tex
 store_case()
 sound("shutter",-4)
 if fresh and ix==2:sound("default_dig_metal",-18,.57,Vector3(0,2,-6.8))
 flash=.43
 idle=0
 page=ix
 return_to="play"
 switch("photo")

func examine():
 if target<0:
  notice("靠近物件，望向它。按 H 获取调查提示。",2.35)
  return
 idle=0
 feedback=""
 read_id=target
 set_phone(false)
 match read_id:
  4:
   letter_read=true
   store_case()
   switch("read")
  8:
   if not registered:switch("read")
   else:
    gate_motion=1.8
    sound("doors_steel_door_open",-5,.67,Vector3(0,1,7.21))
    sound("doors_door_open",-6,.48,Vector3(0,1.14,7.18))
  5:
   if released:notice("铜槽已经接通。去东墙找落地钟。")
   elif matched:switch("lock")
   else:switch("read")
  11:
   if released and not opened and wall_motion<=0:
    wall_motion=3.1
    sound("doors_steel_door_open",-4,.55,Vector3(3,1,0))
    sound("toll",-18,.52,Vector3(0,.6,-7.0))
    sound("doors_door_open",-3,.31,Vector3(0,.3,-6.9))
    notice("钢索绷紧了。",1.5)
  10:
   if not photos.has(3):switch("read")
   elif links_done<2:open_links(true)
   else:start_signal()
  _:switch("read")

func journal():
 if mode in ["photo","journal"]:
  close()
  return
 if mode not in ["play","compare","lock","ring","links","account"] or reply>=0:return
 return_to=mode
 page=4 if photos.is_empty() else photos.keys().back()
 if mode in ["links","account","compare"]:page=5
 elif mode=="play" and thought_id>=0:page=6
 switch("journal")

func close():
 var last=mode
 switch(return_to if last in ["photo","journal"] else "play")
 if last in ["lock","pause"]:store_case()
 if last=="intro":
  sound("doors_door_close",-9,.73,Vector3(0,1,14.91))
  notice("先读左侧柜台上的信。移动鼠标，低头看柜台。",6)
  store_case()
 if last=="photo":
  set_phone(false)
  if fresh_photo==0:reflect_on(0)
  elif fresh_photo==3:reflect_on(2)
  elif photos.size()==3 and not matched:notice("三张照片已归档。去南门旁的案卷架核对笔录。",4.7)
  fresh_photo=-1
 if last=="finding":reflect_on(1)
 if last=="read" and read_id==9:reflect_on(3)
 if last=="brief":notice("按 Tab 可查阅总管笔录和来信。",3.6)
 if last in ["account","links"]:link_from_pipe=false
 if last=="reveal":notice("靠近右侧门环，按 E 拨开门闩。",5.2)
 if last=="read" and read_id==4 and not registered:notice("找地上的铜盘。面向内门，按 Q 复拍。",5.2)
 if last=="ring":replay=-1.0
 freeze=.115

func ready_to_compare():
 return mode=="read" and read_id==6 and not matched and photos.size()>=3

func compare(i):
 if i in selections:selections.erase(i)
 else:
  if selections.size()==2:selections=[]
  selections.append(i)
 feedback=""
 sound("default_dug_metal.1",-18,.85)
 if selections.size()<2:return
 if 0 in selections and 2 in selections:
  matched=true
  store_case()
  switch("finding")
  sound("default_chest_close",-9,.77)
 else:
  feedback="这两件事可以同时发生。再看看谁提到了伊莉丝的行踪。"

func start_signal():
 link_from_pipe=false
 thought_id=-1
 switch("ring")
 listen()

func open_links(from_pipe):
 if not photos.has(3):return
 set_phone(false)
 link_from_pipe=from_pipe
 link_selection.clear()
 feedback=""
 switch("links" if links_done<2 else "account")

func pair_proofs(i):
 if mode!="links" or links_done>=2:return
 feedback=""
 if i in link_selection:
  link_selection.erase(i)
  return
 if link_selection.size()==2:link_selection.clear()
 link_selection.append(i)
 sound("default_dug_metal.1",-18,1.09)
 if link_selection.size()<2:return
 var pair=C.PAIRS[links_done]
 if pair[0] not in link_selection or pair[1] not in link_selection:
  feedback=C.LINK_ERRORS[links_done]
  return
 links_done+=1
 link_selection.clear()
 store_case()
 if links_done==2:
  switch("account")
  sound("default_chest_close",-12,.85)
 else:sound("default_chest_close",-19,1.2)

func connected():
 var inlet=0
 for i in 3:
  if phase[i]!=inlet:return i
  inlet=posmod(inlet+SHIFT[i],8)
 return 3

func turn_ring(i,step):
 slot=i
 phase[i]=posmod(phase[i]+step,8)
 sound("default_dug_metal.1",-12,1.13+slot*.134)
 feedback=""

func try_lock():
 if connected()<3:
  feedback="铜珠停在"+["外环的入口。","外环和中环之间。","中环和内环之间。"][connected()]
  sound("default_dig_metal",-9,.81)
  return
 rolling=0.0
 idle=0
 feedback=""
 sound("doors_steel_door_open",-8,.86,Vector3(0,1,-6.7))

func listen():
 if reply>=0:return
 tune=[]
 replay=0.0
 feedback=""
 beat=-1
 pulse=0.0

func play_note(value):
 sound("pipe"+str(value),-7,1.0,Vector3(.75,1.16,-9.17))
 beat=value
 pulse=.51

func knock(value):
 if replay>=0 or reply>=0:return
 if tune.size()==3:tune=[]
 feedback=""
 tune.append(value)
 play_note(value)
 if tune.size()==3:
  if tune==MELODY:
   reply=0.0
   feedback="三声已送出。"
  else:feedback="音序不同。可重听示范，或再弹一遍。"

func fullscreen():
 var full=DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN,DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
 DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)

func action(key):
 if key=="" or reply>=0:return
 match key:
  "start","chapter","resume","practice":begin(key)
  "compare":
   selections=[]
   feedback=""
   switch("compare")
  "build":open_links(false)
  "transmit":start_signal()
  "forward":
   if link_from_pipe:start_signal()
   else:close()
  "cancel":
   confirm_start=""
   switch("title")
  "yes":begin(confirm_start)
  "hub":return_to_collection()
  "advance":advance_chapter()
  "quit":leave()
  "restart":leave(true)
  "quality":hall.set_quality(not hall.quality)
  "volume":
   vol=(vol+25)%125
   set_volume()
  "sensitivity":sensitivity=sensitivity%5+1
  "screen":fullscreen()
  "help":
   if mode=="pause":close()
   notice(hint(),8)
  "back":close()
  "album":journal()
  "enter":try_lock()
  "listen":listen()
  "guide":overlay=not overlay
  "review":
   revisiting=true
   complete=false
   hall.player.position=Vector3(.047,.006,-7.808)
   hall.player.rotation.y=PI
   hall.camera.rotation.x=0
   hall.wall(1.0)
   hall.doors(1.0)
   switch("play")
   notice("可以自由复查现场。本次重访不存档。" if practice else "可以自由复查现场。章节完成记录已保留。")
  _:
   var i=int(key.right(1))
   match key.left(3):
    "tab":page=i
    "src":compare(i)
    "doc":pair_proofs(i)
    "inc":turn_ring(i,1)
    "dec":turn_ring(i,-1)
    "pip":knock(i)

func _input(ev):
 if leaving:return
 if not is_node_ready() or capturing or leaving or reply>=0 or rolling>=0:return
 if tests and not ev.get_meta("walkthrough",false):return
 if ev is InputEventMouseMotion:
  if mode=="play" and (tests or Input.mouse_mode==Input.MOUSE_MODE_CAPTURED):
   var factor=(.00068+sensitivity*.00049)*(.67 if phone else 1.0)
   hall.player.rotate_y(-ev.screen_relative.x*factor)
   hall.camera.rotation.x=clampf(hall.camera.rotation.x-ev.screen_relative.y*factor,-1.41,1.363)
   target=pick_target()
  return
 if ev is InputEventMouseButton and ev.pressed:
  if mode=="play":
   if ev.button_index==MOUSE_BUTTON_RIGHT:set_phone(not phone)
   if ev.button_index==MOUSE_BUTTON_LEFT:
    if phone:photograph()
    elif target>=0:examine()
  elif mode=="lock" and ev.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
   turn_ring(slot,1 if ev.button_index==MOUSE_BUTTON_WHEEL_UP else -1)
  elif ev.button_index==MOUSE_BUTTON_LEFT:action(hud.hit())
  return
 if ev is not InputEventKey or not ev.pressed or ev.echo:return
 var k=ev.keycode
 if k==KEY_F11:
  fullscreen()
  return
 var enter=k in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE,KEY_E]
 if mode=="title":
  if enter:action("resume" if saved else "start")
  elif k==KEY_1:action("chapter")
  elif k==KEY_R and saved:action("practice")
  elif k==KEY_ESCAPE:leave()
  return
 if mode=="confirm":
  if k==KEY_ESCAPE:action("cancel")
  if enter:action("yes")
  return
 if mode=="ending":
  if k==KEY_R:action("review")
  elif k==KEY_ESCAPE:action("hub")
  elif enter:action("advance")
  return
 if k==KEY_TAB:
  journal()
  return
 if k==KEY_ESCAPE:
  if mode=="play":switch("pause")
  else:close()
  return
 var num=-1
 if k>=KEY_0 and k<=KEY_9:num=k-KEY_0
 if k>=KEY_KP_0 and k<=KEY_KP_9:num=k-KEY_KP_0
 match mode:
  "play":
   if k==KEY_Q:set_phone(not phone)
   if k==KEY_E:examine()
   if k==KEY_SPACE:
    if phone:photograph()
    else:examine()
   if k==KEY_F:
    hall.lamp=not hall.lamp
    hall.spectral(phone)
    notice("手电已开启" if hall.lamp else "手电已关闭",1.6)
   if k==KEY_H:action("help")
   if k==KEY_G:action("guide")
  "links":
   if num>=1 and num<=5:pair_proofs(num-1)
   elif link_from_pipe and k==KEY_R:start_signal()
  "account":
   if enter:action("forward")
  "read","intro","pause","reveal","click","finding","brief":
   if enter and ready_to_compare():action("compare")
   elif enter:close()
   elif mode=="read" and k==KEY_Q:
    close()
    set_phone(true)
   elif mode=="pause" and k==KEY_H:action("help")
  "photo","journal":
   if enter or k==KEY_Q:close()
   elif k==KEY_C and mode=="journal" and photos.has(3) and return_to=="play":open_links(false)
   elif k in [KEY_RIGHT,KEY_D]:page=(page+1)%7
   elif k in [KEY_LEFT,KEY_A]:page=posmod(page-1,7)
   elif num>=1 and num<=7:page=num-1
  "compare":
   if num in [1,2,3,4]:compare(num-1)
  "lock":
   if k in [KEY_UP,KEY_W]:slot=posmod(slot-1,3)
   elif k in [KEY_DOWN,KEY_S]:slot=(slot+1)%3
   elif k in [KEY_LEFT,KEY_A]:turn_ring(slot,-1)
   elif k in [KEY_RIGHT,KEY_D]:turn_ring(slot,1)
   elif enter:try_lock()
  "ring":
   if num in [1,2,3]:knock(num-1)
   elif k==KEY_R:listen()
   elif k==KEY_BACKSPACE and not tune.is_empty():tune.pop_back()

func _notification(what):
 if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():leave()
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode=="play" and not tests and is_node_ready() and not capturing:switch("pause")

func leave(restart=false):
 if leaving:return
 if mode in ["lock","pause","play"] and profile!="" and not tests:store_case()
 leaving=true
 set_process(false)
 set_physics_process(false)
 stop_audio()
 await get_tree().create_timer(.32).timeout
 if restart:navigate.emit(0)
 else:get_tree().quit()
