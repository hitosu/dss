# Rebuild the periodic scalar fields and suspended particles from the film's own generators.
from pathlib import Path
import numpy as np
from scipy.ndimage import gaussian_filter
src=Path('../Track08/intro.py').read_text(encoding='utf8')
exec(src[src.index('rng=np.random.default_rng(88)'):src.index('fog=c.texture')])
fog=np.stack([noise() for _ in range(3)],-1)
exec(src[src.index('dust=rng.uniform'):src.index('r=np.load(\'../Rhythm')])
out=Path('full8/assets')
rgba=np.full((768,768,4),255,'u1')
rgba[:,:,:3]=fog
rgba.tofile(out/'fog.bin')
points=np.vstack([dust,flakes])
points[points[:,2].argsort()].astype('<f4').tofile(out/'plankton.bin')
print(len(points))

