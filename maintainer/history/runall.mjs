import fs from 'fs';import{runScript}from'./app.mjs';
const D='/mnt/user-data/outputs/chess-app/test-data/scripts/';
for(const f of fs.readdirSync(D).filter(x=>x.endsWith('.script')).sort()){const n=f.slice(0,-7),d=fs.mkdtempSync('/tmp/lc-');if(fs.existsSync(D+n+'.json'))fs.copyFileSync(D+n+'.json',d+'/game.json');
 fs.writeFileSync(D+n+'.expected',runScript(fs.readFileSync(D+f,'utf8'),d));console.log(n)}
