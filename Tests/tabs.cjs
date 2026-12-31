// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// 一次保存多个标签页：最多同时两个，不开的、无痕的和非网页的跳过；抖音等其他消息不受影响
const fs=require('node:fs'),vm=require('node:vm'),path=require('node:path'),assert=require('node:assert/strict')
const w=fs.readFileSync(path.join(__dirname,'../Chrome/worker.js'),'utf8'),mark='let savingTabs=false\n',end=w.indexOf(mark)+mark.length,from=w.lastIndexOf('chrome.runtime.onMessage.addListener(',w.indexOf('Array.isArray(m.saveTabs)'));assert(from>0&&end>from)
let on,live=0,peak=0;const said=[],asked=[]
const tabs=Object.fromEntries([...Array(6)].map((_,i)=>[i+1,{id:i+1,url:'https://a.example/'+i}]));tabs[7]={id:7,url:'chrome://settings/'};tabs[8]={id:8,url:'https://a.example/x',incognito:true};tabs[9]={id:9,url:'https://a.example/y',discarded:true}
const c=vm.createContext({Promise,Number,setInterval:()=>1,clearInterval(){},chrome:{runtime:{id:'me',onMessage:{addListener:f=>{on=f}},sendMessage:async m=>{said.push(m)}},tabs:{
 get:async id=>{if(!tabs[id])throw Error('closed');return tabs[id]},
 sendMessage:async(id,m,o)=>{asked.push(id);assert.deepEqual({...m},{savePage:true,quiet:true});assert.equal(o.frameId,0);peak=Math.max(peak,++live);await new Promise(r=>setTimeout(r,5));live--;if(id===4)throw Error('no receiver');return id!==5}}}})
vm.runInContext(w.slice(from,end),c)
const run=(m,s={id:'me'})=>new Promise(ok=>{if(on(m,s,ok)!==true)ok(undefined)})
;(async()=>{
 const first=run({saveTabs:[1,2,3,4,5,6,7,8,9,10,'x']});assert.equal(await run({saveTabs:[1]}),undefined,'一次只进行一批')
 assert.deepEqual({...await first},{saved:4,failed:6});assert.deepEqual(asked.sort(),[1,2,3,4,5,6]);assert.equal(peak,2);assert.deepEqual({...said.at(-1)},{tabsSaved:4,tabsFailed:6})
 await new Promise(r=>setTimeout(r));assert.deepEqual({...await run({saveTabs:[1]})},{saved:1,failed:0})
 for(const [m,s] of[[{saveTabs:[1]},{id:'other'}],[{saveTabs:[1]},{id:'me',tab:{id:1}}],[{saveTabs:1},{id:'me'}]])assert.equal(await run(m,s),undefined)
 console.log('PASS 一次保存多个标签页')
})().catch(e=>{console.error(e);process.exit(1)})
