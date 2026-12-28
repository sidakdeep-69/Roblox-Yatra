"""Run from the repository root with Blender in background factory mode."""
import bpy, math, re, sys
from pathlib import Path
from mathutils import Vector
assert bpy.app.background, "Use background Blender"
out = Path(sys.argv[sys.argv.index("--")+1]).resolve()
assert not out.exists() and out.suffix == ".blend", "Choose a fresh .blend path"
src = Path("src/server")
dome = (src/"Dome.luau").read_text()
relief = (src/"Relief.luau").read_text()
nodes = [tuple(map(int, x)) for x in re.findall(r"{(\d+),(\d+),(\d+)}", dome.split("D.camps")[0])]
base = 80 + sum(map(int, re.search(r'local rises={(.*)}', relief)[1].split(',')))
base += sum(3+int(5*math.sin(i*.24)**2) for i in range(49,145) if 3<=i%24<=21)
# Blender X east, Y north, Z up. One unit corresponds to a stud.
def at(d):
    for (a,h,n),(b,j,m) in zip(nodes,nodes[1:]):
        if a<=d<=b:
            return Vector((-8-d,5184+n+(m-n)*(d-a)/(b-a),base+h+(j-h)*(d-a)/(b-a)))
    raise ValueError(d)
assert tuple(at(1455)) == (-1463,5638,base+546)
assert "at(1510),at(1562)" in (src/"Alpine.luau").read_text()
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
def line(name,pts,width):
    data=bpy.data.curves.new(name,"CURVE")
    data.dimensions="3D"
    data.bevel_depth=width
    poly=data.splines.new("POLY")
    poly.points.add(len(pts)-1)
    for point,p in zip(poly.points,pts):
        point.co=(*p,1)
    obj=bpy.data.objects.new(name,data)
    scene.collection.objects.link(obj)
    obj.hide_render=True
line("Walkable centre guide",[at(i) for i in range(1100,2061,4)],.3)
line("Ladder deck axis",[at(1510),at(1562)],2.15)
for d in (1455,1510,1562,1670):
    p=at(d)
    line(str(d)+" | avatar scale",[p,p+Vector((0,0,5))],.65)
    print(d,"Studio XYZ",p.x,p.z,-p.y)
for frame,(name,d,target) in enumerate([("Approach",1320,1455),("Camp",1455,1510),("Ladder",1506,1562),("Reverse",1600,1510)],1):
    bpy.ops.object.camera_add(location=at(d)+Vector((0,0,5)))
    cam=bpy.context.object
    cam.name=name
    cam.rotation_euler=(at(target)-cam.location).to_track_quat("-Z","Y").to_euler()
    cam.data.angle=math.radians(85)
    cam.data.clip_end=12000
    scene.timeline_markers.new(name,frame=frame).camera=cam
scene.frame_end=4
scene.frame_set(1)
scene.render.resolution_x,scene.render.resolution_y=1600,900
bpy.ops.wm.save_as_mainfile(filepath=str(out))
