import * as A from './a.mjs';import fs from 'fs';import{run}from'./tool.mjs';
const O='/mnt/user-data/outputs/chess-app/test-data/';fs.mkdirSync(O,{recursive:true});
const S='rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1',K='r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1';
const W=(n,L)=>{fs.writeFileSync(O+n+'.in',L.join('\n')+'\n');fs.writeFileSync(O+n+'.expected',L.map(run).join('\n')+'\n');console.log(n,L.length)};
const J=f=>fs.readFileSync(f,'utf8').trim().split('\n').map(JSON.parse);
const pos=[[S,1],[S,2],[S,3],[S,4],[K,1],[K,2],[K,3],['8/2p5/3p4/KP5r/1R3p1k/8/4P1P1/8 w - - 0 1',5],['r3k2r/Pppp1ppp/1b3nbN/nP6/BBP1P3/q4N2/Pp1P2PP/R2Q1RK1 w kq - 0 1',3],['rnbq1k1r/pp1Pbppp/2p5/8/2B5/8/PPP1NnPP/RNBQK2R w KQ - 1 8',3],['r4rk1/1pp1qppp/p1np1n2/2b1p1B1/2B1P1b1/P1NP1N2/1PP1QPPP/R4RK1 w - - 0 10',3],['8/8/8/K2pP2r/8/8/8/7k w - d6 0 2',3],['4k3/8/8/8/8/8/8/R3K2R w KQ - 0 1',4],['r3k2r/8/8/8/8/8/8/4K3 b kq - 0 1',4],['8/Pk6/8/8/8/8/6Kp/8 w - - 0 1',4]];
W('perft',pos.map(([f,d])=>`perft\t${f}\t${d}`));
const c=J('cmp.jsonl'),mid=c.filter(x=>x.d===2),end=c.filter(x=>x.d===3);
W('eval',[S,K,...mid.map(x=>x.fen),...end.slice(0,20).map(x=>x.fen)].map(f=>`eval\t${f}`));
const s=J('s.jsonl'),ex=J('ex.jsonl').filter(x=>x.label!=='kiwi');
W('best',[...ex.map(x=>`best\t${x.fen}\t${x.moves.join(' ')}`),...s.map(x=>`best\t${x.fen}\t`),...end.map(x=>`best\t${x.fen}\t`)]);
const R=['g1f3 g8f6 f3g1 f6g8','g1f3 g8f6 f3g1 f6g8 g1f3 g8f6 f3g1 f6g8','f2f3 e7e5 g2g4 d8h4','e2e4 a7a6 e4e5 d7d5 e5d6','e2e4 e7e5 g1f3 b8c6 f1c4 g8f6 e1g1','d2d4 d7d5 b1c3 b8c6 c1f4 c8f5 d1d2 d8d7 e1c1 e8c8','a2a4 b7b5 a4b5 a7a6 b5a6 c8b7 a6b7 h7h6 b7a8n','e2e4 a7a6 e4e5 d7d5 h2h3 a6a5','e2e4','e2e4 e7e5 f1c4 b8c6 d1h5 g8f6 h5f7',''].map(m=>[S,m]);
R.push(['4k3/8/8/8/8/8/8/R4K1R w - - 0 1',''],['8/6k1/8/8/8/8/K7/R6R w - - 0 1','a1d1'],['7k/8/8/R7/8/8/1K6/R7 w - - 0 1','a1a3'],['7k/8/8/R7/8/8/1K6/R7 w - - 0 1','a5a3'],['1k6/8/8/8/Q6Q/8/8/K6Q w - - 0 1','h4e1'],['8/8/8/1k6/4Q2Q/8/7K/7Q w - - 0 1','h4e1'],['4k3/8/8/1N6/1b6/2N5/8/4K3 w - - 0 1','b5d4'],['4k3/P7/8/8/8/8/8/4K3 w - - 0 1','a7a8q'],['4k3/P7/8/8/8/8/8/4K3 w - - 0 1','a7a8b'],
['7k/5Q2/8/6K1/8/8/8/8 w - - 0 1','g5g6'],['7k/8/8/8/8/8/1p6/K1B5 w - - 0 1','a1b2'],['6bk/8/8/8/8/8/1p6/K1B5 w - - 0 1','a1b2'],['5b1k/8/8/8/8/8/1p6/K1B5 w - - 0 1','a1b2'],['6nk/8/8/8/8/8/1p6/K1N5 w - - 0 1','a1b2'],['7k/8/8/8/8/8/R7/K7 w - - 99 80','a2a3'],['7k/8/8/8/8/P7/R7/K7 w - - 99 80','a3a4'],['6k1/5ppp/8/8/8/8/5PPP/3R2K1 w - - 99 80','d1d8'],
['r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1','a1a8'],['r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1','e1e2 e8c8'],['r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1','h1h2 e8g8'],
['8/8/8/K2pP2r/8/8/8/7k w - d6 0 2',''],['rnbqkbnr/1ppppppp/p7/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1','']);
let seed=99;const rnd=n=>(seed=(seed*1103515245+12345)%2147483648,Math.floor(seed/65536)%n);
for(let g=0;g<30;g++){let P=A.parse(S),H=[],u=[];const N=20+rnd(140);while(u.length<N){const M=A.moves(P);if(A.outcome(P,M,H))break;const c=M.filter(m=>m.x),m=c.length&&rnd(3)===0?c[rnd(c.length)]:M[rnd(M.length)];u.push(A.uci(m));H.push(A.key(P));P=m.N}R.push([S,u.join(' ')])}
W('play',R.map(([f,m])=>`play\t${f}\t${m}`));
W('errors',[`play\t${S}\te2e5`,`play\t${S}\te2e4 e2e4`,'hello',`play\tnot a position\te2e4`,`best\t${S}\tf2f3 e7e5 g2g4 d8h4`,`play\t${S}\tf2f3 e7e5 g2g4 d8h4 a2a3`,`play\t${S}\tg1f3 g8f6 f3g1 f6g8 g1f3 g8f6 f3g1 f6g8 e2e4`,`play\t8/P6k/8/8/8/8/8/K7 w - - 0 1\ta7a8`,`eval\t8/8/8/8/8/8/8/8 w - - 0 1`,`best\t7k/8/8/8/8/8/8/K7 w - - 0 1\t`,`eval\t${S}`]);

let bad=0,seen=0;for(const n of['perft','eval','best','play'])for(const l of fs.readFileSync(O+n+'.in','utf8').trim().split('\n')){const P=A.parse(l.split('\t')[1]);seen++;if(A.inCheck(P,!P.w)){bad++;console.log('IMPOSSIBLE',l)}}console.log('positions',seen,'impossible',bad);
// games for the pictures
fs.mkdirSync(O+'pictures',{recursive:true});const G=(n,mode,side,fl,m)=>{if(run(`play\t${S}\t${m}`)==='error')throw Error(n);fs.writeFileSync(O+'pictures/'+n+'.json',JSON.stringify({version:1,mode,humanSide:side,flipped:fl,moves:m?m.split(' '):[]},null,2)+'\n');console.log(n,run(`play\t${S}\t${m}`).split('\t').slice(0,2).join(' '))};
const I='e2e4 e7e5 g1f3 b8c6 f1c4 g8f6';
G('start','computer','white',false,'');G('opening','computer','white',false,I);G('thinking','computer','white',false,I+' d2d3');G('black','computer','black',true,'b1c3 d7d5 d2d4');G('promotion','two-players','white',false,'a2a4 b7b5 a4b5 a7a6 b5a6 c8b7 a6b7 h7h6');G('check','two-players','white',false,'e2e4 e7e5 d1h5 b8c6 h5f7');G('checkmate','two-players','white',false,'f2f3 e7e5 g2g4 d8h4');
seed=5;for(let t=0;;t++){let P=A.parse(S),H=[],u=[],o=null;while(!(o=A.outcome(P,A.moves(P),H))&&u.length<200){const M=A.moves(P),c=M.filter(m=>m.x&&!m.p),m=c.length?c[rnd(c.length)]:M[rnd(M.length)];u.push(A.uci(m));H.push(A.key(P));P=m.N}if(o==='insufficient'){G('long-draw','two-players','white',false,u.join(' '));console.log(u.length,'half-moves');break}if(t>3000){console.log('none');break}}
