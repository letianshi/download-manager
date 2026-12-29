// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// 记住的清晰度：点面板直接下载不超过它的最高一档；点箭头、没有合适的或菜单已收起时不自动开始
const fs=require('node:fs'),vm=require('node:vm'),path=require('node:path'),assert=require('node:assert/strict')
const src=fs.readFileSync(path.join(__dirname,'../Chrome/video.js'),'utf8')
const cut=(a,b)=>{const i=src.indexOf(a),j=src.indexOf(b,i);assert(i>=0&&j>i,a);return src.slice(i,j)}
const node=()=>({className:'',style:{},append(){},addEventListener(){},setAttribute(){},replaceChildren(){},insertBefore(){},querySelector(){return null}})
const ctx=vm.createContext({menu:Object.assign(node(),{hidden:false}),document:{createElement:node},say:x=>x,accessible(){},status:node()})
vm.runInContext(cut('let pickHeight=0','const validCount')+'\n'+cut(' let picks=[]',' function openMenu(){')+cut(' function pickNow(all){',' async function choose(more){')+'\nglobalThis.set=(n,l)=>{pickHeight=validPick(n);picks=[];menu.hidden=false;for(const [t,f] of l)entry(t,"",f)};globalThis.go=pickNow',ctx)
let got
const rows=['1080p · MP4','2160p · MP4','720p · 1280×720','边播边存','480p'].map(t=>[t,()=>{got=t}])
const run=(n,all,l=rows)=>{got=undefined;ctx.set(n,l);const r=ctx.go(all);assert.equal(r,got!==undefined);return got}
assert.equal(run(0),undefined);assert.equal(run(1080),'1080p · MP4');assert.equal(run(1440),'1080p · MP4');assert.equal(run(16384),'2160p · MP4');assert.equal(run(720),'720p · 1280×720')
assert.equal(run(1080,'all'),undefined);assert.equal(run(480,undefined,rows.slice(0,4)),undefined);assert.equal(run(999),undefined);assert.equal(run('1080'),undefined)
ctx.set(1080,rows);ctx.menu.hidden=true;got=undefined;assert.equal(ctx.go(),false);assert.equal(got,undefined)
console.log('PASS preferred quality starts the best allowed row, never without one')
