"""Build a rectangular, exterior-only skyline from the original Garhwal survey."""
from pathlib import Path
import json, struct, sys
import numpy as np
from scipy.ndimage import distance_transform_edt, gaussian_filter
import horizon as gl

# East and north in studs. Each rectangle is outside the playable voxel field.
regions = [(-7168,-384,-1024,4800), (-7168,-5632,4800,9216),
           (-5632,-3328,4800,4992), (-5632,-3328,7232,9216),
           (-3328,-384,6336,9216), (-384,384,5824,9216),
           (-384,384,-1024,-320), (384,3072,-1024,9216)]

def survey():
    raw = Path('assets/MandakiniRanges.glb').read_bytes()
    length = struct.unpack_from('<I', raw, 12)[0]
    doc = json.loads(raw[20:20+length])
    h = np.full((321,321),np.nan)
    for node in doc['nodes']:
        index = node['mesh']
        pos = doc['meshes'][index]['primitives'][0]['attributes']['POSITION']
        offset = doc['bufferViews'][doc['accessors'][pos]['bufferView']]['byteOffset']
        xyz = np.frombuffer(raw,'<f4',65*65*3,28+length+offset).reshape(65,65,3)
        x,z = index%5*64,index//5*64
        h[z:z+65,x:x+65] = 16*(xyz[:,:,1]+node['translation'][1])
    assert np.isfinite(h).all()
    return h

def split(a,b):
    cells = (b-a)//32
    points = a+32*np.rint(np.linspace(0,cells,1+(cells+59)//60)).astype(int)
    return zip(points[:-1],points[1:])

def main():
    h = survey()
    x,n = np.meshgrid(np.arange(-7168,3073,32),np.arange(-1024,9217,32))
    depth = gl.halo(x,n)
    # Restore the native border where the previous survey dipped beneath the shrine.
    field = np.fromfile(sys.argv[1],'<f4').reshape(1537,1537)
    field = field[128:1409:4,128:1409:4]
    field = np.where(field < -9000,-10000-field,field)
    inside = field != -999
    dist,idx = distance_transform_edt(~inside,return_indices=True)
    h += (field-h)[tuple(idx)]*gl.atlas.smooth(1-dist/5)
    # Glacial ribs follow the prevailing slope. Fade to the native seam.
    weight = gl.atlas.smooth(dist/6)*gl.atlas.smooth((h-950)/700)
    h += weight*(.46*(h-gaussian_filter(h,2.4)) +
        25*(.5-np.abs(np.sin(x/101+n/176+1.3*np.sin(n/193))))+
        11*np.sin(x/49-n/83))
    h = np.rint(h)
    north,east = np.gradient(h,32)
    slope = np.hypot(north,east)
    normal = np.stack([-east,np.ones_like(h),north],-1)
    normal /= np.linalg.norm(normal,axis=2,keepdims=True)
    # Continuous snow retention instead of two-tone vertex thresholds.
    snow = gl.atlas.smooth((h-975-220*slope-80*east)/405)*gl.atlas.smooth((1.8-slope)/.99)
    rock = gl.atlas.smooth((h-430)/670 + .56*slope)
    color = np.array([66,96,75]) + rock[...,None]*np.array([40,17,46])
    color += snow[...,None]*(np.array([213,227,239])-color)
    color = (color/255)**2.2
    # Roll the last few studs down into the voxel rim. Never span a route.
    x,n = x.astype(float),n.astype(float)
    for a,b,c,d in [(-384,384,-320,5824),(-3328,-384,4800,6336),(-5632,-3328,4992,7232)]:
        for axis,other,left,right,lo,hi in [(x,n,a,b,c,d),(n,x,c,d,a,b)]:
            for edge,delta in [(left,6),(right,-6)]:
                mask=(axis==edge)&(other>lo)&(other<hi)&(depth==0)
                axis[mask]+=delta
                h[mask]-=10
    world = np.stack([x,h,-n],-1)
    coverage = np.zeros((320,320),int)
    rows=[]
    for a,b,c,d in regions:
        for l,r in split(a,b):
            for s,t in split(c,d):
                i,j,k,m = (l+7168)//32,(r+7168)//32,(s+1024)//32,(t+1024)//32
                coverage[k:m,i:j]+=1
                section=np.s_[k:m+1,i:j+1]
                points=world[section].reshape(-1,3)
                size=np.ptp(points,axis=0)
                center=points.min(axis=0)+size/2
                assert max(size)<=2048,(l,s,size)
                rows.append('    {'+','.join('%g'%v for v in [*center,*size])+'},')
                ix=np.arange(len(points)).reshape(m-k+1,j-i+1)[:-1,:-1].flatten()
                step=j-i+1
                tri=(ix[:,None]+np.array([0,1,step,step,1,step+1])).reshape(-1,3)
                p,q,u=points[tri].transpose(1,0,2)
                assert np.all(np.cross(q-p,u-p)[:,1]>0)
                name='Rim%02d'%len(rows)
                attr=gl.attr
                primitive=dict(attributes=dict(POSITION=attr(((points-center)/16).astype('<f4'),'VEC3',5126),
                    NORMAL=attr(normal[section].reshape(-1,3).astype('<f4'),'VEC3',5126),
                    COLOR_0=attr(color[section].reshape(-1,3).astype('<f4'),'VEC3',5126)),
                    indices=attr(tri.flatten().astype('<u2'),'SCALAR',5123))
                gl.gltf['meshes'].append(dict(name=name,primitives=[primitive]))
                gl.gltf['nodes'].append(dict(name=name,mesh=len(rows)-1,translation=list(center/16)))
                gl.gltf['scenes'][0]['nodes'].append(len(rows)-1)
    X,N=np.meshgrid(np.arange(-7152,3072,32),np.arange(-1008,9216,32))
    assert np.array_equal(coverage,gl.halo(X,N)<0)
    gl.gltf['buffers']=[dict(byteLength=len(gl.data))]
    header=json.dumps(gl.gltf,separators=(',',':')).encode()
    header+=b' '*(-len(header)%4)
    Path('assets/MandakiniRim.glb').write_bytes(struct.pack('<4sIII4s',b'glTF',2,len(header)+28+len(gl.data),len(header),b'JSON')+
            header+struct.pack('<I4s',len(gl.data),b'BIN\0')+gl.data)
    path=Path('src/client/CloudSea.luau')
    src=path.read_text()
    path.write_text(src[:src.index('-- Rim begin')]+'-- Rim begin\nlocal rim={\n'+'\n'.join(rows)+'\n}\n'+src[src.index('-- Rim end'):])
    print(len(rows),'exterior meshes,',coverage.sum()*2,'triangles')
if __name__=='__main__':
    main()
