"""blender -b --factory-startup -P tools/c7_preview.py -- fresh.blend heights.txt"""
from pathlib import Path
exec(Path("tools/c7_survey.py").read_text().split("bpy.ops.wm.save_as_mainfile")[0])
def mat(name,col):
    m=bpy.data.materials.new(name)
    m.diffuse_color=(*col,1)
    return m
mats=[mat("Firn",(.80,.88,.97)),mat("Gneiss",(.12,.15,.186)),mat("Ice",(.19,.48,.64)),mat("Rope",(.75,.032,.01)),mat("Canvas",(.99,.34,.012)),mat("Alloy",(.22,.26,.29))]
rows=[list(map(float,r.split())) for r in Path(sys.argv[-1]).read_text().splitlines()]
verts=[(-448-i*4,5084+j*4,base+h) for i,row in enumerate(rows) for j,h in enumerate(row)]
w=len(rows[0])
faces=[(a,a+1,a+w+1,a+w) for a in range(len(verts)-w) if a%w<w-1]
mesh=bpy.data.meshes.new("Icefall")
mesh.from_pydata(verts,[],faces)
mesh.update()
obj=bpy.data.objects.new("Glacier study",mesh)
scene.collection.objects.link(obj)
for m in mats: mesh.materials.append(m)
for f in mesh.polygons:
    f.use_smooth=True
    f.material_index=2 if (abs(f.center.x+1544)<22 and f.normal.z<.7) or (-1828<f.center.x<-1118 and f.center.y>5790 and f.normal.z<.77) else 1 if f.normal.z<.64 else 0
def span(a,b,width,idx):
    bpy.ops.mesh.primitive_cube_add(size=1,location=(a+b)*.5)
    o=bpy.context.object
    o.rotation_euler=(b-a).to_track_quat('Z','Y').to_euler()
    o.scale=(width,width,(b-a).length)
    o.data.materials.append(mats[idx])
a,b=at(1510),at(1562)
side=Vector((b.y-a.y,a.x-b.x,0)).normalized()*2.12
for j in range(29):
    q=a.lerp(b,j/28)
    span(q-side,q+side,.28,5)
for sign in (-1,1):
    for h in (0,2.8):
        off=side*sign+Vector((0,0,h))
        span(a+off,b+off,.14 if h else .32,3 if h else 5)
for end in (a,b):
    for sign in (-1,1):
        q=end+side*sign
        span(q-Vector((0,0,1.5)),q+Vector((0,0,3.6)),.29,5)
        span(q+Vector((0,0,2.9)),q+Vector((0,0,3.6)),.35,4)
for d in range(1180,1900,12):
    if 1494<d<1563:continue
    q=at(d)+Vector((0,3,0))
    span(q-Vector((0,0,1.5)),q+Vector((0,0,3)),.16,3)
for sign in (-1,1):
    q=at(1455)+Vector((sign*5,sign*10,0))
    bpy.ops.mesh.primitive_cone_add(vertices=4,radius1=7,depth=5,location=q+Vector((0,0,2.5)))
    bpy.context.object.data.materials.append(mats[4])
for frame,(name,d,target) in enumerate([("Mirror lake",2260,2261),("High camp",2865,3130),("Final ridge",4770,4980),("Summit descent",4980,4770)],5):
    eye=at(d)+Vector((0,0,7))
    aim=at(target)
    if d==4770: eye+=Vector((210,-260,324))
    if d==4980: aim=eye+Vector((-110,200,-25))
    if d==2260: aim=Vector((-2278,5593,1437))
    bpy.ops.object.camera_add(location=eye)
    cam=bpy.context.object
    cam.name=name
    cam.rotation_euler=(aim-eye).to_track_quat("-Z","Y").to_euler()
    cam.data.angle=math.radians(85)
    cam.data.clip_end=12000
    scene.timeline_markers.new(name,frame=frame).camera=cam
scene.frame_end=8
water=mat("Water",(.046,.277,.36))
mesh.materials.append(water)
for f in mesh.polygons:
    if abs(f.center.z-base-819)<.005 and -2560<f.center.x<-1910 and f.center.y>5425:
        f.material_index=len(mats)
raw=Path('src/client/CloudSea.luau').read_text().split('local ranges={')[1].split('local function buildRanges')[0]
for i,row in enumerate(re.findall(r'{([^{}]+)}',raw),1):
    x,z,top,yaw,scale=map(float,row.split(','))
    a,b=math.cos(yaw),math.sin(yaw)
    points,triangles=[],[]
    for line in Path(f'C7-import/Divide{(i-1)%3+1}.obj').read_text().splitlines():
        if line.startswith('v '):
            u,h,v=map(float,line.split()[1:])
            u*=(1790+110*math.sin(i))/1792
            points.append((x+a*u+b*v,-z+b*u-a*v,top+(h-427.5)*scale))
        if line.startswith('f '):triangles.append(tuple(int(n)-1 for n in line.split()[1:]))
    ridge=bpy.data.meshes.new('Divide')
    ridge.from_pydata(points,[],triangles)
    ridge.update()
    ridge.materials.append(mats[0])
    for f in ridge.polygons:f.use_smooth=True
    scene.collection.objects.link(bpy.data.objects.new(f'Divide {i}',ridge))
scene.world=bpy.data.worlds.new("High sky")
scene.world.color=(.34,.52,.79)
bpy.ops.object.light_add(type='SUN',rotation=(.6,-.7,-.65))
bpy.context.object.data.energy=3.4
scene.render.engine='CYCLES'
scene.cycles.samples=8
scene.cycles.use_denoising=False
scene.cycles.max_bounces=1
scene.render.resolution_percentage=45
scene.render.filepath=str(out.parent/'view')
bpy.ops.wm.save_as_mainfile(filepath=str(out))
bpy.ops.render.render(animation=True)
