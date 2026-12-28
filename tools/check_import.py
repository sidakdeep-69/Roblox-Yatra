import bpy,sys
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=sys.argv[-1])
parts=[a for a in bpy.context.scene.objects if a.type=='MESH']
assert len(parts)==25
assert set(a.name for a in parts)=={'Garhwal%02d'%i for i in range(1,26)}
for a in parts:
    assert len(a.data.polygons)==8192 and len(a.data.color_attributes)==1
    assert a.dimensions.x==128 and a.dimensions.y==128 and a.dimensions.z<128
print("Blender verified",len(parts),"terrain tiles",min(a.dimensions.z for a in parts),max(a.dimensions.z for a in parts))
