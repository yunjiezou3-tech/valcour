extends Control

const Chapters=preload("res://chapters.gd")
const SERIF=preload("res://ui/Serif.ttf")
const SANS=preload("res://ui/Sans.ttf")
const IVORY=Color("f3e9d4")
const GOLD=Color("dbb782")
const GRAY=Color("b6b7ac")
const INK=Color("141610")
const EDGE=Color("c7a36866")
var buttons={}
var controller
var shade=GradientTexture2D.new()
var offset=Vector2.ZERO
var scale_ui=1.0
var mouse=Vector2.ZERO

func _ready():
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var ramp=Gradient.new()
 ramp.offsets=PackedFloat32Array([0,.28,.45,.66,1.])
 ramp.colors=PackedColorArray([Color("060908fb"),Color("080d0bf4"),Color("080d0bc2"),Color("060c0c22"),Color("080d0b34")])
 shade.gradient=ramp
 shade.fill_to=Vector2(1,0)
 shade.width=512
 shade.height=4

func pointer():
 return (get_local_mouse_position()-offset)/scale_ui
func hit():
 var p=pointer()
 for k in buttons:
  if buttons[k].has_point(p):return k
 return ""

func _process(_dt):
 if not visible:return
 if mouse!=pointer():queue_redraw()
func text_at(x,y,t,fs,c,width=700,alignment=0,use_serif=false):
 draw_string(SERIF if use_serif else SANS,Vector2(x,y),t,alignment,width,fs,c)

func line(x,y,u,v,c,w=1.0):
 draw_line(Vector2(x,y),Vector2(u,v),c,w,true)

func rose(cx,cy):
 var o=Vector2(cx,cy)
 for r in [31,26,10]:
  draw_arc(o,r,0,TAU,80,GOLD,1.15,true)
 for i in 8:
  draw_arc(o+Vector2.from_angle(i*TAU/8)*17.8,8.0,0,TAU,36,GOLD,1.15,true)

func option(id,x,y,w,t,primary=false):
 var h=62 if primary else 48
 var box=Rect2(x,y,w,h)
 buttons[id]=box
 var focus=box.has_point(mouse)
 if primary:
  draw_rect(box,IVORY if focus else GOLD)
 else:
  draw_rect(box,Color("94683669") if focus else Color("050808a3"))
  draw_rect(box,GOLD if focus else EDGE,false,1.2)
 text_at(x,y+h*.5+8,t,23 if primary else 19,INK if primary else (IVORY if focus else GRAY),w,1,primary)

func _draw():
 if not controller or size.x<=0 or size.y<=0:return
 buttons.clear()
 var id=controller.selected
 var entry=Chapters.ENTRIES[id]
 var plate=entry.plate
 var factor=maxf(size.x/plate.get_width(),size.y/plate.get_height())
 var extent=plate.get_size()*factor
 draw_texture_rect(plate,Rect2((size-extent)*.5,extent),false)
 draw_texture_rect(shade,Rect2(Vector2.ZERO,size),false)
 scale_ui=minf(size.x/1440.,size.y/900.)
 offset=(size-Vector2(1440,900)*scale_ui)*.5
 mouse=pointer()
 draw_set_transform(offset,0,Vector2.ONE*scale_ui)
 if controller.busy:
  text_at(112,438,Chapters.label(id),22,GOLD)
  text_at(108,511,("无邮票的信  ·  " if id==1 else "")+entry.name,47,IVORY,1040,0,true)
  line(112,553,522,553,EDGE)
  text_at(112,603,"正在载入现场 …",20,GRAY)
  return
 rose(134,102)
 line(187,102,320,102,EDGE,1.4)
 text_at(342,110,"V   A   L   C   O   U   R",20,GOLD,330,0,true)
 text_at(96,245,"哑  钟",106,IVORY,520,0,true)
 text_at(107,302,"瓦尔库尔堡    /    一八九六年失火案",21,GRAY)
 var first=clampi(id-1,1,maxi(1,Chapters.total()-2))
 for i in range(first,mini(first+3,Chapters.total()+1)):
  var info=Chapters.ENTRIES[i]
  var y=352+77*(i-first)
  var box=Rect2(102,y,542,69)
  buttons["row"+str(i)]=box
  var on=i==id
  var hover=box.has_point(mouse)
  var col=IVORY if on or hover else GRAY
  draw_rect(box,Color("6b50357f") if on else (Color("9f836032") if hover else Color("06080892")))
  if on:
   draw_rect(box,EDGE,false,1.3)
   draw_rect(Rect2(102,y,3,69),GOLD)
  text_at(126,y+43,info.roman,23,GOLD,43,0,true)
  text_at(179,y+43,"序章  /  第一章" if i==1 else Chapters.label(i),19,col,156)
  text_at(334,y+43,info.name,23,col,183,0,true)
  text_at(512,y+42,["未开始","调查中","已完成","无法读取"][controller.progress[i]],18,GOLD if on else GRAY,108,2)
 option("primary",102,603,542,controller.primary_title()+"     [ 回车 ]",true)
 var saved=controller.progress[id] in [1,2]
 if saved:
  option("revisit",102,685,270,"重访本章 · 不存档   [ R ]")
  option("reset",385,685,259,"重新开始本章 …")
 if id==1:
  option("skip",102,747,302,"直达第一章"+("   ·   不存档" if controller.progress[1] else ""))
 elif id==3 and controller.can_rehearse:option("hooks",102,747,302,"衣钩复盘     [ P ]")
 option("quit",487,747,157,"退出   [ Esc ]")
 text_at(104,851,controller.alert if controller.alert else "数字 1 – %d 选章     ·     回车进入     ·     F11 全屏"%Chapters.total(),18,GRAY)
 text_at(984,849,entry.roman+"     /     "+entry.subtitle,17,IVORY,360,2,true)
