from math import sin,cos,pi,atan2,hypot
import numpy as np

def stage(draw,cam,i,j,u,dist,rng,score):
    t=i/24;attack,beat,breath=score[:3];phase=score[11]
    def place(obj,x,y,z,size,turn,local,target=False):
        if target:cam.target=(x,y,z*dist)
        draw(obj,x,y,z*dist,size,turn,local)
    if 6<=j<=8:
        # Mother surfaces out of the planet's night side, calf joins, dive into shadow.
        x,y,size={6:(-1.18+1.73*u,.22-.13*u,.17+.15*u),
                  7:(-.76+1.25*u,.15-.24*u,.54+.075*sin(pi*u)),
                  8:(.13+.93*u,-.08+.28*u,.32-.2*u)}[j]
        v=1.28*t+.23*phase
        y+=.036*sin(v-.7)
        place(7,x,y,.72 if j==7 else 1.8,size,(.19*sin(t*.37),.27*cos(3*u),.16*sin(3*u+j)),v,True)
        if j!=6:
            place(7,x-size*.92,y+.45*size+.087*sin(5*u),1.7,size*.43,(-.24,.09,.12*cos(4*u)),t*2.13+.38*phase)
    if j in (12,13):
        for n in range(11):
            s=n/10
            x=-1.18+n*.202+.75*u;y=.26*sin(3*s+2*u)+.09
            z=1.36+.77*s
            r=.072+.042*sin(n+3*u)
            if n==3:
                x=-.57+.43*u if j==12 else -.15+.74*u
                y=.15-.12*u;r=.28 if j==12 else .22-.12*u
                z=.71
            turn=(.22*cos(t+n),.81*sin(.61*t+n),-.38+.41*sin(n*.69+t*.63))
            place(9,x,y,z,r,turn,t,n==3)
    if j in (14,15,16):
        # Bioluminescent medusae contract on the bass phrase, then coast upward.
        for n in range(9):
            q,v,m=rng.random(3)
            x=-.94+1.9*q+.17*sin(3*u+n)
            y=-.85+.9*v+.84*u
            size=.039+.107*m;z=1.33+.78*m
            if n==0:
                x,y,size={14:(.55-.28*u,-.47+.75*u,.32),15:(-.74+.14*u,-.16+.49*u,.344),16:(.37+.14*u,.05+.46*u,.23)}[j]
                z=.82
            cycle=t*1.38+.47*phase+n*.84
            place(8,x,y+.037*sin(cycle)+breath*.023,z,size,(.23*sin(q+t*.46),t*.16,.18*cos(t*.53+n)),cycle,n==0)
    if j in (17,18,19,20):
        # Pipe resonators motor into a scale. A note lights only the speaking pipe.
        x,y,r={17:(.42,.09,.09+.18*u),18:(.53-.029*u,.065,.273),19:(-.606+.006*u,.074,.249),20:(.54+.13*u,.12,.31-.18*u)}[j]
        yaw=t*.26
        for n in range(13):
            k=(n-6)/6
            theta=k*.97+yaw
            xx=x+r*k*1.29
            wave=.09*sin(n*.7-t*1.34)
            active=np.exp(-((k-sin(phase*.84))/.23)**2)
            yy=y+r*(wave+.22*active*breath+.106*cos(2.89*n+t*.46))
            size=r*(.38+.37*(1-abs(k))+.16*cos(n*1.2)+.11*active*breath)
            cam.key=n
            place(10,xx,yy,(1.67 if j==19 else 1.43)+.11*cos(theta),size*.87,(.19*sin(theta),yaw+n*.41,-k*.31),t*3.+n*.7,n==6)
        for n in range(3):
            a=t*.67+n*2*pi/3
            place(13,x+r*1.2*sin(a),y+r*.66*cos(a),(1.7 if j==19 else 1.16)+.5*sin(a),r*.083,(.3,t*.4,a),t)

    if 23<=j<=26:
        # Ribbon dragons surf the aurora. The older one describes a coil around a calf.
        x,y,size={23:(-1.26+1.83*u,.12+.17*sin(5*u),.215),
                  24:(-.58+1.15*u,.12+.092*sin(5*u),.404+.116*sin(pi*u)),
                  25:(-.71+.346*u,-.18+.51*u,.247),
                  26:(-.5+1.36*u,.26-.34*u,.24-.052*u)}[j]
        phaseD=t*2.11+.42*phase
        place(11,x,y,.68 if j==24 else 1.52,size,(.31*cos(3*u),.38*sin(t*.67),.32*sin(j+5*u)),phaseD,True)
        if j in (23,25,26):
            for n in range(3):
                a=n*2.0944+u*4.2
                place(11,x-.33+.23*cos(a),y+.195*sin(a),1.38+.48*cos(a),size*(.34+.051*n),(.14,.34*sin(a),.45*cos(a)),phaseD*1.38+n)
    if 27<=j<=31:
        # Solar moth: chrysalis against the limb, unfolding, dispersal of the brood.
        x,y,r={27:(-.72+.22*u,.17,.17+.065*u),28:(.52-.37*u,.14,.22+.086*u),
               29:(.094-.18*u,.046,.32+.13*sin(pi*u)),30:(-.58+.27*u,.04+.12*u,.32),31:(.35+.52*u,.11+.20*u,.22-.073*u)}[j]
        a=.1*t+u
        if j<29:
            place(13,x,y,1.37,r,(.28*sin(a),1.29*t,.25*sin(a)),t,True)
            for n in range(6):
                cam.key=n
                b=n*pi/3+.76*t
                place(13,x+.74*r*cos(b),y+.64*r*sin(b),1.37+.17*cos(b),.32*r,(.47,b,b),t)
        else:
            emergence=np.clip((u-.09)/.43,0.,1.) if j==29 else 1.
            spread=emergence**2*(3-2*emergence)
            if j==29:
                for n in range(6):
                    b=n*pi/3+.76*t
                    place(13,x+(.51+1.06*spread)*r*cos(b),y+(.58+1.06*spread)*r*sin(b),1.37+.17*cos(b),(.53-.47*spread)*r,(.47,b,b),t)
            # Keep the narrow channel between the antennae and the leading
            # edges readable in projection, even off-axis at full stroke.
            def bank(x0,y0,roll,sway,pitch):
                lx=x0*cos(roll)+y0*sin(roll)
                ly=y0*cos(roll)-x0*sin(roll)
                focal=1.65  # Locked lens on 29–31. See check_brood.py.
                return atan2(ly,hypot(focal,lx))+pitch,atan2(-lx,focal)+sway,roll
            pose=bank(x,y,.16*sin(t),.041*sin(t*.48),.088*cos(t))
            place(12,x,y,1.21,r*(.27+.73*spread),pose,t*2.81+phase*.49,True)
            if j>=30:
                for n in range(7):
                    # Keep a corridor around the full wing stroke. Sweep
                    # past the lower tips, then spread out on the reverse.
                    wave=5.15*u+1.47*n
                    if j==30:
                        angle=-2.58+.44*n+.91*u+.052*sin(wave)
                        dx=(.61+.17*u+.052*cos(wave))*cos(angle)
                        dy=(.46+.056*u+.017*cos(wave))*sin(angle)
                    else:
                        angle=1.98+.438*n+.52*u+.059*sin(wave)
                        dx=(.53+.88*u+.073*cos(wave))*cos(angle)
                        dy=(.39+.29*u+.026*cos(wave))*sin(angle)
                    depth=1.98+.17*cos(wave*.68)+.074*n
                    scale=.047+.009*sin(.41*t+n*2.1)+.005*u
                    turn=bank(x+dx,y+dy,.44*cos(angle)+.14*sin(wave),.041*sin(angle),.077*cos(wave))
                    place(12,x+dx,y+dy,depth,scale,turn,t*(4.73+.11*n)+n)
    if 32<=j<=34:
        # A passage of mirrored shards assembles in steps and parts to let the ship through.
        x,y,r={32:(-.62+.27*u,.1,.22+.17*u),33:(.29-.29*u,.04,.23+.25*u),34:(.0,.0,.48+.9*u*u)}[j]
        for n in range(22):
            angle=n*pi/11+t*.124
            opened=(1.-u)**2 if j==32 else (u*u if j==34 else 0)
            rad=r*(1.+.047*breath+.39*opened*sin(3*n+1.))
            xx=x+rad*cos(angle);yy=y+rad*.8*sin(angle)
            z=1.62+.22*cos(angle) if j!=34 else .92-.38*u+.086*cos(angle)
            place(13,xx,yy,z,r*(.18+.057*cos(n*3.14159)),(.26*sin(angle),t*.89+n,angle+pi/2+opened*n*.37),t+n)
    if j in (37,38,39):
        # The Builders seed life here. Swifts emerge from the crystal and split into two flocks.
        for n in range(18):
            q=(n%9)/9
            side=-1 if n<9 else 1
            b=.43*n+t
            if j==37:
                age=u-.46*q
                if age<=0:continue
                x=-.6+1.58*age;y=.11+side*(.41*age+.07*sin(b)*age)
                r=.006+.082*min(1.,age*3.)
            elif j==38:
                x=-1.14+u*2.32-.82*q;y=side*(.236+.122*sin(b*.76)+.035*cos(n*2.7));r=.055+.027*q
            else:
                x=-.55+1.89*u-.89*q+.11*side;y=side*(.18+.14*u)+.105*sin(b*.55)+.038*cos(n*2.4);r=.054+.033*q
            d=1.8+.21*cos(b)
            if n==2 and j==39:
                x=-1.4+2.8*u;y=.17*cos(4*u);r=.39;d=.62
            place(14,x,y,d,r,(.64+.25*cos(b),.27*sin(b*.7),side*.23*cos(b*.7)),t*5.4+.55*phase+q*3,n==2)
        if j==37:
            place(3,-.61,.11,1.43,.21*(1-.93*u),(t,t*.42,.18*t),t)

