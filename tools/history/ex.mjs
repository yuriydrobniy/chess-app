import * as A from './a.mjs';import fs from 'fs';
const S='rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1';
function go(fen,mv=[]){let P=A.parse(fen),H=[];for(const u of mv){const m=A.moves(P).find(x=>A.uci(x)===u);if(!m)throw Error(fen+u);H.push(A.key(P));P=m.N}return{P,H}}
const out=[];const T=(label,fen,mv='')=>{const a=mv?mv.split(' '):[];const{P,H}=go(fen,a);const b=A.best(P,H);out.push({label,fen,moves:a,d:3,u:b.u,s:b.s});};
T('start',S);T('reply e4',S,'e2e4');T('reply d4',S,'d2d4');T('Italian',S,'e2e4 e7e5 g1f3 b8c6 f1c4 g8f6');
T('kiwi','r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1');
T('mate1','6k1/5ppp/8/8/8/8/5PPP/3R2K1 w - - 0 1');
T('mate2','7k/8/8/8/8/8/R7/1R4K1 w - - 0 1');
T('black mate1',S,'f2f3 e7e5 g2g4');
T('promo','8/P6k/8/8/8/8/8/K7 w - - 0 1');
T('underpromo','8/5P1k/8/6K1/8/8/8/8 w - - 0 1');
T('ep','4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 2');
T('fifty','7k/8/8/8/8/P7/R7/K7 w - - 99 80');
T('hanging queen','rnb1kbnr/pppp1ppp/8/4p1q1/4P3/3P4/PPP2PPP/RNBQKBNR w KQkq - 1 3');
// repetition example where history matters
const ends=fs.readFileSync('cmp.jsonl','utf8').trim().split('\n').map(JSON.parse).filter(x=>x.d===3).map(x=>x.fen);
let found=0;outer:for(const f of ends){const P0=A.parse(f);P0.h=0;const fen=A.toFen(P0);const b=A.best(P0).u;
 for(const m1 of A.moves(P0).filter(m=>A.uci(m)===b&&!m.x&&P0.B[m.f].toLowerCase()!=='p'))for(const m2 of A.moves(m1.N).filter(m=>!m.x&&m1.N.B[m.f].toLowerCase()!=='p')){
  const r=u=>u.slice(2,4)+u.slice(0,2),a=A.uci(m1),c=A.uci(m2),seq=[a,c,r(a),r(c),a,c,r(a),r(c)];try{const{P,H}=go(fen,seq);const x=A.best(P,H),y=A.best(P,[]);if(x.u!==y.u){T('repetition (without history: '+y.u+' '+y.s+')',fen,seq.join(' '));if(++found>=2)break outer;continue outer}}catch{}}}
for(const o of out)console.log([o.label,o.fen,o.moves.join(' '),o.u,o.s].join(' | '));
fs.writeFileSync('ex.jsonl',out.map(x=>JSON.stringify(x)).join('\n')+'\n');
const L=fs.readFileSync('cmp.jsonl','utf8').trim().split('\n').map(JSON.parse).filter(x=>x.d===2).map(x=>{const b=A.best(A.parse(x.fen));return JSON.stringify({...x,d:3,u:b.u,s:b.s})});fs.writeFileSync('cmp3.jsonl',L.join('\n')+'\n');
for(const f of [S,go(S,['e2e4']).P,go(S,['e2e4','e7e5','g1f3']).P,A.parse('r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1'),A.parse('4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 2'),A.parse('8/P6k/8/8/8/8/8/K7 w - - 0 1')]){const P=typeof f==='string'?A.parse(f):f;console.log('eval',A.toFen(P),A.evalW(P.B))}
