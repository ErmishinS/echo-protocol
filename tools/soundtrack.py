"""Generate the original score and cues. Python 3, ffmpeg with libvorbis."""
from pathlib import Path
from array import array
from math import exp, sin, pi
from random import Random
import wave, tempfile, subprocess
root = Path(__file__).resolve().parents[1] / "audio"
sr, tau = 32000, 2*pi
rng = Random(17)

def samples(duration):
    return array("f", [0])*int(sr*duration)

def write(path, buf, gain):
    with wave.open(str(path),"wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(sr)
        f.writeframes(array("h", (int(32765*max(-.99,min(.99,v*gain))) for v in buf)).tobytes())

def tone(data, start, f, dur, volume, end=None, attack=.01, noise=0, harmonics=.1, decay=4):
    pos=int(start*sr)
    b = (end-f)/dur/2 if end else 0
    for i in range(int(dur*sr)):
        t=i/sr
        a=min(1,t/attack)*min(1,(dur-t)*15)*exp(-t*decay/dur)
        theta=tau*t*(f+b*t)
        val=sin(theta)+harmonics*sin(theta*2.002)+harmonics*.45*sin(theta*3.01)
        if noise:
            val+=noise*rng.uniform(-1,1)
        data[(pos+i)%len(data)]+=a*volume*val

cues={
"on":[(0,495,.24,.5),(.08,740,.38,.5)],
"off":[(0,316,.22,.34,138)],"jump":[(0,248,.18,.4,650)],
"step":[(0,137,.064,.3,55,.003,.07)],"land":[(0,141,.135,.45,41,.004,.11)],
"lift":[(0,84,1.43,.32,260,.23,.03,.21,1.4),(1.23,142,.27,.35,60)],
"tick":[(0,1010,.14,.3,839)],"menu":[(0,416,.11,.28,690)],
"rewind":[(0,465,.32,.32,82,.01,.04)],
"save":[(0,794,.32,.33,98),(.08,197,.35,.39,449),(.21,880,.28,.23)],
"shard":[(0,740,.35,.32),(.06,988,.48,.41),(.14,1480,.62,.26)],
"win":[(i*.12,v,1.21,.35) for i,v in enumerate([294,440,588,740,880,1175])]}
for name, parts in cues.items():
    a=samples(max(p[0]+p[2] for p in parts)+.01)
    for p in parts: tone(a,*p)
    write(root/(name+'.wav'),a,.76)
# Sixteen four-beat bars, arpeggio plus a delayed answer on alternate bars.
song=samples(40)
notes=[(50,57,64,65,69),(46,53,60,62,65),(53,60,64,67,69),(48,55,62,64,67),
       (50,57,64,65,72),(46,53,62,65,69),(43,50,57,58,65),(48,55,60,64,67)]
def hz(n):
    return 440*2**((n-69)/12)
for bar,chord in enumerate(notes):
    t=bar*5
    tone(song,t,hz(chord[0]-12),5.65,.27,attack=.43,harmonics=.17,decay=.96)
    for v in chord[1:]:
        for detune in [.998,1.002]:
            tone(song,t,hz(v)*detune,6,.051,attack=1.3,harmonics=.15,decay=1)
    for j,v in enumerate([0,2,1,3,2,4,1,3,0,2,1,4,3,1,2,1]):
        start=t+j*.3125
        if j%2==0 or bar>=2:
            tone(song,start,hz(chord[v]+12),.52,.075 if j%2==0 else .035,attack=.023)
            tone(song,start+.469,hz(chord[v]+12),.8,.023,attack=.041)
        if j%4==0:
            tone(song,start,80,.48,.13,40,.016,harmonics=.15)
        if bar in (1,3,4,5,6) and j in (2,6,9,12):
            tone(song,start,3760,.16,.015,3850,.005,1.6)
    if bar in (1,3,5,7):
        for j,k in enumerate([4,2,3,1]):
            tone(song,t+.31+1.25*j,hz(chord[k]+12),2.25,.088,attack=.16,decay=2.4)
with tempfile.TemporaryDirectory() as folder:
    path=Path(folder)/"score.wav"
    write(path,song,.92)
    subprocess.run(["ffmpeg","-loglevel","error","-y","-i",str(path),"-c:a","libvorbis","-q:a","6",str(root/"drift.ogg")],check=True)
