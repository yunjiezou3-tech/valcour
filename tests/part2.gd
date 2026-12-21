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
  im.save_png(g.save_dir+"vc2_"+n+".png")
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
 look(g.C.POS[i])
 key(KEY_Q)
 await snap("lens"+str(i),.43)
 check(g.target==i,"focus "+str(i))
 key(KEY_SPACE)
 for j in 20:
  if not g.capturing:break
  await tree.process_frame
 check(g.mode=="journal" and i in g.photos,"capture "+str(i))
 if video:check(g.photos.get(i) is ImageTexture,"pixel data "+str(i))
 await snap("album"+str(i))
 key(KEY_E)
 await wait(.12)

func thought(id):
 check(g.mode=="play" and g.thought_id==id and id in g.thought_ids,"question on return "+str(id))
 await snap("thought"+str(id),.66)
 var age=g.thought_time
 key(KEY_TAB)
 check(g.mode=="journal" and g.page==g.C.QUESTION_TAB,"recent question in archive")
 key(KEY_RIGHT)
 check(g.page==0,"last tab wraps")
 key(KEY_1+g.C.QUESTION_TAB)
 check(g.page==g.C.QUESTION_TAB,"shortcut to questions")
 await snap("ideas"+str(id))
 key(KEY_TAB)
 check(g.mode=="play" and g.thought_time==age,"archive pauses thought")
 var seen=g.thought_ids.duplicate()
 check(not g.reflect_on(id) and g.thought_ids==seen and g.thought_time==age,"deduplicate question")

func run(game):
 g=game
 tree=g.get_tree()
 h=g.hall
 video=DisplayServer.get_name()!="headless"
 await snap("intro")
 key(KEY_E)
 check(g.mode=="play" and g.saved,"start new chapter")
 await snap("begin")
 key(KEY_TAB)
 await snap("people")
 key(KEY_8)
 await snap("old")
 key(KEY_TAB)
 key(KEY_ESCAPE)
 await snap("pause")
 g.action("quality")
 check(not h.quality and not h.env.ssr_enabled,"performance preset")
 g.action("quality")
 key(KEY_ESCAPE)
 key(KEY_G)
 check(not g.overlay,"hide guide")
 key(KEY_G)
 await go(-5.103,9.497)
 look(Vector3(-9.91,1.54,11.331))
 await snap("reception",.4)
 await go(-9.167,9.171)
 inspect(12)
 await snap("duty")
 key(KEY_E)
 await thought(0)
 inspect(12)
 key(KEY_E)
 check(g.thought_id<0 and g.thought_ids==[0],"reread does not replay")
 await go(-7.735,10.329)
 await go(-7.725,11.514)
 look(g.C.POS[0])
 await snap("volumes")
 inspect(0)
 await snap("read")
 key(KEY_E)
 check(g.mode=="bind","bindings")
 key(KEY_ENTER)
 check(not g.catalog and not g.feedback.is_empty(),"bad folio order")
 await snap("bind")
 key(KEY_1)
 key(KEY_3)
 key(KEY_2)
 key(KEY_4)
 key(KEY_3)
 key(KEY_4)
 check(g.phase==[0,1,2,3],"folios swapped")
 await snap("bindgood")
 key(KEY_ENTER)
 check(g.motion=="index","first mechanism")
 await wait(2.56)
 check(g.catalog and h.drives.Index.position.z>2.5,"shelf opens")
 await go(-6.184,10.118)
 await go(-6.181,6.795)
 look(Vector3(-6.702,1.385,-3.67))
 await snap("rain",.51)
 await go(-5.658,5.3)
 await photo(1)
 await go(-5.678,-.103)
 await photo(2)
 await go(-5.653,-5.498)
 await photo(3)
 check(g.panorama(),"seven openings covered")
 await go(-6.184,.22)
 await go(-6.166,9.513)
 var partial=ConfigFile.new()
 check(partial.load(g.profile)==OK and partial.get_value("case","catalog",false),"partial checkpoint")
 g.catalog=false
 g.photos.clear()
 g.begin(true)
 check(g.catalog and g.panorama() and not g.proof,"restore partial chapter")
 await go(-13.619,9.512)
 await go(-13.619,6.353)
 look(Vector3(-13.52,1.755,-5.9))
 await snap("library",.51)
 await go(-13.651,-.101)
 await go(-13.617,-5.481)
 check(h.player.position.y>.288,"ascending stairs")
 await photo(4)
 await thought(1)
 key(KEY_H)
 var held=g.thought_time
 await wait(.16)
 check(g.thought_time==held and g.toast_time>0,"manual hint wins")
 key(KEY_Q)
 await wait(.15)
 check(g.thought_time==held,"camera pauses question")
 key(KEY_Q)
 await photo(4)
 check(g.thought_id<0 and g.thought_ids==[0,1],"reshoot does not repeat")
 await go(-13.638,-1.885)
 check(h.player.position.y<.04,"descending stairs")
 await go(-12.236,-1.891)
 inspect(5)
 check(g.mode=="rule","measure")
 key(KEY_ENTER)
 check(not g.measured and not g.feedback.is_empty(),"reversed elevation rejected")
 key(KEY_R)
 key(KEY_ENTER)
 check(not g.measured and not g.feedback.is_empty() and g.mirrored,"false bay rejected")
 await snap("measure")
 key(KEY_TAB)
 check(g.mode=="journal","album from puzzle")
 key(KEY_TAB)
 check(g.mode=="rule","return to ruler")
 key(KEY_RIGHT)
 key(KEY_RIGHT)
 key(KEY_ENTER)
 check(g.measured and g.mode=="document","correct registration")
 key(KEY_E)
 await go(-13.519,-1.885)
 await go(-13.536,5.965)
 await go(-11.812,6.49)
 inspect(6)
 check(g.motion=="case","lift")
 await snap("crank",.51)
 await wait(4.02)
 check(g.opened and h.drives.Panel.position.z< -1.75 and h.drives.Cart.position.x>2.8,"rack retracted and cart moved")
 look(Vector3(-13.295,1.293,2.105))
 await snap("cart")
 await go(-13.936,6.237)
 await go(-13.957,-1.569)
 await go(-11.491,-1.532)
 look(Vector3(-8.916,1.331,-1.976))
 await snap("hidden")
 await go(-8.812,-1.547)
 await go(-8.792,-.288)
 inspect(7)
 check(g.mode=="light","light table")
 key(KEY_ENTER)
 check(g.mode=="light" and not g.matched,"misalignment")
 await snap("light")
 key(KEY_R)
 for j in 4:key(KEY_RIGHT)
 for j in 3:key(KEY_UP)
 await snap("lightok")
 key(KEY_ENTER)
 check(g.mode=="infer" and g.matched,"register ink")
 key(KEY_1)
 check(not g.proof and g.mode=="infer","reject overclaim")
 await snap("infer")
 key(KEY_2)
 check(g.proof and g.mode=="document","record conclusion")
 await snap("reason")
 key(KEY_E)
 await thought(2)
 if not video:
  await go(-8.599,1.879)
  inspect(8)
  key(KEY_ESCAPE)
  check(not g.optional and g.mode=="play","skip side evidence")
 else:
  await go(-8.599,1.879)
  inspect(8)
  check(g.mode=="spine","optional evidence")
  key(KEY_RIGHT)
  check(not g.optional,"wrong pull")
  await snap("spine")
  key(KEY_LEFT)
  check(g.optional,"east river")
  await snap("optional")
  key(KEY_E)
  await thought(3)
 await go(-8.591,6.91)
 inspect(9)
 await wait(1.76)
 check(g.shortcut_open,"unlock bypass")
 await go(-8.807,9.491)
 await go(-8.805,6.695)
 await go(-8.801,9.456)
 check(g.shortcut_open and h.player.position.z>8.8,"two way shortcut")
 await go(-14.992,9.51)
 look(g.C.POS[10])
 await snap("weststair")
 inspect(10)
 check(g.complete and g.mode=="ending","chapter complete")
 return
