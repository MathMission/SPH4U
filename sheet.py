import sys,subprocess,glob,os
from PIL import Image
pdf=sys.argv[1]; out=sys.argv[2]; r=sys.argv[3] if len(sys.argv)>3 else '60'
subprocess.run(['pdftoppm','-r',r,'-png',pdf,'/tmp/sh'],check=True)
fs=sorted(glob.glob('/tmp/sh-*.png'))
ims=[Image.open(f) for f in fs]
w=sum(i.width for i in ims); h=max(i.height for i in ims)
o=Image.new('RGB',(w,h),'white'); x=0
for i in ims: o.paste(i,(x,0)); x+=i.width
o.save(out)
for f in fs: os.remove(f)
