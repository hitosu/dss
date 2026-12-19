b.context.preferences.filepaths.save_version=0
sc.frame_end=8304
frames=np.load('frames.npy')
pos=np.load('flight.npz')['position']
discs=np.load('discs.npy')
b.ops.mesh.primitive_cube_add(size=2)
case=b.context.object
case.name='HITOSU | Jewel case'
case.scale=(.0069,.096,.09)
case.rotation_mode='QUATERNION'
for i,row in enumerate(frames):
  root.location=pos[i];root.rotation_quaternion=Matrix(row[13:].reshape(3,3)).to_quaternion()
  cam.location=pos[i]+row[:3];cam.rotation_quaternion=Matrix([row[6:9],row[9:12],-row[3:6]]).transposed().to_quaternion()
  cam.data.lens=row[12]*18
  if i<=126:
    d=discs[i]
    case.location=pos[i]+d[:3] if i<126 else (0,0,-1500)
    case.rotation_quaternion=Matrix([np.cross(d[3:6],d[6:]),d[3:6],d[6:]]).transposed().to_quaternion()
  for obj in ([root,cam,case] if i<=126 else [root,cam]):
    for k in ('location','rotation_quaternion'):obj.keyframe_insert(k,frame=i+1)
  if i==0 or row[12]!=frames[i-1,12] or i==len(frames)-1 or row[12]!=frames[i+1,12]:cam.data.keyframe_insert('lens',frame=i+1)
for row in open('edit.tsv'):
  j,a,z,t,n=row.strip().split('\t')
  sc.timeline_markers.new(j+' '+n,frame=int(a))
for k,n in [(117,'Case strike'),(163,'Turn'),(254,'Ignition'),(300,'Nozzle'),(345,'Bank')]:
  sc.timeline_markers.new(n,frame=k+1)
for k,n in [(3389,"Resonators"),(4868,"Dragon song"),(8245,"Departure"),(8249,"Hyperjump"),(8266,"Pulsar catch")]:
  sc.timeline_markers.new(n,frame=k+1)
cam.data.clip_end=90000.
sc.frame_set(1)
b.context.preferences.filepaths.file_preview_type='NONE'
b.ops.wm.save_as_mainfile(filepath=os.path.abspath('Deep Space Probe.blend'),compress=True)
