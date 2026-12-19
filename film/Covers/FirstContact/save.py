s.render.resolution_x=s.render.resolution_y=6000
s.cycles.samples=20;s.cycles.use_adaptive_sampling=True;s.cycles.adaptive_threshold=.035
s.cycles.adaptive_min_samples=6
s.cycles.use_auto_tile=True;s.cycles.tile_size=2048
s.render.image_settings.color_mode='RGB'
s.render.image_settings.color_depth='8'
s.render.image_settings.compression=28
s.render.filepath='//HITOSU_DSS_6000.png'
s.render.film_transparent=False
s.cycles.sample_clamp_indirect=3
s.cycles.sample_clamp_direct=9
s.render.filter_size=1.27
b.context.preferences.filepaths.save_version=0
for screen in b.data.screens:
 for area in screen.areas:
  if area.type=='VIEW_3D':
   area.spaces.active.region_3d.view_perspective='CAMERA';area.spaces.active.overlay.show_overlays=False
for ma in b.data.materials:
 if not ma.use_nodes:continue
 layers={}
 def walk(n,depth):
  if n in layers and layers[n]>=depth:return
  layers[n]=depth
  for t in n.inputs:
   for link1 in t.links:walk(link1.from_node,depth+1)
 for n in ma.node_tree.nodes:
  if n.type=='OUTPUT_MATERIAL':walk(n,0)
 ys={}
 for n,depth in layers.items():
  n.location=(450-depth*340,ys.get(depth,0));ys[depth]=ys.get(depth,0)-530
b.ops.file.pack_all()
b.ops.wm.save_as_mainfile(filepath=str(base/'FirstContact.blend'))
render('HITOSU_DSS_6000')
title.hide_render=True
render('FirstContact_Art_6000')

