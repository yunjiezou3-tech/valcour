extends Control
const C=preload("res://part1/case.gd")
const W=Color("f0eada")
const G=Color("d9b078")
const S=Color("a7b0aa")
const AQUA=Color("a6efd8")
const CRIMSON=Color("e79971")
const DARK=Color("101516ef")
const LINE=Color("967e595f")
var plate=preload("res://ui/plate.jpg")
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
   var need=advance+fs if part in "「‘“（《" else advance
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
 var on=b.has_point(mouse) or selected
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

func title_view():
 ornament(171,155,40)
 line(240,155,506,155,G)
 txt(125,291,"哑  钟",104,W,560,0,true)
 txt(134,349,"V   A   L   C   O   U   R",28,G,530,0,true)
 txt(134,429,"序章    无邮票的信     /     第一章    哑钟",23,W)
 txt(134,472,"北境档案馆    ·    1896 年失火案",19,S)
 var y=505 if g.saved else 535
 if g.saved:
  button("resume",133,y,348,"继续调查     [ 回车 ]",true,53)
  button("practice",133,y+63,348,"重访第一章   ·   不存档     [ R ]",false,53)
  y+=126
 button("start",133,y,348,("从序章重新开始" if g.saved else "从序章开始     [ 回车 ]"),not g.saved,53)
 button("chapter",133,y+63,348,"直接进入第一章     [ 1 ]",false,53)
 button("quit",133,y+126,150,"退出",false,49)
 txt(959,838,"I     /     THE SILENT BELL",17,S,395,2,true)

func guide(y):
 rect(109,y,1222,54,Color("060b10c4"))
 center(y+35,"W 前进    S 后退    A 左移    D 右移     ｜     移动鼠标调整视野     ｜     E 调查    Q 手机    左键拍照    Tab 相册    H 提示    Esc 暂停",19,Color("eee9dbdd"))

func viewfinder():
 # Same vertical FOV for the archival plate and this camera, also in ultrawide.
 var height=size.y/zoom
 var frame=Vector2(height*1.6,height)
 var dst=Rect2(Vector2(720,450)-frame*.5,frame).intersection(Rect2(66,86,1308,701))
 var src=Rect2((dst.position-Vector2(720,450)+frame*.5)*800/height,dst.size*800/height)
 draw_texture_rect_region(plate,dst,src,Color(1,.92,.73,.29 if not g.perfect() else .10))
 for i in 3:
  var ref=g.reference(i)
  var real=g.mark_point(i)
  var ok=g.aligned(i)
  var col=AQUA if ok else W
  draw_circle(ref,39,Color("08111456"))
  draw_arc(ref,39,0,TAU,48,col,2.2,true)
  for j in 4:
   var v=Vector2.from_angle(j*PI*.5)
   draw_line(ref+v*30,ref+v*46,col,1.7,true)
  if real.x>78 and real.x<1364 and real.y>91 and real.y<770:
   draw_arc(real,16,0,TAU,32,AQUA if ok else G,3,true)
   if not ok:draw_dashed_line(real,ref,Color("ebc898b0"),1.6,7,true,true)
 rect(509,720,422,46,Color("090e11d9"))
 center(750,g.advice(),20,AQUA if g.perfect() else G)

func field():
 if g.phone:
  var ex=offset.x/zoom
  var ey=offset.y/zoom
  rect(-ex,-ey,1440+ex*2,86+ey,Color("050b0cec"))
  rect(-ex,787,1440+ex*2,116+ey,Color("050b0cf2"))
  rect(-ex,86,66+ex,701,Color("050b0cec"))
  rect(1374,86,66+ex,701,Color("050b0cec"))
  txt(108,55,"VALCOUR    /    "+("旧照叠合" if g.aligning() else "斜光取证"),22,AQUA)
  var minute=74+int(g.time_played/60)
  center(55,"%02d : %02d     •     RAW"%[(minute/60)%24,minute%60],19,W)
  txt(998,55,"已归档    %d  /  4"%g.photos.size(),20,W,280,2)
  draw_rect(Rect2(1300,37,40,19),W,false,1.8)
  rect(1304,41,24,11,AQUA)
  rect(1342,43,3,7,W)
  if g.aligning():viewfinder()
  else:
   for i in [-1,1]:
    for j in [-1,1]:
     var x=720+135*i
     var y=450+103*j
     line(x,y,x-26*i,y,AQUA,2.4)
     line(x,y,x,y-26*j,AQUA,2.4)
  if g.overlay:guide(818)
  else:center(850,"左键或空格拍摄      ·      Q 收起手机      ·      Tab 相册",21,S)
 else:
  rect(35,33,utf_width(g.objective(),21)+63,53,Color("060b10bd"))
  rect(35,33,3,53,G)
  txt(62,68,g.objective(),21)
  rect(1140,33,261,53,Color("060b10bd"))
  txt(1161,67,"证据    %d / 4      [ Tab ]  相册"%g.photos.size(),19,G)
  if g.overlay:guide(810)
 draw_circle(Vector2(720,450),3.5,Color("05050596"))
 draw_circle(Vector2(720,450),2.15,W)
 if g.target>=0 and not g.aligning():
  var msg=g.interact_hint()
  var w=utf_width(msg,22)+54
  rect(720-w*.5,585,w,50,Color("0a1012de"))
  center(619,msg,22,AQUA if g.phone else W)
  if not g.phone:draw_arc(Vector2(720,450),10,0,TAU,32,G,1.9,true)
 if g.toast_time>0 and (not g.aligning() or g.toast==g.hint()):
  var w=utf_width(g.toast,22)+56
  var base=557 if g.aligning() else 705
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

func utf_width(t,fs):
 return sans.get_string_size(t,0,-1,fs).x

func album():
 rect(97,99,1246,706,DARK)
 txt(156,166,"现场相册",36,W,680,0,true)
 txt(804,165,"VALCOUR   /   案卷 N°  04",18,G,472,2)
 line(154,189,1281,189)
 for i in 7:
  var caption
  if i<4:caption=["账册底联","门卫交班单","修钟工单","钟室便笺"][i] if g.photos.has(i) else "未取证"
  else:caption=["信件与任务","总管笔录","疑问"][i-4]
  button("tab"+str(i),157+i*162,212,149,caption,g.page==i)
 if g.page==4:
  txt(158,321,g.objective(),23,G,1080)
  ink_text(157,369,1065,C.LETTER if g.letter_read else "柜台上有一封没有寄出的信。",21,30)
 elif g.page==5:
  if g.gate:
   ink_text(158,344,1030,C.REPORT,23,38)
  else:center(456,"进入礼拜堂后可查阅这份笔录。",22,S)
 elif g.page==6:
  if g.thought_ids.is_empty():center(456,"调查时想到的问题会记在这里。",23,S)
  for j in g.thought_ids.size():
   var idx=g.thought_ids[j]
   var y=343+j*90
   txt(161,y,C.THOUGHT_SOURCES[idx],21,G)
   txt(356,y,C.THOUGHTS[idx],25,W,898,0,true)
   if j+1<g.thought_ids.size():line(160,y+37,1260,y+37)
 elif g.page in g.photos:
  var i=g.page
  var im=g.photos[i]
  if im:
   var scale_factor=minf(514.0/im.get_width(),315.0/im.get_height())
   var dim=im.get_size()*scale_factor
   var p=Rect2(Vector2(417,466)-dim*.5,dim)
   draw_texture_rect(im,p,false)
   draw_rect(p,LINE,false,1.4)
  txt(164,664,"底片  %02d       /       "%(i+1)+C.TIMES[i],21,AQUA)
  txt(716,344,C.TITLES[i],30,G,550,0,true)
  ink_text(716,389,523,C.EVIDENCE[i],21,32)
 else:
  center(420,"尚未拍摄",32,S,true)
  center(501,["在入口左边找摊开的账册。","中殿右墙边有一座落地钟。","西窗下，许多蜡烛围着一圈绳索。","北墙后面藏着一间钟室。"][g.page],23,W)
 line(154,697,1281,697)
 txt(156,750,"[ ← / → ]   切换记录",19,S)
 if g.mode=="journal" and g.photos.has(3) and g.return_to=="play":
  button("build",658,715,296,("查看推断" if g.links_done==2 else "还原案情")+"    [ C ]")
 button("back",996,715,279,"返回    [ Tab / Esc ]")


func deductions():
 var step=g.links_done
 paper("北钟室    /    还原案情       ·       %d  /  2"%(step+1),"银器的下落" if step==0 else "沉默的警钟")
 txt(294,346,C.LINK_QUESTIONS[step],27,W,840,0,true)
 line(294,379,1146,379)
 for i in 5:
  var x=294+(i%3)*294
  var y=414+int(i/3)*89
  var sel=i in g.link_selection
  button("doc"+str(i),x,y,262,"[ %d ]    "%(i+1)+C.LINK_LABELS[i],sel,69)
  if sel:rect(x+1,y+1,3,67,G)
 button("album",882,503,264,"查阅原件    [ Tab ]",false,69)
 var guide_text="选择两份证据互相印证。再次点击可以取消。"
 if step==1 and g.link_selection.is_empty():guide_text="已核实　收下银款的人，正是指认她的人。"
 center(640,g.feedback if g.feedback else guide_text,20,CRIMSON if g.feedback else (G if step==1 and g.link_selection.is_empty() else S))
 button("back",294,703,216,"离开    [ Esc ]")
 if g.link_from_pipe:button("transmit",837,703,309,"直接试听铜管    [ R ]")

func account():
 paper("第一章    /    我的推断","被嫁祸的守钟人")
 ink_text(294,330,831,C.FINDINGS,23,36)
 line(294,592,1146,592)
 txt(294,649,C.THEORY,26,INK_NAME,850,0,true)
 button("album",294,703,241,"查阅原件    [ Tab ]")
 button("forward",864,703,282,"试听铜管    [ E ]" if g.link_from_pipe else "返回现场    [ E ]",true)

func channel_point(c,r,k):
 return c+Vector2.from_angle(k*PI/4-PI/2)*r

func brass_lock():
 paper("北墙    /    铜制锁盘","让铜珠从顶端滚进圆心")
 var c=Vector2(505,481)
 draw_circle(c,165,Color("38251a"))
 draw_arc(c,165,0,TAU,96,G,3,true)
 var count=g.connected()
 for j in 32:
  draw_line(channel_point(c,151,j*.25),channel_point(c,159 if j%4==0 else 155,j*.25),G,1.3,true)
 for i in 3:
  var outer=145-i*42
  var inner=outer-42
  var hue=Color("936635") if i==g.slot else Color("68452a")
  draw_arc(c,(outer+inner)*.5,0,TAU,96,hue,40,true)
  draw_arc(c,outer,0,TAU,96,Color("d1a261"),1.3,true)
  for j in 8:
   draw_circle(channel_point(c,inner+6,j+.43),2.3,Color("382817"))
  var u=g.phase[i]
  var shift=g.SHIFT[i]
  var path=PackedVector2Array([channel_point(c,outer,u)])
  for k in range(25):path.append(channel_point(c,outer-20,u+shift*k/24.0))
  path.append(channel_point(c,inner,u+shift))
  draw_polyline(path,Color("171510"),14,true)
  draw_polyline(path,AQUA if i<count else Color("e5c189"),5.5,true)
  draw_circle(path[0],6.5,AQUA if i<count else W)
  draw_circle(path[-1],5,AQUA if i<count else G)
 draw_line(Vector2(505,304),Vector2(505,335),G,7,true)
 draw_circle(Vector2(505,309),10,W)
 if count==3:
  draw_circle(c,14,AQUA)
  var at=Vector2(505,309)
  if g.rolling>=0:
   var f=minf(2.999,g.rolling*2.7)
   var ring=int(f)
   var t=f-ring
   var r=145-ring*42
   if t<.23:at=channel_point(c,r-20*t/.23,g.phase[ring])
   elif t<.78:at=channel_point(c,r-20,g.phase[ring]+g.SHIFT[ring]*(t-.23)/.55)
   else:at=channel_point(c,r-20-(22 if ring<2 else 41)*(t-.78)/.22,g.phase[ring]+g.SHIFT[ring])
  draw_circle(at,10,Color("62401e"))
  draw_circle(at,8,G)
  draw_circle(at-Vector2(3,3),3,W)
 else:
  var inlet=0
  for i in count:inlet+=g.SHIFT[i]
  draw_circle(channel_point(c,145-count*42,inlet),9,Color("fff4ab"))
 for i in 3:
  var y=328+i*70
  txt(765,y+34,["外 环","中 环","内 环"][i],22,G if i==g.slot else S)
  button("dec"+str(i),856,y,124,"逆时针",g.slot==i)
  button("inc"+str(i),993,y,124,"顺时针",g.slot==i)
 txt(762,569,"上下选环，左右旋转。",20,S)
 txt(762,608,"浅绿色的铜槽已经接通。",20,AQUA)
 txt(762,653,g.feedback if g.feedback else ("通路已接好，可以放珠。" if count==3 else "先对准最上方的进珠口。"),19,CRIMSON if g.feedback else G)
 button("back",294,703,163,"离开")
 button("enter",897,703,246,"放珠    [ 回车 ]",count==3)

func transmitter():
 paper("北钟室    /    墙内传讯管","用同样的顺序敲三下")
 var state="看亮起的铜管，或听音高。示范结束后，按顺序敲击。"
 if g.replay>=0:state="正在示范。请记住哪三根铜管依次亮起。"
 elif g.feedback:state=g.feedback
 elif g.tune.size()>0:state="你敲了  "+"  ·  ".join(g.tune.map(func(x):return ["低音","中音","高音"][x]))
 center(352,state,22,G)
 for i in 3:
  var x=502+218*i
  var h=142-i*29
  var on=g.beat==i and g.pulse>0
  var col=AQUA if on else G
  if on:draw_circle(Vector2(x,467),85,Color("90f0d621"))
  rect(x-28,544-h,56,h,Color("6b4927"))
  rect(x-12,544-h,9,h,Color("a47d45"))
  rect(x-18,544-h,4,h,col)
  for j in [544-h,551-h,528,541]:line(x-35,j,x+35,j,col,4)
  button("pip"+str(i),x-86,575,172,["低音   [ 1 ]","中音   [ 2 ]","高音   [ 3 ]"][i],on)
 if g.reply<0:
  button("back",294,703,154,"离开")
  button("listen",851,703,295,"重听示范    [ R ]",false)
 else:center(739,"……",28,G)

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
   paper("瓦尔库尔堡    /    调查档案","重新开始调查？")
   paragraph(294,370,819,"开始后会替换本章存档。选择返回可以继续上次的调查。")
   button("cancel",294,703,202,"返回   [ Esc ]")
   button("yes",875,703,271,"确认开始    [ 回车 ]")
  "reveal":
   paper("序章    /    旧照叠合成功","藏在铜环下面")
   var box=Rect2(291,336,482,301)
   draw_texture_rect(plate,box,false)
   draw_rect(box,G,false,1.4)
   var focus=Vector2(569,577)
   draw_arc(focus,21,0,TAU,50,Color("efb769"),2.6,true)
   line(focus.x+20,focus.y,753,focus.y,G,1.6)
   paragraph(803,385,335,"三颗铜钉都没动过。\n\n旧照片里，右侧门环下方有一根短柄。现在它和门上的铁条锈成了一片。\n\n走近右侧门环，拨开暗闩。",20,32)
   back()
  "finding":
   paper("第一章    /    笔录有误","相差十分钟")
   ink_text(294,348,818,C.CONTRADICTION,24,41)
   back()
  "click":
   paper("第一章    /    北墙","铜珠落进了锁芯")
   paragraph(294,363,818,"锁开了，石板却没动。\n\n一根钢索从碑后伸出来，沿着右侧的墙一直通到落地钟。钟摆旁边有一只红柄。")
   back()
  "intro":
   paper("序章    /    入堡委托"+("      ·      重访，不写入存档" if g.protected_run else ""),"无邮票的信")
   ink_text(294,339,830,C.INTRO,21,34)
   button("back",875,703,271,"开始调查     [ E ]",true)
  "brief":
   paper("第一章    /    哑钟"+("      ·      重访，不写入存档" if g.practice else ""),"那晚，她还在堡里吗？")
   ink_text(294,342,819,C.BRIEF,23,36)
   button("back",875,703,271,"开始调查     [ E ]",true)
  "play":field()
  "journal","photo":album()
  "read":
   paper("现场检视     /     %02d"%(g.read_id+1),C.NAMES[g.read_id])
   ink_text(294,332,815,C.OBS[g.read_id],22,31 if g.read_id==4 else 36)
   if g.read_id<4 or g.read_id==4 and not g.registered:txt(294,744,"[ Q ]    直接举起手机",20,AQUA)
   if g.ready_to_compare():
    button("back",294,703,218,"离开    [ Esc ]")
    button("compare",866,703,280,"对照证词    [ E ]",true)
   else:back()
  "links":deductions()
  "account":account()
  "lock":brass_lock()
  "ring":transmitter()
  "compare":
   paper("南门案卷    /    证词对照","伊莉丝当晚的行踪")
   txt(294,348,"关于她的去向，哪两份记录互相矛盾？",27,W,844,0,true)
   line(294,379,1146,379)
   for i in 4:
    var x=294+(i%2)*440
    var y=410+int(i/2)*91
    button("src"+str(i),x,y,412,"[ %d ]    "%(i+1)+C.SOURCES[i],i in g.selections,70)
   center(643,g.feedback if g.feedback else "选出两份。可点击记录，也可按数字键。",20,CRIMSON if g.feedback else S)
   button("back",294,703,170,"离开")
   button("album",872,703,274,"查阅相册    [ Tab ]")
  "ending":
   paper("第一章完    /    调查用时    ·    %02d 分 %02d 秒"%[int(g.time_played/60),int(g.time_played)%60],"第四声")
   ink_text(294,333,824,C.ENDING,22,34)
   txt(1144-401,185,"本次重访未改动存档" if g.protected_run else ("存档已保留" if g.saved else "未能写入存档"),18,S,401,2)
   button("review",294,703,202,"复查现场   [ R ]")
   button("hub",514,703,213,"章节目录   [ Esc ]")
   button("advance",747,703,399,g.next_caption+"    [ 回车 ]",true)
  "pause":
   paper("VALCOUR   /   现场调查","暂停")
   txt(294,343,"W 前进    S 后退    A 左移    D 右移    ·    移动鼠标调整视野    ·    E 查看    ·    Q 手机",20,S)
   txt(294,382,"左键 / 空格 拍摄    ·    Tab 相册    ·    F 手电    ·    H 提示    ·    G 隐藏或显示操作栏",20,S)
   button("quality",294,417,407,"画质    /    "+("精细" if g.hall.quality else "流畅"))
   button("volume",738,417,407,"音量    /    %d %%"%g.vol)
   button("sensitivity",294,490,407,"鼠标灵敏度    /    "+str(g.sensitivity))
   button("screen",738,490,407,"切换全屏    [ F11 ]")
   button("help",294,564,407,"调查提示    [ H ]")
   button("restart",738,564,407,"返回章节目录")
   button("quit",294,703,164,"退出游戏")
   button("back",890,703,255,"继续    [ Esc ]",true)
