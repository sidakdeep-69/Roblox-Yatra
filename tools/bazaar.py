"""Blender 4.3 build. Supply the library directory and decompressed gola GLB.
The exported meshes share the same coordinate frame, measured in studs.
"""
import bpy,sys,os,math
from mathutils import Matrix,Vector
from pathlib import Path
import numpy as np
root,gola=map(Path,sys.argv[-2:])
bpy.ops.wm.read_factory_settings(use_empty=True)
pieces=[]
def load(path):
    prior=set(bpy.data.objects)
    if path.suffix=='.obj':
        bpy.ops.wm.obj_import(filepath=str(path.resolve()))
    else:
        bpy.ops.import_scene.gltf(filepath=str(path.resolve()))
    return sorted([o for o in bpy.data.objects if o.type=='MESH' and o not in prior],key=lambda o:o.name)

def fit(group,turn,height):
    # Turn both fronts toward local -Z in Studio and place feet at zero.
    for o in group:
        o.data.transform(Matrix.Rotation(turn,4,'Z')@o.matrix_world)
        o.parent=None
        o.matrix_world=Matrix.Identity(4)
    pts=np.array([v.co[:] for o in group for v in o.data.vertices])
    center=(pts.min(0)+pts.max(0))/2
    center[2]=pts[:,2].min()
    for o in group:
        o.data.transform(Matrix.Scale(height/np.ptp(pts[:,2]),4)@Matrix.Translation(Vector(-center)))
        pieces.append(o)

fit(load(root/'indian-tea-stall.glb'),math.pi,7.65)
fit(load(gola),math.pi/2,7.35)
assert len(pieces)==11
# No .mtl or leaf alpha texture was supplied. Preserve the branching structure
# and reconstruct opaque clusters from the original leaf card distribution.
trees=load(root/'MapleTree.obj')
tree=next(o for o in trees if o.name=='tree_Mesh')
foliage=next(o for o in trees if o.name=='leaves')
pts=np.array([(foliage.matrix_world@p.center)[:] for p in foliage.data.polygons])
rng=np.random.default_rng(481)
centers=pts[rng.choice(len(pts),64,replace=False)]
for _ in range(8):
    label=np.argmin(((pts[:,None]-centers)**2).sum(axis=2),axis=1)
    for i in range(len(centers)):
        if (label==i).any(): centers[i]=pts[label==i].mean(0)
bpy.context.view_layer.objects.active=tree
mod=tree.modifiers.new('Trunk','DECIMATE')
mod.ratio=.028
bpy.ops.object.modifier_apply(modifier=mod.name)
verts=[(tree.matrix_world@v.co)[:] for v in tree.data.vertices]
faces=[tuple(p.vertices) for p in tree.data.polygons]
colors=[(.12,.055,.025,1)]*len(verts)
for i,center in enumerate(centers):
    a=pts[label==i]
    if len(a)<3:continue
    r=np.maximum(np.std(a,axis=0)*2.45,[1.15,1.15,1.2])
    k=len(verts)
    light=rng.uniform(.7,1.35)
    for j in range(5):
        angle=j*math.tau/5+i
        verts.append(center+r*[math.cos(angle),math.sin(angle),rng.uniform(-.3,.3)])
    verts.extend([center+[0,0,r[2]],center-[0,0,r[2]]])
    colors.extend([(.078*light,.219*light,.063*light,1)]*5+[(.115,.305,.085,1),(.038,.107,.047,1)])
    for j in range(5):
        faces.extend([(k+j,k+(j+1)%5,k+5),(k+(j+1)%5,k+j,k+6)])
mesh=bpy.data.meshes.new('Broadleaf')
mesh.from_pydata(verts,[],faces)
attr=mesh.color_attributes.new(name='Col',type='FLOAT_COLOR',domain='POINT')
for c,v in zip(attr.data,colors):c.color=v
o=bpy.data.objects.new('Broadleaf',mesh)
bpy.context.collection.objects.link(o)
fit([o],0,25)
bpy.ops.object.select_all(action='DESELECT')
for i,o in enumerate(pieces,1):
    o.name=o.data.name='Shop%02d'%i
    o.select_set(True)
    o.data.calc_loop_triangles()
    assert len(o.data.loop_triangles)<20000
    print(o.name,len(o.data.loop_triangles))
bpy.ops.export_scene.gltf(filepath=os.path.abspath('assets/YatraBazaar.glb'),use_selection=True,
    export_format='GLB',export_cameras=False,export_lights=False,export_yup=True,
    export_vertex_color='ACTIVE',export_all_vertex_colors=True)
