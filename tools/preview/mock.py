import json,os
HERE=os.path.dirname(os.path.abspath(__file__));PKG=os.path.abspath(os.path.join(HERE,'..','..'))
D=json.load(open(os.path.join(PKG,'app','design-values.json')));C=D['colors'];O=D['opacity'];R=D['cornerRadius'];T=D['text'];o=[]
W={'regular':400,'medium':500,'semibold':600}
def box(x,y,w,h,bg,r=0,op=1,extra='',t=''):o.append(f'<div style="position:absolute;box-sizing:border-box;left:{x}px;top:{y}px;width:{w}px;height:{h}px;background:{C.get(bg,bg)};border-radius:{r}px;opacity:{op};{extra}">{t}</div>')
def txt(x,y,w,h,s,k,al=None,color=None):
    t=T[k];al=al or t['align'];o.append(f'<div style="position:absolute;left:{x}px;top:{y}px;width:{w}px;height:{h}px;display:flex;align-items:center;justify-content:{"center" if al=="center" else "flex-start"};font-size:{t["size"]}px;font-weight:{W[t["weight"]]};color:{color or C[t["color"]]}">{s}</div>')
def btn(b,s,bg=None,dx=0,dy=0):box(b['x']+dx,b['y']+dy,b['width'],b['height'],bg or b['background'],R['control']);txt(b['x']+dx,b['y']+dy,b['width'],b['height'],s,'button')
def main(fen,last,sel,legal,status,mv):
    M=D['main'];b=M['board'];S=b['squareSize'];box(0,0,1000,720,'background');P={}
    for i,row in enumerate(fen.split('/')):
        x=0
        for ch in row:
            if ch.isdigit():x+=int(ch)
            else:P['abcdefgh'[x]+str(8-i)]=ch;x+=1
    for i in range(8):
        for j in range(8):
            n='abcdefgh'[j]+str(8-i);x=b['x']+j*S;y=b['y']+i*S;light=(i+j)%2==0;box(x,y,S,S,'lightSquare' if light else 'darkSquare')
            if n in last:box(x,y,S,S,'lastMove',0,O['lastMove'])
            if n==sel:box(x,y,S,S,'selected',0,O['selected'])
            cc=C['coordinateOnLight' if light else 'coordinateOnDark'];st=f'position:absolute;font-size:12px;font-weight:600;color:{cc};'
            if j==0:o.append(f'<div style="{st}left:{x+4}px;top:{y+4}px;line-height:1">{8-i}</div>')
            if i==7:o.append(f'<div style="{st}left:{x}px;width:{S-4}px;text-align:right;top:{y+S-16}px;line-height:1">{n[0]}</div>')
            if n in P:
                w=P[n].isupper();z=D['square']['pieceSize'];o.append(f'<img src="file://{PKG}/app/assets/pieces/{"w" if w else "b"}{P[n].upper()}.png" style="position:absolute;left:{x+(S-z)/2}px;top:{y+(S-z)/2}px;width:{z}px;height:{z}px">')
            if n in legal:
                q=D['square'];d=q['legalRingDiameter' if n in P else 'legalDotDiameter'];box(x+(S-d)/2,y+(S-d)/2,d,d,'transparent' if n in P else 'legalMarker',d,O['legalMarker'],f'border:{q["legalRingLineWidth"]}px solid {C["legalMarker"]}' if n in P else '')
    s=M['status'];box(s['x'],s['y'],s['width'],s['height'],'panel',R['panel']);txt(s['x']+12,s['y'],s['width']-24,s['height'],status,'status')
    m=M['moveList'];box(m['x'],m['y'],m['width'],m['height'],'panel',R['panel'])
    for i in range(0,len(mv),2):
        x=m['x']+m['paddingX'];y=m['y']+m['paddingY']+i//2*m['rowHeight'];h=m['rowHeight'];txt(x,y,40,h,f'{i//2+1}.','moveNumber');txt(x+40,y,88,h,mv[i],'move')
        if i+1<len(mv):txt(x+128,y,88,h,mv[i+1],'move')
    btn(M['undoButton'],'Undo');btn(M['flipButton'],'Flip');btn(M['newGameButton'],'New Game')
def card():
    box(0,0,1000,720,'scrim',0,O['scrim']);c=D['newGameCard'];X,Y=c['x'],c['y'];box(X,Y,c['width'],c['height'],'panel',R['card'])
    for k,s,t in(('title','New Game','cardTitle'),('opponentLabel','Opponent','cardLabel'),('sideLabel','You play','cardLabel')):b=c[k];txt(X+b['x'],Y+b['y'],b['width'],b['height'],s,t)
    for k,s,sel in(('computerOption','Computer',1),('twoPlayersOption','Two Players',0),('whiteOption','White',1),('blackOption','Black',0)):btn(c[k],s,c['optionSelectedBackground' if sel else 'optionBackground'],X,Y)
    btn(c['cancelButton'],'Cancel',None,X,Y);btn(c['startButton'],'Start',None,X,Y)
F='r1bqkbnr/pppp1ppp/2n5/4p3/2B1P3/5N2/PPPP1PPP/RNBQK2R'
H='<body style="margin:0;display:flex;flex-direction:column;gap:20px;background:#fff;font-family:Inter,Helvetica,Arial,sans-serif">'
wrap=lambda:'<div style="position:relative;width:1000px;height:720px;overflow:hidden">'+''.join(o)+'</div>'
main('r1bqkb1r/pppp1ppp/2n2n2/4p3/2B1P3/5N2/PPPP1PPP/RNBQK2R',['g8','f6'],'f3',['e5','g5','d4','h4','g1'],'White to move',['e4','e5','Nf3','Nc6','Bc4','Nf6']);H+=wrap();o.clear()
main('rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR',[],'',[],'White to move',[]);card();H+=wrap();open(os.path.join(HERE,'m.html'),'w').write('<meta charset=utf-8>'+H)
def L(h):
    v=[int(h[i:i+2],16)/255 for i in(1,3,5)];v=[x/12.92 if x<=.03928 else((x+.055)/1.055)**2.4 for x in v];return .2126*v[0]+.7152*v[1]+.0722*v[2]
def cr(a,b):a,b=sorted((L(C[a]),L(C[b])),reverse=True);return round((a+.05)/(b+.05),1)
for p in(('text','panel'),('text','control'),('text','primary'),('textSecondary','panel'),('coordinateOnLight','lightSquare'),('coordinateOnDark','darkSquare')):print(p,cr(*p))
