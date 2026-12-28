"""Run at project root with the public N30 E079 GLO-30 GeoTIFF as argv[1]."""
from PIL import Image
import numpy as np,sys
from scipy.ndimage import gaussian_filter,map_coordinates
from pathlib import Path
a=np.asarray(Image.open(sys.argv[1]))
assert a.shape==(3600,3600)
y,x=np.mgrid[0:97,0:361]
# Approximate local north/east metres around Chorabari, 60 m spacing
z=map_coordinates(a,[(31-30.755-(y-48)*60/110860)*3600,(.071+(x-108)*60/95600)*3600],order=1)
assert 1500<z.min()<z.max()<8100
print(z.min(),z.max())
r=z-gaussian_filter(z.mean(axis=0),18)[None,:]
s=np.clip(np.round(r/14),-120,120).astype(int)
with Path('src/server/Garhwal.luau').open('w') as f:
    f.write('-- Adapted Copernicus GLO-30. See C7.md. Rows run south to north.\nlocal rows={\n')
    for row in s:f.write('{'+','.join(map(str,row))+'},\n')
    f.write('''}
return function(x,z)
    local a=math.clamp(x/16,0,359.999)
    local b=math.clamp((z+192)/16,0,95.999)
    local i,j=math.floor(a)+1,math.floor(b)+1
    local u,v=a-i+1,b-j+1
    local p,q=rows[j],rows[j+1]
    local lo=p[i]+u*(p[i+1]-p[i])
    return lo+v*(q[i]+u*(q[i+1]-q[i])-lo)
end
''')
# Three cropped ridgelines. Offline OBJ variants and a compact built-in LOD.
sky=Path('src/client/CloudSea.luau')
if 'local grids={' in sky.read_text():
    grids=[]
    import re
    folder=Path('C7-import')
    folder.mkdir(exist_ok=True)
    for number,(start,stop) in enumerate([(18,139),(110,236),(221,344)],1):
        yy,xx=np.mgrid[0:96:21j,start:stop:57j]
        field=map_coordinates(z,[yy,xx],order=1)
        field=(field-field.min())/(field.max()-field.min())
        falloff=np.minimum(1,np.minimum(xx-start,stop-xx)/19)*np.minimum(1,np.minimum(yy,96-yy)/19)
        field=(.13+.87*field)*np.sqrt(falloff)
        field/=field.max()
        grids.append('{'+','.join(str(round(h*255)) for h in field.flat)+'},')
        with (folder/f'Divide{number}.obj').open('w') as f:
            f.write(f'o Divide{number}\ns 1\n')
            for j,row in enumerate(field):
                for i,h in enumerate(row):
                    f.write(f'v {32*i-896} {855*h-427.5:.2f} {48*j-480}\n')
            for j in range(20):
                for i in range(56):
                    v=j*57+i+1
                    f.write(f'f {v} {v+57} {v+58}\nf {v} {v+58} {v+1}\n')

    text=sky.read_text()
    sky.write_text(text[:text.index("local grids={")]+ "local grids={\n"+"\n".join(grids)+"\n}\n"+text[text.index("local function watershed"):])
