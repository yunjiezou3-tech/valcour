"""Valcour. Generate meter-scale joinery, tracery, furnishings and moving assemblies in Blender."""
import bpy,bmesh,random,math,json
from math import sin,cos,pi,sqrt
from mathutils import Vector,Matrix,Euler
from pathlib import Path
from collections import defaultdict
from contextlib import contextmanager
here=Path(__file__).resolve().parent
root=here.parents[1]
chapter=root/'game'/here.name
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
scene.unit_settings.system='METRIC'
scene.unit_settings.scale_length=1.0
random.seed(1896)
U=random.uniform
pick=random.choice
# name, scan, tint, repeat length (m), metallic, roughness, normal scale, emission
M={}
def mat(n,f,c,s=1,m=0,r=.86,nrm=1,e=0):M[n]=[f,c,s,m,r,nrm,e]
mat('Block','medieval_blocks_02','aab5bc',2.25)
mat('Flag','monastery_stone_floor','b3bec7',2.65,0,.58,1.1)
mat('Lime','damaged_plaster','69686a',2.8)
mat('Char','damaged_plaster','2b2828',1.8)
mat('Stone','old_sandstone_02','b4aca2',1.62)
mat('Ash','old_sandstone_02','675f58',1.3)
mat('Oak','wood_table_worn','8b694d',.93)
mat('Dark','wood_cabinet_worn_long','7e6250',1.2)
mat('Burn','wood_table_worn','473d38',1.1)
mat('Plank','old_wooden_floor_02','8d7965',2.3)
mat('Iron','rusty_metal_03','696468',.8,.75,.73)
mat('Bronze','rusty_metal_03','f7c165',.65,.75,.54,.5)
mat('Gilt','brown_leather','ffe19c',.75,.76,.46,.38)
mat('Claret','brown_leather','b33d34',.35)
mat('Hide','brown_leather','8b7459',.45)
mat('Indigo','quatrefoil_jacquard_fabric','567f98',.3)
mat('Velvet','quatrefoil_jacquard_fabric','962b27',.38)
mat('Wire','wood_table_worn','ad9571',.22)
mat('Vellum','damaged_plaster','f8dd9d',.45)
mat('Wax','damaged_plaster','ffe7bb',.36,0,.55,.18)
mat('Glow','','ffc663',1,0,.9,0,6.5)
mat('Fire','','fff4c3',1,0,.9,0,9)
mat('Moss','damaged_plaster','374234',.52,0,.78,1.2)
mat('Sea','brown_leather','275457',.31,0,.51,.51)
mat('Wine','brown_leather','873128',.34,0,.46,.69)
mat('Tan','brown_leather','bf8457',.26,0,.61,.45)
mat('Slate','old_sandstone_02','444e5c',.91,0,.22,.4)
mat('Bone','damaged_plaster','fffbe0',.6,0,.59,.38,1.25)
mat('Sky','','2d445d',1,0,.9,0,1.4)
for n in ['Ration','Count','Survey','Plate','Atlas','Ticket','Quire','Louise','Elise','Return','Herald','Ledger','Note','Dial','Tablet','Carpet','Pane','Rose']:
 mat(n,n,'ffffff',1,.24 if n in ['Tablet','Dial'] else 0,.78,.32,1.85 if n=='Rose' else (1.3 if n=='Pane' else 0))
(here/'palette.json').write_text(json.dumps(M,indent=2))
(chapter/'palette.gd').write_text('extends RefCounted\nconst MATERIALS = '+json.dumps(M,indent=1)+'\n')
t=Matrix.Identity(4)
group='Hall'
batches={}
@contextmanager
def place(x=0,y=0,z=0,angle=0,rx=0,rz=0,tag=None):
 global group,t
 old=t;prev=group
 t=t @ Matrix.Translation((x,y,z)) @ Euler((rx,angle,rz),'ZXY').to_matrix().to_4x4()
 if tag:group=tag
 yield
 group=prev;t=old
def mesh(m,verts,faces,b=0,uv=None,smooth=False):
 # Joined by process, preserving islands across fitted joints.
 k=(group,m,b,smooth)
 V,F,A=batches.setdefault(k,([],[],[]))
 off=len(V)
 vs=[t@Vector(v) for v in verts]
 V.extend((v.x,-v.z,v.y) for v in vs)
 uoff=U(0,1);voff=U(0,1);s=M[m][2]
 for f in faces:
  F.append(tuple(i+off for i in f))
  if uv is not None:
   A.extend((uv[i][0],1-uv[i][1]) for i in f)
  else:
   p=vs[f[0]];N=(vs[f[1]]-p).cross(vs[f[-1]]-p)
   j=max(range(3),key=lambda a:abs(N[a]))
   for i in f:
    a=vs[i]
    A.append(((a.z if j==0 else a.x)/s+uoff,(-a.z if j==1 else a.y)/s+voff))
def box(m,x,y,z,w,h,d,b=.008):
 v=[(x+i*w/2,y+j*h/2,z+k*d/2) for k in (-1,1) for j in (-1,1) for i in (-1,1)]
 mesh(m,v,[(0,2,3,1),(4,5,7,6),(0,4,6,2),(1,3,7,5),(2,6,7,3),(0,1,5,4)],b)
def sheet(m,x,y,z,w,h,flat=False,curl=0,n=1):
 V=[];A=[];F=[]
 for j in range(n+1):
  for i in range(n+1):
   u=i/n;v=j/n; a=(u-.5)*w;c=(v-.5)*h
   e=curl*((2*u-1)**6*(.5+.5*cos(v*6))+sin(v*8+u)*.14+.25)
   V.append((x+a,y+e,z+c) if flat else (x+a,y-c,z+e)); A.append((u,v))
   q=len(V)-1
   if j*i:F.append((q-n-2,q-1,q,q-n-1))
 mesh(m,V,F,0,A,True)
def lathe(m,x,y,z,profile,N=32,rough=0,cap=True):
 V=[];F=[]
 for j,(h,r) in enumerate(profile):
  for i in range(N):
   a=i*2*pi/N;R=r*(1+rough*U(-1,1))
   V.append((x+R*cos(a),y+h,z+R*sin(a)))
   if j:
    p=(j-1)*N+i;q=(j-1)*N+(i+1)%N
    F.append((p,p+N,q+N,q))
 if cap:F.extend([tuple(range(N)),tuple(range(len(V)-1,len(V)-N-1,-1))])
 mesh(m,V,F,smooth=True)
def rod(m,p,q,r,n=12,r2=None):
 a=Vector(p);v=Vector(q)-a
 if v.length<1e-6:return
 v1=v.orthogonal().normalized();v2=v.normalized().cross(v1)
 V=[];F=[]
 for j in range(2):
  for i in range(n):
   A=i*2*pi/n;V.append(a+j*v+(r if not j or r2==None else r2)*(v1*cos(A)+v2*sin(A)))
   if j:F.append((i,(i+1)%n,(i+1)%n+n,i+n))
 F.extend([tuple(reversed(range(n))),tuple(range(n,n*2))])
 mesh(m,V,F,smooth=True)
def pipe(m,points,r,n=10,loop=False):
 p=list(map(Vector,points));V=[];F=[];L=len(p)
 for i,a in enumerate(p):
  axis=(p[(i+1)%L if loop else min(i+1,L-1)]-p[i-1 if loop else max(i-1,0)]).normalized()
  b=axis.orthogonal().normalized() if not i else (b-axis*axis.dot(b)).normalized()
  c=axis.cross(b)
  for j in range(n):
   th=j*2*pi/n;V.append(a+(cos(th)*b+sin(th)*c)*r)
   if loop or i:
    s=(i-1)%L*n;u=i*n;w=(j+1)%n
    F.append((s+j,s+w,u+w,u+j))
 mesh(m,V,F,smooth=True)
def ring(m,x,y,z,R,r,flat=False,N=52):
 pipe(m,[(x+R*cos(a),y+(0 if flat else R*sin(a)),z+(R*sin(a) if flat else 0)) for a in [i*2*pi/N for i in range(N)]],r,10,True)
def spin(m,x,y,z,r,h):
 lathe(m,x,y,z,[(dy*h,dr*r) for dy,dr in [(0,.74),(.04,.96),(.08,1),(.11,.65),(.19,.5),(.25,.8),(.3,.85),(.35,.58),(.37,.62),(.4,.44),(.74,.34),(.8,.78),(.85,.8),(.9,.48),(.94,.82),(1,.82)]],24)
def pointed(w,rise,base,N=32):
 return [(w*u,base+rise*sqrt(max(0,1-((abs(u)+.46)/1.46)**2))/.949,0) for u in (2*i/N-1 for i in range(N+1))]
def arch(w,rise,base,z,r,m='Stone'):
 for i in [-1,1]:rod(m,(w*i,0,z),(w*i,base,z),r,20)
 pipe(m,[(x,y,z) for x,y,_ in pointed(w,rise,base,48)],r,16)
def archblocks(w,rise,base,z,thick,depth,m='Stone'):
 p=pointed(w,rise,base,20); q=pointed(w+thick,rise+thick,base,20)
 for i in range(20):
  vv=[]
  for dx in (-1,1):
   for a,b in [(p[i],p[i+1]),(p[i+1],p[i]),(q[i+1],q[i]),(q[i],q[i+1])]:
    x,y,_=Vector(a).lerp(Vector(b),.006);vv.append((x,y,z+dx*depth*.5))
  mesh(m,vv,[(0,1,2,3),(7,6,5,4),(0,4,5,1),(1,5,6,2),(2,6,7,3),(3,7,4,0)],.008)
def column(x,z,h=3.72):
 for dx,dz,r in [(0,0,.215),(-.175,0,.10),(.175,0,.10),(0,-.175,.12),(0,.175,.12)]:
  lathe('Stone',x+dx,0,z+dz,[(0,r*1.6),(.22,r*1.6),(.27,r*1.45),(.32,r*1.54),(.39,r*1.18),(.42,r*1.23),(.48,r),(.56,r*.98),(h-.43,r*.96),(h-.4,r*1.17),(h-.33,r*1.12),(h-.21,r*1.52),(h-.15,r*1.66),(h-.09,r*1.48),(h,r*1.65)],32,.014)
 for y,w,h1 in [(.1,.83,.2),(h,.76,.1),(h+.13,.89,.14)]:box('Stone',x,y,z,w,h1,w,.018)
def window(w,base,z=0):
 # Deep reveal, stained lancets, stone mullions and diamond leading.
 for side in [-1,1]:
  u=side*w*.5
  for y in (1.13,base):box('Ash',u,y,z,w-.03,.06,.14)
  sheet('Pane',u,(base+1.14)/2,z-.018,w-.065,base-1.14)
  for j in range(1,5):box('Iron',u,1.13+(base-1.13)*j/5,z+.015,w,.024,.034,.003)
  for j in range(1,4):box('Iron',u+w*(j/4-.5),(1.13+base)/2,z+.015,.021,base-1.12,.035,.003)
  with place(u,1.1,z+.04):
   arch(w*.48,w*.58,base-1.1,0,.055)
   p=pointed(w*.455,w*.55,base-1.1)
   mesh('Pane',p,[tuple(reversed(range(len(p))))],0,[(x/w+.5,1-(y-base+1.1)/w) for x,y,_ in p])
 archblocks(w+.055,w*1.27,base,z+.048,.19,.23)
 arch(w+.04,w*1.28,base,z+.15,.055,'Ash')
 ring('Stone',0,base+.7*w,z+.085,.32*w,.061)
 with place(0,base+.7*w,z-.01):disc('Rose',.32*w)
 box('Stone',0,1.04,z+.06,w*2+.5,.17,.44,.023)
def disc(m,r,N=72):
 vs=[(0,0,0)]+[(r*cos(i*2*pi/N),r*sin(i*2*pi/N),0) for i in range(N)]
 mesh(m,vs,[(0,i+1,(i+1)%N+1) for i in range(N)],0,[(x/(r*2)+.5,.5-y/(2*r)) for x,y,_ in vs])
# Shell and rib vault
box('Flag',0,-.15,0,8.55,.3,14.14,.018)
box('Plank',0,-.153,-9.47,5.38,.3,4.94)
for side in [-1,1]:
 box('Block',4.39*side,3.67,0,.5,7.4,14.45)
 for y,w,h in [(.16,.32,.32),(.365,.37,.082),(.47,.26,.12),(3.81,.245,.2),(5.85,.28,.2)]:box('Ash',side*4.1,y,0,w,h,14)
 for z in [-6.63,-2.25,2.25,6.63]: column(side*3.87,z)
 for i,z in enumerate([-4.48,0,4.48]):
  with place(side*4.09,0,z,-side*pi/2):
   arch(1.92,2.33,3.83,.14,.114)
   if side==-1 or i!=1:window([.92,1.17,1.02][i],3.92,.043)
   else:
    archblocks(1.15,1.62,2.67,.08,.32,.29)
    for a in [-1,1]:spin('Ash',a*1.17,0,.15,.18,2.73)
for z in (-6.63,-2.25,2.25,6.63):
 for r,m,dz in [(.155,'Stone',0),(.074,'Ash',.175),(.074,'Ash',-.175)]:
  pipe(m,[(x,y,z+dz) for x,y,_ in pointed(3.88,3.32,3.82,52)],r,16)
for z in [-4.44,0,4.44]:
 for side in (-1,1):
  pipe('Stone',[(x,y,z+side*x*.573) for x,y,_ in pointed(3.88,3.32,3.82,52)],.093,14)
 lathe('Bronze',0,6.82,z,[(0,.04),(.08,.17),(.15,.3),(.23,.32),(.45,.25)])
p=pointed(4.29,3.59,3.91,52)
mesh('Lime',[(x,y,z) for x,y,_ in p for z in [-7.12,7.12]],[(i*2,i*2+2,i*2+3,i*2+1) for i in range(len(p)-1)])
for side in [-1,1]:box('Block',2.884*side,3.8,7.24,2.888,7.6,.48)
box('Block',0,5.065,7.24,2.891,5.078,.48)
for s in [-1,1]:box('Block',s*2.7,3.8,-7.23,3.03,7.6,.46)
box('Block',0,5.5,-7.23,2.41,4.04,.46)
box('Block',0,2.65,-12.18,5.56,5.4,.42)
box('Burn',0,5.16,-9.47,5.45,.34,5.04)
for side in [-1,1]:
 box('Char',side*2.86,2.5,-9.47,.42,5.05,4.99)
 box('Char',side*1.94,2.5,-7.34,1.53,5.05,.25)
 for z in (-8.13,-10.9):
  box('Burn',side*2.5,2.44,z,.25,5,.24,.018)
  rod('Burn',(side*2.48,3.2,z),(side*.94,4.98,z),.145,14)
for z in [-8.13,-9.48,-10.9]:box('Burn',0,4.81,z,5.32,.31,.26,.022)
with place(0,0,-11.89):window(.83,3.23,.03)
with place(0,0,-6.93):
 archblocks(1.19,1.6,2.43,0,.3,.5)
 arch(1.19,1.6,2.43,.22,.07,'Ash')
 for s in (-1,1):spin('Stone',1.36*s,0,.19,.255,2.48)
 with place(0,5.32,.13):
  disc('Rose',1.12)
  for r,b,m in [(1.13,.092,'Ash'),(1.22,.06,'Stone'),(.18,.045,'Bronze'),(1.31,.085,'Stone')]:ring(m,0,0,.087,r,b)
  for i in range(12):
   a=i*pi/6
   with place(rz=a):
    pipe('Ash',[(0,.16,.08),(-.152,.52,.08),(-.199,.84,.08),(0,1.1,.08),(.199,.84,.08),(.152,.52,.08)],.032,10,True)
    ring('Stone',0,.82,.08,.142,.029)
 with place(tag='Seal'):
  box('Ash',0,1.745,0,2.4,3.49,.24)
  for y,w,h in [(.2,2.35,.4),(.46,2.3,.098),(.55,1.96,.14),(2.34,2.08,.14),(2.47,2.22,.09)]:box('Stone',0,y,.15,w,h,.33,.018)
  for s in (-1,1):spin('Stone',.95*s,.63,.235,.126,1.65)
  box('Bronze',0,1.57,.19,1.72,1.018,.18,.025)
  sheet('Tablet',0,1.57,.284,1.61,.91)
  for x in (-.39,0,.39):
   rod('Bronze',(x,.86,.14),(x,.86,.32),.139,40)
   ring('Gilt',x,.86,.322,.105,.014)
   box('Iron',x,.86,.334,.028,.135,.016,.003)
  for a in [0,1,2]:ring('Bronze',0,2.86,.2,.165+.052*a,.022)
# Entrance: strapped oak, forged studs and knocker
with place(0,0,6.93,pi):
 archblocks(1.43,1.37,2.58,.08,.33,.36)
 for s in (-1,1):
  column(s*1.67,.07,2.52)
  with place(tag="GateW" if s==1 else "GateE"):
   for y in (.28,1.67,2.4):
    box('Iron',s*.85,y,-.19,1.16,.117,.07)
    for j in range(6):rod('Bronze',(s*(.37+j*.18),y,-.19),(s*(.37+j*.18),y,-.14),.026,12,.016)
   ring('Bronze',s*.24,1.25,-.105,.133,.024)
   rod('Iron',(s*.24,1.38,-.22),(s*.24,1.38,-.096),.073,24)
sheet('Carpet',0,.012,.18,1.81,11.55,True,.018,65)
for i in range(124):
 x=U(-.9,.9);z=pick([-5.59,5.95])
 rod(pick(['Wire','Hide']),(x,.014,z),(x+U(-.018,.018),.005,z+U(.038,.105)*(-1 if z<0 else 1)),U(.0018,.004),5)
def candle(x,y,z,h,r=.035,lit=True):
 lathe('Wax',x,y,z,[(0,r*1.17),(.018,r),(.05,r*.98),(h-.017,r),(h,r*1.04),(h+.003,r*.84),(h-.007,r*.66),(h-.009,.002)],20,.054)
 for j in range(5):
  a=U(0,6.28);l=U(.018,h*.72)
  lathe('Wax',x+r*cos(a),y+h-l,z+r*sin(a),[(0,.003),(.009,.006),(l,.004)],9,.14)
 rod('Burn',(x,y+h-.01,z),(x+.004,y+h+.013,z),.0028,8)
 if lit:lathe('Fire',x,y+h+.009,z,[(0,.006),(.013,.011),(.03,.009),(.06,.001)],14)
def stand(x,z,h,arms):
 spin('Bronze',x,.01,z,.149,h)
 for i in range(arms):
  a=i*2*pi/arms
  with place(x,h,z,a):
   pipe('Bronze',[(0,-.21,0),(.12,-.14,0),(.19,-.135,0),(.239,-.072,0),(.24,.024,0)],.018)
   lathe('Bronze',.24,.01,0,[(0,.022),(.035,.096),(.048,.099),(.051,.046)])
   candle(.24,.063,0,U(.136,.278))
 candle(x,h,z,.31,.054)
def folio(x,y,z,a,w,h,d,m=None):
 with place(x,y,z,a):
  m=m or pick(['Hide','Claret','Dark','Burn'])
  box('Vellum',0,h*.5,0,w-.016,h-.012,d-.015,.003)
  for s in (.004,h-.004):box(m,0,s,0,w,.009,d,.003)
  rod(m,(-w*.49,h*.5,-d/2),(-w*.49,h*.5,d/2),h*.5,18)
  for k in [-.4,-.29,.27,.38]:rod('Bronze',(-w*.49,h*.5,d*k-.006),(-w*.49,h*.5,d*k+.006),h*.53,18)
def vessel(x,y,z,r,h,m='Bronze'):
 lathe(m,x,y,z,[(0,.7*r),(.03*h,.85*r),(.1*h,.84*r),(.16*h,.66*r),(.39*h,.99*r),(.53*h,r),(.76*h,.43*r),(.85*h,.415*r),(.92*h,.54*r),(.99*h,.52*r),(h,.38*r),(.86*h,.33*r),(.45*h,.77*r),(.21*h,.14*r)],32,.014)
# Scribe's station
with place(-2.37,0,2.09,.19,tag='Scriptorium'):
 for i in (-1,1):
  for s in (-1,1):spin('Dark',i*.829,0,s*.31,.098,.758)
  box('Oak',0,.649,i*.288,1.6,.162,.072)
  box('Dark',i*.83,.23,0,.078,.068,.67)
  box('Oak',i*.831,.682,0,.08,.135,.7)
  box('Dark',i*.404,.654,.34,.736,.139,.041)
  ring('Bronze',i*.404,.646,.379,.035,.008)
  rod('Bronze',(i*.404,.665,.333),(i*.404,.665,.387),.022)
 box('Dark',0,.21,0,1.68,.086,.096)
 box('Dark',0,.763,0,1.99,.074,.83,.012)
 box('Oak',0,.815,0,2.05,.056,.91,.014)
 for j in range(6):
  with place(U(-.25,.44),.847+j*.002,U(-.15,.16),U(-1,1)):sheet('Note',0,0,0,.21,.304,True,.003,9)
 with place(.014,.865,.078,-.046):
  for s in (-1,1):
   with place(s*.157,.019,0,rz=-s*.061):
    box('Claret',0,0,0,.317,.022,.442)
    box('Vellum',0,.029,0,.295,.049,.422,.006)
    sheet('Ledger',0,.056,0,.29,.415,True,.009,14)
  box('Velvet',0,.062,.181,.021,.005,.312,.001)
 y=.845
 for i in range(4):folio(-.686,y,-.17,U(-.24,.15),U(.216,.315),.056,.336);y+=.056
 candle(-.61,.85,.188,.312,.044);candle(-.749,.85,.275,.178,.049)
 vessel(.595,.844,-.096,.084,.146,'Iron')
 pipe('Wire',[(.595,.935,-.096),(.62,1.06,-.084),(.745,1.28,-.071),(.823,1.39,-.06)],.004)
 for i in range(32):
  a=i/32;u=.662+.162*a;v=1.15+.24*a;w=.033*sin(a*pi)**.5
  rod('Vellum',(u-w,v+.005,-.071),(u+w,v-.041,-.071),U(.002,.005),7)
 for side in (-1,1):
  V=[];F=[]
  for i in range(64):
   a=i/63;u=.658+.165*a;v=1.13+.26*a;w=.037*sin(a*pi)**.62*side
   V.extend([(u,v,-.072),(u+w,v-.59*w,-.067+sin(7*a)*.009)])
   if i:F.append((i*2-2,i*2-1,i*2+1,i*2))
  mesh('Vellum',V,F,smooth=True)
 for i in range(18):
  x=U(.425,.8);z=U(.106,.35)
  lathe('Bronze',x,.848,z,[(0,.018),(.004,.018)],18)
 box('Claret',.378,.853,-.302,.079,.022,.161,.005)
 spin('Bronze',.803,.85,-.274,.063,.219)
# High backed seat, separately reoriented outside the frustum
with place(tag='Chair'):
 for i in (-1,1):
  for s in (-1,1):spin('Dark',s*.234,0,i*.214,.053,.484)
  box('Oak',i*.233,.186,0,.05,.053,.441)
  spin('Oak',i*.231,.46,-.204,.05,.827)
  box('Bronze',i*.23,1.164,-.205,.077,.056,.074)
  box('Dark',0,.426,i*.213,.523,.102,.044)
 box('Claret',0,.514,0,.552,.107,.534,.036)
 box('Oak',0,.93,-.214,.458,.516,.065,.022)
 box('Claret',0,.93,-.181,.378,.437,.057,.021)
 ring('Gilt',0,1.01,-.134,.09,.009)
 for i in range(10):
  for s in [-1,1]:rod('Bronze',(s*.176,.732+i*.044,-.163),(s*.176,.732+i*.044,-.144),.009,10)
 with place(tag='Letter'):sheet('Note',0,.57,0,.25,.343,True,.012,14)
# Tall case clock, mechanical parts visible
with place(3.53,0,-.24,-pi/2,tag='Clock'):
 for y,w,h,d,m in [(.11,.92,.22,.68,'Dark'),(.27,.815,.22,.568,'Oak'),(.419,.868,.086,.62,'Dark'),(1,.676,1.187,.443,'Dark'),(1.566,.86,.125,.565,'Oak'),(1.982,.925,.815,.55,'Dark'),(2.401,.969,.093,.638,'Oak'),(2.496,1.037,.105,.694,'Dark')]:
  box(m,0,y,0,w,h,d,.015)
 box('Burn',0,.998,.225,.474,1.006,.026)
 for i in (-1,1):
  spin('Oak',i*.306,.459,.241,.055,1.072)
  spin('Bronze',i*.41,1.613,.269,.042,.735)
  spin('Bronze',i*.38,2.52,0,.086,.243)
  rod('Bronze',(i*.13,1.5,.252),(i*.13,.984,.252),.005)
  lathe('Bronze',i*.13,.927+.08*i,.261,[(0,.018),(.032,.041),(.227,.041),(.259,.02)])
 rod('Gilt',(0,1.51,.322),(0,.74,.322),.014)
 rod('Bronze',(0,.748,.295),(0,.748,.358),.155,42)
 ring('Gilt',0,.748,.36,.126,.011)
 with place(0,1.977,.287):
  disc('Dial',.345)
  ring('Bronze',0,0,.009,.361,.026)
  for length,a,z in [(.197,-1.5,.021),(.3,.502,.039)]:
   with place(z=z,rz=-a):
    rod('Iron',(0,-.046,0),(0,length,0),.018,12,.003)
    ring('Iron',0,length*.68,0,.021,.006)
  rod('Bronze',(0,0,0),(0,0,.07),.026,18)
 ring('Bronze',0,2.544,.14,.132,.018)
 for i in range(4):folio(U(-.19,.12),.009+i*.035,.603,U(-.63,.9),.209,.035,.261)
# Red votive shrine with severed rope and knife
with place(-3.456,0,-4.24,pi/2,tag='Votive'):
 box('Stone',0,.11,0,1.96,.22,.844,.025)
 box('Ash',0,.486,0,1.65,.596,.694,.023)
 for i in [-1,1]:
  spin('Stone',i*.748,.194,.328,.098,.587)
  ring('Bronze',i*.401,.494,.361,.155,.022)
 for y,w,d,h in [(.788,1.86,.768,.135),(.882,2.012,.86,.092)]:box('Stone',0,y,0,w,h,d,.021)
 box('Velvet',0,.932,0,1.807,.011,.816,.004)
 box('Velvet',0,.749,.422,.57,.379,.038,.01)
 for i in range(27):rod('Wire',(i*.02-.26,.578,.437),(i*.02-.24,.49+U(-.017,.022),.43),.005,6)
 for j in range(17):
  x=(j%2*2-1)*U(.46,.87);z=U(-.352,.312)
  candle(x,.937,z,U(.093,.394),U(.023,.052),j%4==0)
 for j in range(3):
  pipe('Wire',[(.253*cos(i*.11)*(.91+.002*i),.961+.034*j+.00032*i,.204*sin(i*.11)) for i in range(58)],.017)
 for j in range(9):
  pipe('Wire',[(.21,1.051,.071),(.268,1.093,.14),(.262+U(-.032,.032),1.145+U(-.023,.033),.226+U(-.018,.018))],.004)
 rod('Iron',(-.39,.965,.269),(-.031,.969,.296),.021,16,.003)
 rod('Claret',(-.468,.965,.267),(-.326,.966,.269),.029,16)
# Choir stalls with mismatched finials, hymnals, broken rails
for idx,(x,z,a,width) in enumerate([(2.44,2.19,-.06,2.06),(2.32,3.64,.143,1.93),(-2.49,-1.09,.27,1.89),(2.56,-3.45,-.171,2.16)]):
 with place(x,0,z,a,tag='Pews'):
  for s in [-1,1]:
   box('Dark',s*width*.438,.239,0,.094,.487,.477,.016)
   box('Dark',s*width*.438,.585,.191,.104,.727,.111,.012)
   if idx!=1 or s!=1:spin('Oak',s*width*.438,.912,.185,.067,.209)
   box('Oak',s*width*.438,.61,0,.106,.067,.526,.011)
  box('Oak',0,.469,0,width,.077,.433,.014)
  with place(0,.73,.231,rx=.125):
   box('Dark',0,0,0,width-.18,.369,.064)
   box('Oak',0,.195,0,width,.075,.088)
   for j in range(9):box('Oak',(j-4)*width*.088,-.014,.042,.04,.298,.018,.005)
  if idx!=1:folio(U(-.65,.65),.513,0,U(-.2,.5),.17,.055,.243)
  if idx==2:sheet('Herald',.55,.514,-.025,.211,.296,True,.012,10)
# Candles and fluted suspended chandelier
for i,(x,z,h) in enumerate([(-1.887,-6.09,1.53),(1.94,-5.97,1.32),(2.89,5.69,1.11),(-3.466,4.07,1.22)]):
 with place(tag='Lights'):stand(x,z,h,[5,4,3,2][i])
with place(0,3.94,.69,tag='Lights'):
 rod('Iron',(0,0,0),(0,3.168,0),.026,18)
 spin('Bronze',0,-.612,0,.173,1.41)
 for y in (-.071,.074):ring('Bronze',0,y,0,1.16,.043,True,90)
 for j in range(12):
  with place(angle=j*pi/6):
   if j%3==0:
    rod('Iron',(0,1.48,0),(1.16,.016,0),.019)
    rod('Bronze',(0,-.31,0),(1.16,.012,0),.023)
   lathe('Bronze',1.16,-.139,0,[(0,.011),(.089,.05),(.173,.048),(.24,.096),(.261,.093)])
   candle(1.16,.127,0,U(.137,.294),.037,j not in [0,3,7,11])
# Burnt belfry
with place(0,0,-9.944,tag='Belfry'):
 rod('Iron',(0,3.31,0),(0,4.89,0),.08,24)
 box('Burn',0,3.847,0,3.123,.34,.353,.036)
 for s in [-1,1]:
  box('Burn',s*1.411,1.904,0,.245,3.856,.255,.021)
  box('Burn',s*1.411,.146,0,.385,.291,1.372,.021)
  for y in (.387,2.91,3.55):box('Iron',s*1.411,y,0,.268,.13,.27)
  rod('Burn',(s*1.411,2.774,0),(s*.641,3.78,0),.119,12)
  ring('Bronze',s*.181,3.53,0,.175,.049)
 lathe('Bronze',0,1.613,0,[(.141,.934),(.088,1.016),(.018,1.038),(0,1.013),(.002,.912),(.085,.832),(.39,.579),(.814,.414),(1.415,.35),(1.488,.02),(1.817,.025),(1.805,.338),(1.745,.483),(1.679,.526),(1.6,.538),(1.56,.575),(1.51,.542),(1.344,.567),(1.091,.589),(.903,.627),(.745,.669),(.557,.731),(.353,.835),(.314,.88),(.258,.866),(.141,.934)],96,.004,False)
 for y,r in [(1.732,1.009),(1.868,.883),(2.046,.809),(2.835,.596),(3.123,.574)]:ring('Gilt',0,y,0,r,.018,True,84)
 rod('Iron',(0,3.2,0),(0,1.264,0),.056)
 lathe('Iron',0,1.18,0,[(0,.07),(.078,.153),(.19,.168),(.247,.087),(.297,.052)])
 for i in range(6):
  a=i*pi/3
  pipe('Wire',[(.024*cos(a+j*.34),1.25-j*.017,.024*sin(a+j*.34)) for j in range(46)],.014)
 ring('Bronze',0,.53,.008,.14,.029)
 with place(.086,.968,.067,rz=-.14):sheet('Elise',0,0,0,.286,.386)
 for i in range(3):
  candle(-1.45+.117*i,.01,.91,U(.093,.258),.043,i<2)
 for j in range(11):
  with place(U(1.65,2.27),.03+.045*j,U(-.78,.39),U(-.29,.26),rx=U(-.18,.18)):
   box('Burn',0,0,0,U(.09,.16),.074,U(.71,1.68))
# Damp stains, scattered mail, splinters and broken limestone
with place(tag='Litter'):
 for i in range(38):
  x=pick([-1,1])*U(1.01,3.47);z=U(-6.1,6.47)
  with place(x,.005+.0005*i,z,U(0,pi)):
   if i<12:sheet(pick(['Note','Ledger']),0,0,0,U(.162,.286),.307,True,U(.008,.054),8)
   else:box(pick(['Oak','Burn']),0,.011,0,U(.013,.044),.026,U(.128,.73),.003)
 for i in range(540):
  x=pick([-1,1])*U(.96,4.09);z=U(-6.84,6.84)
  if i%3==0:x=pick([-1,1])*U(3.67,4.09)
  r=U(.005,.036)*(1.95 if i%5==0 else 1)
  lathe(pick(['Stone','Ash','Burn','Char']),x,-.005,z,[(0,r),(.35*r,r*.88),(.824*r,.466*r)],8,.56)
 for i in range(44):
  x=pick([-1,1])*U(1.34,3.9);z=U(-6.56,6.61)
  for j in range(6):
   x2=x+U(-.076,.083);z2=z+U(.038,.199)
   rod('Char',(x,.001,z),(x2,.001,z2),U(.0018,.004),6)
   x=x2;z=z2
# High, frayed damask banners
for side in (-1,1):
 with place(2.806*side,0,-6.65,tag='Hangings'):
  rod('Bronze',(-.816,5.64,0),(.816,5.64,0),.049)
  V=[];F=[]
  for j in range(43):
   for i in range(33):
    a=i/32;k=j/42
    V.append(((a-.5)*1.39,5.661-k*(4.54-.68*abs(a-.5)+U(-.117,.137)*(k**18)),.096*cos(a*32+k*2)+.075*sin(k*7+a)+.221*k))
    if j*i:
     q=len(V)-1;F.append((q-34,q-1,q,q-33))
  mesh('Velvet',V,F,smooth=True)
  for j in [1,31]:pipe('Gilt',[V[i*33+j] for i in range(43)],.014)
  ring('Bronze',0,3.406,.297,.363,.026)
  for a in range(4):
   with place(0,3.407,.304,rz=a*pi/2):
    pipe('Bronze',[(0,0,0),(.083,.173,0),(0,.273,0),(-.083,.173,0)],.015,8,True)
# Cobweb strands below the sill and between ribs, partially broken over time
with place(tag='Web'):
 for x,y,z,w,h,yaw in [(-3.729,3.68,2.58,.795,.757,pi/2),(3.678,3.68,-2.54,.918,.577,-pi/2),(-3.66,3.688,-2.59,-1.13,1.227,pi/2),(3.643,3.68,6.31,1.047,.864,-pi/2),(-3.62,3.714,-6.33,1.226,1.038,0)]:
  with place(x,y,z,yaw):
   def pt(i,r):
    a=i*pi/20
    return (cos(a)*w*r,-sin(a)*h*r-.036*r*r,.121*r*sin(3*a))
   for i in range(11):pipe('Ash',[pt(i,j/11) for j in range(12)],.0014,5)
   for j in range(11):
    r=.06+j*.081
    for i in range(10):
     if U(0,1)<.16:continue
     m=Vector(pt(i+.5,r+U(-.013,.014)))
     m.y-=.028*r
     pipe('Stone',[pt(i,r),m,pt(i+1,r)],.00091,5)
exec((here/'portico.py').read_text())
exec((here/'west.py').read_text())
# Finish in Blender: bevel real edges, generate weighted normals and export glTF.
materials={}
def getmat(m):
 if m in materials:return materials[m]
 f,c,s,metal,rough,nrm,e=M[m]
 a=bpy.data.materials.new(m);a.use_nodes=True
 a.diffuse_color=tuple((int(c[i:i+2],16)/255.)**2.2 for i in (0,2,4))+(1,)
 bs=a.node_tree.nodes.get('Principled BSDF');bs.inputs['Base Color'].default_value=a.diffuse_color;bs.inputs['Metallic'].default_value=metal;bs.inputs['Roughness'].default_value=rough
 if f:
  im=bpy.data.images.load(str(root/'game'/'pbr'/(f+('' if f==m else '_diff')+'.jpg')),check_existing=True)
  node=a.node_tree.nodes.new('ShaderNodeTexImage');node.image=im;node.location=(-430,300)
  a.node_tree.links.new(node.outputs[0],bs.inputs['Base Color'])
 materials[m]=a
 return a
for i,((g,m,b,sm),(v,faces,tex)) in enumerate(batches.items()):
 name=g+'_'+m+'_'+str(i)
 me=bpy.data.meshes.new(name);me.from_pydata(v,[],faces);me.update()
 uv=me.uv_layers.new(name='UVMap')
 uv.data.foreach_set('uv',[v for t in tex for v in t])
 me.materials.append(getmat(m))
 bm=bmesh.new();bm.from_mesh(me)
 bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
 if sm:
  for p in bm.faces:p.smooth=True
  for ed in bm.edges:
   if ed.is_manifold and ed.calc_face_angle(0)>.91:ed.smooth=False
 bm.to_mesh(me);bm.free();me.update()
 ob=bpy.data.objects.new(name,me);scene.collection.objects.link(ob)
 if b:
  be=ob.modifiers.new('Worn arris','BEVEL');be.width=b;be.segments=3;be.harden_normals=True
  be.limit_method='ANGLE';be.angle_limit=.38
  wn=ob.modifiers.new('Face weighting','WEIGHTED_NORMAL');wn.keep_sharp=True
 if g in ['Chair','Letter']:
  ob.location=(-1.63,-3.124,.012);ob.rotation_euler[2]=-2.52
  if g=='Letter':ob.hide_render=True
bpy.context.preferences.filepaths.save_version=0
bpy.ops.file.pack_all()
bpy.ops.wm.save_as_mainfile(filepath=str(here/'Valcour.blend'),compress=True)
for ob in scene.objects:
 if ob.name.startswith(('Chair_','Letter_')):ob.location=(0,0,0);ob.rotation_euler[2]=0;ob.hide_render=False
bpy.ops.export_scene.gltf(filepath=str(chapter/'Valcour.glb'),export_format='GLB',export_apply=True,export_image_format='NONE',export_texcoords=True,export_yup=True,export_animations=False)
print('Exported',len(batches),'batches')
