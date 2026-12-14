import * as A from './a.mjs';import fs from 'fs';import{run}from'./tool.mjs';
const L=fs.readFileSync('ex.jsonl','utf8').trim().split('\n').map(JSON.parse);let i=0;
for(const x of L)if(x.label.startsWith('repetition')&&x.moves.length===8){const P=A.parse(x.fen),m=A.moves(P).find(z=>A.uci(z)===x.moves[0]);m.N.h=0;x.fen=A.toFen(m.N);x.moves=x.moves.slice(1);
 const r=run(`best\t${x.fen}\t${x.moves.join(' ')}`);const g=run(`play\t${x.fen}\t${x.moves.join(' ')}`).split('\t');const [f]=g;const nh=run(`best\t${f}\t`);const[u,s]=r.split(' ');x.u=u;x.s=+s;x.nohist=nh.split(' ')[0];x.draw=run(`play\t${x.fen}\t${x.moves.join(' ')} ${x.nohist}`).split('\t')[1];console.log(x.fen,x.moves.join(' '),'=>',r,'| state',g[1],'| no history:',nh,'->',x.draw)}
fs.writeFileSync('ex.jsonl',L.map(JSON.stringify).join('\n')+'\n');
