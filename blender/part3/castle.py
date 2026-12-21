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
mat('Mirror','rusty_metal_03','bdcbd2',1.2,.88,.16,.049)
mat('Linen','quatrefoil_jacquard_fabric','bba083',.33)
mat('Woad','quatrefoil_jacquard_fabric','4d797f',.38)
mat('Pale','damaged_plaster','988370',1.9)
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
box('Block',0,3.53,7.24,2.891,2.006,.48)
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
"""The missing folios. West wing additions. Coordinates are metres in Y-up world space."""
random.seed(21896)
def mould(x,y,z,w,d,m='Dark'):
 for h,g,H in [(0,.035,.054),(.068,.072,.08),(.125,.105,.041)]:box(m,x,y+h,z,w+g,H,d+g,.009)
def stacks(x,y,z,n):
 for j in range(n):
  h=U(.038,.087)
  folio(x+U(-.026,.026),y,z+U(-.021,.022),U(-.33,.34),U(.18,.28),h,U(.26,.374),pick(['Sea','Tan','Wine','Burn','Hide']))
  y+=h
def rack(w,h,ns,stock=True):
 # Shelf fronts face local +Z. Bands, edges and paper blocks vary with binding.
 box('Burn',0,h/2,-.177,w,h,.058)
 for s in [-1,1]:
  x=s*(w*.5-.054)
  box('Dark',x,h*.5,0,.108,h,.47)
  spin('Oak',x,.042,.257,.065,h-.083)
  for y in (.28,h-.31):box('Gilt',x,y,.238,.144,.031,.092,.004)
 mould(0,h-.104,0,w+.077,.47)
 mould(0,.043,0,w,.42)
 pitch=(h-.39)/ns
 for j in range(ns+1):
  y=.234+j*pitch
  box('Oak',0,y,0,w-.17,.047,.423,.006)
  box('Dark',0,y,.221,w-.198,.068,.047)
  box('Bronze',0,y+.019,.248,w-.21,.007,.008,.002)
  if j==ns or not stock:continue
  x=-w*.5+.127
  while x<w*.5-.19:
   b=U(.041,.103);d=U(.183,.29);H=U(pitch*.62,pitch-.06)
   if x+b>w*.5-.111:break
   if U(0,1)<.061:
    x+=U(.077,.196);continue
   m=pick(['Wine','Hide','Sea','Burn','Dark','Hide','Tan','Wine','Claret'])
   with place(x+b/2,y+.025,U(-.027,.048),U(-.06,.074),rz=U(-.016,.016)):
    box('Vellum',0,H*.5,0,b-.01,H-.008,d-.018,0)
    for ss in [-1,1]:box(m,ss*(b/2-.003),H*.5,.001,.006,H,d,.0014)
    # Curved back and face label
    rod(m,(0,.002,d*.481),(0,H-.002,d*.481),b*.498,10)
    for k in (U(.072,.176),U(.794,.928)):
     rod(pick(['Gilt','Bronze','Tan']),(0,H*k,d*.481),(0,H*k+.007,d*.481),b*.52,10)
    if U(0,1)>.36:
     box(pick(['Gilt','Vellum','Burn','Wine']),0,.67*H,d*.481+b*.498,b*.662,.043,.005,0)
   x+=b+U(.001,.008)
def table(w,d):
 for s in [-1,1]:
  x=s*(w*.5-.119)
  for side in [-1,1]:spin('Dark',x,0,side*(d/2-.114),.092,.864)
  box('Oak',x,.176,0,.099,.123,d-.047)
 box('Dark',0,.192,0,w-.19,.107,.107)
 box('Burn',0,.754,0,w-.155,.243,d-.164)
 for i in range(4):
  x=(i-1.5)*(w-.184)/4
  box('Oak',x,.75,d/2-.054,(w-.194)/4-.009,.195,.076)
  rod('Gilt',(x,.792,d/2-.032),(x,.792,d/2+.03),.026,18)
  ring('Bronze',x,.744,d/2+.023,.048,.007)
 box('Dark',0,.869,0,w+.062,.092,d+.063,.016)
 box('Oak',0,.924,0,w,.038,d,.007)
def sheets(x,y,z,n):
 for j in range(n):
  with place(x+U(-.1,.14),y+.0023*j,z+U(-.103,.115),U(-1.6,1.7)):
   sheet(pick(['Count','Ration','Survey','Note']),0,0,0,.21,.302,True,.0047,9)
def spread(m,x,y,z,w=.266,d=.34,a=-.1):
 with place(x,y,z,a):
  for s in [-1,1]:
   with place(s*(w*.497),.027,0,rz=s*.074):
    box('Wine',0,-.015,0,w+.008,.013,d+.02)
    box('Vellum',0,.009,0,w-.002,.036,d)
    sheet(m,s*.002,.029,0,w-.007,d-.006,True,.0064,17)
  pipe('Claret',[(0,.055,0),(.008,.046,d*.54),(.024,.012,d*.64),(.031,.002,d*.97)],.008)
def archdoor(x,z,a,w=.922):
 with place(x,0,z,a):
  archblocks(w,.832,2.36,0,.163,.247,'Ash')
  arch(w,.817,2.36,.136,.059)
  for j in [-1,1]:
   spin('Stone',w*j,.012,.021,.141,2.387)
   box('Ash',j*w,.151,0,.359,.302,.393)
def lantern(x,y,z,length):
 with place(x,y,z):
  rod('Iron',(0,.306,0),(0,length,0),.014)
  for h in [-.118,.109]:
   lathe('Bronze',0,h,0,[(0,.144),(.039,.146),(.063,.116)],8)
  lathe('Bone',0,-.093,0,[(0,.123),(.213,.127)],8)
  lathe('Bronze',0,.173,0,[(0,.153),(.115,.045),(.161,.032)],8)
  for j in range(8):
   with place(angle=pi*j/4):rod('Iron',(.132,-.079,0),(.132,.12,0),.011,8)
  ring('Bronze',0,-.155,0,.052,.011)
def beamroof(x,z,w,l,y=3.89):
 box('Lime',x,y+.117,z,w,.238,l)
 for s in [-1,1]:
  box('Oak',x+s*(w*.5-.113),y-.292,z,.178,.297,l)
  box('Dark',x+s*(w*.5-.093),y-.46,z,.212,.078,l)
 for i in range(int(l//2)+1):
  zz=z-l*.5+.093+(l-.186)*i/int(l//2)
  box('Burn',x,y-.172,zz,w,.345,.215,.019)
  box('Oak',x,y-.337,zz,w-.1,.064,.259,.017)
  for s in [-1,1]:
   xx=x+s*(w*.5-.211)
   rod('Dark',(xx,y-.893,zz),(xx-s*.91,y-.258,zz),.116,8)
   for k in range(2):box('Iron',xx-s*(.151+.619*k),y-.173,zz,.082,.421,.272)
def clutter(x,z,w,d,n,y=.005):
 for j in range(n):
  xx=x+U(-w*.5,w*.5);zz=z+U(-d*.5,d*.5)
  if j%6:
   r=U(.006,.037)
   lathe(pick(['Moss','Char','Burn','Ash']),xx,y-.005,zz,[(0,r),(.007,.98*r),(r*.86,r*.54)],7,.42)
  else:
   with place(xx,y+j*.00017,zz,U(-3.1,3.1)):
    sheet(pick(['Count','Ration','Note','Ledger']),0,0,0,U(.145,.249),U(.161,.316),True,U(.009,.047),7)
def codesign(m,x,y,z,w,h,a=0):
 with place(x,y,z,a):
  box('Dark',0,0,0,w+.088,h+.082,.049,.009)
  box('Bronze',0,0,.026,w+.063,h+.054,.021)
  sheet(m,0,0,.04,w,h)

exec((here/'upper.py').read_text())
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
