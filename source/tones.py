import numpy as n,wave
from pathlib import Path
for i,f in enumerate([293.665,440,659.25]):
 t=n.arange(79380)/44100
 a=sum(vol*n.sin(2*n.pi*f*m*t)*n.exp(-d*t) for m,vol,d in [(1,1,3.5),(2.027,.33,5.5),(3.932,.14,8.3),(5.12,.12,15)])
 a*=n.minimum(1,t*670)*n.minimum(1,(1.8-t)*10)
 with wave.open(str(Path(__file__).resolve().parents[1]/'game'/'audio'/('pipe%d.wav'%i)),'w') as w:
  w.setparams((1,2,44100,len(t),'NONE',''))
  w.writeframes((a*16200).astype('<i2').tobytes())
