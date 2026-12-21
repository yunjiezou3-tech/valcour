extends SceneTree

# Simulate upgrades without reading, writing or shipping anyone's actual progress.
func _initialize():call_deferred("run")
var failed=false
func check(ok,label):
 if ok:print("PASS ",label)
 else:
  failed=true
  push_error(label)

func run():
 var game=load("res://collection.tscn").instantiate()
 game.folder="user://upgrade-%d/"%Time.get_ticks_usec()
 DirAccess.make_dir_recursive_absolute(game.folder)
 game.testing=true
 root.add_child(game)
 await process_frame
 var first=ConfigFile.new()
 first.set_value("case","complete",true)
 first.set_value("case","photos",[0])
 first.save(game.path_for(1))
 var prior=ConfigFile.new()
 prior.set_value("case","schema",2)
 prior.set_value("case","complete",true)
 prior.set_value("case","optional",true)
 prior.save(game.path_for(2))
 game.scan(true)
 check(game.selected==3 and game.progress[1]==2,"legacy saves select the next chapter")
 check(game.path_for(1)==game.folder+"file01.cfg","legacy filename")
 for i in game.Chapters.ids():
  check(ResourceLoader.exists(game.Chapters.scene_path(i)),"registered scene %d"%i)
  check(game.Chapters.following(i)==(i+1 if i<game.Chapters.total() else 0),"continuous route %d"%i)
 # A future schema must not be overwritten by the older build.
 var future=ConfigFile.new()
 future.set_value("case","schema",99)
 future.save(game.path_for(3))
 var before=FileAccess.get_sha256(game.path_for(3))
 game.scan()
 check(game.progress[3]==3,"future format is read-only")
 game.click("primary")
 for j in 8:await process_frame
 check(game.current.protected_run,"read-only entry")
 check(game.current.inherited and game.current.optional,"prior clues still inherited")
 game.current.store_case()
 check(FileAccess.get_sha256(game.path_for(3))==before,"foreign schema preserved")
 game.current.action("hub")
 for j in 8:await process_frame
 game.ambience.stop()
 await create_timer(.4).timeout
 if not failed:print("UPGRADE OK")
 quit(1 if failed else 0)
