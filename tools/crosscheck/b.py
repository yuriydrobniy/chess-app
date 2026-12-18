# Implementation B: Python, different board, different generator, written from the rule text
import sys,json,os
from gen_b import *
# The numbers of the computer opponent (engine-rules.md).
E=json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','app','engine.json')))
def name(m): return chr(97+m[0][0])+str(m[0][1]+1)+chr(97+m[1][0])+str(m[1][1]+1)+(m[2] or '')
def ev(B):
    has={'w':'Q' in B.values(),'b':'q' in B.values()};tot={'w':0,'b':0}
    for (f,rank),p in B.items():
        s=col(p);r=rank if s=='w' else 7-rank;k=p.upper();c=min(f,7-f)+min(r,7-r);central=f in(3,4)
        if k=='P':v=E['pawn']['base']+E['pawn']['rankBonus'][r]+(E['pawn']['centreBonus'] if central and r in(3,4) else 0)
        elif k=='N':v=E['knight']['base']+E['knight']['centreFactor']*c
        elif k=='B':v=E['bishop']['base']+E['bishop']['centreFactor']*c
        elif k=='R':v=E['rook']['base']+E['rook']['seventhRankBonus']*(r==6)+E['rook']['centreFileBonus']*central
        elif k=='Q':v=E['queen']['base']+E['queen']['centreFactor']*c
        elif has['b' if s=='w' else 'w']:v=-E['king']['withQueen']['advancePenalty']*r if r else E['king']['withQueen']['backRankByFile'][f]
        else:v=E['king']['withoutQueen']['centreFactor']*c
        tot[s]+=v
    return tot['w']-tot['b']
def insuff(B):
    o=[(p.lower(),(x+y)%2) for (x,y),p in B.items() if p.lower()!='k']
    return len(o)<=1 and all(k in 'nb' for k,_ in o) or all(k=='b' for k,_ in o) and len({c for _,c in o})<=1
def pkey(P):
    B,s,c,e=P;ep=e if e and any(m[1]==e and B[m[0]].lower()=='p' for m in gen(P)) else None
    return (frozenset(B.items()),s,c.replace('-',''),ep)
def noisy(B,e,m): return m[1] in B or m[2] is not None or (B[m[0]].lower()=='p' and m[1]==e)
def val(P,h,d,ply,a,b,H):
    B,s,c,e=P;M=gen(P)
    if not M:return -(E['mateScore']-ply) if chk(B,s) else 0
    if insuff(B) or h>=100:return 0
    k=pkey(P)
    if H.count(k)>=2:return 0
    M.sort(key=lambda m:(not noisy(B,e,m), name(m)))
    best=-10**9
    if d==0:
        best=ev(B)*(1 if s=='w' else -1);M=[m for m in M if noisy(B,e,m)]
        if best>=b:return best
        a=max(a,best)
    for m in M:
        z=m[1] in B or B[m[0]].lower()=='p'
        v=-val(mk(P,m),0 if z else h+1,max(d-1,0),ply+1,-b,-a,H+[k])
        best=max(best,v);a=max(a,v)
        if a>=b:break
    return best
def best(fen,d,moves=()):
    P=parse(fen);h=int(fen.split()[4]);H=[]
    for u in moves:
        m=next(x for x in gen(P) if name(x)==u);H.append(pkey(P));h=0 if m[1] in P[0] or P[0][m[0]].lower()=='p' else h+1;P=mk(P,m)
    R=[]
    bs=-10**9
    k=pkey(P)
    # window one below best keeps ties exact; tie -> smallest name
    for m in reversed(sorted(gen(P),key=name)):
        z=m[1] in P[0] or P[0][m[0]].lower()=='p'
        v=-val(mk(P,m),0 if z else h+1,d-1,1,-10**9,-(bs-1),H+[k])
        if v>=bs:bs=v;bm=name(m)
    return [bm,bs]
if __name__=='__main__':
    bad=0;n=0
    for l in open(sys.argv[1]):
        t=json.loads(l);r=best(t['fen'],t['d'],t.get('moves',[]));w=1 if t['fen'].split()[1]=='w' else -1
        ok=r==[t['u'],t['s']] and ('ev' not in t or ev(parse(t['fen'])[0])==t['ev']);n+=1
        if not ok:bad+=1;print('DIFF',t,r)
    print('compared',n,'different',bad)
