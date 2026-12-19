from pathlib import Path
plans=[
(30,'Opening'),
(48.95,'Above the sleeping moon'),
(67.23,'Amber tides'),
(86.07,'Two reflections'),
(106.08,'The blue winter'),
(125.53,'First eclipse'),
(148.96,'The long arm'),
(170.4,'Outer orbits'),
(188.7,'Alignment'),
(211.57,'Einstein arc'),
(235.58,'Passing through'),
(253.88,'Wake in the gas'),
(275.6,'A thread between'),
(299.28,'Apart'),
(317.56,'Periastron'),
(339.,'Tidal mirror'),
(354.14,'Across the group'),
(377.0,'The web'),
(406.8906875,'Inside the star')]
cuts=[0]+[round(t*24) for t,n in plans]
if __name__=='__main__':
 Path('Shots.tsv').write_text('shot\tfirst\tstop\tname\n'+''.join(f'{j}\t{cuts[j]}\t{cuts[j+1]}\t{name}\n' for j,(_,name) in enumerate(plans)))

