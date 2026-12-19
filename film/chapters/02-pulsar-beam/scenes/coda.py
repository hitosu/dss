"""Last high-register sprays, in source time. These are separate from bass and pulse rotation."""
import numpy as np
# s, limb azimuth in camera plane, gain, spectral colour
hits=np.array([
 [274.335,-.34,1.00,.02], [275.400,-.94,.39,.55],
 [277.155,-2.78,.97,.91], [278.220,-2.15,.40,.66],
 [279.960,-1.13,.88,.08], [280.180,-.93,.39,.32],
 [281.370,-1.96,.64,.85], [281.770,-1.86,.27,.74],
 [282.780,-1.52,1.,.36], [283.140,-1.22,.44,.2],
 [284.190,-2.08,.51,.67], [285.610,2.94,.88,.85],
 [288.440,-2.55,.63,.15]])
def sprays(i):
    age=(i-np.rint(hits[:,0]*24))/24
    idx=np.where((age>=-1/24)&(age<1.47))[0][-3:]
    w=np.zeros((3,4),'f')
    w[:len(idx)]=hits[idx]
    w[:len(idx),0]=age[idx]
    return w

