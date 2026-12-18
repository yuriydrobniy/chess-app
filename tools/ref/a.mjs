// Implementation A: JS, 64-array, make by copy, alpha-beta, MVV ordering (or plain minimax with prune=false)
const K8=[[1,0],[-1,0],[0,1],[0,-1],[1,1],[1,-1],[-1,1],[-1,-1]],NJ=[[1,2],[2,1],[-1,2],[-2,1],[1,-2],[2,-1],[-1,-2],[-2,-1]];
const on=(f,r)=>f>=0&&f<8&&r>=0&&r<8, isW=p=>p>='A'&&p<='Z', nm=s=>'abcdefgh'[s&7]+((s>>3)+1), sq=n=>n.charCodeAt(0)-97+8*(n[1]-1);
export function parse(fen){const [b,s,c,e,h,n]=fen.split(' ');const B=Array(64).fill('');b.split('/').forEach((row,i)=>{let f=0;for(const ch of row){if(ch>='1'&&ch<='8')f+=+ch;else B[(7-i)*8+f++]=ch}});return{B,w:s==='w',c:c==='-'?'':c,e:e==='-'?-1:sq(e),h:+h,n:+n}}
export function attacked(B,s,byW){const f=s&7,r=s>>3;const is=(x,y,k)=>{if(!on(x,y))return false;const p=B[y*8+x];return p&&isW(p)===byW&&k.includes(p.toLowerCase())};
 for(const[a,b]of NJ)if(is(f+a,r+b,'n'))return true;const d=byW?-1:1;if(is(f+1,r+d,'p')||is(f-1,r+d,'p'))return true;
 for(let i=0;i<8;i++){const[a,b]=K8[i];if(is(f+a,r+b,'k'))return true;let x=f+a,y=r+b;while(on(x,y)){const p=B[y*8+x];if(p){if(isW(p)===byW&&(i<4?'rq':'bq').includes(p.toLowerCase()))return true;break}x+=a;y+=b}}return false}
export const inCheck=(P,w=P.w)=>attacked(P.B,P.B.indexOf(w?'K':'k'),!w);
export function make(P,m){const B=P.B.slice(),p=B[m.f],k=p.toLowerCase();let c=P.c;const cap=B[m.t]!==''||(k==='p'&&m.t===P.e);B[m.f]='';if(k==='p'&&m.t===P.e)B[(m.f>>3)*8+(m.t&7)]='';B[m.t]=m.p?(P.w?m.p.toUpperCase():m.p):p;
 if(k==='k'&&Math.abs(m.t-m.f)===2){const r=(m.f>>3)*8,ks=(m.t&7)===6;B[r+(ks?5:3)]=B[r+(ks?7:0)];B[r+(ks?7:0)]=''}
 if(c)for(const s of[m.f,m.t]){const x={4:'KQ',0:'Q',7:'K',60:'kq',56:'q',63:'k'}[s];if(x)for(const z of x)c=c.replace(z,'')}
 return{B,w:!P.w,c,e:k==='p'&&Math.abs(m.t-m.f)===16?(m.f+m.t)/2:-1,h:k==='p'||cap?0:P.h+1,n:P.n+(P.w?0:1)}}
export function moves(P){const{B,w}=P,M=[];for(let s=0;s<64;s++){const p=B[s];if(!p||isW(p)!==w)continue;const k=p.toLowerCase(),f=s&7,r=s>>3;
 if(k==='p'){const d=w?1:-1,add=t=>{const R=t>>3;if(R===0||R===7)for(const q of'qrbn')M.push({f:s,t,p:q,x:1});else M.push({f:s,t,x:(t&7)!==f?1:0})};
  const o=s+8*d;if(!B[o]){add(o);if(r===(w?1:6)&&!B[o+8*d])add(o+8*d)}for(const a of[-1,1])if(on(f+a,r+d)){const t=o+a;if((B[t]&&isW(B[t])!==w)||t===P.e)add(t)}continue}
 const D=k==='n'?NJ:k==='b'?K8.slice(4):k==='r'?K8.slice(0,4):K8;for(const[a,b]of D){let x=f+a,y=r+b;while(on(x,y)){const q=B[y*8+x];if(q&&isW(q)===w)break;M.push({f:s,t:y*8+x,x:q?1:0});if(q||k==='n'||k==='k')break;x+=a;y+=b}}
 if(k==='k'&&!attacked(B,s,!w)){const R=w?0:56;if(P.c.includes(w?'K':'k')&&!B[R+5]&&!B[R+6]&&!attacked(B,R+5,!w))M.push({f:s,t:R+6,x:0});if(P.c.includes(w?'Q':'q')&&!B[R+3]&&!B[R+2]&&!B[R+1]&&!attacked(B,R+3,!w))M.push({f:s,t:R+2,x:0})}}
 const L=[];for(const m of M){const N=make(P,m);if(!inCheck(N,w)){m.N=N;L.push(m)}}return L}
export const uci=m=>nm(m.f)+nm(m.t)+(m.p||'');
export const perft=(P,d)=>{const M=moves(P);return d===1?M.length:M.reduce((a,m)=>a+perft(m.N,d-1),0)};
import fs from 'fs';
// The numbers of the computer opponent (engine-rules.md).
export const E=JSON.parse(fs.readFileSync(new URL('../../app/engine.json',import.meta.url),'utf8'));
const PR=E.pawn.rankBonus;
export function evalW(B){let t=0;const wq=B.includes('Q'),bq=B.includes('q');for(let s=0;s<64;s++){const p=B[s];if(!p)continue;const w=isW(p),f=s&7,r=w?s>>3:7-(s>>3),c=Math.min(f,7-f)+Math.min(r,7-r),mid=f===3||f===4;let v;
 switch(p.toLowerCase()){case'p':v=E.pawn.base+PR[r]+(mid&&(r===3||r===4)?E.pawn.centreBonus:0);break;case'n':v=E.knight.base+E.knight.centreFactor*c;break;case'b':v=E.bishop.base+E.bishop.centreFactor*c;break;case'r':v=E.rook.base+(r===6?E.rook.seventhRankBonus:0)+(mid?E.rook.centreFileBonus:0);break;case'q':v=E.queen.base+E.queen.centreFactor*c;break;
 default:v=(w?bq:wq)?(r===0?E.king.withQueen.backRankByFile[f]:-E.king.withQueen.advancePenalty*r):E.king.withoutQueen.centreFactor*c}t+=w?v:-v}return t}
export function insufficient(B){const o=[];B.forEach((p,s)=>{if(p&&p.toLowerCase()!=='k')o.push([p.toLowerCase(),((s&7)+(s>>3))&1])});return o.length===0||(o.length===1&&'nb'.includes(o[0][0]))||o.every(x=>x[0]==='b'&&x[1]===o[0][1])}
export function key(P){let e='-';if(P.e>=0&&moves(P).some(m=>m.t===P.e&&P.B[m.f].toLowerCase()==='p'))e=nm(P.e);return P.B.map(x=>x||'.').join('')+P.w+P.c+e}
export function outcome(P,M,H){if(!M.length)return inCheck(P)?'checkmate':'stalemate';if(insufficient(P.B))return'insufficient';if(H){const k=key(P);if(H.filter(x=>x===k).length>=2)return'repetition'}if(P.h>=100)return'fifty-move';return null}
export let nodes=0;const val={p:1,n:3,b:3,r:5,q:9,k:0};
// H: keys of all earlier positions
function search(P,d,ply,a,b,H,pr){nodes++;const M=moves(P);const o=outcome(P,M,P.h>=4?H:null);if(o)return o==='checkmate'?-(E.mateScore-ply):0;
 let best=-1e9,L=M;if(d===0){best=P.w?evalW(P.B):-evalW(P.B);if(pr){if(best>=b)return best;a=Math.max(a,best)}L=M.filter(m=>m.x)}
 if(pr)L.sort((x,y)=>(y.x?10*(val[(P.B[y.t]||'p').toLowerCase()])-val[P.B[y.f].toLowerCase()]+100:0)-(x.x?10*(val[(P.B[x.t]||'p').toLowerCase()])-val[P.B[x.f].toLowerCase()]+100:0));
 const H2=d>0?[...H,key(P)]:H;
 for(const m of L){const v=-search(m.N,Math.max(0,d-1),ply+1,-b,-a,H2,pr);if(v>best)best=v;if(pr){if(v>a)a=v;if(a>=b)break}}return best}
export function best(P,H=[],depth=E.searchDepth,pr=true){nodes=0;const M=moves(P).sort((x,y)=>uci(x)<uci(y)?-1:1);let bs=-1e9,bm=null;const H2=[...H,key(P)];
 for(const m of M){const v=-search(m.N,depth-1,1,-1e9,pr?-bs:1e9,H2,pr);if(v>bs){bs=v;bm=m}}return{m:bm,u:bm&&uci(bm),s:bs,nodes}}
export function toFen(P){let r=[];for(let y=7;y>=0;y--){let t='',e=0;for(let x=0;x<8;x++){const p=P.B[y*8+x];if(p){if(e)t+=e;e=0;t+=p}else e++}r.push(t+(e||''))}const k=key(P).slice(64).replace(/^(true|false)/,'').slice(P.c.length);return`${r.join('/')} ${P.w?'w':'b'} ${P.c||'-'} ${k} ${P.h} ${P.n}`}
