"""Procedural dust prints for the spectral path and custom application mark."""
from PIL import Image, ImageDraw, ImageFilter
import math,random
from pathlib import Path
import numpy as np
root=Path(__file__).resolve().parents[1]/'game'/'ui'
def shoe():
 for i in range(4):
  rng=np.random.default_rng(i+3266)
  im=Image.new('L',(192,384))
  d=ImageDraw.Draw(im)
  d.ellipse((26,17,170,211),fill=229)
  d.ellipse((35,70,157,238),fill=246)
  d.polygon([(52,219),(138,202),(129,245),(125,271),(40,270)],fill=193)
  d.rounded_rectangle((41,268,151,368),32,fill=248)
  d.rounded_rectangle((54,282,139,351),18,outline=37,width=6)
  d.line((24,257,165,257),0,width=19)
  for j in range(10):
   y=42+j*19
   d.line([(27,y),(72,y+13),(166,y-11)],26,width=6)
  for _ in range(1800):
   x,y=rng.integers([0,0],[192,384])
   d.ellipse((x,y,x+rng.integers(1,8),y+rng.integers(1,7)),int(rng.integers(14,145)))
  def rand(n):return np.asarray(Image.fromarray(rng.normal(0,1,(384//n,192//n)).astype('f')).resize(im.size,3))
  a=np.clip(np.asarray(im.filter(ImageFilter.GaussianBlur(1.25)))*(.71+.21*rand(22)+.24*rand(7)+.22*rand(1)),0,255).astype('uint8')
  img=Image.new('RGBA',im.size,(255,255,255,255));img.putalpha(Image.fromarray(a))
  if i%2:img=img.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
  img.save(root/f'print{i}.png')
def icon():
 im=Image.new('RGBA',(1024,1024))
 d=ImageDraw.Draw(im)
 d.rounded_rectangle((55,55,969,969),202,fill='#0e1a20',outline='#654532',width=15)
 d.rounded_rectangle((87,87,937,937),176,outline='#997147',width=4)
 for r in [320,342,303,202]:
  d.ellipse((512-r,512-r,512+r,512+r),outline='#614536',width=6)
 for i in range(12):
  a=i*math.pi/6
  x=512+227*math.cos(a);y=512+227*math.sin(a)
  d.ellipse((x-71,y-71,x+71,y+71),outline='#754e34',width=6)
 d.ellipse((442,219,582,357),fill='#15191a',outline='#dfaf6a',width=22)
 d.ellipse((449,612,575,752),fill='#b27d44')
 d.polygon([(250,666),(250,621),(310,564),(335,505),(355,375),(388,301),(446,268),(578,268),(636,301),(669,375),(689,505),(714,564),(774,621),(774,666)],fill='#ddb370')
 d.line([(479,268),(526,410),(477,463),(522,523),(487,590),(523,671)],fill='#251b13',width=24)
 d.line((292,596,732,596),fill='#251b13',width=15)
 im.save(root/'Valcour.png')
shoe();icon()
