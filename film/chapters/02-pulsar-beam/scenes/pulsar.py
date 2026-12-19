"""One pulse per observer time. In the far field, position only affects visibility."""
from math import pi,exp
# Measured from the remaster, in local seconds. One turn spans sixteen beats.
BPM=170.13
REFERENCE=31.152
BEAT=60./BPM
PASS_BEATS=8
TURN=2*PASS_BEATS*BEAT
PERIOD=TURN/2
OMEGA=2*pi/TURN
TITLE=tuple(REFERENCE+k*PERIOD for k in range(-10,-5))
# Excitation only. Unlit engraving is part of the quartz material.
WIDTH=2.0
RISE=.148*WIDTH
FALL=.186*WIDTH
TITLE_ATTACK=3*RISE
TITLE_RELEASE=2.
TITLE_FLOOR=0.
TITLE_OUT=15.96

def title_charge(t):
    def ease(x):
        return x*x*(3.-2.*x)
    for peak in TITLE:
        age=t-peak
        if -TITLE_ATTACK<=age<0.:
            return envelope(t)
        if 0.<=age<min(TITLE_RELEASE,TITLE_OUT-peak):
            x=age/min(TITLE_RELEASE,TITLE_OUT-peak)
            return (1.-ease(x))*exp(-.86*x)
    return 0.

def phase_at(t):
    return (t-REFERENCE)*OMEGA
def nearest_peak(t):
    return REFERENCE+round((t-REFERENCE)/PERIOD)*PERIOD
def envelope(t):
    return from_phase(phase_at(t))
def from_phase(phase):
    # Both magnetic poles contribute. No distance, UV or world point in the envelope.
    dt=((phase+.5*pi)%pi-.5*pi)/OMEGA
    return exp(-(dt/(RISE if dt<0 else FALL))**2)
