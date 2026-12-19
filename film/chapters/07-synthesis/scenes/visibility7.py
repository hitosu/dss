from forge import S
def visibility(scale):
 px=1.04*1920*scale
 return S((px-2.8)/4.2),S((px-10.)/11.)
def detail(scale):
 return S((scale-.008)/.012)
