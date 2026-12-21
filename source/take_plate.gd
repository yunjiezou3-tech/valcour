extends SceneTree
var env
func _initialize():
 call_deferred("take")
func take():
 root.size=Vector2i(1280,800)
 env=load("res://part1/chapel.gd").new()
 root.add_child(env)
 env.build()
 env.camera.global_position=Vector3(0,1.624,11.38)
 env.camera.rotation.x=.104
 env.camera.fov=52
 env.torch.light_energy=2.2
 env.env.ambient_light_energy=.44
 var layer=CanvasLayer.new()
 root.add_child(layer)
 var filter=ColorRect.new()
 layer.add_child(filter)
 filter.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var mat=ShaderMaterial.new()
 var shader=Shader.new()
 shader.code="""shader_type canvas_item;
uniform sampler2D src:hint_screen_texture,filter_linear;
void fragment(){
 vec2 u=SCREEN_UV;
 float n=fract(sin(dot(floor(FRAGCOORD.xy),vec2(23.431,76.1)))*811.8);
 vec3 c=texture(src,u).rgb;
 float y=dot(c,vec3(.32,.53,.15));
 float v=1.0-smoothstep(.36,.72,length(u-.5))*.62;
 float stripe=step(.997,fract(sin(floor(u.x*900.))*7291.34))*.098;
 vec3 grey=vec3(1.,.886,.685)*(pow(max(.0,y),.6)*1.13+.09+(n-.5)*.10+stripe)*v;
 COLOR=vec4(grey,1.);
}"""
 mat.shader=shader
 filter.material=mat
 for i in 28:await process_frame
 await RenderingServer.frame_post_draw
 var im=root.get_texture().get_image()
 im.save_jpg(ProjectSettings.globalize_path("res://ui/plate.jpg"),.95)
 print(im.get_size())
 quit()
