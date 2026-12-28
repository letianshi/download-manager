// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
const fs=require('node:fs'),vm=require('node:vm'),path=require('node:path'),assert=require('node:assert/strict')
const js=fs.readFileSync(path.join(__dirname,'../Chrome/worker.js'),'utf8')
const db={}
let listener,submitted
const id='aqz-KE-bpKQ',url='https://www.youtube.com/watch?v='+id
const tab={url,id:34}
const chrome={runtime:{getURL:path=>'chrome-extension://test/'+path,onMessage:{addListener:f=>listener=f}},
 storage:{session:{get:async()=>db,set:async x=>Object.assign(db,x),remove:async key=>delete db[key]}},
 tabs:{reload:async()=>{},get:async()=>tab}}
vm.runInNewContext(js.slice(js.indexOf('function mediaPage(')),{chrome,URL,bridge:async(p,b)=>{submitted={p,b};return 'accepted'}})
const sender={tab,frameId:0,url,documentId:'doc'}
const request=(m,who=sender)=>new Promise(resolve=>listener(m,who,resolve))
;(async()=>{
 assert.equal(await request({umpStart:id}),false)
 assert.equal(await request({umpArm:true,id},{...sender,frameId:1}),false)
 assert.equal(await request({umpArm:true,id},{...sender,tab:{...tab,incognito:true}}),false)
 assert.equal(await request({umpArm:true,id}),true)
 assert.equal(await request({umpStart:id},{...sender,tab:{...tab,id:50}}),false)
 assert.equal(await request({umpStart:id}),true)
 assert.equal(await request({umpStart:id}),false)
 const ready={umpExport:true,id,key:'blob',height:720,split:100,size:160,ms:5000}
 assert.equal(await request(ready,{...sender,documentId:'unrelated'}),false)
 assert.equal(await request({...ready,split:180}),false)
 assert.equal(await request(ready),true)
 assert.equal(submitted.p.name,'video-'+id+'-720p.mp4')
 assert.deepEqual(JSON.parse(JSON.stringify(submitted.p.ump)),{split:100,ms:5000,height:720})
 assert.equal(submitted.b.tab,34)
 assert.equal(await request(ready),false)
 console.log('PASS one-shot activation, document, tab, incognito, split and export guards')
})().catch(e=>{console.error(e);process.exitCode=1})
