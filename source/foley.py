"""Modal resonance of a cracked bell and a sprung shutter; complements recorded audio."""
import wave,numpy as np
from pathlib import Path
root=Path(__file__).resolve().parents[1]/'game'/'audio'
def save(name,v):
 with wave.open(str(root/(name+'.wav')),'w') as f:
  f.setparams((1,2,44100,len(v),'NONE',''))
  f.writeframes((v/abs(v).max()*29490).astype('<i2').tobytes())
rng=np.random.default_rng(1986)
t=np.arange(44100*9)/44100
v=t*0
for freq,volume,tau in [(83,.46,2.6),(167,.9,2.1),(202,.45,2.46),(249,.24,1.21),(331,.52,2.17),(402,.32,.69),(526,.4,.76),(651,.18,.59),(982,.22,.53),(1351,.19,.24),(3012,.08,.17)]:
 for dev in [0,1.37]:
  v+=volume*np.exp(-t/tau)*np.sin(2*np.pi*t*(freq+dev))
v+=rng.normal(0,.32,len(t))*np.exp(-t*39)
save('toll',v*np.minimum(t*300,1)*np.clip((9-t)*2,0,1))
t=t[:11466];v=t*0
for dt in [.01,.087,.107]:
 u=np.maximum(0,t-dt)
 v+=(u>0)*np.exp(-u*86)*(rng.normal(0,.6,len(t))+.37*np.sin(u*17800)+np.sin(u*5400))
save('shutter',v)
