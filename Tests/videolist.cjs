// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// 视频列表：点下载链接不会离开网页，列表要留着；真的换了网页才清空；直接打开的视频留着
const assert=require('node:assert/strict'),vm=require('node:vm'),fs=require('node:fs'),path=require('node:path')
const any=()=>new Proxy({},{get:(o,k)=>o[k]??={addListener(f){this.fire=f}}}),db={},badge=[]
const chrome={runtime:any(),commands:any(),contextMenus:any(),downloads:any(),tabs:any(),webNavigation:any(),webRequest:any(),
 storage:{local:{get:async()=>({}),set:async()=>{}},session:{get:async k=>structuredClone(db),set:async x=>Object.assign(db,x),remove:async k=>delete db[k]}},action:{setBadgeText:async x=>badge.push(x.text)}}
const ctx=vm.createContext({chrome,URL,AbortController,console,crypto,setTimeout:()=>{}})
vm.runInContext(fs.readFileSync(path.join(__dirname,'../Chrome/worker.js'),'utf8'),ctx)
const settle=()=>vm.runInContext('chain',ctx),list=()=>Array.from(db.v5||[],x=>x.url)
const seen=(url,type='media')=>chrome.webRequest.onHeadersReceived.fire({tabId:5,frameId:0,url,statusCode:200,type,method:'GET',responseHeaders:[{name:'Content-Type',value:'video/mp4'},{name:'Content-Length',value:'9000000'}]})
;(async()=>{
 const A='https://a.test/one.mp4',B='https://a.test/two.mp4'
 seen(A);await settle();assert.deepEqual(list(),[A])
 chrome.webNavigation.onBeforeNavigate.fire?.({tabId:5,frameId:0,url:'https://a.test/file.zip'});await settle();assert.deepEqual(list(),[A],'点下载链接后列表被清空')
 chrome.webNavigation.onCommitted.fire({tabId:5,frameId:3,url:'https://ad.test/'});await settle();assert.deepEqual(list(),[A],'网页里的小框不算换网页')
 seen(B,'main_frame');await settle();chrome.webNavigation.onCommitted.fire({tabId:5,frameId:0,url:B});await settle();assert.deepEqual(list(),[B],'直接打开的视频');assert.equal(badge.at(-1),'1')
 chrome.webNavigation.onCommitted.fire({tabId:5,frameId:0,url:'https://a.test/next'});await settle();assert.deepEqual(list(),[]);assert.equal(badge.at(-1),'')
 console.log('PASS 视频列表只在换网页时清空')
})().catch(e=>{console.error(e);process.exitCode=1})
