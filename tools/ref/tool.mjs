// Reference chess-tool, implementation A
import * as A from './a.mjs';import readline from 'readline';
export function san(P,m){const p=P.B[m.f],k=p.toLowerCase(),n=x=>'abcdefgh'[x&7]+((x>>3)+1);let s;
 if(k==='k'&&Math.abs(m.t-m.f)===2)s=(m.t&7)===6?'O-O':'O-O-O';else{const cap=P.B[m.t]!==''||(k==='p'&&(m.t&7)!==(m.f&7));
 if(k==='p')s=(cap?n(m.f)[0]+'x':'')+n(m.t)+(m.p?'='+m.p.toUpperCase():'');else{const o=A.moves(P).filter(x=>x.t===m.t&&x.f!==m.f&&P.B[x.f]===p);let d='';if(o.length){if(!o.some(x=>(x.f&7)===(m.f&7)))d=n(m.f)[0];else if(!o.some(x=>(x.f>>3)===(m.f>>3)))d=n(m.f)[1];else d=n(m.f)}s=p.toUpperCase()+d+(cap?'x':'')+n(m.t)}}
 if(A.inCheck(m.N))s+=A.moves(m.N).length?'+':'#';return s}
export function run(line){try{const[c,fen,x='']=line.split('\t');if(!['perft','eval','best','play'].includes(c))return'error';if(!/^([1-8kqrbnpKQRBNP]+\/){7}[1-8kqrbnpKQRBNP]+ [wb] (-|K?Q?k?q?) (-|[a-h][36]) \d+ \d+$/.test(fen))return'error';
 let P=A.parse(fen);if(P.B.filter(z=>z==='K').length!==1||P.B.filter(z=>z==='k').length!==1)return'error';
 const f=fen.split(' ');if(+f[5]<1)return'error';if(f[3]!=='-'&&f[3][1]!==(P.w?'6':'3'))return'error';
 for(let i=0;i<64;i++)if((i<8||i>55)&&P.B[i].toLowerCase()==='p')return'error';
 P.c=[...P.c].filter(z=>({K:P.B[4]==='K'&&P.B[7]==='R',Q:P.B[4]==='K'&&P.B[0]==='R',k:P.B[60]==='k'&&P.B[63]==='r',q:P.B[60]==='k'&&P.B[56]==='r'})[z]).join('');
 if(c==='perft')return''+A.perft(P,+x);if(c==='eval')return''+A.evalW(P.B);const H=[],S=[];
 for(const u of x?x.split(' '):[]){if(A.outcome(P,A.moves(P),H))return'error';const m=A.moves(P).find(z=>A.uci(z)===u);if(!m)return'error';S.push(san(P,m));H.push(A.key(P));P=m.N}
 const o=A.outcome(P,A.moves(P),H);if(c==='play')return[A.toFen(P),o||'none',S.join(' ')].join('\t');if(o)return'error';const b=A.best(P,H);return b.u+' '+b.s}catch{return'error'}}
if(process.argv[1].endsWith('tool.mjs')){for await(const l of readline.createInterface({input:process.stdin}))console.log(run(l))}
