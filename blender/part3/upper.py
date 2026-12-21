"""Upper court. All measurements in metres, Y up. The gallery crosses the south door."""
random.seed(341896)
def fabric(m,fn,n=68,k=39,edge=False):
 V=[];F=[];A=[]
 for j in range(k+1):
  for i in range(n+1):
   u=i/n;v=j/k
   V.append(fn(u,v));A.append((u*4.65,v*6.9))
   if i*j:
    q=len(V)-1;F.append((q-n-2,q-1,q,q-n-1))
 mesh(m,V,F,0,A,True)
 if edge:
  pipe('Gilt',V[-n-1:],.009,7)
  for a in [0,n]:pipe('Hide',V[a::n+1],.008,7)
def drape(width,h,m,open_,s):
 phase=U(.1,4)
 def fold(u,v):
  tuck=(.20+.116*cos(6.95*v-.46)+.53*(1-v)**3) if open_ else .993
  a=u*42+phase+sin(7*v+u*5)*.76
  x=s*width*(1-u*tuck)+.025*sin(8*v)*u
  y=h*(1-v)+v*.111+.06*sin(u*6)*v+.03*sin(a)*v**6
  z=(.083*cos(a)+.019*sin(a*2))*(.5+tuck*.6)+.103*sin(4*v+u)+.074*v**8
  return (x,y,z)
 fabric(m,fold,68,51,True)
 if open_:
  with place(s*width*.91,h*.525,.04,rx=.17):
   for k in range(4):ring('Gilt',0,k*.013,0,.174,.008,True)
   pipe('Bronze',[(0,0,.172),(.063,-.179,.19),(.073,-.45,.221)],.011)
   lathe('Gilt',.073,-.62,.221,[(0,.056),(.134,.019),(.158,.033),(.18,.012)],18)
def cover(w,d,h,m,turned):
 def fn(u,v):
  a=u-.5;edge=max(0,abs(a)-.396)*9.625
  b=max(0,v-.866)*7.46
  dx=w*(a*.985+math.copysign(.027*sin(edge*pi*.76),a)-.084*edge*(2*u-1))
  dz=d*(v-.46-.126*b+.024*sin(b*2.5))
  r=.38*sin(7*u+v*3)
  l=.018*cos(29*v+6*u+r)+.011*cos(53*v+7*u)+.013*sin(u*38+v*7)
  return (dx+edge*.026*sin(v*48),h+l-.379*max(edge,b)**1.6+turned*.12*math.exp(-((v-.14-.109*cos(6*u))**2)*182),dz+.053*b*sin(u*39)+turned*.166*(1-v)**4*sin(6*u))
 fabric(m,fn,70,68,True)
def quilt(x,y,z,w,d,a):
 with place(x,y,z,a):
  box('Linen',0,.061,0,w*.93,.11,d*.95,.05)
  fabric('Linen',lambda u,v:((u-.5)*w,.073+.119*(sin(u*pi)*sin(v*pi))**.475+.009*sin(u*26)*sin(v*24),(v-.5)*d),42,27,True)
def panels(w):
 n=round(w/.89)
 box('Burn',0,.543,0,w,1.08,.104)
 for h,s,d in [(.083,.17,.199),(.961,.078,.143),(1.077,.063,.204),(1.128,.039,.163)]:box('Oak',0,h,0,w,s,d)
 for i in range(n):
  x=(i+.5)*w/n-w/2
  box('Dark',x,.553,.048,w/n-.068,.736,.078)
  box('Oak',x,.561,.089,w/n-.171,.58,.054,.018)
  box('Dark',x,.558,.115,w/n-.228,.51,.035,.012)
def trunk(w,d,h):
 box('Dark',0,h*.5,0,w,h,d,.02)
 mould(0,h,0,w,d)
 for s in (-1,1):
  x=w*.364*s
  box('Bronze',x,h*.5,d/2,.067,h,.036)
  box('Iron',x,h+.148,0,.07,.028,d+.12)
  for j in range(5):rod('Bronze',(x,h*(j+.48)/5,d/2),(x,h*(j+.48)/5,d/2+.028),.014)
 box('Bronze',0,h-.021,d/2+.06,.15,.207,.042)
 ring('Iron',0,h-.083,d/2+.092,.056,.011)
def ironwork(w,h,n):
 for k in range(n+1):
  x=w*(k/n-.5)
  rod('Iron',(x,0,0),(x,h,0),.021,10)
  if k<n:
   for y in (.31,h-.366):ring('Bronze',x+w/n*.5,y,0,w/n*.492,.013,False,24)
 for y in (.118,h-.155,h-.548):box('Iron',0,y,0,w,.053,.083)
def cots(w,d,h,m,broken):
 for s in [-1,1]:
  for k in [-1,1]:
   x=w*s/2;z=d*k/2
   lathe('Iron',x,0,z,[(0,.03),(.03,.047),(.105,.022),(h-.07,.021),(h,.046),(h+.045,.036)],18,.03)
   lathe('Bronze',x,h+.041,z,[(0,.032),(.053,.056),(.089,.018)],16)
  box('Iron',w*.5*s,.406,0,.073,.096,d)
  with place(0,.395,d*s*.5):
   pipe('Iron',[(w*(i/32-.5),h-.411+.111*sin(i*pi/32),0) for i in range(33)],.026)
   for i in range(1,8):
    x=w*(i/8-.5)
    if broken and i in (3,4,5):
     pipe('Iron',[(x,0,0),(x,.157,.017),(x+.076,.246,.16)],.012);continue
    rod('Iron',(x,0,0),(x,h-.413+.11*sin(i*pi/8),0),.012)
    ring('Bronze',x,h*.54-.109,.011,.057,.009,False,22)
 box('Hide',0,.476,0,w,.167,d-.058,.054)
 if not broken:
  quilt(.026,.541,-d*.33,w*.766,.378,U(-.28,.26))
  with place(z=.27):cover(w*1.1,d*.793,.597,m,1)
 else:
  for i in range(14):rod('Wire',(-.42,.57,-.75+.11*i),(.41,.57,-.75+.11*i),.007)
  sheets(0,.579,.14,4)
def stairgate(s):
 with place(s*14.88,0,11.39,pi):
  archdoor(0,0,0,1.31)
  ironwork(2.54,2.81,14)
  codesign('Herald',0,1.36,.076,.388,.49)
  for j in range(12):
   box('Ash',0,-.175*j-.089,-.28*j-.28,2.58,.178,.28)
  box('Block',0,.56,-3.84,3,7,.34)
  for k in (-1,1):box('Block',1.45*k,.39,-2.18,.36,6.72,4.47)
  box('Lime',0,3.52,-2.18,3.1,.31,4.47)
# Upper shell and tall passage
with place(0,4.2,0,tag='Gallery'):
 for s in [-1,1]:
  x=12.5*s
  with place(x,0,0,tag='West' if s==-1 else 'East'):
   box('Plank',0,-.122,0,9,.244,16)
   beamroof(0,0,9,16,4.86)
   for i in (-1,1):
    box('Pale' if s==-1 else 'Lime',4.67*i,2.4,0,.34,4.92,16.4)
    with place(4.46*i,0,0,-i*pi/2):panels(15.88)
   box('Block',0,2.4,-8.16,9.32,4.92,.32)
   for k in (-1,1):
    with place(k*2.86,0,-7.949):window(.81,3.16)
   with place(0,0,-7.926):panels(8.88)
   for zz in [-5.36,.54,5.58]:
    with place(s*4.446,0,zz,-s*pi/2):window(1.086,3.12)
   for zz in [-2.34,2.89]:
    with place(s*4.33,0,zz,-s*pi/2):column(0,0,4.27)
   for k in [-1,1]:
    box('Block',k*2.979,2.4,8,3.04,4.8,.286)
    with place(k*2.979,0,7.835,pi):panels(2.94)
   box('Block',0,4.02,8,2.93,1.59,.286)
   archdoor(0,7.81,pi,1.54)
   archdoor(0,8.19,0,1.54)
   for j in range(6):clutter(U(-4,4),U(-7.46,7.42),.86,1.012,13)
  box('Flag',s*13.57,-.17,9.8,7.14,.34,3.6)
  box('Block',17.2*s,2.5,9.8,.4,5.1,4)
  box('Block',s*11.72,2.51,11.766,3.74,5.1,.332)
  box('Block',s*16.71,2.51,11.766,1.275,5.1,.332)
  box('Block',s*14.88,4.076,11.76,2.58,1.964,.366)
  stairgate(s)
  box('Lime',13.56*s,4.86,9.8,7.1,.34,3.7)
  lantern(s*14.63,2.68,9.868,2.1)
  for k in range(9):
   box('Stone',s*(10-(k+.5)*.28),.175*(k+1)-.224,9.8,.281,.448,3.6,.012)
   for z in (8.261,11.339):box('Bronze',s*(10-(k+.5)*.28),.175*(k+1),z,.261,.01,.088,.002)
  for z in (7.835,11.765):box('Block',s*7.18,2.87,z,5.97,6.34,.33)
  with place(s*9.95,0,9.8,s*pi/2):
   archdoor(0,0,0,1.71)
   if s<0:
    with place(tag='Bars'):ironwork(3.275,3.435,18)
  with place(s*6.32,1.575,11.52,pi):window(.95,2.71)
  with place(s*6.26,1.575,8.062):
   archblocks(1.23,1.3,2.54,.042,.241,.214)
   arch(1.22,1.28,2.54,.061,.077)
   codesign('Herald',0,1.646,.063,.86,1.174)
 box('Flag',0,1.402,9.8,14.96,.346,3.6)
 box('Block',0,3.25,11.78,8.62,6.5,.36)
 for x in (-2.37,0,2.37):
  with place(x,1.575,11.526,pi):window(.82,2.868)
 box('Lime',0,6.144,9.8,20,.38,4.14)
 for i,x in enumerate((-8.7,-5.62,-3,0,3,5.62,8.7)):
  if x==0:
   with place(tag='Lamp1'):lantern(0,4.34,9.83,1.64)
   continue
  with place(x,0,9.8,pi/2):
   box('Dark',0,5.835,0,3.62,.34,.236)
   archblocks(1.779,1.784,3.897,0,.204,.34)
   arch(1.709,1.72,3.89,0,.08,'Ash')
  if i%2:
   with place(tag='Lamp'+str(i//2)):lantern(x,4.34,9.83,1.45)
 for s in [-1,1]:
  box('Block',2.91*s,1.106,7.79,2.66,3.07,.49)
  box('Block',2.982*s,3.23,7.804,2.561,3.24,.377)
  for x in (1.653,4.02):column(s*x,8.127,4.87)
  with place(2.84*s,1.575,8.106):window(.701,2.47)
 box('Burn',0,1.605,8.071,3.419,.298,.231)
 with place(0,1.677,8.101):ironwork(3.11,.657,16)
 box('Oak',0,2.334,8.088,3.3,.09,.145,.022)
 box('Bronze',0,2.195,8.154,.516,.261,.062)
 for x in [-.157,0,.157]:rod('Gilt',(x,2.204,8.179),(x,2.204,8.241),.036)
 box('Block',0,4.899,7.48,8.6,2.4,1.06)
 for s in (-1,1):
  box('Ash',s*2.986,2.983,7.58,3.08,3.15,.836)
 box('Lime',0,3.858,7.478,3.282,.625,1.38)
 with place(0,3.408,7.584,rx=-.448):
  box('Ash',0,.144,0,3.095,.292,1.404,.027)
 archblocks(1.428,.844,3.045,8.042,.192,.242)
 for side in [-1,1]:spin('Stone',side*1.433,1.692,8.043,.115,1.177)
 sheet('Carpet',0,1.589,9.86,1.36,3.155,True,.005,28)
 for i in range(12):
  x=U(-6.88,6.88)
  if abs(x)>1:clutter(x,U(8.65,11.2),.86,.636,7,1.582)

# Chamber of the patroness
with place(0,4.2,0,tag='West'):
 with place(-12.96,0,-5.61):
  box('Dark',0,.446,0,2.612,.432,3.04,.047)
  box('Linen',0,.742,0,2.493,.232,2.974,.101)
  box('Oak',0,1.268,-1.456,2.475,1.457,.167,.032)
  for s in [-1,1]:
   for a in (-1,1):
    x=1.28*s;z=1.493*a
    spin('Dark',x,.012,z,.144,3.269)
    for y in (.34,.815,1.343,2.74,3.227):
     lathe('Gilt',x,y,z,[(0,.109),(.026,.141),(.055,.115)],24)
    lathe('Bronze',x,3.44,z,[(0,.145),(.04,.084),(.139,.124),(.213,.063),(.305,.002)])
   for side in (0,pi/2):
    with place(angle=side):
     w=1.28 if side==0 else 1.493
     d=1.493 if side==0 else 1.28
     with place(0,0,s*d,0 if s==1 else pi):
      box('Oak',0,3.275,0,w*2+.087,.218,.173)
      box('Bronze',0,3.184,0,w*2+.108,.045,.195)
      fabric('Velvet',lambda u,v:((u-.5)*w*2,3.188-v*(.253+.221*abs(sin(3*pi*u))),.101+.032*cos(95*u+v)),96,17,True)
      for i in range(25):
       x=(i/24-.5)*w*2
       h=2.932-.22*abs(sin(3*pi*i/24))
       lathe('Gilt',x,h-.093,.09,[(0,.022),(.064,.011),(.092,.018)],9)
      if side==0 and s==1:
       for tag,opened in [('Drawn',False),('Parted',True)]:
        with place(tag=tag):
         for edge in [-1,1]:drape(w*.994,3.142,'Velvet',opened,edge)
      else:
       for edge in [-1,1]:drape(w*.949,3.145,'Velvet',s==1 or side!=0,edge)
   quilt(.52*s,.848,-1.075,1.024,.596,U(-.18,.23))
  box('Dark',0,3.347,0,2.719,.14,3.13)
  mould(0,3.409,0,2.841,3.147)
  with place(z=.355):cover(2.892,2.557,.913,'Woad',1)
  sheet('Note',-.42,.996,.447,.252,.294,True,.006,11)
  ring('Bronze',-.199,.99,.517,.069,.009,True)
 sheet('Carpet',-12.611,.012,1.861,3.811,9.476,True,.019,53)
 stand(-14.956,-4.604,1.14,5)
 stand(-10.848,-5.969,1.556,3)
 # Brass shaving mirror and the carrier
 with place(-16.316,0,.503,pi/2):
  table(2.944,1.006)
  for s in [-1,1]:
   spin('Oak',s*.715,.942,-.11,.092,1.516)
   rod('Gilt',(s*.733,1.692,-.11),(s*.47,1.692,-.11),.035)
  with place(0,1.743,-.096,rx=-.148,tag='Looking'):
   for j in range(4):
    pipe(['Bronze','Oak','Gilt','Dark'][j],[((.521+.036*j)*cos(i*pi/60),(.69+.034*j)*sin(i*pi/60),0) for i in range(120)],.021 if j%2==0 else .031,10,True)
   verts=[(.527*cos(i*pi/64),.69*sin(i*pi/64),0) for i in range(128)]
   mesh('Mirror',verts,[tuple(range(128))])
   for j in range(24):
    with place(.578*cos(j*pi/12),.736*sin(j*pi/12),.044):
     rod('Gilt',(0,0,-.022),(0,0,.023),.026,12,.012)
   for i in range(6):
    a=i*.416+1.97
    pipe('Char',[(.521*cos(a)*r,.69*sin(a)*r+.007*sin(r*117),.003) for r in [1-j*.013 for j in range(random.randint(9,30))]],.0021,5)
  vessel(-1.054,.947,-.232,.128,.477)
  for s in [-1,1]:
   for j in range(3):candle(s*(.903+.2*j),.944,.147,U(.149,.347),.04,j!=2)
  sheets(-.07,.953,.227,4)
  with place(0,.973,.21,-.06):
   box('Wine',0,.016,0,.695,.032,.48)
   sheet('Survey',0,.036,0,.543,.397,True,.004,14)
  ring('Bronze',.666,.961,.348,.076,.012,True)
  for j in range(18):
   a=j*.189
   lathe('Wax',.674+.154*cos(a),.951,.264+.138*sin(a),[(0,.016),(.019,.011)],11)
 with place(-8.395,0,3.748,-pi/2):
  box('Dark',0,1.371,0,1.562,2.742,.514)
  mould(0,2.704,0,1.61,.564)
  for k in [-1,1]:spin('Bronze',k*.713,.023,.289,.093,2.617)
  for j in range(4):
   y=.416+.284*j
   box('Oak',0,y,.295,1.236,.259,.124)
   box('Burn',0,y,.359,1.136,.082,.016)
   box('Bronze',0,y+.054,.382,1.162,.022,.093)
   for k in [-1,1]:ring('Bronze',k*.469,y-.069,.391,.049,.008)
  sheet('Return',0,1.273,.398,.447,.196)
  with place(0,1.986,.31):
   disc('Dial',.468)
   ring('Gilt',0,0,.016,.472,.033)
   for a,r in [(3.971,.26),(3.666,.417)]:
    rod('Iron',(0,0,.055),(r*sin(a),r*cos(a),.055),.02,9,.009)
  rod('Bronze',(0,2.819,0),(0,4.601,0),.11,16)
  codesign('Herald',0,2.592,.326,.217,.231)
 with place(-8.492,0,-4.113,-pi/2):
  table(2.143,.73)
  trunk_base=.944
  with place(-.36,trunk_base,0):trunk(.913,.491,.371)
  sheet('Ticket',-.34,1.33,.315,.278,.143)
  spread('Return',.546,.944,.006)
  candle(.837,.95,-.21,.326)
  codesign('Atlas',.43,1.933,-.261,.783,.933)
 with place(-15.968,0,5.684,.994):trunk(1.478,.721,.496)
 with place(-9.211,0,-6.857,-.876):rack(1.876,2.293,4)
 with place(-15.828,0,-6.78,.364):
  table(1.343,.81)
  stacks(.31,.945,.017,4)
  vessel(-.25,.944,-.012,.162,.45,'Sea')
 with place(-14.848,0,7.497,pi):rack(1.282,2.626,5,False)
 with place(-9.447,0,7.4,pi):trunk(1.598,.672,.689)
 # Flat screen under the beam
 for j in range(3):
  with place(-9.794+.526*j,0,-1.09+.13*(j%2),-.24 if j==0 else (.24 if j==1 else -.24)):
   for k in [-1,1]:
    spin('Oak',k*.262,0,0,.042,2.02)
    box('Bronze',k*.242,.982,0,.031,1.655,.074)
   box('Woad',0,.997,0,.49,1.691,.044)
   ring('Bronze',0,1.436,.043,.174,.012)
   for y in (.161,1.86):box('Oak',0,y,0,.54,.096,.048)
 clutter(-8.976,3.766,1.09,1.821,25)
 clutter(-15.506,.456,.94,1.337,17)
# Nursery
with place(0,4.2,0,tag='East'):
 for i,(x,z,a) in enumerate([(9.443,-3.396,.211),(15.071,-2.437,-.502),(9.54,.881,1.3),(15.456,2.05,.244)]):
  with place(x,0,z,a):cots(.896,1.786,U(.97,1.151),['Woad','Linen','Velvet','Linen'][i],i==2)
 with place(12.52,0,-7.483):
  box('Dark',0,1.178,0,4.219,2.353,.363)
  mould(0,2.318,0,4.217,.47)
  for j in range(7):
   x=(j-3)*.562
   with place(x,0,.231):
    box('Oak',0,1.168,0,.544,1.992,.077)
    for k in [-1,1]:box('Burn',k*.261,1.151,.054,.022,1.962,.05)
    with place(tag='Badge'+str(j)):
     box('Hide',0,1.811,.052,.421,.379,.039)
     box('Linen',0,1.811,.076,.383,.341,.016)
     pattern=[[(0,-.118),(0,-.04),(-.102,.048),(-.06,.102),(.067,.102),(.108,.044),(0,-.04),(.075,-.099)],[(-.11,0),(.111,0),(.053,-.071),(-.058,-.071),(-.11,0)],[(0,-.113),(0,.06),(-.113,.117),(-.081,.007),(0,-.04),(.103,.019),(.111,.106),(0,.06)],[(-.11,-.116),(-.11,.106),(0,.029),(.11,.106),(.11,-.116),(0,-.043),(-.11,-.116)],[(-.08,-.111),(-.08,.118),(-.08,0),(.08,0),(.08,.118),(.08,-.111),(.08,-.06),(-.08,-.06)],[(-.112,.088),(.109,.088),(.064,-.057),(-.063,-.057),(-.112,.088),(.109,.088),(.139,.064),(.132,.006),(.085,-.014)],[(0,.117),(.103,0),(0,-.114),(-.103,0),(0,.117)]][j]
     pipe('Claret',[(a,1.811+b,.098) for a,b in pattern],.011)
    rod('Bronze',(0,1.43,.041),(0,1.43,.101),.112,20)
    pipe('Gilt',[(0,1.45,.09),(0,1.34,.141),(0,1.31,.198),(0,1.34,.278),(0,1.439,.307)],.023)
    if j!=3:
     with place(tag='Coat'+str(j)):
      fabric(['Woad','Linen','Velvet','Linen','Woad','Velvet','Linen'][j],lambda u,v:((u-.5)*(.143+.32*v),1.396-v*(.818+.047*j)+.033*cos(7*u)*v,.216+.046*sin(23*u+v*6)+.062*v),24,28,True)
    else:
     with place(tag='Lining'):sheet('Louise',0,1.03,.113,.338,.43,False,.017,16)
  for k in [-1,1]:spin('Dark',k*2.032,.03,.252,.086,2.278)
  stand(-2.904,.871,1.722,3)
 with place(16.413,0,5.631,-pi/2):
  table(1.814,.847)
  with place(.179,.944,0):trunk(.67,.444,.265)
  codesign('Note',.176,1.179,.291,.179,.156)
  for i in range(7):vessel(U(-.772,-.331),.945,U(-.289,.249),U(.036,.065),U(.136,.261),pick(['Sea','Wine','Slate']))
  candle(.677,.946,.141,.243)
  sheets(-.492,.96,.162,3)
 with place(8.646,0,5.522,pi/2):
  table(2.51,.978)
  spread('Ledger',0,.944,.054,.37,.453)
  stacks(.827,.944,.063,5)
  vessel(-.941,.944,-.161,.116,.32,'Sea')
  candle(-.68,.944,.233,.298)
  for j in range(4):candle(-1.099+.185*j,.944,-.022,U(.13,.249),.043,j!=1)
  codesign('Count',0,1.763,-.365,.691,.861)
 # Pipe mouth beside the rack
 with place(15.782,0,-6.923,-.71):
  pipe('Bronze',[(0,4.621,0),(0,1.852,0),(0,1.541,.032),(0,1.481,.163),(0,1.481,.383)],.081)
  with place(0,1.481,.234,rx=pi/2):
   lathe('Bronze',0,0,0,[(0,.077),(.144,.096),(.26,.157),(.341,.249),(.373,.246),(.383,.219),(.319,.209),(.18,.084)],42)
   lathe('Burn',0,.179,0,[(0,.083),(.015,.088)],32)
  for j in range(9):ring('Gilt',0,1.784+.31*j,0,.092,.016,True)
  box('Oak',0,.61,0,.44,1.22,.41)
  codesign('Ticket',0,1.033,.222,.29,.173)
 # A vacant swing in a window draught
 with place(12.526,0,1.981,tag='Swing'):
  for s in [-1,1]:
   x=.422*s
   for i in range(3):
    pipe('Wire',[(x+.008*sin(.74*j+2.093*i),.476+j*.033,.008*cos(.74*j+2.093*i)) for j in range(129)],.009,6)
   ring('Iron',x,4.497,0,.075,.013)
   ring('Wire',x,.486,0,.035,.015,True)
  box('Oak',0,.499,0,1.033,.079,.336,.027)
  box('Woad',0,.551,.006,.328,.035,.298,.014)
  sheet('Louise',0,.571,.035,.246,.163,True,.004,7)
 # Tumbled blocks, broken wheel, learning hoops
 for j in range(18):
  with place(U(13.276,14.091),.069,U(-.462,.856),U(0,pi)):
   box(pick(['Wine','Sea','Oak','Tan']),0,0,0,.134,.134,.134,.014)
   ring('Bronze',0,.068,0,.042,.005,True,18)
 with place(10.234,0,-6.864,.496):
  for k in (0,1):ring('Oak',0,.417,.127*k,.425,.021)
  for j in range(10):rod('Dark',(0,.42,0),(.425*cos(j*pi/5),.42+.425*sin(j*pi/5),0),.012)
 with place(9.565,0,7.356,pi):rack(1.93,2.116,4,False)
 with place(15.412,0,7.461,pi):trunk(1.884,.644,.363)
 clutter(12.693,-6.342,3.312,.953,23)
 clutter(9.438,4.212,.829,2.003,14)

# Retractable storm shutters. The bottom edge stops against the sill.
with place(0,5.775,0,tag='Gallery'):
 for j,x in enumerate([-6.32,-2.37,0,2.37,6.32]):
  w=1.943 if j in (0,4) else 1.725
  with place(x,0,11.286,pi):
   for s in [-1,1]:
    box('Burn',s*(w/2+.045),2.69,0,.094,3.42,.123)
    box('Bronze',s*(w/2+.047),2.69,.073,.034,3.45,.033,.003)
   with place(tag='Blind'+str(j)):
    for k in range(17):
     y=1.183+k*.192
     box(pick(['Dark','Dark','Burn','Oak']),0,y,0,w,.181,.057,.005)
     if k%3==0:
      for s in [-1,1]:
       rod('Iron',(s*w*.37,y,.039),(s*w*.37,y,.089),.018,8,.011)
    for s in [-1,1]:box('Iron',s*w*.37,2.718,.041,.059,3.236,.023)
    box('Bronze',0,1.144,.044,w,.126,.102)
    ring('Iron',0,1.086,.099,.075,.012)
# Guide wires, trunking and a splintered release spindle on the back of the handrail
with place(0,4.2,0,tag='Gallery'):
 for y in [2.031,2.09]:
  pipe('Bronze',[(.103,y,8.149),(1.51,y,8.149),(1.704,y+.23,8.214),(1.704,4.917,8.214),(1.977,5.045,8.214),(9.667,5.045,8.214)],.016)
 with place(-12.5,0,7.831,pi):
  codesign('Herald',0,3.839,.124,.572,.661)
