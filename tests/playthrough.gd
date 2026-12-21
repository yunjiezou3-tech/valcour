extends SceneTree
func _initialize():call_deferred("run")

func run():
 var hub=load("res://collection.tscn").instantiate()
 hub.testing=true
 hub.folder="user://playthrough-%d/"%OS.get_process_id()
 DirAccess.make_dir_recursive_absolute(hub.folder)
 root.add_child(hub)
 await process_frame
 hub.click("primary")
 var total=0
 for i in hub.Chapters.ids():
  for j in 8:await process_frame
  var chapter=hub.current
  if chapter==null or chapter.mode!="intro" or (i>1 and not chapter.inherited):
   push_error("Failed to enter with previous record "+str(i))
   quit(1)
   return
  print("CHAPTER ",i," PREVIOUS PHOTOS ",chapter.legacy.size() if i>1 else 0)
  if DisplayServer.get_name()!="headless" and i>1 and chapter.legacy.size()!=(i-1)*4:
   push_error("Missing inherited photograph")
   quit(1)
   return
  var suite=load(OS.get_cmdline_user_args()[0].path_join("part%d.gd"%i))
  if not suite:
   quit(1)
   return
  var runner=suite.new()
  await runner.run(chapter)
  total+=runner.count
  print("FINISHED ",i," CHECKS ",runner.count," FAILURES ",runner.failures)
  if not runner.failures.is_empty() or not chapter.complete:
   quit(1)
   return
  runner.key(KEY_ENTER)
 for k in 9:await process_frame
 hub.ambience.stop()
 # --fixed-fps accelerates the scene clock. The audio mixer uses wall time.
 var deadline=Time.get_ticks_msec()+650
 while Time.get_ticks_msec()<deadline:
  OS.delay_msec(5)
  await process_frame
 print("TOTAL ",total," PROGRESS ",hub.progress)
 quit(0 if hub.progress.count(2)==hub.Chapters.total() and hub.current==null else 1)
