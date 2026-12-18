import sys
from b import *
def cell(q):return 'abcdefgh'[q[0]]+str(q[1]+1)
def fen_of(P,h,n):
    B,s,c,e=P;rows=[]
    for y in range(7,-1,-1):
        t=''.join(B.get((x,y),'1') for x in range(8))
        for k in range(8,1,-1):t=t.replace('1'*k,str(k))
        rows.append(t)
    ep=pkey(P)[3];return f"{'/'.join(rows)} {s} {c.replace('-','') or '-'} {cell(ep) if ep else '-'} {h} {n}"
def result(P,h,H):
    if not gen(P):return 'checkmate' if chk(P[0],P[1]) else 'stalemate'
    if insuff(P[0]):return 'insufficient'
    if H.count(pkey(P))>=2:return 'repetition'
    return 'fifty-move' if h>=100 else 'none'
def sanb(P,m):
    B=P[0];p=B[m[0]].upper();t=cell(m[1]);cap='x' if m[1] in B or (p=='P' and m[0][0]!=m[1][0]) else ''
    if p=='K' and abs(m[0][0]-m[1][0])==2:r='O-O' if m[1][0]==6 else 'O-O-O'
    elif p=='P':r=(cell(m[0])[0] if cap else '')+cap+t+('='+m[2].upper() if m[2] else '')
    else:
        riv=[x[0] for x in gen(P) if x[1]==m[1] and x[0]!=m[0] and B[x[0]]==B[m[0]]];a=cell(m[0]);d=''
        if riv:d=next(z for z,ok in((a[0],all(q[0]!=m[0][0] for q in riv)),(a[1],all(q[1]!=m[0][1] for q in riv)),(a,True)) if ok)
        r=p+d+cap+t
    N=mk(P,m);return r+(('+' if gen(N) else '#') if chk(N[0],N[1]) else '')
def run(l):
    q=l.rstrip('\n').split('\t');c,fen=q[0],q[1];P=parse(fen);h,n=map(int,fen.split()[4:])
    B=P[0];ok={'K':B.get((4,0))=='K' and B.get((7,0))=='R','Q':B.get((4,0))=='K' and B.get((0,0))=='R','k':B.get((4,7))=='k' and B.get((7,7))=='r','q':B.get((4,7))=='k' and B.get((0,7))=='r'}
    P=(B,P[1],''.join(z for z in P[2] if ok.get(z)) or '-',P[3])
    if c=='perft':return str(perft(P,int(q[2])))
    if c=='eval':return str(ev(P[0]))
    mv=q[2].split() if len(q)>2 else []
    if c=='best':r=best(fen,E['searchDepth'],mv);return f'{r[0]} {r[1]}'
    H=[];S=[]
    for u in mv:
        if result(P,h,H)!='none':return 'error'
        m=next((x for x in gen(P) if name(x)==u),None)
        if not m:return 'error'
        S.append(sanb(P,m));H.append(pkey(P));h=0 if m[1] in P[0] or P[0][m[0]].lower()=='p' else h+1;n+=P[1]=='b';P=mk(P,m)
    return '\t'.join([fen_of(P,h,n),result(P,h,H),' '.join(S)])
if __name__=='__main__':
    inp=open(sys.argv[1]).read().splitlines();exp=open(sys.argv[2]).read().splitlines();assert len(inp)==len(exp);bad=0
    for i,e in zip(inp,exp):
        r=run(i)
        if r!=e:bad+=1;print('DIFF',i,'\nA',e,'\nB',r)
    print(sys.argv[1],len(inp),'different',bad)
