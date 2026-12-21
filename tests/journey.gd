extends SceneTree

var game
var video
var failed=[]
var total=0
func _initialize():call_deferred("run")
func expect(ok,why):
 total+=1
 if ok:print("PASS ",why)
 else:
  push_error(why)
  failed.append(why)
func wait_for_load():
 for n in 6:await process_frame
 for n in 200:
  if not game.busy:break
  await process_frame
func snap(id):
 if not video:return
 await create_timer(.22).timeout
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(game.folder+"bell_"+id+".png")
func key(k):
 var ev=InputEventKey.new()
 ev.pressed=true
 ev.keycode=k
 ev.set_meta("walkthrough",true)
 if game.current!=null:game.current._input(ev)
 else:game._input(ev)
func finish_for_transition(i):
 var g=game.current
 g.complete=true
 if i==1:
  g.gate=true
  g.registered=true
  g.letter_read=true
  g.opened=true
 elif i==2:g.optional=true
 else:g.hung=true
 g.store_case()
 g.switch("ending")

func run():
 video=DisplayServer.get_name()!="headless"
 game=load("res://collection.tscn").instantiate()
 game.folder="user://journey-%d/"%OS.get_process_id()
 DirAccess.make_dir_recursive_absolute(game.folder)
 game.testing=true
 root.add_child(game)
 await wait_for_load()
 await snap("menu")
 expect(game.selected==1 and game.current==null and not game.busy,"first launch")
 key(KEY_2)
 await snap("menu2")
 key(KEY_3)
 await snap("menu3")
 key(KEY_1)
 key(KEY_ENTER)
 await wait_for_load()
 expect(game.current!=null and game.current.mode=="intro","prologue")
 await snap("intro1")
 key(KEY_E)
 expect(game.current.mode=="play" and not game.current.gate,"prologue world")
 var px=Image.create(24,24,false,Image.FORMAT_RGB8)
 px.fill(Color("be8e5e"))
 px.save_png(game.folder+"exhibit0.png")
 game.current.photos[0]=null
 finish_for_transition(1)
 await snap("done1")
 key(KEY_ENTER)
 await wait_for_load()
 expect(game.selected==2 and game.current.inherited and game.current.mode=="intro","first to second")
 if video:expect(game.current.legacy.has(0),"photo from prologue game")
 await snap("intro2")
 key(KEY_E)
 expect(game.current.mode=="play","west world")
 px.save_png(game.folder+"west1.png")
 game.current.photos[1]=null
 finish_for_transition(2)
 await snap("done2")
 key(KEY_ENTER)
 await wait_for_load()
 expect(game.selected==3 and game.current.inherited and game.current.optional and game.current.mode=="intro","second to third and optional evidence")
 if video:expect(game.current.legacy.has(0) and game.current.legacy.has(4),"both inherited photos")
 await snap("intro3")
 key(KEY_E)
 expect(game.current.mode=="play","upper world")
 finish_for_transition(3)
 await snap("done3")
 key(KEY_ENTER if game.Chapters.total()==3 else KEY_ESCAPE)
 await wait_for_load()
 expect(game.current==null and game.progress.slice(0,4)==[0,2,2,2] and game.can_rehearse,"third to index")
 await snap("all")
 key(KEY_P)
 await wait_for_load()
 expect(game.current.mode=="hooks" and game.current.practice,"rack review")
 key(KEY_ESCAPE)
 await wait_for_load()
 expect(game.current==null,"exit practice to selector")
 key(KEY_2)
 game.click("reset")
 await wait_for_load()
 expect(game.current.mode=="confirm","confirm before replacing save")
 key(KEY_ESCAPE)
 await wait_for_load()
 expect(game.current==null and game.progress[2]==2,"cancel reset")
 key(KEY_1)
 key(KEY_ENTER)
 await wait_for_load()
 expect(game.current.mode=="ending","reopen first ending")
 key(KEY_ENTER)
 await wait_for_load()
 expect(game.selected==2 and game.current.revisit and game.current.protected_run,"existing completion not overwritten")
 key(KEY_E)
 key(KEY_ESCAPE)
 game.current.action("restart")
 await create_timer(.48).timeout
 await wait_for_load()
 expect(game.current==null and game.progress[2]==2,"pause to index")
 key(KEY_1)
 key(KEY_R)
 await wait_for_load()
 expect(game.current.practice and game.current.mode=="intro","first chapter replay includes prologue")
 key(KEY_E)
 game.current.action("restart")
 await create_timer(.48).timeout
 await wait_for_load()
 expect(game.progress.slice(0,4)==[0,2,2,2],"replay write protection")
 var temp=ConfigFile.new()
 temp.load(game.path_for(2))
 temp.set_value("case","complete",false)
 temp.save(game.path_for(2))
 game.scan(true)
 expect(game.selected==2,"detect unfinished chapter")
 key(KEY_ENTER)
 await wait_for_load()
 expect(game.current.mode=="play" and not game.current.revisit,"continue chapter two")
 game.current.stop_audio()
 await create_timer(.53).timeout
 print("CHECKS ",total," FAILURES ",failed)
 quit(0 if failed.is_empty() else 1)
