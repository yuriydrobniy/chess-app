// Reference model of the app behaviour, driven by test scripts.
import * as A from './a.mjs';import{san}from'./tool.mjs';import fs from 'fs';import os from 'os';import path from 'path';
const S='rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1';
const DV=JSON.parse(fs.readFileSync(new URL('../../app/design-values.json',import.meta.url),'utf8'));
const TX=JSON.parse(fs.readFileSync(new URL('../../app/texts.json',import.meta.url),'utf8')).status;
const fill=(t,k,v)=>t.replace('{'+k+'}',v);
const nm=s=>'abcdefgh'[s&7]+((s>>3)+1),sq=n=>n.charCodeAt(0)-97+8*(n[1]-1);
function replay(moves){let P=A.parse(S),H=[],sans=[];for(const u of moves){if(A.outcome(P,A.moves(P),H))return null;const m=A.moves(P).find(x=>A.uci(x)===u);if(!m)return null;sans.push(san(P,m));H.push(A.key(P));P=m.N}return{P,H,sans,o:A.outcome(P,A.moves(P),H)}}
export class App{
 constructor(dir){this.dir=dir;this.file=path.join(dir,'game.json');this.launch()}
 read(){try{const g=JSON.parse(fs.readFileSync(this.file,'utf8'));
   if(g.version!==1||!['computer','two-players'].includes(g.mode)||!['white','black'].includes(g.humanSide)||typeof g.flipped!=='boolean'||!Array.isArray(g.moves)||!g.moves.every(x=>typeof x==='string'))return null;
   if(!replay(g.moves))return null;return g}catch{return null}}
 launch(){this.card=null;this.sel=null;this.pend=null;this.press=null;const g=this.read();
  if(g){this.mode=g.mode;this.human=g.mode==='computer'?g.humanSide:'white';this.flipped=g.flipped;this.moves=g.moves;this.hasGame=true}
  else{this.mode='computer';this.human='white';this.flipped=false;this.moves=[];this.hasGame=false;this.openCard()}}
 save(){fs.writeFileSync(this.file,JSON.stringify({version:1,mode:this.mode,humanSide:this.human,flipped:this.flipped,moves:this.moves}))}
 get g(){return replay(this.moves)}
 side(){return this.moves.length%2?'black':'white'}
 compTurn(){return this.hasGame&&this.mode==='computer'&&!this.g.o&&this.side()!==this.human}
 selectable(s){if(this.card||s==null||!this.hasGame||this.g.o||this.compTurn())return false;const p=this.g.P.B[s];return !!p&&((p===p.toUpperCase())===(this.side()==='white'))}
 legal(){if(this.sel==null)return[];return[...new Set(A.moves(this.g.P).filter(m=>m.f===this.sel).map(m=>m.t))]}
 canUndo(){if(this.card)return false;if(this.mode==='two-players')return this.moves.length>0;const h=this.human==='white'?0:1;return this.moves.length>h}
 openCard(){this.card={t:'new',opp:'computer',side:'white'};this.sel=null}
 tryMove(f,t){const ms=A.moves(this.g.P).filter(m=>m.f===f&&m.t===t);if(!ms.length)return;if(ms[0].p){this.card={t:'promo'};this.pend=[f,t];return}this.moves=[...this.moves,A.uci(ms[0])];this.sel=null;this.save()}
 cancelPromo(){this.card=null;this.pend=null;this.sel=null}
 // geometry
 center(n){const s=sq(n),f=s&7,r=s>>3,x=this.flipped?7-f:f,y=this.flipped?r:7-r;return[40+80*x+40,40+80*y+40]}
 at([x,y]){if(x<40||y<40||x>=680||y>=680)return null;let f=Math.floor((x-40)/80),r=7-Math.floor((y-40)/80);if(this.flipped){f=7-f;r=7-r}return r*8+f}
 // controls: buttons, card options and promotion pieces, from design-values.json
 controlAt([x,y]){const D=DV,inR=(r,ox=0,oy=0)=>x>=ox+r.x&&x<ox+r.x+r.width&&y>=oy+r.y&&y<oy+r.y+r.height,c=this.card;
  if(c&&c.t==='new'){const k=D.newGameCard,o=[['computer','computerOption'],['two-players','twoPlayersOption'],['white','whiteOption'],['black','blackOption'],['cancel','cancelButton'],['start','startButton']];
   for(const[n,v]of o)if(inR(k[v],k.x,k.y))return n;return null}
  if(c&&c.t==='promo'){const k=D.promotionCard;for(let i=0;i<4;i++){const r={x:k.firstOption.x+i*(k.optionSize+k.optionGap),y:k.firstOption.y,width:k.optionSize,height:k.optionSize};if(inR(r,k.x,k.y))return k.order[i]}return null}
  const m=D.main;for(const[n,v]of[['undo','undoButton'],['flip','flipButton'],['new-game','newGameButton']])if(inR(m[v]))return n;return null}
 inPromo([x,y]){const k=DV.promotionCard;return x>=k.x&&x<k.x+k.width&&y>=k.y&&y<k.y+k.height}
 down(p){const ctl=this.controlAt(p);if(ctl){this.press={ctl};return}
  if(this.card){this.press={card:true,outside:this.card.t==='promo'&&!this.inPromo(p)};return}
  const s=this.at(p);this.press={p,s,was:this.sel===s&&s!=null,piece:this.selectable(s),drag:false};if(this.press.piece)this.sel=s}
 move(p){const q=this.press;if(q&&q.piece&&Math.hypot(p[0]-q.p[0],p[1]-q.p[1])>=4)q.drag=true}
 up(p){const q=this.press;this.press=null;if(!q)return;
  if(q.ctl){if(this.controlAt(p)===q.ctl)this.button(q.ctl);return}
  if(q.card){if(this.card&&this.card.t==='promo'&&q.outside&&!this.inPromo(p))this.cancelPromo();return}
  if(this.card)return;const s=this.at(p);
  if(q.drag){if(s!=null&&this.legal().includes(s))this.tryMove(this.sel,s);else this.sel=null;return}
  if(q.piece){if(q.was)this.sel=null;return}
  if(s!==q.s)return;
  if(this.sel!=null&&s!=null&&this.legal().includes(s))this.tryMove(this.sel,s);else this.sel=null}
 button(b){const c=this.card;
  if(['undo','flip','new-game'].includes(b)&&c)return;
  if(b==='undo'){if(!this.canUndo())return;let n=2;if(this.mode==='two-players'||this.compTurn())n=1;else if(this.g.o&&(this.moves.length%2===1)===(this.human==='white'))n=1;this.moves=this.moves.slice(0,-n);this.sel=null;this.save()}
  else if(b==='flip'){this.flipped=!this.flipped;this.save()}
  else if(b==='new-game')this.openCard();
  else if(c&&c.t==='new'){if(b==='computer'||b==='two-players')c.opp=b;else if((b==='white'||b==='black')&&c.opp==='computer')c.side=b;
   else if(b==='cancel'&&this.hasGame)this.card=null;
   else if(b==='start'){this.mode=c.opp;this.human=c.opp==='computer'?c.side:'white';this.flipped=this.mode==='computer'&&this.human==='black';this.moves=[];this.hasGame=true;this.card=null;this.sel=null;this.save()}}
  else if(c&&c.t==='promo'&&['queen','rook','bishop','knight'].includes(b)){const[f,t]=this.pend;this.card=null;this.pend=null;this.moves=[...this.moves,nm(f)+nm(t)+{queen:'q',rook:'r',bishop:'b',knight:'n'}[b]];this.sel=null;this.save()}}
 key(k){const c=this.card;if(k==='cmd-n')this.button('new-game');else if(k==='cmd-z')this.button('undo');else if(k==='cmd-f')this.button('flip');
  else if(k==='return'){if(c&&c.t==='new')this.button('start')}
  else if(k==='escape'){if(c&&c.t==='new')this.button('cancel');else if(c)this.cancelPromo();else this.sel=null}else throw Error('key '+k)}
 wait(){if(this.compTurn()){const g=this.g;this.moves=[...this.moves,A.best(g.P,g.H).u];this.save()}}
 state(){const g=this.g,o=g.o,P=g.P,last=this.moves.at(-1);let st;
  if(o==='checkmate')st=fill(TX.checkmate,'winner',TX.sides[this.side()==='white'?'black':'white']);else if(o)st=TX[{stalemate:'stalemate',insufficient:'insufficient',repetition:'repetition','fifty-move':'fiftyMove'}[o]];
  else if(this.compTurn())st=TX.computerThinking;else st=fill(A.inCheck(P)?TX.toMoveCheck:TX.toMove,'side',TX.sides[this.side()]);
  let saved='none';if(fs.existsSync(this.file)){const r=this.read();if(!r)saved='damaged';else saved=[r.mode,r.humanSide,r.flipped,...r.moves].join(' ')}
  const c=this.card;const on=x=>x?'on':'off';
  return[`status: ${st}`,`board: ${A.toFen(P).split(' ')[0]}`,`bottom: ${this.flipped?'black':'white'}`,`selected: ${this.sel==null?'-':nm(this.sel)}`,`legal: ${this.legal().map(nm).sort().join(' ')||'-'}`,
   `last-move: ${last?last.slice(0,2)+' '+last.slice(2,4):'-'}`,`check: ${A.inCheck(P)?nm(P.B.indexOf(P.w?'K':'k')):'-'}`,`moves: ${g.sans.join(' ')||'-'}`,
   `card: ${!c?'none':c.t==='promo'?'promotion':`new-game opponent=${c.opp} side=${c.side} cancel=${on(this.hasGame)}`}`,
   `buttons: undo=${on(this.canUndo())} flip=${on(!c)} new-game=${on(!c)}`,`saved: ${saved}`]}
}
const ARGS={click:'q','drag':'qq','drag-short':'q','click-point':'nn','pointer-down':'nn','pointer-move':'nn','pointer-up':'nn',button:'b',key:'k','wait-computer':'',restart:'',state:''};
const BUTTONS=['undo','flip','new-game','computer','two-players','white','black','cancel','start','queen','rook','bishop','knight'],KEYS=['cmd-n','cmd-z','cmd-f','return','escape'];
export function runScript(text,dir){const a=new App(dir),out=[];text.split('\n').forEach((raw,i)=>{const l=raw.trim();if(!l||l.startsWith('#'))return;const[c,...x]=l.split(/[ \t]+/);
 const t=ARGS[c],bad=()=>{throw Error('error at line '+(i+1))};if(t===undefined||x.length!==t.length)bad();
 [...t].forEach((k,j)=>{const v=x[j];if(k==='q'&&!/^[a-h][1-8]$/.test(v)||k==='n'&&!/^\d+$/.test(v)||k==='b'&&!BUTTONS.includes(v)||k==='k'&&!KEYS.includes(v))bad()});
 if(c==='click'){const p=a.center(x[0]);a.down(p);a.up(p)}
 else if(c==='drag'){const p=a.center(x[0]),q=a.center(x[1]);a.down(p);for(let k=1;k<=10;k++)a.move([p[0]+(q[0]-p[0])*k/10,p[1]+(q[1]-p[1])*k/10]);a.up(q)}
 else if(c==='drag-short'){const p=a.center(x[0]),q=[p[0]+3,p[1]];a.down(p);a.move(q);a.up(q)}
 else if(c==='click-point'){const p=[+x[0],+x[1]];a.down(p);a.up(p)}
 else if(c==='pointer-down')a.down([+x[0],+x[1]]);else if(c==='pointer-move')a.move([+x[0],+x[1]]);else if(c==='pointer-up')a.up([+x[0],+x[1]])
 else if(c==='button')a.button(x[0]);else if(c==='key')a.key(x[0]);else if(c==='wait-computer')a.wait();else if(c==='restart')a.launch();
 else if(c==='state')out.push(`state at line ${i+1}`,...a.state(),'');else throw Error('line '+(i+1))});return out.map(l=>l+'\n').join('')}
if(process.argv[1].endsWith('app.mjs')){const d=fs.mkdtempSync(path.join(os.tmpdir(),'lc-'));if(process.argv[3])fs.copyFileSync(process.argv[3],d+'/game.json');process.stdout.write(runScript(fs.readFileSync(process.argv[2],'utf8'),d))}
