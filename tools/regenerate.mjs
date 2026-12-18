// Recomputes every .expected file in app/tests/ from its input with the reference model.
//   node tools/regenerate.mjs           write the files that changed
//   node tools/regenerate.mjs --check   only report differences (exit code 1 if any)
import fs from 'fs';import os from 'os';import path from 'path';import {fileURLToPath} from 'url';
import {run} from './ref/tool.mjs';import {runScript} from './ref/app.mjs';
const PKG=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'..'),T=path.join(PKG,'app','tests','chess-tool');
const check=process.argv.includes('--check');let changed=0;
function put(file,content){const old=fs.existsSync(file)?fs.readFileSync(file,'utf8'):null;
 if(old!==content){changed++;console.log((check?'DIFFERENT ':'UPDATED   ')+path.relative(PKG,file));if(!check)fs.writeFileSync(file,content)}}
for(const s of['perft','eval','best','play','errors']){
 const lines=fs.readFileSync(path.join(T,s+'.in'),'utf8').split('\n').filter(l=>l.length);
 put(path.join(T,s+'.expected'),lines.map(run).join('\n')+'\n')}
const SD=path.join(PKG,'app','tests','scripts');
for(const f of fs.readdirSync(SD).filter(x=>x.endsWith('.script')).sort()){
 const n=f.slice(0,-7),d=fs.mkdtempSync(path.join(os.tmpdir(),'lc-')),j=path.join(SD,n+'.json');
 if(fs.existsSync(j))fs.copyFileSync(j,path.join(d,'game.json'));
 put(path.join(SD,n+'.expected'),runScript(fs.readFileSync(path.join(SD,f),'utf8'),d));fs.rmSync(d,{recursive:true})}
console.log(changed?`${changed} file(s) ${check?'differ':'updated'}`:'All expected files match the reference model.');
process.exit(check&&changed?1:0);
