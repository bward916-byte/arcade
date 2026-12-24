// joins src/*.js into the page template and writes index.html
const fs=require('fs'),path=require('path'),dir=path.join(__dirname,'src');
const js=fs.readdirSync(dir).filter(f=>f.endsWith('.js')).sort().map(f=>fs.readFileSync(path.join(dir,f),'utf8')).join('\n');
fs.writeFileSync(path.join(__dirname,'index.html'),fs.readFileSync(path.join(dir,'index.tpl.html'),'utf8').replace('/*__JS__*/',()=>js));
console.log('index.html',fs.statSync(path.join(__dirname,'index.html')).size,'bytes');
