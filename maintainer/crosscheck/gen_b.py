# independent small move generator: verifies perft figures and scripted test games
def parse(f):
    b,s,c,e,*_=f.split();B={}
    for r,row in enumerate(b.split('/')):
        x=0
        for ch in row:
            if ch.isdigit():x+=int(ch)
            else:B[(x,7-r)]=ch;x+=1
    return B,s,c,None if e=='-' else (ord(e[0])-97,int(e[1])-1)
N=[(1,2),(2,1),(-1,2),(-2,1),(1,-2),(2,-1),(-1,-2),(-2,-1)];D=[(1,1),(1,-1),(-1,1),(-1,-1)];O=[(1,0),(-1,0),(0,1),(0,-1)]
col=lambda p:'w' if p.isupper() else 'b'
def att(B,s,by):
    x,y=s
    for S,k in((N,'n'),(D+O,'k')):
        for a,b in S:
            p=B.get((x+a,y+b))
            if p and col(p)==by and p.lower()==k:return True
    d=-1 if by=='w' else 1
    for a in(1,-1):
        p=B.get((x+a,y+d))
        if p and col(p)==by and p.lower()=='p':return True
    for S,k in((D,'bq'),(O,'rq')):
        for a,b in S:
            i,j=x+a,y+b
            while 0<=i<8 and 0<=j<8:
                p=B.get((i,j))
                if p:
                    if col(p)==by and p.lower() in k:return True
                    break
                i+=a;j+=b
    return False
def chk(B,s):return att(B,next(q for q,p in B.items() if p==('K' if s=='w' else 'k')),'b' if s=='w' else 'w')
def mk(P,m):
    B,s,c,e=P;f,t,pr=m;B=dict(B);p=B.pop(f)
    if p.lower()=='p' and t==e:B.pop((t[0],f[1]))
    if p.lower()=='k' and abs(t[0]-f[0])==2:
        r=f[1];B[(5 if t[0]==6 else 3,r)]=B.pop((7 if t[0]==6 else 0,r))
    B[t]=(pr.upper() if s=='w' else pr) if pr else p
    for q,k in(((4,0),'KQ'),((4,7),'kq'),((0,0),'Q'),((7,0),'K'),((0,7),'q'),((7,7),'k')):
        if q in(f,t):
            for z in k:c=c.replace(z,'')
    ne=(f[0],(f[1]+t[1])//2) if p.lower()=='p' and abs(f[1]-t[1])==2 else None
    return B,'b' if s=='w' else 'w',c,ne
def gen(P):
    B,s,c,e=P;M=[];o='b' if s=='w' else 'w'
    for (x,y),p in B.items():
        if col(p)!=s:continue
        k=p.lower()
        if k=='p':
            d=1 if s=='w' else -1;T=[]
            if (x,y+d) not in B:
                T.append((x,y+d))
                if y==(1 if s=='w' else 6) and (x,y+2*d) not in B:T.append((x,y+2*d))
            for a in(1,-1):
                q=(x+a,y+d)
                if (q in B and col(B[q])==o) or (q==e and e):T.append(q)
            for q in T:M+=[((x,y),q,z) for z in('qrbn' if q[1] in(0,7) else [None])]
            continue
        for a,b in {'n':N,'b':D,'r':O}.get(k,D+O):
            i,j=x+a,y+b
            while 0<=i<8 and 0<=j<8:
                q=B.get((i,j))
                if q and col(q)==s:break
                M.append(((x,y),(i,j),None))
                if q or k in'nk':break
                i+=a;j+=b
        if k=='k' and not chk(B,s):
            for z,E,A,t in(('K',(5,6),(5,6),6),('Q',(1,2,3),(3,2),2)):
                if (z if s=='w' else z.lower()) in c and all((g,y) not in B for g in E) and not any(att(B,(g,y),o) for g in A):M.append(((4,y),(t,y),None))
    return [m for m in M if not chk(mk(P,m)[0],s)]
def perft(P,d):
    m=gen(P);return len(m) if d==1 else sum(perft(mk(P,x),d-1) for x in m)
