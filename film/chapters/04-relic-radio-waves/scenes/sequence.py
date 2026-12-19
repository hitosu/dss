from route import *
names={3:'Occultation',5:'Nursery',8:'Pinwheel',11:'Radio pole',12:'Edge on',14:'Oxygen shell',17:'Einstein arc',19:'Black sun',21:'Expansion',22:'Plasma',25:'Free passage',26:'Transparency',27:'Light echo',28:'Quasar',31:'Ignition',23:'Cooling',24:'Hydrogen'}
if __name__=='__main__':
 names[20]='Listening buoy'
 names[20]+='\n4059\t169.1250\tBasin overhead'
 names[26]+='\n5518\t229.9167\tGreen limb'
 Path('EditR26.tsv').write_text('frame0\tseconds\tshot\n'+''.join(f'{n}\t{n/24:.4f}\t{names.get(j,shots[j][1])}\n' for j,n in enumerate(cuts[:-1])))
