"""Run in repo root, python tools/views.py west.tif east.tif output_dir [surface.bin]."""
import sys,subprocess,os
from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw,ImageFont
from scipy.ndimage import zoom
import atlas
views=[
 ('Garhwal relief',0,0,0,0,0),('Mandakini valley',-580,-800,2200,6,-23),
 ('Gaurikund',0,0,-10,13,8),('Jungle Chatti',0,854,-16,5,4),
 ('Rambara',19,2440,-22,8,4),('Lincholi',45,3376,-18,-21,1),
 ('Kedarnath floodplain',-8,4800,852,-1,5),('Glacial approach',-236,5390,-33,-67,13),
 ('High camp',-2873,5510,-35,-101,20),('Upper traverse',-4320,5780,-165,-28,6),
 ('Last ridge',-4690,6360,-142,-43,7),('Summit',-4988,6684,3004,117,-12),
 ('Western skyline',-4988,6684,3004,-56,-8),('Kedar Dome',-1840,5980,3160,-88,-14),('Mirror Lake',-2260,5388,-49,-6,-10),('Icefall',-1310,5540,-170,-48,-8)]
out=Path(sys.argv[3]).resolve()
out.mkdir(parents=True,exist_ok=True)
atlas.load(*sys.argv[1:3])
h=zoom(atlas.raster(-8192,4096,-2048,10240,16),1537/769,order=1)
if len(sys.argv)>4:
    raw=np.fromfile(sys.argv[4],dtype='<f4').reshape(1537,1537)
    import horizon
    far,_=horizon.grid(32)
    h[128:1409,128:1409]=zoom(far,1281/321,order=1)
    wet=raw< -9000
    actual=np.where(wet,-10000-raw,raw)
    print('Max horizon excess at river and lake:',(h-actual)[wet].max())
    h=np.maximum(actual,h)
else:
    wet=np.zeros_like(h,dtype=bool)
subprocess.run(['g++','-O3','-std=c++17','tools/lookout.cpp','-o',str(out/'look')],check=True)
subprocess.run(['./look'],cwd=out,input=h.astype('f').tobytes()+wet.tobytes()+''.join(' '.join(map(str,v[1:]))+'\n' for v in views).encode(),check=True)
sheet=Image.new('RGB',(960,2160))
for i,v in enumerate(views):
    path=out/('%02d.ppm'%(i+1))
    im=Image.open(path)
    label='%02d   %s'%(i+1,v[0])
    pen=ImageDraw.Draw(im)
    pen.rectangle((18,18,45+len(label)*12,56),fill='#172738')
    pen.text((32,24),label,font=ImageFont.truetype('DejaVuSans.ttf',21),fill='white')
    im.save(out/('%02d.jpg'%(i+1)),quality=94)
    sheet.paste(im.resize((480,270)),(i%2*480,i//2*270))
    path.unlink()
sheet.save(out/'Overview.jpg',quality=90)
