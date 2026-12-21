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
def papersign(x,y,z,a,tag):
 with place(x,y,z,a):
  codesign(tag,0,0,0,.382,.511)
  rod('Gilt',(0,.231,.04),(0,.231,.067),.019)
def wallz(z,a,b,h=4.12,m='Block',th=.292):
 box(m,(a+b)/2,h*.5,z,b-a,h,th,.009)
def wallx(x,a,b,h=4.12,m='Block',th=.292):
 box(m,x,h*.5,(a+b)/2,th,h,b-a,.009)
# West receiving room, access via the west portal of the old vestibule.
with place(tag='Depot'):
 box('Flag',-10.48,-.136,11.045,13.16,.272,6.08,.005)
 box('Flag',-3.818,-.121,9.48,.323,.239,1.945,.004)
 wallz(14.133,-17.1,-3.9)
 wallx(-17.14,7.89,14.19)
 for x1,x2 in [(-17.05,-14.631),(-12.611,-9.526),(-8.15,-7.259),(-5.067,-4.008)]:wallz(8,x1,x2)
 for x,w in [(-13.62,2.04),(-8.84,1.407),(-6.16,2.207)]:
  box('Block',x,3.342,8,w,1.415,.308)
 for x,z,a,w in [(-4.029,9.48,-pi/2,.95),(-6.163,8.17,0,1.072),(-13.625,8.19,0,1.019),(-13.625,7.829,pi,1.023),(-8.839,8.158,0,.704)]:archdoor(x,z,a,w)
 with place(-10.51,0,11,pi/2):beamroof(0,0,6.0,13.078)
 for x in [-5.075,-10.98,-16.661]:
  for z in [8.335,13.687]:column(x,z,3.247)
 # Locked stacks move on two steel rails. A carved partition isolates the west stair.
 wallx(-11.88,10.809,14.032,3.86,'Dark')
 wallx(-11.88,7.948,8.406,3.86,'Dark')
 box('Burn',-11.88,3.489,9.595,.369,.89,2.44)
 for j in (0,1):
  box('Iron',-11.74-j*.221,.013,10.92,.05,.022,5.21,.003)
  box('Oak',-11.742-j*.22,3.094,10.926,.089,.126,5.23)
 with place(-11.881,0,9.596,pi/2,tag='Index'):
  rack(2.367,2.968,6)
  codesign('Plate',0,1.446,.338,.365,.483)
  for i in (-1,1):rod('Bronze',(i*.955,1.09,.333),(i*.955,1.687,.333),.022)
 with place(-7.853,0,13.103,pi):
  table(3.484,1.128)
  sheets(-.874,.949,.033,8)
  spread('Survey',-.897,.975,.04,.193,.303)
  stacks(1.263,.946,-.164,4)
  for j in range(4):
   x=(j-1.5)*.317
   with place(x,.955,.028,[.102,-.061,.051,.099][j]):
    folio(0,0,0,0,.274,.096,.41,['Sea','Wine','Hide','Tan'][j])
    sheet('Quire' if j%2==0 else 'Plate',0,.097,0,.242,.384,True,.004,10)
    for r in (-1,1):box('Gilt',0,.106,r*.153,.251,.005,.014,.002)
  for k in range(3):candle(-1.4+.111*k,.944,-.042+k*.104,[.303,.168,.235][k])
  vessel(.936,.946,.136,.068,.119,'Iron')
  pipe('Vellum',[(.94,1.029,.149),(1.01,1.312,.165),(1.26,1.534,.171)],.009)
  for i in range(16):
   x=1.02+.014*i
   for s in [-1,1]:rod('Vellum',(x,1.317+.013*i,.167),(x+.04+s*.021,1.355+.013*i-s*.017,.166),.009,9,.002)
 with place(-7.801,1.995,13.89,pi):codesign('Survey',0,0,0,1.331,.879)
 for x,w in [(-5.64,1.501),(-10.31,1.120)]:
  with place(x,0,13.655,pi):rack(w,3.015,7)
 for i,x in enumerate([-9.957,-5.38,-8.067]):lantern(x,2.654,10.353+i%2*.34,1.22)
 sheet('Atlas',-7.941,.014,11.106,2.201,2.711,True,.018,29)
 clutter(-8.024,11.606,6.891,4.394,117,.018)
 stand(-10.627,8.728,1.19,4)
 with place(-4.237,0,12.162,-pi/2):rack(2.588,2.96,6)
 # Iron grille and visible winding flight
 for j in range(11):box('Stone',-15.165,.087+j*.173,11.946+j*.19,2.989,.173,.213,.015)
 with place(-15.132,0,11.638,pi):
  archblocks(1.166,.998,2.277,0,.237,.37)
  for s in [-1,1]:
   wallz(0,min(s*1.192,s*1.901),max(s*1.192,s*1.901),3.86)
   spin('Stone',1.189*s,.046,.21,.21,2.354)
  for j in range(17):
   x=(j-8)*.136
   rod('Iron',(x,0,0),(x,2.306+.754*sqrt(1-(x/1.14)**2),0),.021)
   if j%2==0:ring('Bronze',x,.456,.009,.112,.013)
  for y in [.263,1.354,1.648,2.119]:box('Iron',0,y,.039,2.31,.082,.063)
  codesign('Quire',0,1.512,.103,.295,.394)
  ring('Gilt',0,1.127,.15,.117,.019)
 wallx(-13.348,11.667,14,3.91,'Dark')
 stand(-16.427,10.756,1.031,3)
 papersign(-10.332,1.59,8.192,0,'Plate')
 with place(-8.84,0,7.999,tag='Bypass'):
  for j in range(8):box('Burn',(j-3.5)*.174,1.328,0,.171,2.656,.165)
  for y in [.21,1.336,2.385]:box('Iron',0,y,0,1.319,.091,.214)
  for s in [-1,1]:ring('Bronze',-.212,1.279,.132*s,.11,.022)
# A cold, wet open-air court. East elevation faces the ambulatory.
with place(tag='Court'):
 box('Slate',-6.181,-.145,.417,3.664,.29,15.356)
 wallz(-7.349,-8.162,-4.351,7.645,'Char')
 wallx(-8.044,-8.029,8.004,7.998,'Block',.293)
 wallx(-7.924,-7.221,7.997,.66,'Ash',.228)
 wallx(-7.905,-7.232,7.993,.153,'Stone',.446)
 for yy,hh in [(3.849,.148),(4.082,.214),(7.529,.251)]:
  box('Ash',-7.875,yy,.37,.339,hh,15.402)
 for i in range(7):
  z=-5.5+i*1.8
  with place(-7.838,0,z,pi/2):
   window(.54,2.566,.023)
   for h in [2.62,2.86,3.12]:
    for s in [-1,1]:box('Ash',s*.734,h,-.007,.135,.22,.188)
   with place(0,3.937,0):window(.439,2.157)
   if i in [0,3,6]:
    ring('Gilt',0,.738,.183,.159,.026)
    for a in range(i//3+1):
     x=(a-i//6)*.064 if i!=3 else (a-.5)*.064
     rod('Gilt',(x,.67,.183),(x,.806,.183),.012)
   if i==2:
    for a in range(4):
     with place(.29+.047*a,3.177-.071*a,.245,rz=-.54):box('Char',0,0,0,.068,.107,.135,.012)
   for j in range(4):
    x=pick([-.82,.781])+U(-.07,.06);y=U(2.164,4.195)
    p=[(x+U(-.082,.082),y-.141*k,.236) for k in range(11)]
    pipe('Burn',p,.009,6)
    for x,y,v in p:
     s=pick([1,-1])
     mesh('Moss',[(x,y,v),(x+s*.065,y-.012,v+.041),(x+.095*s,y-.131,v+.021),(x+.006*s,y-.082,v+.018)],[(0,1,2),(0,2,3)])
  if i in (0,3,6):
   for r,m in [(.48,'Iron'),(.397,'Bronze'),(.104,'Gilt')]:ring(m,-5.772,.014,z,r,.013,True)
   for j in range(12):
    with place(-5.772,.014,z,j*pi/6):box('Gilt',0,0,.329,.025,.012,.091,.003)
  with place(-4.865,0,z,-pi/2):
   if i%2:spin('Ash',0,0,.025,.166,3.386)
   box('Stone',0,3.842,-.103,1.781,.217,.62)
   if i in (0,3,6):lantern(0,2.297,.294,1.52)
 for y in [.14,.532,.821]:
  box('Ash',-4.856,y,.261,.282,.107,15.011)
 for j in range(48):spin('Char',-4.856,.208,-6.926+j*.301,.068,.585)
 for x in [-7.341,-5.062]:
  for j in range(50):
   with place(x+U(-.265,.265),.007,U(-7.078,7.792),U(-pi,pi)):
    r=U(.038,.123)
    mesh(pick(['Tan','Moss','Wine']),[(0,.002,r),(-r*.42,.011,0),(0,0,-r),(.38*r,.004,0),(0,.019,.008)],[(k,(k+1)%4,4) for k in range(4)])
 # bowed metal gutter, downpipe and iron gratings
 pipe('Iron',[(-7.506,4.16,-7.24),(-7.511,4.072,7.072),(-7.444,.254,7.101),(-7.171,.109,7.089)],.078,16)
 for i in range(20):box('Iron',-7.1,.016,6.615+i*.047,.459,.019,.019,.003)
with place(tag='Reading'):
 box('Plank',-13.426,-.159,-.019,7.243,.318,16.216)
 wallx(-17.149,-8.117,8.134,4.31)
 wallz(-8.116,-17.123,-8.044)
 beamroof(-13.385,-.048,7.246,16.12)
 for j in range(7):
  z=-5.5+j*1.8
  if j!=2:
   wallx(-9.757,z-.905,z+.893,4.03,'Lime',.262)
   with place(-9.99,0,z,-pi/2):window(.521,2.56)
  else:box('Dark',-9.76,3.49,z,.253,1.17,1.8)
  with place(-16.668,0,z,pi/2):
   rack(1.665,3.23,7)
  if j%2==0:
   for s in (-1,1):
    x=-13.39+s*3.09
    box('Dark',x,3.252,z-.77,.31,.633,.163)
    box('Gilt',x,3.166,z-.77,.344,.044,.173)
  if j!=2:
   for y in [.168,.749]:
    box('Oak',-9.969,y,z,.16,.092,1.79,.009)
 wallx(-9.754,6.189,8.072,4.0,'Burn')
 wallx(-9.754,-8.007,-6.394,4.0)
 with place(-16.666,0,7.08,pi/2):rack(1.538,2.971,6)
 # West wall ladder. Turned wheels, sliding iron track and steps
 rod('Bronze',(-16.259,3.155,7.43),(-16.259,3.155,-6.134),.038)
 for s in [-1,1]:
  z=1.817+s*.28
  rod('Oak',(-15.526,.105,z),(-16.26,3.248,z),.048,12)
  ring('Iron',-15.537,.103,z,.095,.023)
  ring('Bronze',-16.267,3.15,z,.082,.023)
 for j in range(11):box('Oak',-15.579-.059*j,.289+j*.261,1.817,.111,.052,.564)
 # Alidade, three low reader's steps and arched lamp behind the pedestal
 for j in range(3):
  box('Oak',-13.41,.058+j*.117,-4.293-j*.276,6.956,.117,.277,.006)
  box('Bronze',-13.41,.106+j*.117,-4.148-j*.276,6.887,.017,.019,.003)
 box('Plank',-13.413,.17,-6.506,7.062,.362,3.122)
 with place(-13.554,0,-7.864):
  archblocks(1.58,1.464,2.026,0,.21,.234)
  for s in (-1,1):column(1.776*s,.039,3.47)
  for k in range(3):
   y=[1.69,1.425,1.2][k]
   box('Ash',0,y,.052,2.974,.097,.173)
  with place(0,2.123,.153):
   disc('Rose',1.222)
   for r in [.186,.841,1.192,1.294]:ring('Bronze',0,0,.051,r,.039)
   for i in range(12):
    with place(rz=i*pi/6):
     ring('Iron',0,.564,.059,.174,.023)
     rod('Bronze',(0,.13,.055),(0,1.197,.055),.017)
     ring('Dark',0,1.019,.071,.138,.022)
 with place(-13.493,.352,-6.657):
  table(2.293,1.007)
  sheets(.229,.953,.045,8)
  spread('Count',.031,.98,.115,.282,.43)
  stacks(-.741,.945,-.128,3)
  vessel(.704,.954,-.196,.106,.228)
  for j in range(3):candle(.733+.113*j,.944,.226-.073*j,[.236,.528,.364][j])
  # Cup and dark ring on desk
  ring('Burn',-.606,.948,.211,.087,.003,True)
  lathe('Wax',-.831,.946,.245,[(0,.048),(.019,.063),(.103,.071),(.112,.069),(.114,.057),(.018,.053)],32)
  ring('Wax',-.903,1.019,.245,.041,.009)
 with place(-15.832,.353,-6.745):
  spin('Dark',0,0,0,.228,1.098)
  lathe('Brass' if 'Brass' in M else 'Bronze',0,1.082,0,[(0,.303),(.072,.339),(.079,.271)])
  with place(0,1.563,0,rz=.317):
   for j in range(5):
    with place(angle=j*pi/5):ring('Bronze',0,0,0,.414,.011)
   for j in (-1,0,1):ring('Gilt',0,j*.2,0,.398 if not j else .356,.016,True)
   rod('Bronze',(0,-.543,0),(0,.556,0),.02)
   lathe('Gilt',0,-.112,0,[(0,.014),(.03,.083),(.118,.111),(.205,.061),(.229,.003)])
 sheet('Atlas',-13.641,.009,.932,2.345,9.865,True,.011,55)
 for j in [-2.991,1.479,5.862]:
  lantern(-13.52,2.813,j,1.058)
  for k in range(4):
   with place(-13.52,2.841,j,k*pi/2):
    pipe('Iron',[(0,.424,0),(.202,.218,0),(.308,0,0),(.476,.037,0),(.48,.092,0)],.018)
    candle(.48,.092,0,U(.118,.237))
 # card catalogue and workshop at south end
 with place(-15.249,0,7.269,pi):
  table(1.483,.892)
  for j in range(4):stacks(-.532+j*.318,.954,U(-.166,.134),j+2)
  papersign(.073,1.893,-.535,0,'Survey')
 stand(-15.291,-3.434,1.123,4)
 stand(-11.321,-3.508,1.298,3)
 clutter(-13.461,.895,5.89,9.76,143,.022)
 for i in range(15):
  x=pick([-15.784,-15.243])+U(-.23,.093)
  folio(x,.009+i*.003,U(2.699,5.774),U(-2,2),.21,.064,.302)
 # Exposed runners, the concealed panel, folded rule
 with place(-10.294,0,-1.901,-pi/2,tag='Panel'):
  rack(1.686,2.882,6)
  box('Bronze',0,1.253,.314,1.41,.117,.058)
  for j in range(29):box('Burn',-.641+j*.045,1.268,.346,.009,.078 if j%4==0 else .039,.006,.002)
  codesign('Survey',0,1.71,.302,.423,.482)
 for y in [.036,2.991]:
  box('Iron',-10.305,y,-2.772,.108,.061,3.778)
 for j in range(3):box('Char',-10.143,3.211-j*.068,-1.566+j*.068,.186,.077,.094)
 # The gate drive. Cage hidden behind partition, crank and moving rope on this side
 with place(-9.998,0,6.826,-pi/2):
  for s in [-1,1]:
   box('Dark',s*.447,1.67,0,.162,3.336,.195)
   rod('Wire',(s*.239,.15,.135),(s*.239,3.385,.135),.019)
  for y in [.234,2.128,3.249]:box('Oak',0,y,0,1.188,.151,.321)
  for r in [.112,.337,.398]:ring('Bronze',0,1.236,.213,r,.037)
  for j in range(8):
   a=j*pi/4
   rod('Iron',(0,1.236,.213),(.381*cos(a),1.236+.381*sin(a),.213),.019)
  codesign('Plate',0,2.454,.121,.329,.449)
  with place(tag='Pull'):
   rod('Claret',(0,1.572,.156),(0,1.572,.479),.047,24)
   ring('Gilt',0,1.572,.458,.055,.009)
# Narrow return duct with the lantern desk, the lift, and its service door.
with place(tag='Returnway'):
 box('Plank',-8.881,-.13,2.601,1.992,.26,11.149)
 wallz(-2.838,-9.842,-7.974,3.92,'Char',.155)
 box('Burn',-8.945,3.213,2.511,1.985,.174,10.863)
 for z in [-2.619,-.854,1.316,3.625,5.642,7.678]:
  box('Oak',-8.885,2.82,z,1.672,.18,.18)
  for s in [-1,1]:
   box('Burn',-8.837+s*.649,1.409,z,.105,2.824,.11)
   rod('Bronze',(-8.821+s*.591,2.441,z),(-8.821+s*.337,2.781,z),.039)
 for x in [-9.341,-8.626,-8.473]:
  rod('Bronze',(x,2.94,-2.68),(x,2.94,7.916),.052)
  for i in range(9):rod('Iron',(x,2.94,i-1.638),(x,2.94,i-1.563),.067)
 with place(-8.893,0,-2.255):
  table(1.366,.679)
  box('Bronze',0,.989,0,1.127,.112,.661)
  box('Bone',0,1.054,0,1.046,.041,.585)
  for j in range(3):
   with place(-.298+j*.291,1.079+.005*j,0,.123-j*.106):
    sheet('Ration',0,0,0,.329,.492,True,.009,14)
  codesign('Count',0,1.855,-.435,.546,.739)
  candle(-.595,.951,.182,.165)
 with place(-9.527,0,2.814,pi/2):
  rack(1.15,2.483,5,False)
  for i in [0,1,3,4]:stacks(.017,.262+i*.419,.031,4)
  folio(0,1.105,.145,-.14,.333,.116,.393,'Wine')
  sheet('Ticket',0,1.224,.188,.223,.309,True,.008,9)
  ring('Gilt',0,1.17,.379,.055,.012)
 with place(-9.469,0,6.816):
  for s in [-1,1]:box('Iron',-.096,1.607,.361*s,.071,3.221,.077)
  with place(tag='Car'):
   for y in [1.991,2.683]:box('Oak',.144,y,0,.468,.069,.749)
   for s in [-1,1]:
    box('Oak',-.067,2.318,.321*s,.056,.767,.052)
    for j in range(5):box('Burn',.134,2.089+j*.114,s*.332,.422,.082,.048)
   ring('Gilt',.163,2.506,0,.199,.024)
 lantern(-8.823,2.355,4.125,.733)
 clutter(-8.795,3.747,.99,6.533,54)
# Loose cart rolls down a short rail when the lift brake comes free.
with place(-15.628,0,4.401,tag='Cart'):
 for s in [-1,1]:
  for j in [-1,1]:
   ring('Iron',s*.384,.108,j*.243,.09,.019)
   rod('Bronze',(s*.384,.108,j*.243),(s*.384,.806,j*.243),.022)
  for y in [.22,.667]:box('Dark',0,y,0,.893,.063,.517)
  box('Oak',0,.753,s*.247,.864,.119,.039)
  rod('Bronze',(s*.384,.808,-.243),(s*.384,.808,.243),.023)
 stacks(.168,.702,.003,3)
 stacks(-.199,.705,.016,4)
 stacks(.122,.252,.022,3)
for j in [-1,1]:box('Iron',-14.233,.004,4.401+j*.243,3.838,.013,.047,.003)
