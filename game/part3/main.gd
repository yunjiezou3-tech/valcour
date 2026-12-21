extends "res://chapter.gd"

const C=preload("res://part3/case.gd")
var read_id=0
var page=0
var subpage=0
var help_on=false
var drag=false
var anchor=Vector2.ZERO
var rain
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
 super(3,preload("res://part3/chapel.gd"),preload("res://part3/interface.gd"))

func is_read_only():
 return revisit or practice

func _ready():
 build_scene()
 place_at(-11.56,1.13,Vector3(-14.0,5.712,-4.876))
 inherit_case()
 var finished=ConfigFile.new()
 can_replay=saved and finished.load(profile)==OK and finished.get_value("case","hung",false)
 sync_rack()
 setup_audio()
 sound("wind",-18,.82,null,true)
 sound("storm",-19,.92,null,true)
 rain=sound("rain",-12,.969,Vector3(.0,7.67,11.281),true)
 rain.unit_size=5.64
 rain.max_distance=12.6
 sound("default_furnace_active",-28,.77,Vector3(-14.752,5.88,-4.382),true)
 switch("title")

func switch(to):
 if to=="title" and mode!="title":
  return_to_collection()
  return
 mode=to
 if to not in ["play","journal","pause"]:thought_id=-1
 feedback=""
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


func store_case():
 if protected_run or is_read_only():return
 var record=case_record(FLAGS)
 record.set_value("case","pos",hall.player.position)
 record.set_value("case","view",Vector2(hall.player.rotation.y,hall.camera.rotation.x))
 record.set_value("case","high",hall.quality)
 record.set_value("case","lamp",hall.lamp)
 record.set_value("case","origin_complete",inherited)
 record.set_value("case","destination","东梯" if complete else "二层")
 write_case(record)

func place_at(x,z,aim):
 hall.player.position=Vector3(x,4.214,z)
 hall.player.velocity=Vector3.ZERO
 var v=aim-hall.camera.global_position
 hall.player.rotation.y=atan2(-v.x,-v.z)
 hall.camera.rotation.x=atan2(v.y,Vector2(v.x,v.z).length())

const FLAGS=["thought_ids","ready_mirror","proof","opened","curtains","east","slots","signs","pipe_note","hung","unfolded","verified","blackout","checked","optional","medical","complete","time_played","vol","overlay","sensitivity","drum","note","rail_seen","visit","finished_swing"]
var ready_mirror=false
var proof=false
var opened=false
var curtains=false
var east=false
var slots=C.START_NAMES.duplicate()
var signs=C.START_SIGNS.duplicate()
var pipe_note=false
var rack_row=0
var rack_history=[]
var can_replay=false
var practice=false
var hung=false
var unfolded=false
var verified=false
var blackout=false
var checked=false
var optional=false
var medical=false
var drum=false
var note=false
var rail_seen=false
var visit=false
var finished_swing=false
var shift=Vector2i(-4,2)
var origin=Vector2i.ZERO
var rot=2
var pull=0
var grab=0
var chosen=-1
var case_id=-1
var creak=-1.0
var advance_gate=0.0
var extinction=0.0
var event_time=-1.0

func inherit_case():
 inherit_evidence(1,0)
 var prev=inherit_evidence(2,3)
 inherited=prev!=null
 if inherited:optional=prev.get_value("case","optional",false)

func begin(resume=false,confirmed=false):
 thought_id=-1
 photo_source=-1
 if saved and not protected_run and not resume and not confirmed:
  switch("confirm")
  return
 if not resume:
  switch("intro")
  return
 var cfg=ConfigFile.new()
 if cfg.load(profile)!=OK or cfg.get_value("case","schema",0)!=3:
  saved=false
  switch("title")
  return
 thought_ids=[]
 var aux=optional
 for k in FLAGS:set(k,cfg.get_value("case",k,get(k)))
 # Pre-update saves only stored the occupied hooks. Keep every name the player
 # placed and fill the vacant hooks without ever relocking a solved scene.
 if not cfg.has_section_key("case","signs"):
  signs=range(7) if hung else C.START_SIGNS.duplicate()
  if not hung:
   for child in C.START_NAMES:
    if child>=0 and child not in slots:slots[slots.find(-1)]=child
 pipe_note=cfg.get_value("case","pipe_note",false)
 rack_history.clear()
 chosen=-1
 optional=optional or aux
 set_volume()
 restore_photos(cfg)
 var xyz=cfg.get_value("case","pos",Vector3(-12.53,4.214,9.736))
 var view=cfg.get_value("case","view",Vector2.ZERO)
 hall.player.position=xyz
 hall.player.velocity=Vector3.ZERO
 hall.player.rotation.y=view.x
 hall.camera.rotation.x=view.y
 hall.set_quality(cfg.get_value("case","high",true))
 hall.lamp=cfg.get_value("case","lamp",true)
 advance_gate=1.0 if opened else 0.0
 hall.gate(advance_gate)
 hall.set_curtains(curtains)
 sync_rack()
 hall.drives.Looking.rotation.z=-.181 if ready_mirror else 0.0
 hall.dark=3.0 if blackout else 0.0
 hall.pressure.visible=ready_mirror
 set_phone(false)
 if complete:switch("ending")
 elif 7 in photos and not verified:
  pull=0
  switch("copy")
 else:
  switch("play")
  notice("已回到上次调查的位置。  [ H ]  查看方向")
func objective():
 if not proof:
  if 0 not in photos and 1 not in photos:return "卧室    /    检查带钟的传件盒和梳妆镜"
  if 0 not in photos:return "卧室    /    拍下传件盒的发件时间"
  if 1 not in photos:return "卧室    /    "+("拍下镜台上的字" if ready_mirror else "检查窗下的梳妆镜")
  return "查证    /    按 Tab 比对昨晚的笔录"
 if not opened:return "出卧室左转    /    拉起高廊栅门"
 if not rail_seen and not east:return "高廊    /    检查中央看台的三颗铜钉"
 if not east:return "穿过高廊    /    左转进儿童房"
 if 6 not in photos:return "儿童房    /    拍下入口旁的发衣簿"
 if not hung:return "儿童房    /    复原北墙衣钩上的布签和斗篷"
 if not unfolded:return "燕尾钩    /    检查背板里的纸"
 if 7 not in photos:return "燕尾钩    /    用手机拍下整页"
 if not verified:return "核对手机里的副本    /    回到燕尾钩"
 if not checked:return "返回高廊    /    查看中央的铜栏"
 return "东翼    /    在儿童房对面的铁门封卷"

func hint():
 match mode:
  "mirror":return "按 R 转动半枚印记，直到缺口朝上。再用方向键把三个圆点移到空圈里。"
  "timeline":return "看韦伊说自己亲眼看见了什么。要用那件事发生的时刻去对照发件时间。"
  "infer":return "草稿能证明是谁先写了证词。点火的经过只能由当晚的目击者证明。"
  "hooks":return rack_hint()
  "paper","copy":return "按住纸往下拉，或按六次下方向键。必须看见上方的六个针孔。"
 var p=hall.player.position
 if not proof:
  if 0 not in photos:return "进卧室向右看。靠近有圆钟的柜子，按 Q 再按左键，拍钟下的纸条。"
  if 1 not in photos:return "镜子在卧室另一侧的窗下。靠近按 E 调整镜面，调好后用 Q 拍照。"
  return "按 Tab 进入比对页，点下方的「并排核对」。也可以回到带钟的传件盒。"
 if not opened:return "顺地毯离开卧室，向左转。靠近铁栅门，按 E 拉动配重。"
 if (not rail_seen and not east) or (verified and not checked):
  if p.z<7.8:return "从两翼的拱门回到高廊，爬上石阶，走到正中间的小地毯。"
  return "到桥中央的小地毯上，面朝楼下的吊灯，低头检查栏杆上的三颗铜钉。"
 if not east:return "背对礼拜堂，向左走下台阶。左手的拱门通向儿童房。"
 if 6 not in photos:return "从高廊走进儿童房，左手就是摊开发衣簿的长桌。用 Q 拍照。"
 if not hung:return rack_hint()
 if not verified:return "走到秋千后面，靠近一排衣钩中间。按 E 调查，纸张展开后按 Q 拍照。"
 return "从桥上面向礼拜堂，往右下楼。东梯铁门就在儿童房入口正对面。"

func pick_target():
 var eye=hall.camera.global_position
 var dir=-hall.camera.global_basis.z
 var id=-1
 var score=-100.0
 for i in C.POS.size():
  if i in [0,1,2,3] and (eye.x> -8 or eye.z>7.96):continue
  if i in [6,7,8,9,10] and (eye.x<8 or eye.z>7.96):continue
  if i in [4,5,11,12] and eye.z<7.94:continue
  if i==4 and opened:continue
  if i==3 and eye.z< -4.18:continue
  if i==7 and eye.z< -6.96:continue
  var v=C.POS[i]-eye
  var d=v.length()
  if d>(3.32 if i in [3,4,7] else 2.77):continue
  var aim=dir.dot(v.normalized())
  var tolerance=.76 if i in [0,1,6,7,9,5,8] else .836
  if aim>tolerance and aim-d*.034>score:
   score=aim-d*.034
   id=i
 return id
func can_shoot(ix):
 return ix in C.LENSES and (ix!=1 or ready_mirror) and (ix!=7 or unfolded)
func interact_hint():
 if target<0:return ""
 var t=C.NAMES[target]
 if target==7 and hung:t="燕尾钩的背板"
 if target==4 and proof:t="拉起栅门"
 if target==11 and checked:t="封卷，走下东梯"
 if target in [0,1] and not proof and photos.has(0) and photos.has(1):t="比对笔录"
 if can_shoot(target):
  if phone:return ("[ 左键 ]  重拍   " if photos.has(target) else "[ 左键 ]  拍摄   ")+C.NAMES[target]
  return "[ E ]  "+t+("    已拍摄" if photos.has(target) else "      [ Q ]  取证")
 return "[ E ]   "+t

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
  var wood=absf(p.position.x)>8 and p.position.z<8
  var soft=absf(p.position.x+12.6)<1.89 and absf(p.position.z-1.86)<4.68
  last_foot=last_foot% (2 if wood else 3) +1
  sound(("default_wood_footstep." if wood else "default_hard_footstep.")+str(last_foot),-19 if soft else -11,randf_range(.78,.96))


func _process(dt):
 hall.advance(dt)
 if mode not in ["title","ending","confirm","pause","intro"] and not complete:time_played+=dt
 freeze=maxf(0,freeze-dt)
 if flash>0:
  flash=maxf(0,flash-dt*2.6)
  post.set_shader_parameter("blink",flash)
 if mode=="play" and not capturing:
  var p=hall.player.position
  if is_instance_valid(rain):
   rain.volume_db=lerpf(rain.volume_db,-6.0 if absf(p.x)<7 and p.z>7.99 else -21.0,minf(1.0,dt*2.45))
  target=pick_target()
  hall.focus=5.2 if target>=0 and target!=5 else 13.2
  toast_time-=dt
  if thought_id>=0 and not phone and toast_time<=0:
   thought_time+=dt
   if thought_time>=THOUGHT_DURATION:thought_id=-1
  idle+=dt
  if idle>84:
   idle=0
   notice("按 H 查看方向，按 Tab 可以重读线索。")
  events(p,dt)
 hud.queue_redraw()

func offscreen(center,size):
 for x in [-1,1]:
  for y in [-1,1]:
   for z in [-1,1]:
    if hall.camera.is_position_in_frustum(center+Vector3(x,y,z)*size):return false
 return true

func events(p,dt):
 if opened and advance_gate<1.0:
  advance_gate=minf(1,advance_gate+dt*.62)
  hall.gate(smoothstep(.0,1.,advance_gate))
 if not visit and p.x< -8 and p.z<3.1:
  visit=true
  sound("doors_fencegate_open",-11,.57,Vector3(-12.48,6.71,7.7))
 if proof and not curtains and (p.z>7.95 or (p.z> -3.44 and offscreen(C.POS[3]+Vector3(0,.35,0),Vector3(1.79,1.89,.493)))):
  curtains=true
  sound("reel",-9,.65,C.POS[3])
  hall.set_curtains(true)
  sound("doors_door_open",-10,.5,C.POS[3])
  sound("default_gravel_footstep.3",-12,.43,C.POS[3])
  creak=0.0
  store_case()
 if creak>=0:
  creak+=dt
  if creak>1.93:
   creak=-1.0
   sound("default_chest_close",-8,.47,C.POS[3])
   if p.z<8.56:notice("有东西擦过床脚。",3.1)
 if p.x>9 and p.z<7.65 and not east:
  east=true
  store_case()
 if east and not finished_swing and p.z<.43 and p.x>8.31 and offscreen(C.POS[9]+Vector3(0,1.06,0),Vector3(.62,1.38,.651)):
  finished_swing=true
  hall.swing_time=.0
  sound("doors_fencegate_open",-8,.49,C.POS[9])
 if verified and not drum and event_time<0.0:
  event_time=0.0
  drum=true
 if event_time>=0:
  var old=event_time
  event_time+=dt
  for j in 4:
   var at=[.46,1.01,1.56,4.07][j]
   if old<at and event_time>=at:
    sound("pipe"+str([1,2,0,0][j]),-11 if j<3 else -4,.793,C.POS[10] if j<3 else Vector3(12.526,6.31,2.25))
  if event_time>4.16:
   event_time=-1.
   hall.swing_time=0.0
   sound("doors_steel_door_close",-14,.51,C.POS[9])
   notice("最后一声从秋千那边传来。",4.1)
 if verified and not blackout and p.x<13.5 and p.z>8.03:
  var seeing=hall.camera.is_position_in_frustum(Vector3(5.62,8.54,9.83))
  if seeing or p.x<9.74:
   blackout=true
   extinction=.01
   sound("tension",-14,.94)
   sound("doors_door_close",-12,.51,Vector3(11.73,5.86,7.714))
 if blackout and extinction>0:
  var before=extinction
  extinction+=dt*.672
  for i in 3:
   if before<i+.261 and extinction>=i+.261:
    sound("default_place_node_metal.1",-7,.56,hall.corridor[i].position)
    sound("reel",-8,1-i*.067,Vector3(hall.corridor[i].position.x,7.967,11.28))
  hall.dark=extinction
  if extinction>=3.0:
   extinction=0.
   notice("楼下还有光。  [ F ]  手电",3.5)
   store_case()

func photograph():
 if freeze>0:return
 var ix=target
 if not can_shoot(ix):
  notice("先按 E 检查眼前的东西。" if ix>=0 else "靠近物证，等镜头里出现拍摄提示。",3)
  return
 if hall.camera.global_position.distance_to(C.POS[ix])>.42 and (-hall.camera.global_basis.z).dot((C.POS[ix]-hall.camera.global_position).normalized())<.9:
  notice("将白点移向物证中央，再按快门。",2.8)
  return
 freeze=.29
 var tex=await capture_photo(ix)
 photo_source=ix if ix not in photos and ix!=7 else -1
 thought_id=-1
 photos[ix]=tex
 if ix==6:sync_rack()
 store_case()
 sound("shutter",-6)
 flash=.31
 idle=0
 set_phone(false)
 if ix==7 and not verified:
  pull=0
  switch("copy")
  return
 page=2
 subpage=C.LENSES.find(ix)
 switch("journal")

func observation(i):
 # Older completed games have a different arrangement in the saved photograph.
 if hung and not practice and signs==range(7):
  if i==9:return "「小露，燕尾给你。要是他们把你的斗篷也拿走了，记得摸一摸空钩子底下那块木板。\n\n把纸拉到底，连最上面那排针眼一起留着。别让他们再剪一回。\n\n妈妈」"
  if i==10:return "铜管比孩子的嘴高得多。地板上有两道浅印，间距刚好容得下一把小凳子。\n\n管口下面的小纸签写着「三下，问安」。旁边另有人添了一笔。\n\n「妈妈，我今天敲得很轻。你也听得到吗？」"
 return C.READ[i]

func read(i):
 read_id=i
 switch("read")
func examine():
 var i=target
 if i<0:return
 idle=0
 set_phone(false)
 match i:
  0,1:
   if not proof and 0 in photos and 1 in photos:switch("timeline")
   else:read(i)
  2:
   optional=true
   sound("default_chest_open",-11,.78)
   store_case()
   read(i)
  3:
   if curtains:switch("silk")
   else:read(i)
  4:
   if not proof:read(i)
   else:
    opened=true
    sound("doors_steel_door_open",-9,.55,C.POS[4])
    notice("去高廊正中，看看栏杆下亮着灯的房间。")
    store_case()
  5:
   if verified and (not blackout or extinction>0):
    notice("听。等那阵开关声停下来。",3)
   elif verified:
    checked=true
    rail_seen=true
    store_case()
    switch("return")
   else:
    rail_seen=true
    store_case()
    read(i)
  7:
   if hung:
    if verified:switch("full")
    elif 7 in photos:
     pull=0
     switch("copy")
    elif unfolded:switch("full")
    else:switch("signed")
   elif 6 in photos:
    chosen=-1
    rack_row=0
    switch("hooks")
   else:read(7)
  8:
   sound("default_chest_open",-10,.67)
   medical=true
   store_case()
   read(i)
  9:
   note=true
   store_case()
   read(i)
  10:
   pipe_note=true
   store_case()
   sound("pipe1",-11,.793,C.POS[10])
   read(i)
  11:
   if not checked:read(i)
   else:
    complete=true
    store_case()
    sound("doors_steel_door_open",-14,.45)
    sound("motor",-9,.83)
    switch("ending")
  _:read(i)

func move_mirror(d):
 shift=(shift+d).clamp(Vector2i(-6,-4),Vector2i(6,4))
 hall.drives.Looking.rotation.z=-.181+.027*shift.y
 feedback=""
func test_mirror():
 if rot or shift!=Vector2i.ZERO:
  feedback="缺角在右上。转一转镜中的王冠。" if rot else "还有重影。让空心圈套住实心点。"
  return
 ready_mirror=true
 hall.pressure.visible=true
 sound("default_dig_metal",-12,.89)
 switch("play")
 notice("吸墨纸上的字能读了。按 Q 拍下镜中的字。",5.2)
 store_case()

func infer(i):
 if i!=1:
  feedback=["韦伊亲手点火的记录还在。有人写了口供，也不能替他开脱。","","这两联都没有提到火。还需要证据才能认定有人指使纵火。"][i]
  return
 proof=true
 store_case()
 sound("default_dug_metal.1",-10,.69)
 sound("tension",-16,1.12,C.POS[3])
 switch("finding")

func rack_hint():
 if not practice:
  if not note:return "去看看秋千上留下的字条。"
  if not pipe_note:return "检查衣柜右边墙角的铜管，看看管口纸签的背面。"
 if mode!="hooks":return "在北墙衣柜前按 E。按 Tab 可以回看已经找到的记录。"
 return "用发衣簿核对针脚，再对照两张字条。记得把空钩也算在内。"

func sync_rack():
 if not practice:hall.restore_clothes(slots if 6 in photos else [],signs,hung)

func reset_rack():
 slots=C.START_NAMES.duplicate()
 signs=C.START_SIGNS.duplicate()
 chosen=-1
 rack_row=0
 feedback=""
 rack_history.clear()

func start_practice():
 if not can_replay:return
 practice=true
 reset_rack()
 switch("hooks")

func end_practice():
 reset_rack()
 practice=false
 switch("title")

func rack_select(row,i):
 if row!=rack_row:
  rack_row=row
  chosen=-1
 feedback=""
 help_on=false
 if chosen<0:
  chosen=i
 elif chosen==i:
  chosen=-1
 else:
  rack_history.append([rack_row,chosen,i])
  if rack_history.size()>80:rack_history.pop_front()
  swap_hooks(rack_row,chosen,i)
  chosen=-1

func swap_hooks(row,a,b):
 for items in ([signs,slots] if row==2 else [signs if row==0 else slots]):
  var temp=items[a]
  items[a]=items[b]
  items[b]=temp
 sound("default_gravel_footstep.3",-16,.88)
 sync_rack()
 store_case()

func undo_hooks():
 feedback=""
 help_on=false
 if chosen>=0:
  chosen=-1
 elif not rack_history.is_empty():
  var step=rack_history.pop_back()
  rack_row=step[0]
  swap_hooks(step[0],step[1],step[2])
 else:feedback="本次还没有交换过位置。"

func test_hang():
 chosen=-1
 help_on=false
 for i in 7:
  if slots[i]!=C.OWNER[signs[i]]:
   feedback="有布签与斗篷的针脚对不上。"
   return
 if signs!=C.RACK_SIGNS:
  feedback="针脚都吻合了，衣钩的顺序还不对。"
  return
 sound("doors_fencegate_open",-12,.64)
 if practice:
  switch("replayed")
  return
 hung=true
 sync_rack()
 store_case()
 switch("signed")

func pull_to(i):
 var old=pull
 pull=clampi(i,0,6)
 if old!=pull:sound("default_gravel_footstep.3",-20,1.2)
 feedback=""
func inspect_edge():
 if pull!=6:
  feedback="上沿还没有露全。继续往下拉。"
  return
 if mode=="paper":
  unfolded=true
  store_case()
  switch("full")
 else:
  verified=true
  store_case()
  sound("motor",-12,.97)
  switch("number")

func album():
 if mode=="hooks":
  switch("rack_notes")
  return
 if mode=="rack_notes":
  switch("hooks")
  return
 if mode=="journal":close_page()
 else:
  set_phone(false)
  page=3 if 0 in photos and 1 in photos and not proof else 0
  if thought_id>=0:page=C.QUESTION_TAB
  subpage=0
  switch("journal")

func close_page(advance=false):
 if mode=="rack_notes":
  switch("hooks")
  return
 if practice and (mode=="replayed" or (mode=="hooks" and not advance)):
  end_practice()
  return
 match mode:
  "intro":
   place_at(-12.622,9.937,Vector3(-12.438,5.778,.598))
   hall.pressure.visible=false
   switch("play")
   store_case()
   sound("pipe2",-19,.61,C.POS[1])
   return
  "read":
   if advance and read_id==1 and not ready_mirror:
    switch("mirror")
    return
  "signed":
   if advance:
    pull=0
    switch("paper")
    return
  "infer":
   switch("timeline")
   return
  "journal":
   var source=photo_source
   photo_source=-1
   if source==6 and optional:reflect_on(1)
   if advance and page==3 and not proof and 0 in photos and 1 in photos:
    switch("timeline")
    return
  "hooks","mirror","paper","copy","timeline":
   if advance:
    match mode:
     "hooks":test_hang()
     "mirror":test_mirror()
     "paper","copy":inspect_edge()
     "timeline":
      if case_id==1:switch("infer")
      else:feedback="要找的是口供中韦伊声称亲眼看见的那一刻。"
    return
 var old=mode
 switch("play")
 if old=="full" and not verified:
  if not reflect_on(2):notice("现在拍下这张纸。务必留下整页。",5.)
 elif old=="finding":reflect_on(0)
 elif old=="read" and read_id==2 and 6 in photos:reflect_on(1)
 elif old=="return":reflect_on(3)
 elif old=="number":notice("收起手机，听听房间里的声音。",3.9)
 elif old=="journal" and not proof and 0 in photos and 1 in photos:notice("两联的编号相同。按 Tab 核对证词。")
 elif old=="read" and read_id==5:notice("面朝楼下的吊灯，往右走。")
 target=pick_target()

func action(k):
 if not k or leaving:return
 idle=0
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
  "quality":hall.set_quality(not hall.quality)
  "volume":
   vol=(vol+25)%125
   set_volume()
  "sensitivity":sensitivity=sensitivity%5+1
  "help":
   if mode=="pause":close_page()
   if mode=="play":notice(hint(),8)
   else:help_on=not help_on
  "review":
   place_at(13.566,9.676,Vector3(12.51,5.596,6.11))
   switch("play")
   notice("可以自由复查。本次重访不存档。" if revisit else "可以自由复查。补充的旁证也会存档。")
  "rotate":
   rot=(rot+1)%4
   sound("default_dig_metal",-19,1.4)
   feedback=""
  "less":pull_to(pull-1)
  "more":pull_to(pull+1)
  "practice","again":start_practice()
  "rackfile":album()
  "undo":undo_hooks()
  "clear":
   reset_rack()
   sync_rack()
   store_case()
  "exit":close_page()
  "pair":
   photo_source=-1
   switch("timeline")
  _:
   var i=int(k.right(1))
   feedback=""
   match k.left(3):
    "doc":
     page=i
     subpage=0
    "pic":subpage=i
    "mov":move_mirror([Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN,Vector2i.RIGHT][i])
    "tim":case_id=i
    "ans":infer(i)
    "sig":rack_select(0,i)
    "kid":rack_select(1,i)
    "col":rack_select(2,i)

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
  elif drag:
   if mode=="mirror":
    shift=origin
    move_mirror(Vector2i(((hud.pointer()-anchor)/21.0).round()))
   elif mode in ["paper","copy"]:pull_to(grab+roundi((hud.pointer().y-anchor.y)/24.0))
  return
 if ev is InputEventMouseButton:
  if not ev.pressed:
   drag=false
   return
  if mode=="play":
   if ev.button_index==MOUSE_BUTTON_RIGHT:set_phone(not phone)
   if ev.button_index==MOUSE_BUTTON_LEFT:
    if phone:photograph()
    else:examine()
  elif ev.button_index==MOUSE_BUTTON_LEFT:
   if (mode=="mirror" and Rect2(187,232,681,419).has_point(hud.pointer())) or (mode in ["copy","paper"] and Rect2(229,231,749,439).has_point(hud.pointer())):
    drag=true
    anchor=hud.pointer()
    origin=shift
    grab=pull
   else:action(hud.hit())
  elif mode in ["paper","copy"]:
   if ev.button_index==MOUSE_BUTTON_WHEEL_DOWN:action("more")
   elif ev.button_index==MOUSE_BUTTON_WHEEL_UP:action("less")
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
  elif num==3:action("practice")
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
 if k==KEY_TAB and mode in ["play","journal","hooks","rack_notes"]:
  album()
  return
 if k==KEY_H:
  action("help")
  return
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
   if k==KEY_G:overlay=not overlay
  "journal":
   if enter:close_page(true)
   elif x:action("doc"+str(posmod(page+x,C.FILES.size())))
   elif num>=1 and num<=C.FILES.size():action("doc"+str(num-1))
   elif y and page in [2,6]:subpage=posmod(subpage+y,4 if page==2 else 8)
  "mirror":
   if enter:test_mirror()
   if k==KEY_R:action("rotate")
   if x or y:move_mirror(Vector2i(x,y))
  "timeline":
   if enter:close_page(true)
   if num in [1,2,3,4]:action("tim"+str(num-1))
  "infer":
   if num in [1,2,3]:infer(num-1)
  "hooks":
   if enter:test_hang()
   elif k==KEY_R:action("clear")
   elif k in [KEY_BACKSPACE,KEY_Z]:undo_hooks()
   elif y:
    chosen=-1
    feedback=""
    rack_row=posmod(rack_row+y,3)
   elif num>=1 and num<=7:rack_select(rack_row,num-1)
  "paper","copy":
   if y:pull_to(pull+y)
   if enter:inspect_edge()
  _:
   if enter:close_page(true)
   elif mode in ["read","full"] and k==KEY_Q:
    close_page()
    set_phone(true)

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
