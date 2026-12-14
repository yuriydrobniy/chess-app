import sys
from PIL import Image
import numpy as np
def av(p):
    a=np.asarray(Image.open(p).convert('RGB')).astype(int);assert a.shape==(1440,2000,3),a.shape
    return a.reshape(180,8,250,8,3).sum((1,3))//64
b=int((abs(av(sys.argv[1])-av(sys.argv[2])).max(2)>24).sum());print(b,'different cells, allowed 12');sys.exit(b>12)
