import * as A from './a.mjs';import fs from 'fs';
const S='rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1';let seed=7;const rnd=n=>(seed=(seed*1103515245+12345)%2147483648,Math.floor(seed/65536)%n);
const mid=[],end=[];for(let g=0;g<14;g++){let P=A.parse(S),H=[];for(let i=0;i<160;i++){const M=A.moves(P);if(A.outcome(P,M,H))break;const n=P.B.filter(x=>x).length;
 if(i%9===4&&n>10&&mid.length<45)mid.push(A.toFen(P));if(n<=10&&i%4===0&&end.length<40)end.push(A.toFen(P));
 H.push(A.key(P));const caps=M.filter(m=>m.x);P=(i>8&&caps.length&&rnd(3)?caps[rnd(caps.length)]:M[rnd(M.length)]).N}}
const L=[];let pd=0,pc=0;const t0=Date.now();
for(const[fs_,d]of[[mid,2],[end,3]])for(const f of fs_){const P=A.parse(f),b=A.best(P,[],d);L.push({fen:f,d,u:b.u,s:b.s,ev:A.evalW(P.B)});
 if(d===3&&Date.now()-t0<60000){const q=A.best(P,[],3,false);pc++;if(q.u!==b.u||q.s!==b.s){pd++;console.log('PRUNE DIFF',f,b,q)}}}
fs.writeFileSync('cmp.jsonl',L.map(x=>JSON.stringify(x)).join('\n')+'\n');console.log('mid',mid.length,'end',end.length,'plain-vs-pruned compared',pc,'different',pd);
