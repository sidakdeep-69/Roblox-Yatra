"""Build a rectangular, exterior-only skyline from the CotaMap survey."""
from pathlib import Path
import json, struct, sys
import numpy as np
import horizon as gl

# East and north in studs. Each rectangle is outside the playable voxel field.
regions = [(-4096,4096,-1024,-320),(-4096,-384,-320,5184),(384,4096,-320,5184),
           (-4096,-2048,5184,10880),(512,4096,5184,8960),(1280,4096,8960,10880),
           (-4096,4096,10880,13312)]

def split(a,b):
    cells = (b-a)//32
    points = a+32*np.rint(np.linspace(0,cells,1+(cells+59)//60)).astype(int)
    return zip(points[:-1],points[1:])

def main():
    h=np.load(sys.argv[1])[::2,::2]
    x,n = np.meshgrid(np.arange(-4096,4097,32),np.arange(-1024,13313,32))
    assert h.shape==x.shape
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
    # The preview uses the same samples at every fourth vertex.
    grid=gl.atlas.packed(h[::4,::4])
    shades=np.select([snow>.68,snow>.3,rock>.88,rock>.53,rock>.27,rock>.09],[6,5,4,3,2,1],default=0)
    shadeTable='{\n'+''.join('    "'+(row+48).astype('uint8').tobytes().decode()+'",\n' for row in shades[::4,::4])+'}'
    # Tuck just the last few studs under the lip of each physical band.
    x,n=x.astype(float),n.astype(float)
    for a,b,c,d in [(-384,384,-320,5184),(-2048,512,5184,8960),(-2048,1280,8960,10880)]:
        for axis,other,left,right,lo,hi in [(x,n,a,b,c,d),(n,x,c,d,a,b)]:
            for edge,delta in [(left,5),(right,-5)]:
                mask=(axis==edge)&(other>lo)&(other<hi)
                axis[mask]+=delta
                h[mask]-=9
    world = np.stack([x,h,-n],-1)
    coverage = np.zeros((448,256),int)
    rows=[]
    for a,b,c,d in regions:
        for l,r in split(a,b):
            for s,t in split(c,d):
                i,j,k,m = (l+4096)//32,(r+4096)//32,(s+1024)//32,(t+1024)//32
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
                name='Cota%02d'%len(rows)
                attr=gl.attr
                primitive=dict(attributes=dict(POSITION=attr(((points-center)/16).astype('<f4'),'VEC3',5126),
                    NORMAL=attr(normal[section].reshape(-1,3).astype('<f4'),'VEC3',5126),
                    COLOR_0=attr(color[section].reshape(-1,3).astype('<f4'),'VEC3',5126)),
                    indices=attr(tri.flatten().astype('<u2'),'SCALAR',5123))
                gl.gltf['meshes'].append(dict(name=name,primitives=[primitive]))
                gl.gltf['nodes'].append(dict(name=name,mesh=len(rows)-1,translation=list(center/16)))
                gl.gltf['scenes'][0]['nodes'].append(len(rows)-1)
    X,N=np.meshgrid(np.arange(-4080,4096,32),np.arange(-1008,13312,32))
    land=((abs(X)<384)&(N>-320)&(N<5184))|((X>-2048)&(X<512)&(N>5184)&(N<8960))|((X>-2048)&(X<1280)&(N>8960)&(N<10880))
    assert np.array_equal(coverage,~land)
    gl.gltf['buffers']=[dict(byteLength=len(gl.data))]
    header=json.dumps(gl.gltf,separators=(',',':')).encode()
    header+=b' '*(-len(header)%4)
    Path('assets/YatraValley.glb').write_bytes(struct.pack('<4sIII4s',b'glTF',2,len(header)+28+len(gl.data),len(header),b'JSON')+
            header+struct.pack('<I4s',len(gl.data),b'BIN\0')+gl.data)
    path=Path('src/client/CloudSea.luau')
    src=path.read_text()
    src=src[:src.index('-- Atlas begin')]+'-- Atlas begin. tools/cota_rim.py\nlocal grid='+grid+'\nlocal shades='+shadeTable+'\n'+src[src.index('local palette='):src.index('local palette=')+len(src[src.index('local palette='):].splitlines()[0])]+'\n-- Atlas end\n'+src[src.index('-- Rim begin'):]
    path.write_text(src[:src.index('-- Rim begin')]+'-- Rim begin\nlocal rim={\n'+'\n'.join(rows)+'\n}\n'+src[src.index('-- Rim end'):])
    print(len(rows),'exterior meshes,',coverage.sum()*2,'triangles')
if __name__=='__main__':
    main()
