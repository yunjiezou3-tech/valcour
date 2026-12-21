"""Create resonant cable, reel and case noises, mono for spatial playback."""
from pathlib import Path
import numpy as np, wave
out=Path(__file__).resolve().parents[1]/'game'/'audio'
rng=np.random.default_rng(4126)
sr=44100
def write(name,a):
 a*=np.minimum(1,np.arange(len(a))/630)*np.minimum(1,np.arange(len(a))[::-1]/1450)
 with wave.open(str(out/(name+'.wav')),'wb') as f:
  f.setparams((1,2,sr,len(a),'NONE',''))
  f.writeframes((16000*a/max(abs(a))).astype('<i2').tobytes())
def osc(t,f):return np.sin(np.cumsum(np.broadcast_to(f,t.shape))*2*np.pi/sr)
def rub(t,w):
 n=rng.normal(0,1,len(t))
 return np.convolve(n,np.hanning(w)/np.sqrt(w),'same')
t=np.arange(int(sr*1.494))/sr
f=(121+9*np.sin(6*t)+6*np.cos(7*t))*(1+.012*rub(t,451))
a=sum(osc(t,m*f)/m for m in [1,2.023,4.18,7.9,11.3])*(1+.36*rub(t,320))*.174
a+=.23*rub(t,78)+.051*rub(t,10)
a*=np.sin(t*np.pi/1.494)**2*(.66+.36*np.sin(36*t+51*t*t))
d=np.maximum(0,t-1.232)
a+=np.minimum(1,d*370)*np.exp(-16*d)*(.57*osc(t,67)+.54*osc(t,109)+.19*rub(t,47))
write('reel',a)
t=np.arange(sr*11)/sr
f=46+.4*np.sin(.54*t)
a=sum(osc(t,m*f+np.cos(m*t*.56)*1.25)*(.46 if m<3 else .11) for m in [1,1.05,2.035,2.07,3.079,5.121])
a+=.246*rub(t,668)
write('tension',a*(np.sin(t*np.pi/11)**1.35)*(.8+.16*osc(t,1.1)))
t=np.arange(int(sr*.625))/sr
a=osc(t,136+rng.normal(0,1,len(t)))+.35*osc(t,267)+.17*rub(t,48)
write('motor',a*(np.exp(-8*t)+.83*np.exp(-9*np.abs(t-.287))))
