"""Validate the actual GLB after Blender reimport, including runtime transforms."""
import bpy, sys, re
from pathlib import Path
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=sys.argv[-1])
manifest=Path('src/client/CloudSea.luau').read_text().split('-- Rim begin')[1].split('-- Rim end')[0]
rows=re.findall(r'\{([-0-9.,]+)\}',manifest)
assert len(rows)==44
count=0
for index,row in enumerate(rows,1):
    obj=bpy.data.objects['Rim%02d'%index]
    x,y,z,w,h,d=map(float,row.split(','))
    expected=(w,d,h)
    assert len(obj.data.color_attributes)==1
    assert all(abs(a*16-b)<.01 for a,b in zip(obj.dimensions,expected))
    assert all(abs(a*16-b)<.01 for a,b in zip(obj.location,(x,-z,y)))
    for a,b,c,e in [(-384,384,-320,5824),(-3328,-384,4800,6336),(-5632,-3328,4992,7232)]:
        assert x+w/2<=a+6 or x-w/2>=b-6 or -z+d/2<=c+6 or -z-d/2>=e-6
    count+=len(obj.data.polygons)
assert count==176672
print('Verified all 44 perimeter boxes, colors and',count,'triangles')
