import sys,os
HTML='file://'+os.path.join(os.path.dirname(os.path.abspath(__file__)),'m.html')
from playwright.sync_api import sync_playwright as s
with s() as p:
 b=p.chromium.launch();g=b.new_page(viewport={'width':1000,'height':1460},device_scale_factor=float(sys.argv[2]) if len(sys.argv)>2 else 1);g.goto(HTML);g.screenshot(path=sys.argv[1],clip={'x':0,'y':0,'width':1000,'height':720})
