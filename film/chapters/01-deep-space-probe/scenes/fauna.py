"""Encounter meshes in the tracking frame. All parts use the main scene depth."""
import numpy as np
from scipy.spatial.transform import Rotation
from math import cos,sin,pi

def collection(grid,bulb,torus):
    def rotate(m,r=(0,0,0),p=(0,0,0)):
        m[:,:3]=Rotation.from_euler('xyz',r).apply(m[:,:3])+p
        return m
    def tube(path,r,tag,n=32,m=7):
        def shape(u,v):
            x,y,z=path(u)
            a,b,c=path(u+.0001)
            T=np.stack([(a-x)+u*0,(b-y)+u*0,(c-z)+u*0],-1)
            def unit(v):return v/(np.linalg.norm(v,axis=-1,keepdims=True)+1e-11)
            t=unit(T);u1=unit(np.cross(t,np.where((abs(t[...,2])>.88)[...,None],[0,1,0],[0,0,1])))
            v1=np.cross(t,u1)
            shift=(u1*np.sin(2*pi*v)[...,None]+v1*np.cos(2*pi*v)[...,None])*np.broadcast_to(r(u),u.shape)[...,None]
            return x+shift[:,:,0],y+shift[:,:,1],z+shift[:,:,2]
        return grid(n,m,shape,tag)
    # Baleen voyager. Paired flukes and pectorals share the travelling spine wave.
    def hull(u,v):
        a=v*2*pi
        rad=np.maximum(0,np.sin(pi*u))**.45*(.066+.43*u**1.88)
        return 2.42*u-1.29,rad*np.cos(a)+.043*np.sin(6*u),rad*1.14*np.sin(a)
    # Subdivide the cheek on both sides, keeping the old body coordinates for paint.
    def refined(count,lo,hi,steps):
        return np.r_[np.arange(lo)/count,np.linspace(lo/count,hi/count,steps+1),
                     np.arange(hi+1,count+1)/count]
    along=refined(136,91,112,168)
    half=refined(36,8,21,69)*.5
    around=np.r_[half,1-half[-2::-1]]
    def cheek_grid(u,v):
        return along[np.rint(u*(len(along)-1)).astype(int)],around[np.rint(v*(len(around)-1)).astype(int)]
    body=grid(len(along)-1,len(around)-1,lambda u,v:hull(*cheek_grid(u,v)),10)
    body[:,3],body[:,4]=cheek_grid(body[:,3],body[:,4])
    whale=[body]
    for side in (-1,1):
        whale.append(grid(32,12,lambda u,v:(-1.17-.34*u+.46*(1-u**.67)*(v-.56),.012+.19*u*u+.05*np.sin(v*pi),side*(u*.74)),11))
        # Rounded shoulder embedded in the flank, tapering to a thin foil.
        def pectoral(u,v):
            a=2*pi*v
            chord=.202*(1-u**1.38)
            x=.413-.623*u+chord*np.cos(a)
            y=-.114-.328*np.sin(u*1.89)+.035*np.cos(a)*(1-u)
            y+=(.012+.052*np.exp(-8*u))*(1-u*u)*np.sin(a)
            s=(x+1.29)/2.42
            rad=np.sin(pi*s)**.45*(.066+.43*s**1.88)
            flank=1.14*np.sqrt(np.maximum(.0001,rad**2-(y-.043*np.sin(6*s))**2))
            w=np.clip(u/.24,0,1)
            z=(1-w*w*(3-2*w))*(flank-.024+.89*u)+w*w*(3-2*w)*(.261+.659*u)
            return x,y,side*z
        whale.append(grid(52,28,pectoral,11))
    # Swept dorsal folds seated at the local height of the back.
    for j in range(9):
        x=.2-.119*j
        def fold(u,v):
            xx=x-.166*u-.073*v
            s=(xx+1.29)/2.42
            h=np.maximum(0,np.sin(pi*s))**.45*(.066+.43*s**1.88)
            return xx,h+.043*np.sin(6*s)+h*(.54*v*np.sin(u*pi)**.78-.072),.021*(1-v)*np.sin(2*pi*u)
        whale.append(grid(18,8,fold,28))
    # Free-swimming carmine medusa. The edge is lobed; filaments attach under the bell.
    def cap(u,v):
        r=np.sin(v*pi*.563)*(.54+.03*np.cos(12*u*pi)*v)
        return r*np.cos(2*pi*u),.17+.49*np.cos(v*1.8)+.049*np.cos(12*pi*u)*v**5,r*np.sin(2*pi*u)
    # Return the scalloped lip inward to the luminous stomach. Each filament
    # starts inside this membrane, on the same radial fold as its attachment.
    def lining(u,v):
        x,y,z=cap(u,1.)
        r=np.hypot(x,z)*(1-v)+.256*v
        h=y*(1-v)+.157*v+.024*np.sin(pi*v)-.012*np.cos(32*pi*u)*np.sin(pi*v)
        return r*np.cos(2*pi*u),h,r*np.sin(2*pi*u)
    bell=[grid(160,40,cap,14),grid(160,18,lining,35),bulb((0,.11,0),(.306,.185,.306),15,64,36)]
    for n in range(16):
        a=2*pi*n/16
        x0,y0,z0=lining(n/16,.41)
        def filament(u):
            drift=1-np.exp(-22*u*u)
            return (x0*(1-.22*u*u)+.038*drift*np.sin(13*u+a),
                    y0+.041-(1.01+.36*cos(a*5))*u,
                    z0+.04*drift*np.sin(u*11))
        def width(u):
            return (.016+.012*(n%3==0)+.036*np.exp(-((u-.018)/.065)**2))*(1-u**1.4)
        bell.append(tube(filament,width,16,72,12))
    # Folded, loose solar sails. A fork of two narrow spars cradles each mirrored foil.
    sail=[]
    for side in (-1,1):
        sail.append(grid(24,14,lambda u,v:((.1+.57*u)*side*(1-v),-.78+1.73*v+.26*u*(1-v),.18*np.sin(u*pi)*(1-v)+.11*np.sin(v*pi)),17))
        sail.append(tube(lambda u:(side*.67*(1-u),-.52+1.47*u,.11*np.sin(pi*u)),lambda u:.016,6,48,14))
    sail+=[bulb((0,-.44,0),(.07,.29,.07),5),bulb((0,-.738,0),(.053,.053,.053),7,32,20)]
    # Resonant organ. Individual pipes are placed on the score below.
    pipe=[grid(32,18,lambda u,v:(.115*np.cos(u*2*pi),2*v-1,.115*np.sin(2*pi*u)),18)]
    for y in (-.96,-.86,.71,.92):
        pipe.append(rotate(torus(.118,.014,.022,6),(pi/2,0,0),(0,y,0)))
    pipe.extend([bulb((0,1,0),(.104,.16,.104),7),bulb((0,-1.,0),(.118,.28,.118),6)])
    # Ribbon dragon, articulated through the length of the body.
    def girth(u):
        return .139*np.maximum(.0,1.-u**1.53)**.74*(.94+.095*np.exp(-((u-.28)/.21)**2))
    def spine(u,v):
        angle=v*2*pi
        x=1.196-2.674*u
        s=np.maximum(0,(.972-x)/2.45)
        r=girth(s)*(1.+.024*np.sin(2*pi*23*s+1.2*np.cos(angle)))
        h=np.clip((x-.735)/.24,0,1)
        h=h*h*(3-2*h)
        skull=np.sqrt(np.maximum(0,1-((np.maximum(.975,x)-.975)/.221)**2))
        return x,.02*h+((1-h)*r+h*.156*skull)*np.cos(angle),((1-h)*.93*r+h*.144*skull)*np.sin(angle)
    dragon=[grid(312,64,spine,19)]
    for n in range(22):
        x=.819-.101*n
        r=girth((.972-x)/2.45)
        def crest(u,v):
            return x-r*(.83*u+.52*v),r*(.84+.86*v*np.sin(pi*u)**.66),.022*np.sin(2*pi*u)*(1.-v)
        dragon.append(grid(18,8,crest,29))
        for side in (-1,1):
            if n%2==0:
                def blade(u,v):
                    a=2*pi*v
                    w=(1-u**1.36)*(1+.14*np.sin(2*pi*u))
                    return (x-r*(1.65*u+.19*w*np.sin(a)-.14*w*np.cos(a)**2),
                            r*(.055-.53*u**1.42+.36*w*np.cos(a)),
                            side*r*(.68+1.76*u))
                fin=grid(28,16,blade,20)
                fin[:,3]+=n
                dragon.append(fin)
    for side in (-1,1):
        dragon.append(tube(lambda u:(.997-.55*u,.117+.36*u+.069*np.sin(6*u),side*(.066+.19*u)),lambda u:.021*(1-.91*u),12))
        dragon.append(tube(lambda u:(1.14+.47*u,-.011+.093*np.sin(u*6),side*(.058+.156*u)),lambda u:.012*(1-.88*u),12))
    # Dawn moth, four independently hinged wings. Elliptic ocelli are in material space.
    moth=[bulb((0,0,0),(.126,.47,.099),21,56,44)]
    for side in (-1,1):
        for n in range(2):
            def wing(u,v):
                a=pi*(u-.5)
                x=.112+v*((.53+.51*np.cos(a))*(1-.32*n)*np.cos(a*.76)-.078)
                # Sweep the leading corners away from the feelers. Fade the
                # change to zero well before the UV patch of the ocellus.
                if n==0:x+=.316*v*np.clip((u-.63)/.37,0.,1.)**2
                # Give the root a finite chord seated inside a scale-covered fold.
                edge=.436+.414*np.sin(a)
                y=.022+(1-2*n)*(.025+v*edge+.018*np.sin(v*pi)+(.033+.026*np.sin(a))*(1-v)**3)
                return side*x,y,.022+.053*np.sin(u*pi*4)*v
            moth.append(grid(60,40,wing,22+n))
            moth.append(bulb((side*.111,.022+(1-2*n)*.058,.022),(.032,.055,.041),36,24,16))
        # The stalk enters the upper thorax, stays close to the midline
        # while it passes the leading edge, then curls out into the club.
        def feeler(u):
            return side*(.029+.026*u+.058*u**3),.413+.51*u-.047*u**5,.009*np.sin(u*pi)
        moth.append(tube(feeler,lambda u:.012-.005*u,12))
        moth.append(bulb(feeler(1.),(.015,.019,.015),12,12,8))
    # Faceted shards of a transit arch.
    prism=[]
    for side in (-1,1):
        prism.append(grid(6,8,lambda u,v:(.17*np.sin(u*2*pi)*(1.-.86*v),side*.85*v,.128*np.cos(u*2*pi)*(1.-.86*v)),24))
        prism.append(grid(6,1,lambda u,v:(.0238*v*np.sin(u*2*pi),side*.85+0*v,.01792*v*np.cos(u*2*pi)),24))
    # Low relief gilded mounting. Six flats aligned with the long facets.
    profile=np.array([[-.079,.906],[-.078,1.016],[-.067,1.069],[-.057,1.077],
         [-.052,1.035],[-.043,1.052],[.043,1.052],[.052,1.035],[.057,1.077],
         [.067,1.069],[.078,1.016],[.079,.906]])
    def ferrule(u,v):
        k=np.rint(v*(len(profile)-1)).astype(int)
        return .17*np.sin(u*2*pi)*profile[k,1],profile[k,0],.128*np.cos(u*2*pi)*profile[k,1]
    prism.append(grid(6,len(profile)-1,ferrule,32))
    # Sky swifts with two ribbon tails.
    swift=[bulb((0,0,0),(.44,.09,.12),25,64,32)]
    for side in (-1,1):
        # The entire root chord is buried in a fixed scapular pad.
        swift.append(bulb((.067,.012,side*.093),(.21,.064,.068),25,40,18))
        swift.append(grid(60,24,lambda u,v:(
            .24-.45*u+.121*np.sin(u*pi)-(.34+.18*np.sin(pi*u))*(1-u)*v,
            .017+.028*np.sin(pi*v)*np.sin(pi*u),side*(.103+.83*u)),26))
        swift.append(grid(48,10,lambda u,v:(-.28-.91*u,.031*np.sin(7*u)+.013*np.sin(v*pi)*(1-u),side*(.011+.175*u+.064*v*(1-u))),34))
    return whale,bell,sail,pipe,dragon,moth,prism,swift
