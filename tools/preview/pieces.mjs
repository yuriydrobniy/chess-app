// Redraws the 12 piece images. Needs the npm package sharp (npm install sharp).
import sharp from 'sharp';import fs from 'fs';import path from 'path';import {fileURLToPath} from 'url';
const O=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'../../app/assets/pieces')+'/';fs.mkdirSync(O,{recursive:true});
const base='<rect x="22" y="80" width="56" height="11" rx="4"/>',low='<path d="M35 64H65L71 80H29Z"/>';
const S={P:'<path d="M43 46H57C57 60 67 68 69 80H31C33 68 43 60 43 46Z"/><rect x="35" y="44" width="30" height="7" rx="3.5"/><circle cx="50" cy="31" r="14"/>'+base,
R:'<path d="M34 42H66L70 80H30Z"/><path d="M26 18H38V26H45V18H55V26H62V18H74V36L67 44H33L26 36Z"/>'+base,
B:'<path d="M42 58H58C59 68 68 72 70 80H30C32 72 41 68 42 58Z"/><path d="M50 18C66 32 69 46 60 56H40C31 46 34 32 50 18Z"/><rect x="34" y="54" width="32" height="7" rx="3.5"/><circle cx="50" cy="14" r="5.5"/><path class="d" d="M52 41L60 31"/>'+base,
Q:low+'<path d="M22 28L36 46L38 20L50 43L62 20L64 46L78 28L68 64H32Z"/><circle cx="22" cy="26" r="5"/><circle cx="38" cy="18" r="5"/><circle cx="62" cy="18" r="5"/><circle cx="78" cy="26" r="5"/><path class="d" d="M35 64H65"/>'+base,
K:low+'<path d="M46 7H54V14H61V22H54V34H46V22H39V14H46Z"/><path d="M50 40C44 27 24 29 25 43C26 52 33 56 34 64H66C67 56 74 52 75 43C76 29 56 27 50 40Z"/><path class="d" d="M50 41V56"/>'+base,
N:'<path d="M32 80C32 66 47 60 48 49C42 54 36 53 31 57C25 60 19 54 22 48L36 29L35 15L47 22C66 23 76 46 71 80Z"/><circle class="e" cx="42" cy="33" r="3"/><path class="d" d="M56 31C64 39 66 52 64 66"/>'+base};
for(const c of'wb')for(const k in S){const[f,s]=c==='w'?['#FFFFFF','#222222']:['#1B1B1B','#1B1B1B'],d=c==='w'?'#222222':'#E8E3D8';
 const svg=`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" width="240" height="240"><style>.d{fill:none;stroke:${d};stroke-width:3}.e{fill:${d};stroke:none}</style><g fill="${f}" stroke="${s}" stroke-width="3" stroke-linejoin="round" stroke-linecap="round">${S[k]}</g></svg>`;
 await sharp(Buffer.from(svg),{density:72}).resize(240,240).png().toFile(O+c+k+'.png')}
