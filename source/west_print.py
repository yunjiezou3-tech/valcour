"""Printing plates for the archive. Inherits the grain synthesis from the original paper stock."""
from pathlib import Path
exec(Path(__file__).with_name('graphics.py').read_text().split("for i in range(2):")[0])
for i,(name,title) in enumerate([('Ration','DÉPENSES  DE  BOUCHE'),('Count','CUISINE  •  NOVEMBRE'),('Survey','BIBLIOTHÈQUE   EST'),('Plate','DÉPÔT     DE     L’OUEST'),('Ticket','FILATURE   •   36'),('Quire','V A L C O U R')]):
 base(720,956,['#d6b377','#ead6a0','#b7ba9d','#7e231c','#c6bb96','#305455'][i])
 c=['#5f3324','#5d4133','#293b42','#f4c879','#392815','#edc67c'][i]
 for r in [21,31,42]:d.rectangle((r,r,W-r,H-r),outline=c,width=3 if r==31 else 1)
 for x in [65,655]:
  for y in [65,891]:ring(x,y,18,4,c)
 text(360,138,title,43,c)
 text(360,211,'V A L C O U R    •    1 8 9 6',24,c)
 if i in [0,1]:
  for j in range(11):d.line((73,270+42*j,647,270+42*j),fill=c,width=2)
  for x in [73,221,531,647]:d.line((x,270,x,690),fill=c,width=2)
  for j in range(8):
   text(146,292+42*j,str(j+1)+'  XI',26,c,True)
   text(374,292+42*j,'Pensionnaires' if i else ['Anne','Mila','Ida','Rose','Jeanne','Suzanne','Total',''][j],33,c,True)
   text(595,292+42*j,str(([1]+[0]*7 if i else [1]*6+[6,''])[j]),27,c)
  text(471,773,'Le régisseur' if not i else 'Intendance',52,c,True)
 elif i==2:
  for j in range(7):
   x=104+84*j
   d.arc((x-29,356,x+29,482),180,360,c,width=3)
   for s in [-1,0,1]:d.line((x+s*29,421 if s else 356,x+s*29,577),fill=c,width=3)
  for y in [323,584,626]:d.line((65,y,660,y),fill=c,width=3)
  text(360,713,'1,80 m    •    Façade orientale',29,c)
 else:
  for j in range(44):
   a=j*math.pi/22
   x=360+118*math.cos(a);y=484+118*math.sin(a)
   ring(x,y,57 if j%2 else 96,2,c)
  for r in [195,202,247,253]:ring(360,484,r,3,c)
  text(360,482,['','','','III','36','V'][i],92,c)
  text(360,834,['','','','REGISTRES','2   XI   1896','ANNUAIRE'][i],32,c)
 age(name,1.15,52)
base(1100,2400,'#203f43')
for k in [12,34,79,92,144,150]:
 d.rectangle((k,k,1099-k,2399-k),outline='#d39154',width=4 if k!=34 else 10)
for x in [112,988]:
 for j in range(30):ring(x,138+j*73,23,3,gold)
for z in [460,1200,1940]:
 for n in range(24):
  a=n*math.pi/12
  ring(550+int(math.cos(a)*173),z+int(math.sin(a)*173),98,4,'#b49057')
  ring(550+int(math.cos(a)*280),z+int(math.sin(a)*280),58,5,'#6a5336')
 for r in [70,142,244,350]:ring(550,z,r,4,'#d29c59')
for _ in range(37000):
 x=random.randrange(W);y=random.randrange(H)
 d.line((x,y,x+random.randint(1,18),y),fill=random.choice(['#172827','#394349','#97704a']))
age('Atlas',1.5,35)
