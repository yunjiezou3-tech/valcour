extends Control
const C=preload("res://part3/case.gd")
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
  txt(108,55,"VALCOUR    /    "+"斜光取证",22,AQUA)
  var minute=87+int(g.time_played/60)
  center(55,"%02d : %02d     •     RAW"%[(minute/60)%24,minute%60],19,W)
  txt(998,55,"已归档    %d  /  4"%g.photos.size(),20,W,280,2)
  draw_rect(Rect2(1300,37,40,19),W,false,1.8)
  rect(1304,41,24,11,AQUA)
  rect(1342,43,3,7,W)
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
 txt(132,428,"第三章    /    没有主人的卧室",34,W,631,0,true)
 txt(133,481,"已接续第二章  ·  旧照 %d 张"%g.legacy.size() if g.inherited else "二层    ·    西寝室与东翼儿童房",20,S)
 var y=505 if g.saved else 539
 if g.saved:
  button("resume",133,y,354,"继续调查      [ 回车 ]",true,53)
  button("revisit",133,y+63,354,"重访第三章   ·   不存档     [ R ]",false,53)
  y+=126
 button("new",133,y,354,"重玩第三章      [ 2 ]" if g.saved else "进入第三章      [ 回车 ]",not g.saved,53)
 if g.can_replay:
  button("practice",133,y+63,354,"衣钩复盘      [ 3 ]",false,53)
  y+=63
 button("quit",133,y+63,164,"退出")
 txt(922,841,"III    /    THE VACANT ROOM",17,S,420,2,true)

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

func preview(im,area):
 if im:
  draw_texture_rect(im,area,false)
 else:
  draw_rect(area,Color("213434"))
  txt(area.position.x,area.get_center().y,"留存文字记录",21,S,area.size.x,1)
 draw_rect(area,LINE,false,1.2)

const INK=Color("35251c")
const RED=Color("822e20")
func stock(x,y,w,h):
 rect(x+7,y+8,w,h,Color("06080cba"))
 rect(x,y,w,h,Color("deb983"))
 draw_texture_rect(paper_tex,Rect2(x,y,w,h),false,Color("ffeace84"))
 draw_rect(Rect2(x+10,y+10,w-20,h-20),Color("6c4e3277"),false,1.2)
func crown(x,y,c):
 var pts=[Vector2(-124,-63),Vector2(-69,-23),Vector2(-47,-78),Vector2(-24,-38),Vector2(0,-91),Vector2(24,-38),Vector2(47,-78),Vector2(69,-23),Vector2(97,-45),Vector2(94,-8),Vector2(82,2),Vector2(76,43),Vector2(-103,43),Vector2(-124,-63)]
 for i in pts.size():pts[i]+=Vector2(x,y)
 stroke(pts,c,4)
 for j in [0,1]:
  line(x-105+j*2,y+17+j*13,x+79-j*2,y+17+j*13,c,3)
 for i in [-1,0,1]:
  draw_arc(Vector2(x-11+i*54,y-4),10,0,TAU,18,c,2.6,true)

func mirror_view():
 desk("西翼    /    斜光拓印","让镜中的印记与残联重合")
 var o=Vector2(515,443)
 draw_circle(o,215,Color("251c15"))
 draw_arc(o,211,0,TAU,156,G,4,true)
 draw_arc(o,202,0,TAU,156,LINE,1.8,true)
 draw_circle(o,199,Color("182728"))
 for i in 64:
  var v=Vector2.from_angle(TAU*i/64.)
  draw_line(o+v*187,o+v*200,LINE,1.4,true)
 var d=Vector2(g.shift)*21
 var marks=[Vector2(-126,-84),Vector2(0,-102),Vector2(104,72)]
 crown(o.x,o.y,Color("9d8664"))
 for p in marks:draw_arc(o+p,11,0,TAU,30,G,2.6,true)
 draw_set_transform(offset+(o+d)*zoom,g.rot*PI*.5,Vector2.ONE*zoom)
 crown(0,0,AQUA)
 for p in marks:draw_circle(p,5.6,AQUA)
 draw_set_transform(offset,0,Vector2.ONE*zoom)
 txt(858,301,"残联    /    甲四一号",23,G)
 paragraph(858,361,343,"右上角少了一块。下方两道金线，左边比右边长。\n\n拖动镜面或按方向键微调。",21,33)
 button("rotate",859,485,346,"旋转镜片    [ R ]")
 for i in 4:button("mov"+str(i),859+i*89,553,79,["左","上","下","右"][i])
 status("让三颗亮点同时落入金圈。")
 button("back",984,746,278,"检查印记    [ E ]",true)

func compare():
 if g.mode=="infer":
  desk("卷宗    /    同一份证词","两张纸放在一起，能确定哪件事？")
  txt(189,290,"十一月四日      19:35     甲四一号发出        /        20:40     韦伊声称目击伊莉丝出门",23,G)
  txt(189,340,"十一月五日      韦伊在笔录上签字。措辞和院董发出的底稿完全相同。",22,S)
  for i in 3:button("ans"+str(i),189,388+i*82,1040,["1     韦伊没有参与纵火，他被人冒用了姓名。","2     伯爵夫人在事发前就替韦伊编好了证词。","3     伯爵夫人给韦伊下了纵火的命令。"][i],false,65)
  status("选择一项有足够证据支持的判断。")
  return
 desk("并排核对    /    甲四一号","韦伊说自己亲眼看见的事，发生在几点？")
 stock(181,253,494,277)
 txt(211,306,"十一月四日    /    院董发件存根",22,RED,453,0,true)
 line(212,327,644,327,INK)
 paragraph(211,374,421,"19:35    发往韦伊    ·    明早照此答复\n\n「昨晚八点四十，我亲眼看见守钟人伊莉丝带着银器出了南门。」",21,32,INK)
 stock(737,253,503,277)
 txt(766,306,"十一月五日    /    韦伊的正式笔录",22,RED,460,0,true)
 line(770,327,1205,327,INK)
 paragraph(767,374,433,"「昨晚八点四十，我亲眼看见守钟人伊莉丝带着银器出了南门。从那时起，堡内再也没人见过她。」",21,33,INK)
 for i in 4:button("tim"+str(i),179+i*270,568,257,str(i+1)+"   "+C.CASES[i],g.case_id==i,63)
 status("选一件事，与传件盒压出的发件时间比对。")
 button("back",992,746,265,"核对    [ E ]",true)

func stitch(i,x,y):
 var a=[
  [[0,23],[0,6],[-19,-7],[-12,-19],[12,-19],[19,-7],[0,6],[15,21]],
  [[-24,0],[24,0],[12,15],[-12,15],[-24,0]],
  [[0,21],[0,-10],[-22,-21],[-16,0],[0,8],[19,-5],[22,-20],[0,-10]],
  [[-22,23],[-22,-23],[0,-6],[22,-23],[22,23],[0,8],[-22,23]],
  [[-15,22],[-15,-22],[-15,-6],[15,-6],[15,-22],[15,22],[15,9],[-15,9]],
  [[-20,-16],[20,-16],[13,12],[-13,12],[-20,-16],[20,-16],[25,-11],[24,1],[18,3]],
  [[0,-23],[20,0],[0,23],[-20,0],[0,-23]]][i]
 var pts=[]
 for p in a:pts.append(Vector2(x+p[0],y+p[1]))
 stroke(pts,RED,3)
func rack():
 desk("衣钩复盘    /    独立练习" if g.practice else "发衣室    /    七枚衣钩","把布签和斗篷挂回原位")
 button("rackfile",1000,143,259,"查阅案卷    [ Tab ]")
 var row=g.rack_row
 var first=g.chosen
 for r in 3:
  var cy=[373,497,586][r]
  var label=["图案","人名","整列"][r]
  txt(173,cy+8,label,22,G if r==row else S,88,1,true)
  if r==row:rect(176,cy-14,3,29,G)
 for i in 7:
  var x=276+i*141
  var selected=first==i
  var tag=g.signs[i]
  var kid=g.slots[i]
  var area=Rect2(x,299,128,137)
  var hover=not g.tests and area.has_point(mouse)
  var marked=selected and row!=1
  txt(x,273,"0"+str(i+1),21,AQUA if selected else G,128,1,true)
  stock(x,299,128,137)
  stitch(tag,x+64,350)
  line(x+25,389,x+103,389,Color("65422f88"))
  txt(x,416,C.MOTIF[tag],20,INK,128,1)
  buttons["sig"+str(i)]=area
  if marked or hover:
   draw_rect(area.grow(3.0),AQUA if marked else G,false,3.0)
  if marked:draw_circle(Vector2(x+112,315),5,RED)
  line(x+64,438,x+64,462,G if selected else LINE,2)
  button("kid"+str(i),x,462,128,"空钩" if kid<0 else C.CHILD[kid],selected and row!=0,68)
  button("col"+str(i),x,558,128,"换整列",selected and row==2,52)
  if selected and row!=0:draw_rect(Rect2(x,462,128,68),AQUA,false,2)
 line(175,638,1262,638)
 var desc=["图案","人名","整列"][row]
 var active="已选第 %d 列。"%[first+1] if row==2 else "已选第 %d 列的%s。"%[first+1,desc]
 status(active+"再选同一行的另一列，点原位取消。" if first>=0 else "点同一行的两格交换位置，换整列可保留配对。上下键选行，数字 1 至 7 选列。")
 button("undo",594,746,147,"撤销  [ Z ]")
 button("clear",762,746,151,"重置  [ R ]")
 button("back",983,746,279,"检查背板    [ E ]",true)

func evidence():
 var items=[
  ["发衣簿",C.CAPTIONS[2],g.practice or 6 in g.photos],
  ["秋千上的字条","「"+C.SWING_CLUE+"」",g.practice or g.note],
  ["铜管纸签背面",C.PIPE_CLUE,g.practice or g.pipe_note]]
 for j in 3:
  var record=items[j]
  var y=[250,437,564][j]
  txt(177,y,"0"+str(j+1),18,G)
  txt(177,y+43,record[0],23,W,230,0,true)
  if record[2]:ink_text(416,y+6,799,record[1].replace("\n\n","\n"),22,33)
  else:txt(417,y+24,"尚未收录",21,S)
  if j<2:line(173,[394,523][j],1260,[394,523][j])
func rack_notes():
 rect(114,63,1212,770,DARK)
 draw_rect(Rect2(125,74,1190,748),LINE,false,1.25)
 txt(173,163,"案卷    /    发衣记录",34,W,741,0,true)
 line(173,197,1260,197)
 evidence()
 line(173,709,1260,709)
 txt(173,780,"复盘时可查阅全部记录。" if g.practice else "只收录在现场找到的记录。",20,S)
 button("rackfile",919,746,345,"回到衣钩    [ Tab / Esc ]")

func edge():
 var scan=g.mode=="copy"
 desk("勘查机    /    箱签模板    ·    自动预览" if scan else "发衣室    /    木框","原片明明拍全了。再看一遍副本。" if scan else "纸的上端还压在木框里")
 var y=134+g.pull*23
 stock(275,y,647,365)
 for i in 6:
  var x=353+i*94
  draw_circle(Vector2(x,y+26),6,INK)
  draw_arc(Vector2(x,y+26),8,0,TAU,21,RED,1.1,true)
 txt(341,y+108,"我绝不",37,RED,530,0,true)
 txt(341,y+173,"同意把露易丝交给东河纺厂。",31,INK,564,0,true)
 line(340,y+203,861,y+203,Color("6a372c70"))
 txt(601,y+268,"伊莉丝·洛朗",31,INK,280,0,true)
 txt(612,y+317,"十一月二日",21,INK)
 rect(264,91,684,174,Color("0e1315"))
 txt(177,126,"勘查机    /    箱签模板    ·    自动预览" if scan else "发衣室    /    木框",19,G)
 txt(174,196,"原片明明拍全了。再看一遍副本。" if scan else "纸的上端还压在木框里",37,W,1024,0,true)
 line(175,221,1262,221)
 rect(234,236,730,36,Color("174342") if scan else Color("5a3d28"))
 if not scan:draw_texture_rect(leather,Rect2(234,236,730,36),false,Color("c59563bd"))
 line(235,272,963,272,AQUA if scan else G,3)
 for i in [247,951]:draw_circle(Vector2(i,253),5,G)
 txt(1000,315,"全幅复核" if scan else "纸边的针孔",25,G)
 paragraph(1000,373,217,"按住纸张往下拖，直到六个针孔全都露出来。",20,33,S)
 button("less",1000,512,220,"向上推  [ W ]")
 button("more",1000,578,220,"向下拉  [ S ]")
 status("自动预览只保留了框下的部分。" if scan else "鼠标拖动、滚轮或上下方向键调节。")
 button("back",968,746,294,"保留整页    [ E ]" if scan else "检查原件    [ E ]",true)

func journal():
 rect(95,66,1250,767,DARK)
 for i in C.FILES.size():button("doc"+str(i),133+i*148,113,141,str(i+1)+"  "+C.FILES[i],g.page==i,61)
 var n=g.page
 var t=g.subpage
 var pair=n==3 and 0 in g.photos and 1 in g.photos and not g.proof
 if n==C.QUESTION_TAB:questions()
 elif n==4 and not g.hung:
  evidence()
 elif n in [2,6]:
  var old=n==6
  var i=t if old else C.LENSES[t]
  var album=g.legacy if old else g.photos
  var exists=album.has(i)
  var title=C.TAGS[t] if old else C.TITLES[t]
  if not old and not exists:title="待调查    /    "+C.NAMES[i]
  txt(151,254,title,32,W,1100,0,true)
  preview(album.get(i),Rect2(153,301,535,309))
  if old:
   paragraph(736,354,503,"从旧案调取的现场原图。\n\n按上下方向键可翻看其他照片。" if exists else "未读到这张旧照。\n\n旧案的摘要和总管的笔录可以随时查阅。",22,36)
  else:ink_text(736,330,515,C.CAPTIONS[t] if exists else g.objective(),22,35)
  for j in (8 if old else 4):
   button("pic"+str(j),152+j*69,630,60,str(j+1),t==j,45)
 else:
  txt(171,256,["瓦尔库尔堡    /    1896","总管的证词","","谁写了这份口供？","发衣记录","补充材料",""][n],33,W,1077,0,true)
  var body=""
  match n:
   0:body=C.HISTORY
   1:body=C.REPORT
   3:body=C.FINDING if g.proof else ("同一编号，分别留在卧室的两件东西上。\n\n把下联和次日的证词排在一起，就能知道有些话是谁先说的。" if pair else g.objective())
   4:body=C.FULL if g.unfolded else C.SIGNED
   5:body=("东河纺厂    /    厂牌三十六号，倒梨枝。十一月二日发出，收件人空白。" if g.optional else "转送联尚未入卷。卧室靠近床的那张小桌上，有一只退件箱。")+"\n\n"+("医务室    /    守钟人伊莉丝的左手腕有一处旧骨折。" if g.medical else "医务室的存根尚未入卷。留意儿童房里堆着药瓶的桌子。")+"\n\n"+("蓝线    /    伊莉丝把燕尾留给了露易丝。" if g.note else "秋千上好像留着什么。")
  ink_text(172,327,1043,body,23,39)
 line(143,701,1299,701)
 txt(146,763,"左右翻页    ·    上下切换照片    ·    数字 1 至 8 选择页签",19,S)
 if pair:button("pair",743,728,253,"并排核对    [ E ]",true)
 button("exit",1016,728,270,"返回    [ Tab / Esc ]")

func story(tag,title,body,label="返回现场"):
 paper(tag,title)
 ink_text(294,343,830,body,22,35)
 back(label)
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
   paper("瓦尔库尔堡   /   二层","重新开始第三章？")
   paragraph(294,372,815,"重新开始会替换第三章的调查进度。前两章的存档和照片都会保留。")
   button("cancel",294,703,211,"返回    [ Esc ]")
   button("yes",882,703,263,"确认重玩    [ 回车 ]")
  "intro":story("第三章    /    西梯"+("      ·      重访，不写入存档" if g.revisit else ""),"没有主人的卧室",C.INTRO,"上楼")
  "play":field()
  "read":
   var id=g.read_id
   story("二层    /    现场勘查",C.NAMES[id],g.observation(id),"调整镜面" if id==1 and not g.ready_mirror else "返回现场")
   if id in [0,1,6] and g.can_shoot(id):txt(294,741,"[ Q ]   举起手机",19,AQUA)
  "mirror":mirror_view()
  "timeline","infer":compare()
  "hooks":rack()
  "rack_notes":rack_notes()
  "replayed":
   paper("衣钩复盘    /    已完成","背板松开了")
   paragraph(294,357,807,"六件斗篷都找到了主人。空钩下面，木板翘起一角。\n\n这次复盘没有改动你的通关记录和照片。")
   button("again",294,703,210,"再试一次")
   back("返回目录")
  "paper","copy":edge()
  "journal":journal()
  "silk":story("西翼    /    拉索","帘子合上了","刚才还能看见床上的信。\n\n我摸了摸床脚的拉绳。绳子绷得很紧，磨下来的麻絮粘了我一手。另一头穿过墙，绕在传件盒的滚轮上。")
  "finding":story("已查明    /    证词的来历","早了六十五分钟",C.FINDING,"取下栅门钥匙")
  "signed":story("燕尾    /    寄送授权","她亲手签了字",C.SIGNED,"抽出纸页")
  "full":
   story("燕尾    /    全幅","她说的是另一句话",C.FULL,"返回现场")
   if not g.verified:txt(294,740,"[ Q ]    举起手机，拍下整页",19,AQUA)
  "number":
   story("离线归档    /    预览已撤回","手机也裁掉了那三个字","原片保留了她写下的每一个字。\n\n归档副本却只剩下「同意把露易丝交给东河纺厂」。\n\n副本下方还有一行刚填好的小字。\n\n「已按箱签模板裁切　　复核人　17」\n\n那是我的工号。","收起手机")
  "return":story("高廊    /    断电","楼下的灯还亮着",C.RETURN)
  "ending":
   paper("第三章完    /    %02d 分 %02d 秒     ·    旁证 %d / 2"%[int(g.time_played/60),int(g.time_played)%60,int(g.optional)+int(g.medical)],"必须本人到场")
   ink_text(294,336,831,C.ENDING,22,31)
   button("review",294,703,216,"复查现场    [ R ]")
   txt(516,739,"本次重访未改动存档" if g.protected_run else ("存档已保留" if g.saved else "未能写入存档"),17,S)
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
