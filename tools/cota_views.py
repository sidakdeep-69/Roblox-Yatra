"""Run in repo root, python tools/cota_views.py survey.npy surface.bin output_dir."""
import sys,subprocess,os
from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw,ImageFont
from scipy.ndimage import zoom
import atlas
views=[
 ('Survey',0,0,0,0,0),('Gaurikund to Kedar Dome',-430,-650,2430,4,-17),
 ('Gaurikund',0,0,-10,13,8),('Jungle Chatti',0,854,-16,5,4),
 ('Rambara',19,2440,-22,8,4),('Linchauli',45,3376,-18,-21,1),
 ('Kedarnath floodplain',-8,4800,852,-1,5),('Beyond the temple',-94,5230,-29,-26,12),
 ('Glacier',-1260,6380,-160,15,4),('Mirror Lake',-1323,7403,-47,81,-8),
 ('High camp',-1223,8008,-31,20,19),('Blue wall',-1146,8350,-138,6,16),
 ('Upper traverse',-458,9218,-156,37,7),('Last ridge',392,9953,-77,56,10),
 ('Kedar Dome',-1500,9430,3190,73,-14),('Summit toward temple',594,10123,2996,187,-20)]
out=Path(sys.argv[3]).resolve()
out.mkdir(parents=True,exist_ok=True)
h=np.full((1793,1793),-10000.)
h[:,:1025]=zoom(np.load(sys.argv[1]),(1793/897,1025/513),order=1)
raw=np.fromfile(sys.argv[2],dtype='<f4').reshape(1537,1537)[128:,512:]
wet=np.zeros_like(h,dtype=bool)
wet[:1409,:1025]=raw< -9000
h[:1409,:1025]=np.where(raw==-999,h[:1409,:1025],np.where(raw< -9000,-10000-raw,raw))
subprocess.run(['g++','-DCOTA','-O3','-std=c++17','tools/lookout.cpp','-o',str(out/'look')],check=True)
subprocess.run(['./look'],cwd=out,input=h.astype('f').tobytes()+wet.tobytes()+''.join(' '.join(map(str,v[1:]))+'\n' for v in views).encode(),check=True)
sheet=Image.new('RGB',(960,2160))
for i,v in enumerate(views):
    path=out/('%02d.ppm'%(i+1))
    if i==0: continue
    im=Image.open(path)
    label='%02d   %s'%(i+1,v[0])
    pen=ImageDraw.Draw(im)
    pen.rectangle((18,18,45+len(label)*12,56),fill='#172738')
    pen.text((32,24),label,font=ImageFont.truetype('DejaVuSans.ttf',21),fill='white')
    im.save(out/('%02d.jpg'%(i+1)),quality=94)
    if i!=1: sheet.paste(im.resize((480,270)),(i%2*480,i//2*270))
    path.unlink()
sheet.paste(Image.open(out/"02.jpg").resize((960,540)).crop((0,126,960,396)),(0,0))
sheet.save(out/'Overview.jpg',quality=90)
