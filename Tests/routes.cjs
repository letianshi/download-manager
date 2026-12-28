// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
const assert=require('node:assert/strict'),vm=require('node:vm'),fs=require('node:fs'),path=require('node:path')
const event=()=>({addListener(f){this.fire=f}})
const db={},calls=[],sent=[],url='https://assets.test/thing'
let d={filename:'/test.abc',url:'https://start.test/item',finalUrl:url,danger:'safe',state:'in_progress'}
const chrome={
 runtime:{onMessage:event(),onInstalled:event(),connectNative(){return {onDisconnect:event(),onMessage:event(),postMessage(obj){sent.push(obj);this.onMessage.fire({status:'complete'})},disconnect(){}}}},
 commands:{onCommand:event()},contextMenus:{onClicked:event()},
 downloads:{onCreated:event(),onChanged:event(),search:async()=>[d],pause:async()=>calls.push('pause'),resume:async()=>calls.push('resume'),cancel:async()=>calls.push('cancel')},
 storage:{local:{get:async()=>({}),set:async()=>{}},session:{get:async()=>db,set:async x=>Object.assign(db,x),remove:async k=>delete db[k]}},
 tabs:{onRemoved:event()},webNavigation:{onBeforeNavigate:event()},webRequest:{onHeadersReceived:event(),onBeforeRedirect:event()},action:{setBadgeText:async()=>{}}
}
const ctx=vm.createContext({chrome,URL,AbortController,console,crypto,setTimeout:()=>{}})
vm.runInContext(fs.readFileSync(path.join(__dirname,'../Chrome/worker.js'),'utf8'),ctx)
function response(method='GET'){
 const r={requestId:'route',tabId:9,method,type:'main_frame',statusCode:200,responseHeaders:[]}
 chrome.webRequest.onBeforeRedirect.fire({...r,url:'https://middle.test/path'})
 chrome.webRequest.onHeadersReceived.fire({...r,url})
}
;(async()=>{
 const emit=(url,mime)=>chrome.webRequest.onHeadersReceived.fire({tabId:17,frameId:0,url,statusCode:200,type:'media',method:'GET',responseHeaders:[{name:'Content-Type',value:mime}]})
 const master='https://media.test/master.m3u8'
 emit(master,'application/vnd.apple.mpegurl')
 for(let i=0;i<60;i++)emit('https://media.test/'+i+'.mp4','video/mp4')
 await vm.runInContext('chain',ctx)
 assert.equal(db.v17.length,40)
 assert.equal(ctx.videoChoices(db.v17,'blob:https://media.test/id')[0].url,master)
 const active='https://media.test/58.mp4'
 assert.deepEqual(Array.from(ctx.videoChoices(db.v17,active).slice(0,2),x=>x.url),[active,master])
 console.log('PASS playlist survives 60 media requests, active source first')
 response()
 chrome.commands.onCommand.fire('force')
 await ctx.take(1)
 assert.equal(sent[0].force,true)
 assert.equal(sent[0].session,true)
 assert(sent[0].hosts.includes('middle.test'))
 assert(sent[0].hosts.includes('start.test'))
 assert.equal(sent[0].url,url)
 response()
 await ctx.take(2)
 assert.equal(sent[1].force,false)
 response()
 chrome.commands.onCommand.fire('bypass')
 await ctx.take(3)
 response('POST')
 await ctx.take(4)
 await ctx.take(3)
 await ctx.take(4)
 db.nextFlux={mode:'force',until:Date.now()-1}
 await ctx.take(5)
 assert.equal(sent.length,3)
 assert.equal(sent[2].force,false)
 assert.equal(calls.join(','),'pause,cancel,pause,cancel,pause,cancel')
 console.log('PASS redirects, force once, bypass, POST, expiry')
})().catch(e=>{console.error(e);process.exitCode=1})
