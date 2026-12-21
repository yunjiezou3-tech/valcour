"""Generate custom physical prints, a wool runner, a dial, and stained glass."""
from PIL import Image,ImageDraw,ImageFont
import numpy as np, random, math
from pathlib import Path
root=Path(__file__).resolve().parents[1]/'game'/'pbr'
random.seed(292)
rng=np.random.default_rng(555)
def base(w,h,bg):
 global im,d,W,H
 W,H=w,h; im=Image.new('RGB',(W,H),bg); d=ImageDraw.Draw(im)
def text(x,y,t,size,col='#493423',script=False):
 f=ImageFont.truetype('/System/Library/Fonts/Supplemental/'+('SnellRoundhand.ttc' if script else 'Baskerville.ttc'),size)
 d.text((x,y),t,font=f,anchor='mm',fill=col)
def ring(x,y,r,w,c):d.ellipse((x-r,y-r,x+r,y+r),outline=c,width=w)
def age(name,v=.9,edge=0):
 def noise(s):
  return np.asarray(Image.fromarray(rng.normal(0,1,(max(2,H//s),max(2,W//s))).astype('f')).resize((W,H),3))
 n=noise(1)*6 + noise(4)*4 + noise(16)*6+noise(64)*7+noise(128)*9
 y,x=np.ogrid[:H,:W]
 e=np.maximum(abs(y/H*2-1),abs(x/W*2-1))
 n-=edge*e**9+np.maximum(0,noise(46)-1.12)*30
 a=np.clip(np.asarray(im).astype('f')+n[:,:,None]*v,0,255).astype('uint8')
 Image.fromarray(a).save(root/(name+'.jpg'),quality=94)
gold='#d2a965';ink='#322921'
for i in range(2):
 base(600,830,'#e2cc98' if i==0 else '#d7b784')
 d.rectangle((28,28,572,802),outline='#735438',width=2)
 text(300,83,['LIVRE  DE  CAISSE','LA  VEILLE'][i],43)
 text(300,134,'V A L C O U R    •    1 8 9 6',19)
 if i==0:
  for x in [65,165,422,505,542]: d.line((x,184,x,715),fill='#90604d',width=2)
  for j in range(14):
   y=184+j*40
   d.line((60,y,548,y),fill='#90604d',width=1)
   if j<13:
    text(113,y+17,str(j+2)+'  XI',22,script=True)
    text(280,y+20,random.choice(['Frais de port','Poudre','Dépôt','Rente','Argent','Monnaie','Hôpital','La chapelle']),29,script=True)
    text(460,y+17,str(random.randint(2,248)),25,script=True)
  d.line((70,277,520,292),fill='#491713',width=5)
  d.rectangle((69,267,501,301),fill='#d6bd90')
  text(113,280,'4 XI',22,script=True)
  text(280,280,'Argenterie',29,script=True)
  text(460,280,'400',27,script=True)
  d.line((207,269,421,286),fill='#6b361b',width=4)
  text(420,750,'A. Vey',48,script=True)
 else:
  for j,t in enumerate(['Inventaire de la maison', 'Chapelle et salles annexes', '', 'Linge, huile et chandelles', 'Argenterie et mobilier', 'Ouvrages à relier', 'Registres à retourner', '', 'Service des archives']):
   text(300,210+55*j,t,34,script=True)
  for r in (42,48):ring(438,703,r,3,'#893624')
  text(438,703,'E',59,'#893624',True)
 age(['Ledger','Note'][i],1.15,52)
base(1024,1024,'#dfc993')
for r,w in [(506,17),(475,4),(413,2),(307,6),(288,2),(145,8),(130,2)]:ring(512,512,r,w,ink)
for i in range(60):
 a=i*math.pi/30
 def pt(r):return (512+math.sin(a)*r,512-math.cos(a)*r)
 d.line((pt(460),pt(431 if i%5 else 415)),fill=ink,width=3 if i%5 else 9)
 if not i%5:text(*pt(361),'XII I II III IV V VI VII VIII IX X XI'.split()[i//5],74,ink)
text(512,296,'Valcour',65,ink,True);text(512,708,'M D C C C L X I',22,ink)
age('Dial',1.6,26)
base(1024,550,'#372f27')
for i in (17,28,43):d.rectangle((i,i,1023-i,549-i),outline=gold,width=3)
text(512,131,'S I L E N T I U M',80,gold)
text(512,237,'4   •   X I   •   1 8 9 6',50,gold)
text(512,359,'V A L C O U R',47,gold)
text(512,427,'REQUIESCANT   IN   PACE',26,gold)
age('Tablet',1.1,22)
base(768,3072,'#641d1a')
for k in (8,24,94,111,125):
 d.rectangle((k,k,767-k,3071-k),outline='#b98f50',width=5 if k!=24 else 11)
def diamond(x,y,r,c,w):
 d.line([(x-r,y),(x,y-r),(x+r,y),(x,y+r),(x-r,y)],fill=c,width=w,joint='curve')
for j in range(36):
 for x in [61,706]:
  diamond(x,88+j*83,30,'#bc975f',7);diamond(x,88+j*83,14,'#251f1b',10)
for j in range(6):
 y=375+j*465
 for k in range(16):
  a=k*math.pi/8;x0=384+math.sin(a)*131;y0=y+math.cos(a)*131
  diamond(x0,y0,29,'#a4653c',3)
 for r,c in [(230,'#c29550'),(211,'#301f1c'),(176,'#ae6131'),(117,'#371a17'),(91,'#c49c5f'),(62,'#a66332'),(33,'#d4a861')]:diamond(384,y,r,c,10)
for i in range(8000):
 x=random.randrange(W);y=random.randrange(H)
 d.line((x,y,x+random.randint(1,12),y),fill=random.choice(['#44251b','#92643b','#a25730']))
age('Carpet',1.3,10)
base(1024,1024,'#243844')
for i in range(16):
 for j in range(16):
  x=i*64;y=j*64
  c=random.choice(['#779ca9','#6184a7','#a0b4b3','#4d788a','#749497'])
  if i in (0,15) or j in (0,15):c=['#562728','#966738'][(i+j)%2]
  d.rectangle((x+2,y+2,x+62,y+62),fill=c)
age('Pane',1.65,15)
base(1024,1024,'#1e2837')
for i in range(24):
 a=i*math.pi/12
 for j in range(6):
  r=460-72*j
  d.pieslice((512-r,512-r,512+r,512+r),i*15+0.45,(i+1)*15-0.45,fill=['#905537','#507e98','#336588','#893839','#7baaac','#bd875d'][(i%2+j)%6],outline='#13181a',width=5)
for i in range(12):
 a=i*math.pi/6
 for r in [312,198]:
  ring(512+math.cos(a)*r,512+math.sin(a)*r,72,11,'#242731')
ring(512,512,95,14,'#f3c880')
age('Rose',1.4,17)

# Independent paper stocks for primary exhibits. The close-up and transcript refer to the same objects.
for name,year,title,rows in [
 ('Louise',1912,'4  NOVEMBRE',['À qui viendra après moi,','Le soir de l’incendie,','j’avais neuf ans.','J’ai frappé trois coups.','Un seul m’a répondu.','Les trois clous de la porte','sont encore à leur place.','','Louise Laurent']),
 ('Elise',1896,'4  NOVEMBRE',['Ma petite Louise,','Ne viens pas me chercher.','J’ai vu Vey mettre le feu','aux papiers dans la bassine.','La copie est dans un livre','envoyé au dépôt ouest.','Ne la lui laisse pas.','Ta mère, Élise     E.L.']),
 ('Return',1896,'2  NOVEMBRE',['Dépôt ouest','Bordereau de retour','','Six manteaux de laine','Taille enfant','','Motif du retour','Il ne reste plus d’enfants.']),
 ('Herald',1896,'LE  COURRIER',['6 novembre 1896', 'INCENDIE À VALCOUR','','Le régisseur déclare','que la sonneuse a emporté','un coffre d’argenterie.','','Les six pensionnaires','avaient déjà quitté le foyer.'])]:
 base(600,830, {'Louise':'#efd098','Elise':'#c3b080','Return':'#cbb18c','Herald':'#d5c6a5'}[name])
 d.rectangle((25,23,575,803),outline='#74543b',width=2)
 text(300,89,title,41)
 text(300,149,'V A L C O U R     •     '+str(year),19)
 for k,row in enumerate(rows):
  text(301,218+k*55,row,36 if name in ['Elise','Louise'] else 31,script=name in ['Elise','Louise'])
 if name=='Return':
  for r in (49,54):ring(425,703,r,3,'#863c32')
  text(425,703,'O',51,'#883c32')
 age(name,1.21,52)
