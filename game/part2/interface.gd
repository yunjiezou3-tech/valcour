extends Control
const C=preload("res://part2/case.gd")
const W=Color("f0eada")
const G=Color("d9b078")
const S=Color("a7b0aa")
const AQUA=Color("a6efd8")
const CRIMSON=Color("e79971")
const DARK=Color("101516ef")
const LINE=Color("967e595f")
var print_plate=preload("res://pbr/Survey.jpg")
var paper_tex=preload("res://pbr/damaged_plaster_diff.jpg")
var brass=preload("res://pbr/rusty_metal_03_diff.jpg")
var leather=preload("res://pbr/brown_leather_diff.jpg")
var serif=preload("res://ui/Serif.ttf")
var sans=preload("res://ui/Sans.ttf")
var g
var buttons:Dictionary={}
var offset:=Vector2.ZERO
var zoom:=1.0
var mouse:=Vector2.ZERO

func _ready():
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func pointer():
 return (get_local_mouse_position()-offset)/zoom

func hit():
 for k in buttons:
  if buttons[k].has_point(pointer()):return k
 return ""

func txt(x,y,t,fs:=22,c:=W,w:=1200,align:=0,ser:=false):
 var ft=serif if ser else sans
 draw_string(ft,Vector2(x,y),t,align,w,fs,c)

func center(y,t,fs:=22,c:=W,ser:=false):
 txt(0,y,t,fs,c,1440,1,ser)

func line(x1,y1,x2,y2,c:=LINE,d:=1.0):
 draw_line(Vector2(x1,y1),Vector2(x2,y2),c,d,true)

func rect(x,y,w,h,c):
 draw_rect(Rect2(x,y,w,h),c)

func paragraph(x,y,w,t,fs:=24,space:=41,c:=W):
 for p in t.split("\n"):
  if p=="":
   y+=space*.56
   continue
  var row=""
  for ch in p:
   if sans.get_string_size(row+ch,0,-1,fs).x>w and not ch in "。！？：，」”’、…":
    txt(x,y,row,fs,c,w+55)
    y+=space
    row=""
   row+=ch
  txt(x,y,row,fs,c,w+55)
  y+=space
 return y

# Group a name or marked phrase into one run so it cannot break across rows.
# Text is static. Measure only on first use, also on low-end GPUs.
var ink_layouts={}
const INK_NAME=Color("f2c98c")
const INK_DETAIL=Color("a9dfd6")
func ink_layout(t,w,fs,space):
 var key=[t,w,fs,space]
 if ink_layouts.has(key):return ink_layouts[key]
 var runs=[]
 var dy=0.0
 for p in t.split("\n"):
  if p.is_empty():
   dy+=space*.45
   continue
  var dx=0.0
  var n=0
  while n<p.length():
   var part=p[n]
   var ink=0
   for word in C.NAMES_IN_INK:
    if p.substr(n,word.length())==word:
     part=word
     ink=1
     break
   if ink==0:
    for word in C.DETAILS_IN_INK:
     if p.substr(n,word.length())==word:
      part=word
      ink=2
      break
   var font=serif if ink==1 else sans
   var pts=fs+1 if ink==1 else fs
   var advance=font.get_string_size(part,0,-1,pts).x
   var need=advance
   if part in "「‘“（《":
    need+=fs
    for word in C.NAMES_IN_INK+C.DETAILS_IN_INK:
     if p.substr(n+1,word.length())==word:
      need=advance+(fs+1)*word.length()
      break
   if dx>0 and dx+need>w and not part in "。！？：，」”’、…）》":
    dx=0
    dy+=space
   if dx>0 and ink==0 and runs[-1][3]==0:
    runs[-1][2]+=part
   else:runs.append([dx,dy,part,ink,advance])
   dx+=advance
   n+=part.length()
  dy+=space
 ink_layouts[key]=runs
 return runs

func ink_text(x,y,w,t,fs:=23,space:=37):
 for run in ink_layout(t,w,fs,space):
  var kind=run[3]
  var dx=x+run[0]
  var dy=y+run[1]
  var color=INK_NAME if kind==1 else (INK_DETAIL if kind==2 else W)
  txt(dx,dy,run[2],fs+1 if kind==1 else fs,color,w+70,0,kind==1)
  if kind==2:line(dx,dy+5,dx+run[4],dy+5,Color(INK_DETAIL,.48),1.0)

func button(key,x,y,w,t,selected:=false,h:=52):
 var b=Rect2(x,y,w,h)
 buttons[key]=b
 var on=(not g.tests and b.has_point(mouse)) or selected
 draw_rect(b,Color("93744661") if on else Color("101617ac"))
 draw_rect(b,G if on else LINE,false,1.3)
 txt(x+4,y+h/2+8,t,21,W if on else S,w-8,1)

func paper(tag,title):
 rect(224,109,992,678,DARK)
 draw_rect(Rect2(235,120,970,656),LINE,false,1.15)
 txt(294,185,tag,19,G)
 line(294,207,1146,207)
 txt(294,281,title,42,W,840,0,true)
 line(294,684,1146,684)

func back(t:="返回现场"):
 button("back",894,703,252,t+"    [ E ]")

func ornament(x,y,s):
 for r in [s,.78*s,.33*s]:
  draw_arc(Vector2(x,y),r,0,TAU,64,G,1.35,true)
 for i in 8:
  var a=TAU*i/8
  draw_arc(Vector2(x,y)+Vector2.from_angle(a)*s*.51,.28*s,0,TAU,26,G,1.05,true)

func guide(y):
 rect(109,y,1222,54,Color("060b10c4"))
 center(y+35,"W 前进    S 后退    A 左移    D 右移     ｜     移动鼠标调整视野     ｜     E 调查    Q 手机    左键拍照    Tab 案卷    H 提示    Esc 暂停",19,Color("eee9dbdd"))

func field():
 if g.phone:
  var ex=offset.x/zoom
  var ey=offset.y/zoom
  rect(-ex,-ey,1440+ex*2,86+ey,Color("050b0cec"))
  rect(-ex,787,1440+ex*2,116+ey,Color("050b0cf2"))
  rect(-ex,86,66+ex,701,Color("050b0cec"))
  rect(1374,86,66+ex,701,Color("050b0cec"))
  txt(108,55,"VALCOUR    /    "+("外墙测绘" if g.target in [1,2,3] else "斜光取证"),22,AQUA)
  var minute=74+int(g.time_played/60)
  center(55,"%02d : %02d     •     RAW"%[(minute/60)%24,minute%60],19,W)
  txt(998,55,"已归档    %d  /  4"%g.photos.size(),20,W,280,2)
  draw_rect(Rect2(1300,37,40,19),W,false,1.8)
  rect(1304,41,24,11,AQUA)
  rect(1342,43,3,7,W)
  if g.target in [1,2,3]:
   var num=4-g.target
   for r in [86,103]:draw_arc(Vector2(720,450),r,0,TAU,88,Color("a2eee6a0"),1.3,true)
   for i in 8:
    var v=Vector2.from_angle(PI*i/4)
    draw_line(Vector2(720,450)+v*92,Vector2(720,450)+v*107,AQUA,2)
   rect(530,271,380,54,Color("061313ce"))
   center(309,"测绘标记　"+["I","II","III"][num-1]+"    /    "+C.NAMES[g.target],23,AQUA)
   for i in 3:rect(633+i*61,669,54,4,AQUA if i+1 in g.photos else S)
  else:
   for i in [-1,1]:
    for j in [-1,1]:
     var x=720+135*i
     var y=450+103*j
     line(x,y,x-26*i,y,AQUA,2.4)
     line(x,y,x,y-26*j,AQUA,2.4)
  if g.overlay:guide(818)
  else:center(850,"左键或空格拍摄      ·      Q 收起手机      ·      Tab 案卷",21,S)
 else:
  rect(35,33,utf_width(g.objective(),21)+63,53,Color("060b10bd"))
  rect(35,33,3,53,G)
  txt(62,68,g.objective(),21)
  rect(1140,33,261,53,Color("060b10bd"))
  txt(1161,67,"证据    %d / 4      [ Tab ]  案卷"%g.photos.size(),19,G)
  if g.overlay:guide(810)
 draw_circle(Vector2(720,450),3.5,Color("05050596"))
 draw_circle(Vector2(720,450),2.15,W)
 if g.target>=0:
  var msg=g.interact_hint()
  var w=utf_width(msg,22)+54
  rect(720-w*.5,585,w,50,Color("0a1012de"))
  center(619,msg,22,AQUA if g.phone else W)
  if not g.phone:draw_arc(Vector2(720,450),10,0,TAU,32,G,1.9,true)
 if g.toast_time>0:
  var w=utf_width(g.toast,22)+56
  var base=705
  rect(720-w*.5,base,w,49,Color("070a0de3"))
  center(base+33,g.toast,22,G)

 elif g.thought_id>=0 and not g.phone:
  var age=g.thought_time
  var fade=smoothstep(0.0,.48,age)*(1.0-smoothstep(g.THOUGHT_DURATION-1.0,g.THOUGHT_DURATION,age))
  var question=C.THOUGHTS[g.thought_id]
  var width=serif.get_string_size(question,0,-1,27).x
  var left=720-width*.5-47
  rect(left,686,width+94,71,Color(.024,.036,.042,.79*fade))
  for sign_x in [-1,1]:
   var px=720+sign_x*(width*.5+24)
   line(px,713,px,731,Color(G,fade),1.7)
  center(731,question,27,Color(W,fade),true)

func questions():
 if g.thought_ids.is_empty():
  center(457,"调查时想到的问题会记在这里。",23,S)
  return
 for j in g.thought_ids.size():
  var id=g.thought_ids[j]
  var y=338+j*92
  txt(165,y,C.THOUGHT_SOURCES[id],21,G,194)
  txt(383,y,C.THOUGHTS[id],25,W,891,0,true)
  if j+1<g.thought_ids.size():line(161,y+39,1262,y+39)

func utf_width(t,fs):
 return sans.get_string_size(t,0,-1,fs).x

func title_view():
 ornament(168,147,39)
 line(236,147,533,147,G)
 txt(123,278,"哑  钟",102,W,518,0,true)
 txt(131,335,"V   A   L   C   O   U   R",27,G,587,0,true)
 txt(132,428,"第二章    /    缺失的书页",34,W,631,0,true)
 txt(133,481,"已接续第一章  ·  照片 %d / 4"%g.legacy.size() if g.inherited else "西翼    ·    雨廊与旧图书馆",20,S)
 var y=505 if g.saved else 539
 if g.saved:
  button("resume",133,y,354,"继续调查      [ 回车 ]",true,53)
  button("revisit",133,y+63,354,"重访第二章   ·   不存档     [ R ]",false,53)
  y+=126
 button("new",133,y,354,"重玩第二章      [ 2 ]" if g.saved else "进入第二章      [ 回车 ]",not g.saved,53)
 button("quit",133,y+63,164,"退出")
 txt(922,841,"II    /    THE MISSING LEAVES",17,S,420,2,true)

func desk(tag,title):
 rect(114,63,1212,770,DARK)
 draw_rect(Rect2(125,74,1190,748),LINE,false,1.26)
 txt(177,126,tag,19,G)
 txt(174,196,title,37,W,1024,0,true)
 line(175,221,1262,221)
 line(175,718,1262,718)
 button("out",176,746,208,"返回    [ Esc ]")
 button("help",404,746,167,"提示    [ H ]",g.help_on)

func status(usual):
 center(692,g.hint() if g.help_on else (g.feedback if g.feedback else usual),20,AQUA if g.help_on else (CRIMSON if g.feedback else S))

func stroke(points,col,w=2.0):
 draw_polyline(PackedVector2Array(points),col,w,true)

func leaf(x,y,a,c):
 var v=Vector2.from_angle(a)
 var n=Vector2(-v.y,v.x)
 var o=Vector2(x,y)
 draw_colored_polygon(PackedVector2Array([o,o+v*8+n*5,o+v*20,o+v*11-n*5]),c)
 draw_line(o,o+v*17,Color("d0b986"),1,true)

func treehalf(x,y,k,c):
 # The cut passes through forked roots, in register only for consecutive bindings.
 var m=Vector2(x,y)
 if k==0:
  for s in [-1,1]:
   stroke([m+Vector2(9*s,0),m+Vector2(3*s,-29),m+Vector2(16*s,-54),m+Vector2(29*s,-72)],c,3.6)
   for j in range(4):
    var b=m+Vector2(s*(25+j*14),-66+j*9)
    stroke([m+Vector2(s*4,-19-j*3),b+Vector2(-s*8,12),b],c,2.1)
    leaf(b.x,b.y,-1.8+j*.27,c)
    leaf(b.x,b.y+.7,-.291 if s==1 else PI+.22,c)
   stroke([m+Vector2(4*s,-27),m+Vector2(s*34,-14),m+Vector2(s*74,-21)],c,2.4)
   leaf(x+74*s,y-21,-.7 if s==1 else PI+.7,c)
  line(x,y-29,x,y-75,c,3.)
  leaf(x,y-73,-1.56,c)
 else:
  for s in [-1,1]:
   stroke([m+Vector2(9*s,0),m+Vector2(14*s,18),m+Vector2(59*s,28),m+Vector2(85*s,44)],c,3.)
   for j in range(4):
    stroke([m+Vector2(9*s,0),m+Vector2(s*(7+j*9),22+j*4),m+Vector2(s*(13+j*13),66-j*7),m+Vector2(s*(9+j*17),79-j*8)],c,2)
   line(x,y+4,x+s*3,y+89,c,1.6)

func riverhalf(x,y,k,c):
 for j in [-2,-1,0,1,2]:
  var pts=[]
  for v in range(25):
   var u=(v/24.0-1 if k==1 else v/24.0)
   pts.append(Vector2(x+sin(u*4.92)*28+j*(16+5*u),y+u*88))
  stroke(pts,c,3.1 if abs(j)==2 else 1.3)
 for j in range(3):
  var a=x+(60 if k==1 else -81)+7*j
  var b=y+(-33 if k==1 else 73)-j*13
  stroke([Vector2(a,b),Vector2(a+7,b-3),Vector2(a+14,b+1),Vector2(a+21,b-3),Vector2(a+28,b)],c,1.6)

func binding():
 desk("西库    /    整理年册","拼合被裁开的水印")
 for i in range(4):
  var x=179+i%2*332
  var y=278+int(i/2)*159
  var id=g.phase[i]
  var hot=g.selected==i
  var b=Rect2(x,y,315,151)
  buttons["bin"+str(i)]=b
  draw_texture_rect(leather,b,false,Color("856054"))
  draw_rect(b,AQUA if hot else (G if i==g.cursor or b.has_point(mouse) else LINE),false,3)
  var paperbox=Rect2(x+84,y+12,219,127)
  draw_rect(paperbox,Color("e7c795"))
  draw_texture_rect(paper_tex,paperbox,false,Color(1,.85,.59,.22))
  var base=y+126 if id<2 else y+21
  var ink=Color("3e3730")
  if id%2==0:treehalf(x+192,base,id,ink)
  else:riverhalf(x+192,base,id,ink)
  for j in 13:
   var sy=base+(4 if id<2 else -4)
   line(x+94+j*15,sy,x+103+j*15,sy,Color("784e36"),1)
  txt(x+14,y+47,"0"+str(i+1),22,G)
  txt(x+9,y+95,("1895" if id<2 else "1896"),21,W,71,0,true)
  if hot:txt(x+14,y+132,"待换",18,AQUA)
 txt(875,313,"装订工留下的规矩",25,G,360,0,true)
 paragraph(874,371,363,"左列是一棵树，右列是一条河。每列中，较早的年份在上。\n\n依次点击两本年册来交换位置。也可以按数字 1 至 4。",21,35)
 status("上下两册的印记应该连成一幅图。")
 button("check",956,746,305,"核对水印    [ 回车 ]",true)

func arch(x,y,broken,lit):
 var c=G if lit else S
 rect(x-36,y-71,72,71,Color("31474b"))
 draw_arc(Vector2(x,y-70),36,PI,TAU,34,c,2.7,true)
 for j in [-1,1]:line(x+36*j,y-70,x+36*j,y,c,2.7)
 line(x-41,y,x+41,y,c,4)
 line(x,y-106,x,y,c,2)
 for j in range(3):line(x-34,y-62+21*j,x+34,y-62+21*j,c)
 if broken:
  stroke([Vector2(x-24,y-99),Vector2(x-11,y-88),Vector2(x-17,y-81),Vector2(x-8,y-69)],CRIMSON,4.4)

func elevation(top):
 var y=363 if top else 553
 var outside=top and not g.mirrored
 txt(181,y-71,"雨廊" if top else "室内",26,G,133,0,true)
 txt(181,y-31,"南 → 北" if outside else "北 → 南",19,S)
 for j in 7:
  if not top and j==2:continue
  var x=381+128*j
  arch(x,y,(j==(4 if outside else 2) if top else false),top)
  if j in [0,3,6]:
   var q=(3-j/3) if outside else (j/3+1)
   for k in q:line(x-6*(q-1)+k*12,y+12,x-6*(q-1)+k*12,y+27,G,3)
 line(315,y+1,1215,y+1,LINE,1.7)

func measuring():
 desk("图书馆    /    铜折尺","哪一个窗位被遮住了？")
 elevation(true)
 elevation(false)
 for j in 7:
  var x=315+j*128
  button("win"+str(j),x,600,122,"%d"%int(j+1),g.cursor==j,43)
  if g.cursor>=j:
   rect(x,587,126,8,G)
   for k in range(7):line(x+18*k,586,x+18*k,592,Color("583917"))
 txt(177,631,"北端起量",21,W)
 status("先核对两侧刻线的方向，再用左右键展开折尺。每格宽 1.8 米。")
 button("reverse",624,746,302,"翻转外墙图    [ R ]",g.mirrored)
 button("mark",957,746,303,"压下定位销    [ 回车 ]",true)

func inkprint(loc,angle,col):
 var step_angle=angle*PI*.5
 var m=Transform2D(step_angle,loc)
 var a=[]
 for v in [Vector2(-12,-96),Vector2(0,-113),Vector2(12,-96)]:a.append(m*v)
 draw_colored_polygon(PackedVector2Array(a),col)
 for j in range(21):
  var r=8+j*2.34
  var pts=[]
  for k in range(108):
   var u=k*.058+.47+sin(j*.64)*.11
   var dist=r+sin(u*3+.5)*2.6+sin(u*.4+j*.37)*1.1
   var x=cos(u)*dist
   var y=sin(u)*dist*1.32
   var loc2=Vector2(-16+x+y*.18+3*sin(y*.076),3+y+.073*x)
   var nick=(j in [6,7,8,12] and k in [36,37,38,39]) or (j>9 and k%59 in [8,9]) or (j in [3,4] and k<22)
   if nick:
    if pts.size()>1:stroke(pts,col,1.32)
    pts=[]
   else:pts.append(m*loc2)
  if pts.size()>1:stroke(pts,col,1.32)
 for j in range(12):
  draw_line(m*Vector2(-112,-96+j*16),m*Vector2(-112,-87+j*16),col,2.1)
 for j in [[93,41,10.1],[102,49,4.6],[84,35,6.6],[111,38,3.1],[127,24,1.72],[93,16,1.88]]:
  draw_circle(m*Vector2(j[0],j[1]),j[2],col)
 draw_line(m*Vector2(74,-45),m*Vector2(124,-45),col,1.4)
 draw_line(m*Vector2(74,-36),m*Vector2(119,-36),col,1.1)

func lightbox():
 desk("夹道    /    透光台","叠合两组领餐单")
 var r=Rect2(183,244,652,410)
 draw_rect(r,Color("cfbe95"))
 draw_texture_rect(paper_tex,r,false,Color(1,.862,.67,.375))
 draw_rect(r,G,false,3)
 for i in 12:line(195+i*55,248,195+i*55,649,Color("9f876a4f"))
 for i in 7:line(188,282+i*55,830,282+i*55,Color("9f876a4f"))
 inkprint(Vector2(502,442),0,Color("153933ce"))
 inkprint(Vector2(502,442)+Vector2(g.band)*13,g.turn,Color("922e1acc"))
 txt(215,282,"VALCOUR    /    XI . 1896",17,Color("483721"),340,0,true)
 txt(208,629,"01 – 03",19,Color("153933"))
 txt(709,629,"04 – 06",19,Color("922e1a"))
 txt(875,292,"三张一组，纸面朝上。",23,G,364,0,true)
 paragraph(875,342,363,"红色印迹可以移动。拖动纸面，或按方向键。按 R 旋转。\n\n让指印、墨点与折痕全部重合。",20,32)
 for j in 4:button("mov"+str(j),878+j*91,513,81,["左","上","下","右"][j])
 button("rotate",878,585,354,"旋转纸张    [ R ]")
 status("纸上有一个标明朝向的三角。")
 button("pair",951,746,310,"透光核验    [ 回车 ]",true)

func deduction():
 desk("夹道    /    确认证据","这些记录能证明什么？")
 txt(179,288,"十一月二日至四日，厨房每天都写着零份。账上却每天发出六份饭钱。",23,S)
 txt(179,331,"六张领餐单的姓名各不相同，纸上的指印、折痕和墨点却完全重合。",23,S)
 for i in 3:
  button("ans"+str(i),203,378+i*86,1033,"[ %d ]     "%(i+1)+["六个孩子都在十一月二日那天遇害了。","有人把一张领餐单复制了六遍，冒领了饭钱。","六个孩子依次在同一张纸上按了手印。"][i],false,67)
 status("点击结论或按数字键。")

func lining():
 desk("旁证    /    退件簿","封底里还有一层")
 ink_text(182,305,425,C.READ[8],22,36)
 var r=Rect2(721,274,374,316)
 draw_texture_rect(leather,r,false,Color("863d34"))
 draw_rect(r,G,false,2.4)
 for i in 5:rect(1056,299+i*62,38,9,G)
 for i in [0,1]:
  draw_arc(Vector2(751,436),28+i*5,0,TAU,52,G,3,true)
 for i in 5:line(660,430+i*4,743,430+i*4,Color("cfb48278"))
 txt(828,448,"RETOURS",31,G,283,0,true)
 status("参考铜圈左侧的旧划痕。")
 button("lin0",732,746,249,"向左抽    [ ← ]")
 button("lin1",1004,746,249,"向右抽    [ → ]")

func preview(im,area):
 if im:
  draw_texture_rect(im,area,false)
 else:
  draw_rect(area,Color("213434"))
  txt(area.position.x,area.get_center().y,"留存文字记录",21,S,area.size.x,1)
 draw_rect(area,LINE,false,1.2)

func journal():
 rect(89,77,1262,748,DARK)
 txt(141,146,"调查案卷",34,W,347,0,true)
 txt(744,143,"瓦尔库尔堡     /     西翼    ·    1896",19,G,535,2)
 line(142,177,1298,177)
 for i in 9:
  button("doc"+str(i),139+i*130,201,121,["人物","年册","雨廊","厨房","折尺","领餐单","旁证","第一章","疑问"][i],g.page==i)
 var n=g.page
 if n==C.QUESTION_TAB:questions()
 elif n==0:
  txt(154,326,"母亲与女儿",28,G,430,0,true)
  ink_text(154,377,655,C.DOCS[0],21,32)
  line(855,304,855,668)
  txt(902,327,"当前任务",25,AQUA,331,0,true)
  paragraph(902,385,365,g.objective()+"\n\n"+g.hint(),20,32)
 elif n==7:
  var i=clampi(g.subpage-1,0,3)
  preview(g.legacy.get(i),Rect2(155,297,504,291))
  for j in 4:button("pic"+str(j+1),155+j*128,607,121,"0"+str(j+1),i==j)
  txt(709,323,C.PREV[i],29,G,510,0,true)
  ink_text(709,376,539,C.EVIDENCE[i],21,33)
 elif n==2 or n==3:
  var i=clampi(g.subpage,1,3) if n==2 else 4
  if i in g.photos:
   preview(g.photos[i],Rect2(151,296,519,300))
  else:txt(173,456,"尚未拍摄这个位置",24,S)
  if n==2:
   for j in range(3):button("pic"+str(j+1),150+j*177,616,163,["南端","中段","北端"][j],i==j+1)
  txt(711,325,C.NAMES[i],28,G,511,0,true)
  ink_text(712,370,540,C.DOCS[n] if (n==2 and g.panorama() or n==3 and 4 in g.photos) else (C.READ[i]+"\n\n"+g.objective()),21,34)
 else:
  var has_entry=[true,g.catalog,false,false,g.measured,g.proof,g.optional][n]
  txt(186,333,["","夹在封皮里的索引","","","尺上的定位孔","六份饭钱","退件簿的内封"][n] if has_entry else "尚未归档",29,G,809,0,true)
  ink_text(186,389,931,C.DOCS[n] if has_entry else ("可以在夹道内寻找退回来的书。" if n==6 and g.opened else g.objective()),23,38)
 line(143,701,1299,701)
 txt(146,763,"左右切换页签    ·    上下切换照片    ·    数字 1 至 9 直达页签",19,S)
 button("back",1001,728,282,"返回    [ Tab / Esc ]")

func _draw():
 if not g:return
 zoom=minf(size.x/1440.0,size.y/900.0)
 if zoom<=0:return
 offset=(size-Vector2(1440,900)*zoom)*.5
 draw_set_transform(offset,0,Vector2.ONE*zoom)
 buttons.clear()
 mouse=pointer()
 match g.mode:
  "title":title_view()
  "confirm":
   paper("瓦尔库尔堡   /   西翼","重新开始第二章？")
   paragraph(294,372,815,"重玩会替换第二章的调查进度。第一章的存档和照片将保留。")
   button("cancel",294,703,211,"返回    [ Esc ]")
   button("yes",882,703,263,"确认重玩    [ 回车 ]")
  "intro":
   paper("第二章    /    前情回顾"+("      ·      重访，不写入存档" if g.revisit else ""),"缺失的书页")
   ink_text(294,348,828,C.INTRO,22,36)
   button("back",854,703,292,"进入西库    [ E ]",true)
  "play":field()
  "read":
   paper("西翼    /    现场勘查",C.NAMES[g.read_id])
   ink_text(294,341,827,C.READ[g.read_id],22,35)
   if g.read_id==0:back("整理年册")
   else:
    if g.read_id in [1,2,3,4]:txt(294,741,"[ Q ]   举起手机",19,AQUA)
    back()
  "document":
   paper("归档    /    调查笔记",["","书柜移开了","","","折尺卡住了","六张一样的收据","倒着绣的梨枝"][g.paper_id])
   ink_text(294,346,828,C.DOCS[g.paper_id],22,36)
   if g.paper_id==5 and not g.optional:txt(294,738,"离开前，可以沿夹道翻一翻退回来的书。",19,S,586)
   back()
  "bind":binding()
  "rule":measuring()
  "light":lightbox()
  "infer":deduction()
  "spine":lining()
  "journal":journal()
  "ending":
   paper("第二章完    /    %02d 分 %02d 秒     ·    "%[int(g.time_played/60),int(g.time_played)%60]+("旁证已入卷" if g.optional else "仍可补查旁证"),"收件人")
   ink_text(294,348,829,C.ENDING,22,34)
   txt(1144-401,185,"本次重访未改动存档" if g.protected_run else ("存档已保留" if g.saved else "未能写入存档"),18,S,401,2)
   button("review",294,703,202,"复查现场   [ R ]")
   button("hub",514,703,213,"章节目录   [ Esc ]")
   button("advance",747,703,399,g.next_caption+"    [ 回车 ]",true)
  "pause":
   paper("VALCOUR   /   现场调查","暂停")
   txt(294,343,"W 前进    S 后退    A 左移    D 右移    ·    移动鼠标调整视野    ·    E 查看    ·    Q 手机",20,S)
   txt(294,382,"左键 / 空格 拍摄    ·    Tab 案卷    ·    F 手电    ·    H 提示    ·    G 隐藏或显示操作栏",20,S)
   button("quality",294,417,407,"画质    /    "+("精细" if g.hall.quality else "流畅"))
   button("volume",738,417,407,"音量    /    %d %%"%g.vol)
   button("sensitivity",294,490,407,"鼠标灵敏度    /    "+str(g.sensitivity))
   button("screen",738,490,407,"切换全屏    [ F11 ]")
   button("help",294,564,407,"调查提示    [ H ]")
   button("restart",738,564,407,"返回章节目录")
   button("quit",294,703,164,"退出游戏")
   button("back",890,703,255,"继续    [ Esc ]",true)
