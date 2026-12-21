extends SceneTree
# Render the chapter selector backgrounds from the playable scenes.
func _initialize():call_deferred("run")
func run():
 var argv=OS.get_cmdline_user_args()
 var g=load("res://part%s/main.tscn"%argv[0]).instantiate()
 g.configure("user://",true,true)
 root.add_child(g)
 g.tests=true
 g.hud.hide()
 g.post.set_shader_parameter("title",0.0)
 g.post.set_shader_parameter("veil",0.0)
 match argv[0]:
  "1":
   g.hall.player.rotation.y=.21
   g.hall.camera.rotation.x=.094
  "2":
   g.hall.move_case(1)
   g.place_at(-13.612,6.22,Vector3(-13.52,2.485,-5.84))
   g.hall.player.rotation.y+=.206
  "3":
   g.place_at(-12.65,2.29,Vector3(-13.23,5.96,-4.145))
   g.hall.player.rotation.y+=.204
 for j in 52:await process_frame
 await RenderingServer.frame_post_draw
 var im=root.get_texture().get_image()
 print("CAPTURE ",argv[0]," ",im.get_size()," ",im.save_jpg(argv[1],.96))
 g.stop_audio()
 await create_timer(.4).timeout
 quit()
