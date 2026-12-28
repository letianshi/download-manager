// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
const fs=require('node:fs'),vm=require('node:vm'),path=require('node:path'),assert=require('node:assert/strict')
const src=fs.readFileSync(path.join(__dirname,'../Chrome/video.js'),'utf8')
const code=src.slice(src.indexOf(' let generation='),src.indexOf(" close.addEventListener('click'"))
const page='https://www.youtube.com/watch?v=aqz-KE-bpKQ'
let finish,rows=[],sent=[]
const video={currentSrc:'blob:https://www.youtube.com/x',videoWidth:1280,videoHeight:720,isConnected:true,querySelectorAll:()=>[]}
const ctx=vm.createContext({allVideos:()=>[],inShadow:()=>false,v:video,p:{},mergeLists:x=>({list:x,locked:false}),ownVideo:x=>x,diagnosis:{},engineFirst:/^$/,trackRows:()=>({rows:[]}),hostOf:x=>x,copyReport:async()=>true,enginePageFor:()=>null,engineOptions:async()=>({}),MediaStream:class{},independentSources:()=>[],playerSources:()=>[],document:{querySelectorAll:()=>[],createElement:()=>({remove(){}})},location:{href:page,hostname:"a.test"},mediaPage:x=>x,
 menu:{replaceChildren(){rows=[]},append(){},hidden:true},openMenu(){ctx.menu.hidden=false},entry:(text,detail,run)=>rows.push({text,run}),note:()=>{},flash:()=>{},
 chrome:{runtime:{sendMessage:async()=>[{url:'https://example.org/demo.m3u8',kind:'HLS'}]}},
 pageOptions:()=>new Promise(resolve=>finish=resolve),mergeSources:x=>x,includedVideo:()=>true,panelOptions:{},fluxChoices:async()=>[{height:720,label:'720p'}],send:x=>sent.push(x)})
vm.runInContext(code,ctx)
;(async()=>{
 const run=ctx.choose()
 await new Promise(r=>setImmediate(r))
 // YouT⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ube 上「边播边存」排第一，不等查询结束
 assert.equal(rows[0].text,'边播边存');assert.equal(rows[1].text,'720p · MP4')
 finish({error:'login'});await run
 assert.equal(rows.at(-1).text,'重新查询画质');assert.equal(rows.filter(x=>x.text==='边播边存').length,1)
 rows[1].run();assert.equal(sent[0].height,720)
 ctx.location.href=page+'x';rows[1].run();assert.equal(sent.length,1)
 const again=ctx.choose();ctx.menu.hidden=true
 finish({levels:[{height:1080,label:'1080p'}]});await again
 assert.deepEqual(rows.map(x=>x.text),['边播边存'])  // 菜单已收起，迟到的画质不再加入
 console.log('PASS browser sources available before page query, stale choices blocked')
})().catch(e=>{console.error(e);process.exitCode=1})
