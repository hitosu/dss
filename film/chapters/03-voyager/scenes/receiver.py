"""Parametric paint and mesh for the focal assembly. Matching cylindrical tracks and planar end caps."""
import numpy as np
from PIL import Image,ImageDraw
from math import pi,sin,cos
def atlas():
 im=Image.new('RGB',(2048,2048),'#151624')
 d=ImageDraw.Draw(im)
 ink='#121526'; brass='#c88a4c'; cream='#f3e1b8'; slate='#465570'
 def rect(x,y,w,h,color):d.rectangle((x,y,x+w-1,y+h-1),fill=color)
 def dot(x,y,r,color):d.ellipse((x-r,y-r,x+r,y+r),fill=color)
 for side in (0,1):
  cx=512+1024*side
  def circ(r,color):dot(cx,512,r,color)
  for r,c in [(507,ink),(488,brass),(469,ink),(456,slate),(445,ink),(432,cream if not side else slate),(275,ink),(262,brass),(242,ink),(216,'#2a384d'),(194,ink),(166,'#73869b'),(155,ink),(119,'#203656'),(90,'#436688'),(77,'#112336'),(60,'#80acb7'),(42,'#172239')]:circ(r,c)
  for k in range(12):
   a=k*pi/6
   def xy(r,t=a):return (cx+r*cos(t),512+r*sin(t))
   d.line([xy(270),xy(445)],fill=ink,width=9)
   d.arc((cx-392,120,cx+392,904),k*30+3,k*30+27,fill='#a29179' if not side else ink,width=5)
   x,y=xy(327,a+pi/12);dot(x,y,22,ink);dot(x,y,14,'#9c927e');d.line([(x-10,y),(x+10,y)],fill=ink,width=6)
   if k%3==0:d.arc((cx-430,82,cx+430,942),k*30+4,k*30+26,fill='#c85a2d',width=30)
   dot(*xy(205,a+.14),10,brass)
 for j,(base,edge) in enumerate([('#303545','#647389'),('#808da0','#e5d8b7'),('#c17a34','#ffe093'),('#154467','#a6fcff'),('#25293b','#6f7790'),('#64748c','#c0c6c4'),('#decba7','#fff0ca')]):
  y=1050+140*j
  rect(0,y,2048,140,base)
  for v,h,c in [(0,10,ink),(10,7,edge),(117,7,edge),(124,16,ink)]:rect(0,y+v,2048,h,c)
  for k in range(16):
   x=k*128
   rect(x,y+14,7,108,ink);rect(x+7,y+17,4,97,edge)
   if j==3:
    d.rounded_rectangle((x+10,y+17,x+124,y+117),12,fill=ink)
    d.rounded_rectangle((x+16,y+23,x+118,y+111),9,fill='#17859e')
    rect(x+19,y+32,97,58,'#47cfd7')
    rect(x+21,y+45,93,26,'#affbf1')
    rect(x+22,y+96,76,5,'#7bfaff')
    rect(x+94,y+27,7,59,'#dafdf3')
   elif j in (0,4):
    for t in range(4):
     rect(x+21+25*t,y+27,16,72,ink);rect(x+21+25*t,y+29,6,70,edge)
    if k%4==0:rect(x+12,y+77,104,21,brass)
   elif j==2:
    rect(x+17,y+23,99,79,'#92512b');rect(x+22,y+25,90,65,'#da8a37')
    rect(x+22,y+26,90,13,edge);rect(x+29,y+41,16,48,'#f2be63')
    for p in (28,104):dot(x+p,y+68,8,ink)
   else:
    if j!=6 or k%4==0:
     rect(x+23,y+38,85,48,ink);rect(x+28,y+44,75,33,'#394459' if j!=6 else '#ba4a22')
     if j!=6:
      for t in range(3):rect(x+35+t*21,y+49,10,24,edge if k%3 else brass)
    else:
     rect(x+13,y+90,109,5,'#a89880')
     if k%4==1:rect(x+22,y+18,19,72,'#ce7137')
    for p in (19,113):dot(x+p,y+100,8,ink);dot(x+p,y+100,4,edge)
 im.save('Receiver.png')
def build(parts):
 # Radii follow the existing feed and stay inside the antenna's support envelope.
 atlas()
 start=len(parts)
 uv=[]
 def face(*pts):
  parts.append([list(p)+list(n)+[7] for p,n,q in pts]);uv.extend(q for p,n,q in pts)
 count=96
 for j in range(7):
  bottom=3.09+j*.085
  r=.19+.085*sin(j*.56)
  h=.085
  def pt(i,v,bevel=0.,cap=False):
   u=i/count;t=2*pi*u
   x,z=cos(t),sin(t)
   rad=r-abs(bevel)*.011
   p=(x*rad,bottom+h*v,z*rad)
   n=(x*cos(bevel*pi/4),sin(bevel*pi/4),z*cos(bevel*pi/4))
   q=(u,(1050+j*140+3+(1-v)*133)/2048)
   if cap:
    n=(0,1 if v else -1,0)
    top=(j==6 and v==1)
    q=((.25 if top else .75)+x*.241,.25+z*.241)
   return p,n,q
  for i in range(count):
   for (v,a),(w,b) in zip([(0,-1),(.135,0),(.865,0)],[(.135,0),(.865,0),(1,1)]):
    A,B,C,D=pt(i,v,a),pt(i,w,b),pt(i+1,w,b),pt(i+1,v,a)
    face(A,B,C);face(A,C,D)
   for v in (0,1):
    mid=((0,bottom+h*v,0),(0,1 if v else -1,0),(.25 if j==6 and v else .75,.25))
    # Narrow shared faces are hidden inside the stack.
    face(mid,pt(i+v,v,cap=True),pt(i+1-v,v,cap=True))
 return start,len(parts),np.array(uv)
