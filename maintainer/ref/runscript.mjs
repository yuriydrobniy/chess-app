import fs from 'fs';import{runScript}from'./app.mjs';process.stdout.write(runScript(fs.readFileSync(process.argv[2],'utf8'),process.argv[3]));
