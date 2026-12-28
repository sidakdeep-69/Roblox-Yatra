"""blender -b -t 1 -P tools/bough.py (from repository root).
Bake an original tapered cedar spray into the client, without asset uploads.
"""
import bpy, bmesh
from pathlib import Path
from mathutils import Vector
bm=bmesh.new()
def tuft(root, tip, width, lift):
    a,b=Vector(root),Vector(tip)
    m=a.lerp(b,.45)
    lateral=Vector((-(b-a).y,(b-a).x,0)).normalized()*width
    ring=[bm.verts.new(q) for q in (a,m-lateral,b,m+lateral)]
    up=bm.verts.new(m+Vector((0,0,lift)))
    down=bm.verts.new(m-Vector((0,0,lift*.52)))
    for i in range(4):
        bm.faces.new((ring[i-1],ring[i],up))
        bm.faces.new((ring[i],ring[i-1],down))
tuft((0,0,0),(0,1,-.09),.17,.2)
for sign in (-1,1):
    for j in range(3):
        t=.14+j*.21
        tuft((0,t,0),(sign*(.36-.057*j),t+.32,-.18+j*.035),.12,.105)
bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
bm.verts.index_update()
data='local sprayVertices={\n'+''.join('    V(%.4f,%.4f,%.4f),\n'%(v.co.x,v.co.z,-v.co.y) for v in bm.verts)+'}\n'
data+='local sprayFaces={\n'+''.join('    {%d,%d,%d},\n'%tuple(v.index+1 for v in f.verts) for f in bm.faces)+'}\n'
path=Path('src/client/MarketLife.client.luau')
s=path.read_text()
path.write_text(s.split('-- Baked cedar start')[0]+'-- Baked cedar start\n'+data+'-- Baked cedar end'+s.split('-- Baked cedar end')[1])
bm.free()
