# South survey hall. This file is evaluated by castle.py before the Blender export.
random.seed(1912)
with place(tag="Portico"):
 box('Flag',0,-.155,11.22,7.56,.305,7.87)
 box('Block',0,2.76,15.24,7.81,5.55,.48)
 for s in [-1,1]:
  if s==1:box('Block',s*3.75,2.75,11.24,.5,5.6,8.14)
  else:
   box('Block',-3.75,2.75,7.84,.5,5.6,1.34)
   box('Block',-3.75,2.75,12.875,.5,5.6,4.87)
   box('Block',-3.75,4.075,9.475,.5,2.94,1.93)
  for h,d,H in [(.135,.26,.27),(.326,.31,.091),(.428,.255,.15),(3.243,.308,.148)]:
   if s==1 or h>3:box('Ash',s*3.455,h,11.228,d,H,7.72,.017)
   else:
    box('Ash',s*3.455,h,7.939,d,H,1.142,.017)
    box('Ash',s*3.455,h,12.764,d,H,4.648,.017)
  for z in (7.86,11.1,14.61):
   column(s*3.171,z,3.02)
  with place(s*3.366,0,9.48,-s*pi/2):
   archblocks(.959,1.16,2.434,.042,.21,.21)
   arch(.94,1.16,2.437,.17,.076)
   for j in range(9 if s>0 else 0):
    x=j*.2-.8;H=2.47+sqrt(1-(abs(x)/.965)**2)*1.04
    box('Burn',x,H*.5,.063,.192,H,.12,.008)
   for h in ([.29,1.91,2.274] if s>0 else []):
    box('Iron',0,h,.143,1.74,.123,.071)
    for j in range(8):rod('Bronze',(j*.219-.767,h,.174),(j*.219-.767,h,.21),.026)
   if s>0:ring('Bronze',.47,1.208,.215,.106,.022)
   if s>0:rod('Iron',(.47,1.3,.129),(.47,1.3,.219),.049)
   if s>0:box('Bronze',0,1.68,.157,.408,.174,.063)
   if s<0:
    box('Bronze',0,2.731,-.102,1.932,.253,.41)
    for i in range(3):box('Gilt',i*.089-.089,2.731,.123,.028,.102,.049,.004)
  with place(s*3.406,0,12.81,-s*pi/2):
   window(.938,2.92,.011)
  for z in (9.49,12.806):
   with place(s*3.259,0,z,-s*pi/2):
    arch(1.588,1.62,3.09,.109,.101,'Stone')
 for z in (7.823,11.114,14.625):
  for r,dz,m in [(.125,0,'Stone'),(.066,.152,'Ash'),(.063,-.152,'Ash')]:
   pipe(m,[(x,y,z+dz)for x,y,_ in pointed(3.212,1.998,3.13,54)],r,14)
 for z in (9.454,12.866):
  for s in (-1,1):
   pipe('Ash',[(x,y,z+s*x*.518)for x,y,_ in pointed(3.204,2.005,3.14,54)],.087,14)
 p=pointed(3.615,2.23,3.125,52)
 mesh('Lime',[(x,y,z) for x,y,_ in p for z in [7.27,15.18]],[(i*2,i*2+2,i*2+3,i*2+1) for i in range(len(p)-1)])
 # Glazed fanlight and three survey studs on two different planes
 with place(0,0,7.557):
  archblocks(1.467,1.478,2.58,.044,.237,.202)
  arch(1.45,1.416,2.58,.163,.081,'Ash')
  box('Dark',0,2.536,.079,2.903,.185,.207,.021)
  for s in [-1,1]:
   column(1.774*s,.171,2.537)

  with place(0,3.166,.117):
   disc('Rose',.574)
   for r,m in ((.27,'Bronze'),(.565,'Iron'),(.609,'Stone')):ring(m,0,0,.025,r,.038)
   for j in range(10):
    with place(rz=pi*j/5):
     ring('Iron',0,.388,.055,.128,.02)
     rod('Bronze',(0,.115,.026),(0,.279,.026),.015)
   rod('Gilt',(0,0,.05),(0,0,.135),.102,36,.066)
  for s in (-1,1):
   with place(tag='GateW' if s==-1 else 'GateE'):
    for j in range(6):
     x=s*(.124+.237*j)
     box('Dark',x,1.294,-.321,.233,2.54,.172,.01)
    for h in (.292,1.73,2.263):
     box('Iron',s*.736,h,-.201,1.383,.105,.073)
     for i in range(9):rod('Bronze',(s*(.11+i*.154),h,-.168),(s*(.11+i*.154),h,-.131),.023,16,.012)
    for j in (-1,1):
     box('Oak',s*.725+j*.526,1.009,-.183,.066,1.328,.081)
    ring('Bronze',s*.464,1.245,-.108,.144,.022)
    rod('Bronze',(s*.464,1.385,-.213),(s*.464,1.385,-.075),.06,32)
    rod('Bronze',(1.066*s,.935,-.19),(1.066*s,.935,-.112),.117,42)
    ring('Gilt',1.066*s,.935,-.098,.086,.015)
    rod('Gilt',(1.066*s,.935,-.11),(1.066*s,.935,-.044),.064,24,.021)
    if s==1:
     box('Iron',.464,.96,-.196,.134,.256,.081)
     box('Bronze',.464,.928,-.139,.167,.044,.057)
     rod('Bronze',(.464,.923,-.146),(.464,.923,-.029),.028,18,.044)
 # Brass survey windrose, inlaid registration lines and marquetry
 with place(0,.002,11.38):
  lathe('Ash',0,0,0,[(0,.727),(.015,.714)],80,.003)
  for r,m in [(.718,'Iron'),(.656,'Bronze'),(.614,'Gilt'),(.322,'Bronze'),(.078,'Gilt')]:ring(m,0,.018,0,r,.011,True,92)
  for i in range(16):
   with place(angle=i*pi/8):
    r=.586 if i%2==0 else .408
    mesh('Gilt',[(0,.024,-.08),(.053,.022,-.22),(0,.023,-r)],[(0,1,2)])
    mesh('Bronze',[(0,.024,-.08),(-.053,.022,-.22),(0,.023,-r)],[(2,1,0)])
    rod('Bronze',(0,.016,-.682),(0,.032,-.682),.012,8)
 # Shelved postal counter
 with place(-2.691,0,12.669,pi/2):
  for ix in (-1,1):
   for iz in (-1,1):spin('Dark',ix*.97,0,iz*.386,.115,.936)
  for h,w,d,m in [(.188,2.05,.929,'Dark'),(.266,2.09,.973,'Oak'),(.828,2.087,.947,'Dark'),(.916,2.271,1.06,'Oak')]:
   box(m,0,h,0,w,.084,d,.016)
  box('Dark',0,.555,0,1.93,.524,.79)
  for q in range(5):
   x=q*.367-.731
   for j in (0,1):
    y=.424+j*.244
    dep=.202 if (q,j)==(1,1) else .06
    box('Oak',x,y,.392+dep*.5,.341,.216,dep,.009)
    box('Bronze',x,y+.027,.41+dep,.134,.058,.024)
    ring('Bronze',x,y-.024,.441+dep,.039,.008)
  for j in range(10):
   with place(U(-.43,.4),.967+j*.002,U(-.29,.21),U(-1,1)):
    sheet(pick(['Note','Ledger']),0,0,0,.23,.32,True,.005,11)
  with place(0,1.003,.231,-.138):
   box('Claret',0,0,0,.415,.024,.362)
   sheet('Louise',0,.018,0,.31,.326,True,.011,14)
   lathe('Claret',.09,.022,.06,[(0,.044),(.012,.047),(.018,.038)],27,.13)
   ring('Bronze',.09,.042,.06,.028,.003,True)
  for j in range(4):folio(-.779,.96+.058*j,-.06,U(-.21,.3),.247,.058,.424)
  vessel(.769,.96,-.237,.135,.364)
  for j in range(3):candle(.654+.102*j,.96,.187+.051*j,U(.161,.369),.043,j!=2)
  spin('Bronze',-.55,.965,.224,.067,.222)
 # Iron rail and a row of empty numbered cloakroom pegs
 with place(2.823,0,12.735,-pi/2):
  for s in (-1,1):spin('Dark',1.11*s,0,0,.134,2.169)
  for h,w,d in [(.22,.133,.276),(1.755,.197,.165),(1.95,.077,.242)]:box('Oak',0,h,0,2.32,w,d)
  for j in range(7):
   x=(j-3)*.29
   pipe('Bronze',[(x,1.784,.071),(x,1.698,.137),(x,1.697,.214),(x,1.746,.248)],.017,12)
   ring('Gilt',x,1.819,.096,.037,.008)
  for j in range(4):box('Oak',0,.467,j*.127-.187,2.427,.072,.119)
  for i in range(3):folio(.45+i*.197,.51,.035,U(-.22,.15),.147,.035,.178)
  with place(-.416,.515,0,-.117):sheet('Ledger',0,0,0,.27,.36,True,.009,10)
 # Rusting grille, flood marks, candle trays, abandoned baggage
 with place(0,0,14.885,pi):
  archblocks(1.125,1.31,2.12,.035,.287,.227)
  for i in range(17):
   x=(i-8)*.136
   rod('Iron',(x,0,.077),(x,2.14+1.221*sqrt(1-(x/1.127)**2),.077),.022,12)
  for y in [.29,1.107,1.96]:box('Iron',0,y,.089,2.33,.083,.106)
 for x,z,h,n in [(-2.168,8.318,1.4,4),(2.27,8.135,1.093,3),(2.319,14.13,1.27,2)]:stand(x,z,h,n)
 for i in range(118):
  x=pick([-1,1])*U(1.3,3.36);z=U(7.9,14.95);r=U(.005,.036)
  lathe(pick(['Stone','Char','Burn','Ash']),x,-.005,z,[(0,r),(.012,r*.95),(r*.7,r*.37)],9,.52)
 for i in range(13):
  x=pick([-1,1])*U(1.1,3.01)
  with place(x,.006+i*.00091,U(8.48,14.7),U(-2,2)):sheet(pick(['Note','Ledger']),0,0,0,.2,.295,True,U(.009,.041),9)
 # Pipe organ transmitter and a paper inspection slot by the bell
 with place(.752,0,-9.176):
  spin('Dark',0,.004,0,.162,.854)
  box('Dark',0,.864,0,.627,.117,.302)
  for j in range(3):
   x=(j-1)*.178;H=.425-.082*j
   lathe('Bronze',x,.92,0,[(0,.058),(.057,.055),(.081,.044),(H,.041),(H+.018,.058),(H+.038,.058),(H+.038,.032),(H,.033),(.086,.028)],27)
   box('Gilt',x,.86,.165,.114,.066,.047)
 # Access drawer at south end with the facsimile
 with place(-1.939,0,6.212,pi):
  spin('Oak',0,0,0,.139,1.007)
  box('Dark',0,.989,0,1.014,.081,.616,.012)
  sheet('Ledger',-.103,1.034,.027,.331,.432,True,.009,13)
  folio(.313,1.031,-.08,.03,.171,.088,.286)
  candle(.345,1.036,.176,.156)
 # Brass release cable and guides
 for x in [1.597,1.63]:
  pipe('Bronze',[(x,2.82,-6.516),(x,3.442,-6.516),(3.471,3.442,-6.31),(3.566,3.442,-.419),(3.57,2.492,-.419)],.011,10)
 with place(3.531,0,-.24,-pi/2):
  rod('Iron',(.493,.962,0),(.51,.962,.277),.037)
  # The grip turns about the pin. The ratchet wheel is fixed to its spindle.
  rod('Iron',(.51,.962,.135),(.51,.962,.276),.093,40)
  ring('Gilt',.51,.962,.24,.078,.012)
  for j in range(10):
   with place(.51,.962,.151,rz=j*pi/5):box('Bronze',0,.099,0,.02,.038,.032,.004)
  with place(tag='Handle'):
   rod('Bronze',(.51,.962,.285),(.51,1.324,.285),.026)
   rod('Claret',(.51,1.325,.253),(.51,1.325,.414),.044,24)
   for z in (.253,.401):ring('Bronze',.51,1.325,z,.046,.006)
   rod('Gilt',(.51,.962,.276),(.51,.962,.324),.047,24,.036)
  with place(-.021,1.272,.244,rz=-.19):
   sheet('Indigo',0,0,0,.21,.264,False,.005,12)
   for j in range(6):box('Wax',-.002,.095-.024*j,.009,.151 if j!=5 else .073,.004,.002,0)
 # Six brass name plates and a torn piece of indigo cloth on the last peg.
 with place(2.823,0,12.735,-pi/2):
  for i in range(6):
   with place((i-3)*.29,1.583,.091,rz=(i%3-1)*.048):
    pipe('Wire',[(0,.11,.121),(-.021,.041,.019),(.019,.042,.019),(0,.11,.121)],.003)
    box('Bronze',0,0,0,.151,.086,.015,.004)
    box('Vellum',0,0,.009,.125,.053,.004,.002)
    for j in range(i+1):box('Burn',.014*(j-i/2),0,.012,.006,.034,.002,.001)
  with place(.866,1.574,.219,rz=-.11):
   sheet('Indigo',0,0,0,.191,.271,False,.023,22)
   pipe('Gilt',[(-.071,.061,.032),(-.011,0,.023),(.071,.073,.03),(.024,-.049,.019),(.04,-.104,.018),(-.009,-.061,.017),(-.054,-.102,.018),(-.031,-.041,.019),(-.071,.061,.032)],.004)
 # A contact print on the lower edge of the bell note. One tooth is missing.
 with place(.086,.968,-9.877,rz=-.14):
  ring('Burn',-.078,-.124,.003,.024,.004)
  rod('Burn',(-.054,-.124,.003),(.089,-.124,.003),.0055)
  for x,h in [(.036,.026),(.05,.009),(.066,.018),(.083,.031)]:
   box('Burn',x,-.123-h*.5,.003,.01,h,.007,.001)
 # Slot and brass runners of the receipt holder
 with place(.752,.772,-9.176):
  box('Oak',0,0,0,.404,.118,.304,.009)
  box('Iron',0,0,.154,.346,.072,.014,.006)
  box('Burn',0,0,.164,.282,.021,.011,.003)
  with place(tag='Receipt'):
   sheet('Return',0,0,.044,.252,.213,True,.004,13)
