extends RefCounted
var g
var h
var tree
var video
var failures=[]
var count=0
func check(ok,label):
 count+=1
 if not ok:
  failures.append(label)
  push_error("FAIL "+label)
 else:print("PASS ",label)

func key(code):
 var e=InputEventKey.new()
 e.set_meta("walkthrough",true)
 e.pressed=true
 e.keycode=code
 g._input(e)

func wait(t):
 await tree.create_timer(t).timeout

func snap(n,seconds=.24):
 await wait(seconds)
 if video:
  await RenderingServer.frame_post_draw
  var im=g.get_viewport().get_texture().get_image()
  im.save_png(g.save_dir+"vc1_"+n+".png")
  print("VIEW ",n," FPS ",Engine.get_frames_per_second())

func look(at):
 var delta=at-h.camera.global_position
 h.player.rotation.y=atan2(-delta.x,-delta.z)
 h.camera.rotation.x=atan2(delta.y,Vector2(delta.x,delta.z).length())
 g.target=g.pick_target()

func go(x,z):
 if g.mode!="play":
  check(false,"movement blocked by "+g.mode)
  return
 var dest=Vector2(x,z)
 var p=h.player
 h.camera.rotation.x=-.06
 for i in 450:
  var diff=dest-Vector2(p.position.x,p.position.z)
  if diff.length()<.125:
   g.test_axis=Vector2.ZERO
   for k in 12:await tree.physics_frame
   check(Vector2(p.position.x,p.position.z).distance_to(dest)<.22,"walk "+str(dest))
   return
  p.rotation.y=atan2(-diff.x,-diff.y)
  g.test_axis=Vector2.UP
  await tree.physics_frame
 g.test_axis=Vector2.ZERO
 check(false,"stuck "+str(p.position)+" -> "+str(dest))

func inspect(i):
 look(g.C.POS[i])
 check(g.target==i,"aim "+str(i))
 key(KEY_E)

func photo(i):
 look(g.C.LENS[i])
 key(KEY_Q)
 await snap("lens"+str(i),.48)
 check(g.target==i,"phone focus "+str(i))
 key(KEY_SPACE)
 for j in 10:
  if not g.capturing:break
  await tree.process_frame
 check(g.photos.has(i) and g.mode=="photo","photo "+str(i))
 if video and g.photos.has(i):check(g.photos[i] is ImageTexture,"actual texture "+str(i))
 await snap("photo"+str(i))
 var fresh=g.fresh_photo>=0
 if i==3:
  key(KEY_C)
  check(g.mode=="photo","cannot accidentally skip the note")
 key(KEY_E)
 await wait(.18)
 if fresh and i in [0,3]:
  var expected=0 if i==0 else 2
  check(g.mode=="play" and g.thought_id==expected,"thought after closing exhibit "+str(i))
  await snap("thought"+str(i),.78)
  key(KEY_TAB)
  check(g.mode=="journal" and g.page==6 and expected in g.thought_ids,"retrieve recent question")
  if i==3:
   key(KEY_5)
   await snap("archived_letter")
   key(KEY_7)
  await snap("ideas"+str(i))
  key(KEY_6)
  check(g.page==5,"can retrieve report")
  key(KEY_RIGHT)
  key(KEY_RIGHT)
  check(g.page==0,"wrap seven tabs")
  key(KEY_TAB)
  check(g.mode=="play","close archive to field")
 elif i in [0,3]:check(g.thought_id==-1,"no repeated thought on retaking photo")

func run(game):
 g=game
 h=g.hall
 tree=g.get_tree()
 video=DisplayServer.get_name()!="headless"
 g.saved=false
 await snap("intro")
 key(KEY_E)
 check(g.mode=="play" and not g.gate,"prologue start")
 await snap("start")
 check(h.handle.get_child_count()>=2 and h.receipt.get_child_count()==1,"mechanism assemblies")
 check(h.materials.has("Elise") and h.materials.has("Herald") and h.materials.has("Louise") and h.materials.has("Return"),"distinct primary documents")
 await go(1.003,12.825)
 look(g.C.POS[9])
 await snap("pegs")
 inspect(9)
 check(g.mode=="read","optional peg evidence")
 key(KEY_E)
 check(g.thought_id==3 and g.thought_ids.size()==1,"optional cold open")
 await snap("thought9",.79)
 inspect(9)
 key(KEY_E)
 check(g.thought_id==-1 and g.thought_ids.size()==1,"repeat reading silent")
 await go(.008,13.312)
 look(g.C.POS[4])
 await snap("counter")
 key(KEY_ESCAPE)
 await snap("pause")
 g.action("quality")
 check(not h.quality and not h.env.ssr_enabled,"performance preset")
 g.action("quality")
 check(h.quality and h.env.ssr_enabled,"restore fine preset")
 key(KEY_ESCAPE)
 key(KEY_G)
 check(not g.overlay,"toggle instructions")
 key(KEY_G)
 check(g.overlay,"restore instructions")
 await go(-.895,12.917)
 look(g.C.POS[4])
 await snap("envelope")
 inspect(4)
 check(g.mode=="read" and g.letter_read,"letter")
 await snap("letter")
 key(KEY_E)
 await go(.007,12.8)
 look(Vector3(0,2.045,7.465))
 key(KEY_Q)
 await snap("offset",.48)
 key(KEY_H)
 await snap("advice")
 check(g.toast==g.hint(),"manual advice during plate alignment")
 key(KEY_SPACE)
 check(not g.registered,"reject false match")
 await go(.0,11.38)
 look(Vector3(0,2.029,7.466))
 await snap("aligned",.53)
 print("Alignment ",g.advice()," ",h.player.position)
 check(g.perfect(),"registration")
 key(KEY_SPACE)
 check(g.registered and not g.gate,"find hidden latch")
 await snap("reveal")
 key(KEY_E)
 await go(.113,8.886)
 inspect(8)
 await snap("slide",.83)
 await wait(1.23)
 check(g.gate and h.barrier.collision_layer==0,"door unlocked")
 await go(.05,5.68)
 look(Vector3(0,2.59,-5.8))
 await snap("nave",.5)
 await go(-1.36,4.013)
 inspect(0)
 await snap("read")
 key(KEY_E)
 await photo(0)
 key(KEY_H)
 check(g.toast==g.hint() and g.toast_time>0,"manual prompt takes priority")
 key(KEY_Q)
 var age=g.thought_time
 await wait(.2)
 check(g.thought_time==age,"camera does not consume question")
 key(KEY_Q)
 await photo(0)
 var previous_dir=g.photo_dir
 g.photo_dir=g.save_dir+"vc-test-empty-fallback-"
 g.gate=false
 g.photos={2:null}
 g.begin("resume")
 check(g.gate and g.photos.size()==1 and g.photos.has(0) and g.photos[0]==null,"checkpoint without image keeps only acquired evidence")
 g.photo_dir=previous_dir
 g.begin("resume")
 check(g.photos.has(0) and (not video or g.photos[0] is ImageTexture),"resume at partial checkpoint")
 check(g.thought_ids==[3,0],"remember questions after reload")
 await go(.05,4.015)
 await go(.02,-.21)
 await go(1.63,-.24)
 await photo(1)
 await go(.047,-.379)
 await go(.033,-4.039)
 await go(-1.78,-4.06)
 await photo(2)
 await go(.046,-4.09)
 await go(.006,5.6)
 await go(-1.184,5.41)
 inspect(6)
 check(g.mode=="read" and g.ready_to_compare(),"full deposition before comparison")
 await snap("report")
 key(KEY_ESCAPE)
 check(g.mode=="play" and not g.matched,"can leave before comparing")
 inspect(6)
 key(KEY_E)
 check(g.mode=="compare","file comparison")
 key(KEY_2)
 key(KEY_4)
 check(not g.matched and not g.feedback.is_empty(),"bad evidence rejected")
 await snap("compare")
 key(KEY_TAB)
 check(g.mode=="journal","review originals")
 key(KEY_TAB)
 check(g.mode=="compare","return to comparison")
 key(KEY_1)
 key(KEY_3)
 check(g.matched,"testimony conflict")
 await snap("finding")
 key(KEY_E)
 check(g.thought_id==1 and g.thought_ids==[3,0,1],"think about the key after contradiction")
 await snap("thought1",.83)
 await go(.013,5.287)
 await go(.009,-5.02)
 check(g.thought_id==-1,"thought fades while moving")
 inspect(5)
 key(KEY_ENTER)
 check(not g.released and g.mode=="lock","reject broken channel")
 await snap("lock")
 var start=g.phase.duplicate()
 var ways=0
 for value in range(512):
  g.phase=[value & 7,(value >> 3) & 7,(value >> 6) & 7]
  if g.connected()==3:ways+=1
 g.phase=start
 check(ways==1,"one solution in 512 positions")
 for i in 3:key(KEY_RIGHT)
 key(KEY_DOWN)
 for i in 3:key(KEY_LEFT)
 key(KEY_DOWN)
 for i in 4:key(KEY_RIGHT)
 check(g.connected()==3,"three rings")
 await snap("unlock")
 key(KEY_ENTER)
 await wait(1.55)
 check(g.released and not g.opened,"pin released but stone stays")
 await snap("click")
 key(KEY_E)
 await go(.085,.004)
 await go(1.81,.047)
 look(g.C.POS[11])
 await snap("grip")
 key(KEY_Q)
 check(g.target==11,"handle usable with phone")
 inspect(11)
 check(not g.phone,"investigate stows phone")
 check(g.wall_motion>0,"counterweight")
 await snap("pulled",.92)
 check(h.handle.rotation.x>1.86 and not g.opened,"grip moves before wall settles")
 await wait(2.52)
 check(g.opened,"wall lowered")
 await go(.047,-.169)
 await go(.016,-5.16)
 look(Vector3(0,1.69,-9.87))
 await snap("opened",.72)
 await go(.007,-7.749)
 await photo(3)
 key(KEY_TAB)
 key(KEY_C)
 check(g.mode=="links" and not g.link_from_pipe,"optional reconstruction via album")
 key(KEY_ESCAPE)
 inspect(10)
 check(g.mode=="links" and g.link_from_pipe,"review at transmitter")
 key(KEY_R)
 check(g.mode=="ring" and g.links_done==0,"skip reconstruction")
 key(KEY_ESCAPE)
 inspect(10)
 await snap("links")
 key(KEY_3)
 key(KEY_1)
 check(g.links_done==0 and g.feedback!="","discard unsupported pair")
 key(KEY_5)
 key(KEY_TAB)
 check(g.page==5 and g.mode=="journal" and g.return_to=="links","read while connecting")
 key(KEY_C)
 key(KEY_1)
 key(KEY_TAB)
 check(g.mode=="links" and g.link_selection==[4],"preserve selected evidence")
 key(KEY_3)
 check(g.links_done==1 and g.link_selection.is_empty(),"evidence for theft and accusation")
 await snap("links2")
 var first=ConfigFile.new()
 check(first.load(g.profile)==OK and first.get_value("case","links_done",0)==1,"save first conclusion")
 key(KEY_ESCAPE)
 inspect(10)
 key(KEY_2)
 key(KEY_4)
 check(g.mode=="account" and g.links_done==2,"reversed document order accepted")
 await snap("account")
 key(KEY_TAB)
 key(KEY_TAB)
 check(g.mode=="account","return from originals to findings")
 key(KEY_E)
 check(g.mode=="ring" and g.replay>=0,"play from completed reconstruction")
 key(KEY_ESCAPE)
 key(KEY_TAB)
 key(KEY_C)
 check(g.mode=="account" and not g.link_from_pipe,"can reread findings in archive")
 key(KEY_E)
 check(g.mode=="play","archive never starts the instrument")
 inspect(10)
 check(g.mode=="ring","reach transmitter")
 await snap("ring",.59)
 await wait(2.95)
 for i in [KEY_1,KEY_1,KEY_1]:key(i)
 check(g.reply<0,"bad melody rejected")
 key(KEY_R)
 await wait(3.09)
 for i in [KEY_2,KEY_3,KEY_1]:
  key(i)
  await wait(.49)
 check(g.reply>0,"correct tones")
 await snap("reply",.45)
 await wait(3.47)
 check(g.mode=="ending" and g.complete,"chapter end")
 return
