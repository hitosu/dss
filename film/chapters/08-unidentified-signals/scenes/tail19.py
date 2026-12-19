"""Film-only stereo postroll from the last breath of 08. Master is read-only."""
from pathlib import Path
import json
import numpy as np
from scipy.signal import correlate
import soundfile as sf

def make(src):
    target=Path("Signals_End_R19.flac")
    assert target.resolve()!=Path(src).resolve()
    with sf.SoundFile(src) as master:
        rate=master.samplerate
        assert rate==48000 and master.channels==2
        start=237*rate
        master.seek(start)
        x=master.read()
    # Search in the settled part of the last rising sound. Use a shared
    # offset and joint stereo correlation, never splice channels separately.
    end=len(x)-96
    n=round(.070*rate)
    first=round(1.058*rate)
    last=end-n-round(.079*rate)
    segment=x[first:last+n]
    ref=x[end-n:end]
    corr=sum(correlate(segment[:,j],ref[:,j],mode="valid",method="fft") for j in range(2))
    energies=np.r_[0.,np.cumsum(np.sum(segment**2,axis=1))]
    energies=energies[n:]-energies[:-n]
    ratio=np.sqrt(energies/np.sum(ref**2))
    rho=corr/(ratio*np.sum(ref**2))
    idx=np.argmax(rho-.65*abs(np.log(ratio)))
    lo=first+idx
    period=end-n-lo
    # Equal energy through a raised-cosine crossfade, compensated for
    # correlation of the two windows. The same waveform continues at each join.
    a=.5-.5*np.cos(np.linspace(0.,np.pi,n))[:,None]
    join=((1.-a)*ref+a*x[lo:lo+n])/np.sqrt(1.-2.*a*(1.-a)*(1.-rho[idx]))
    loop=np.vstack([join,x[lo+n:end-n]])
    assert len(loop)==period
    split=start+end-n
    duration=round(rate*240.48)-split
    y=np.tile(loop,(duration//period+1,1))[:duration]
    # Smooth the loop's level over a wrap before the fade.
    from scipy.ndimage import gaussian_filter1d
    rms=np.sqrt(gaussian_filter1d(np.mean(loop**2,axis=1),.010*rate,mode="wrap"))
    gains=(np.mean(rms)/rms)**.84
    smooth=np.tile(gains,duration//period+1)[:duration]
    blend=np.clip(np.arange(duration)/n,0.,1.)
    y*= (1+(smooth-1)*blend)[:,None]
    # Give the rising pitched part a shorter decay than the air noise.
    from scipy.signal import butter,sosfiltfilt
    # A longer overlapping loop of just the air keeps the high end diffuse.
    hp=butter(4,3400,fs=rate,output='sos')
    air=sosfiltfilt(hp,x,axis=0)
    airStart=round(.73*rate)
    airOverlap=round(.177*rate)
    source=air[airStart:end]
    width=len(source)-airOverlap
    # Match the RMS of the last breath and keep the same stereo image.
    rmsAir=np.sqrt(gaussian_filter1d(np.mean(source**2,axis=1),.023*rate))
    source=source*(rmsAir[-n:].mean()/rmsAir)[:,None]
    theta=np.linspace(0.,np.pi*.5,airOverlap)[:,None]
    airCycle=np.vstack([source[-airOverlap:]*np.cos(theta)+source[:airOverlap]*np.sin(theta),source[airOverlap:width]])
    longAir=np.tile(airCycle,(duration//width+1,1))[:duration]
    high=sosfiltfilt(hp,y,axis=0)
    y=(y-high)*np.exp(-np.arange(duration)/(.97*rate))[:,None]+high*(1.-blend[:,None])+longAir*blend[:,None]
    
    # De-emphasise the return of the high-frequency crest.
    v=np.linspace(0.,1.,duration)
    y*= (np.cos(v*np.pi*.5)**2.8*np.exp(-1.76*v))[:,None]
    merged=np.vstack([x[:end-n],y])
    jumps=np.max(abs(np.diff(merged,axis=0)),axis=1)
    edges=end-n+np.arange(0,duration,period)
    worst=float(max(jumps[edges-1]))
    assert worst<=max(jumps[:end-1])*1.02 and np.isfinite(y).all()
    assert abs(y[-1]).max()<1.e-9 and np.max(abs(y))<1.
    report=dict(airStart=(start+airStart)/rate,airPeriod=width/rate,airCrossfade=airOverlap/rate,input=Path(src).name,loopStart=(start+int(lo))/rate,loopEnd=(start+end)/rate,period=period/rate,crossfade=n/rate,correlation=float(rho[idx]),startFade=split/rate,lastSound=(split+duration)/rate,postroll=243.75-(split+duration)/rate,maxJoinDelta=worst)
    print(report)
    with sf.SoundFile(src) as master, sf.SoundFile(target,"w",rate,2,subtype="PCM_24") as mix:
        for i in range(237):mix.write(master.read(rate))
        mix.write(merged)
    with sf.SoundFile(src) as master,sf.SoundFile(target) as mix:
        for i in range(237):assert np.array_equal(master.read(rate,dtype="int32"),mix.read(rate,dtype="int32"))
        assert np.array_equal(master.read(end-n,dtype="int32"),mix.read(end-n,dtype="int32"))
    Path("Tail_R19.json").write_text(json.dumps(report,indent=2))
    return target
if __name__=="__main__":
    from assemble8 import track
    make(track)
