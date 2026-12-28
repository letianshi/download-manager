// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// Porn⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠hub：phncdn 流保留浏览器取得的地址并附来源；视频页地址交给引擎；页面脚本列出各档画质
const fs=require('node:fs'),vm=require('node:vm'),path=require('node:path'),assert=require('node:assert/strict')
const code=fs.readFileSync(path.join(__dirname,'../Chrome/worker.js'),'utf8')
const listeners=[],posted=[],session={},local={profile:'7c1d9e2a-3b4f-4a6c-8d0e-1f2a3b4c5d6e'}
const event=()=>({addListener(f){listeners.push(f)}})
const any=new Proxy(function(){},{get:(t,k)=>k==='then'?undefined:any,apply:()=>any})
const port={onMessage:{addListener(f){port.reply=f}},onDisconnect:{addListener(){}},disconnect(){},postMessage(m){posted.push(m);setImmediate(()=>port.reply({status:'accepted'}))}}
const wrap=o=>new Proxy(o,{get:(t,k)=>k in t?t[k]:any})
const chrome=wrap({
 runtime:wrap({onMessage:event(),onInstalled:event(),onStartup:event(),getURL:p=>'chrome-extension://x/'+p,getManifest:()=>({version:'t'}),sendNativeMessage:async()=>({}),connectNative:()=>port}),
 storage:wrap({session:wrap({get:async k=>({[k]:session[k]}),set:async o=>Object.assign(session,o),remove:async()=>{}}),local:wrap({get:async k=>({[k]:local[k]}),set:async o=>Object.assign(local,o)})}),
 tabs:wrap({get:async id=>({id,url:'https://cn.pornhub.com/view_video.php?viewkey=demo1234567',incognito:false})})
})
const ctx=vm.createContext({chrome,console,URL,TextEncoder,setTimeout,clearTimeout,setImmediate,AbortController,AbortSignal,crypto,fetch:async()=>{throw Error('no network')}})
vm.runInContext(code,ctx)
const page='https://cn.pornhub.com/view_video.php?viewkey=demo1234567'
const sender={tab:{id:7,url:page,incognito:false},frameId:0,url:page}
function send(msg,s=sender){
 return new Promise(resolve=>{for(const f of listeners){if(f(msg,s,resolve)===true)return}resolve(undefined)})
}
;(async()=>{
 const hls='https://hv-h.phncdn.com/hls/c6251/videos/202605/19/49397695/720P_4000K_49397695.mp4/index-v1-a1.m3u8?h=x&e=1&f=1'
 session.v7=[{frameId:0,url:hls,kind:'HLS'}]
 assert.equal(await send({video:true,url:hls,kind:'HLS'}),true)
 let p=posted.at(-1)
 assert.equal(p.url,hls,'保留浏览器取得的流地址');assert.equal(p.referer,'https://www.pornhub.com/')
 assert.equal(p.quality,undefined);assert.equal(p.stream,true);assert.equal(p.session,false)
 assert.equal(p.name,'video-demo1234567-720p.mp4')
 // 页面脚本⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠列出的各档地址
 const q=vm.createContext({URL});vm.runInContext(fs.readFileSync(path.join(__dirname,'../Chrome/quality.js'),'utf8'),q)
 const def=(h,host='ev-h.phncdn.com')=>({format:'hls',quality:String(h),videoUrl:'https://'+host+'/hls/'+h+'P_1K_1.mp4/master.m3u8?hash=a}"b'})
 const text='var flashvars_12 = '+JSON.stringify({t:'}{"',mediaDefinitions:[def(240),def(1080),def(720,'evil.example'),{format:'mp4',quality:[],videoUrl:'https://cn.pornhub.com/video/get_media'}]})+';\nvar x={};'
 const doc={querySelectorAll:sel=>sel.startsWith('script:not')?[{textContent:text}]:[]}
 assert.equal(q.playerSources(doc,page).map(x=>x.label).join(),'1080p,240p')
 assert.equal(q.independentSources(doc,page).length,2)
 assert.equal(q.playerSources(doc,'https://example.org/').length,0)
 // 视频页地⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠址本身被当成视频交来（曾变成 view_video.php.mp4 会话文件任务）
 assert.equal(await send({video:true,url:page,kind:'视频'}),true)
 p=posted.at(-1);assert.equal(p.url,'https://www.pornhub.com/view_video.php?viewkey=demo1234567');assert.equal(p.stream,true);assert.equal(p.session,false);assert.equal(p.quality,undefined)
 // 其他网站⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的 HLS 不受影响
 const other={tab:{id:8,url:'https://example.org/watch',incognito:false},frameId:0,url:'https://example.org/watch'}
 session.v8=[{frameId:0,url:'https://cdn.example.org/a/720P_4000K_1.mp4/index.m3u8',kind:'HLS'}]
 assert.equal(await send({video:true,url:'https://cdn.example.org/a/720P_4000K_1.mp4/index.m3u8',kind:'HLS'},other),true)
 p=posted.at(-1);assert.equal(p.url,'https://cdn.example.org/a/720P_4000K_1.mp4/index.m3u8');assert.equal(p.quality,undefined)
 // 非 Po⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠rnhub 页面上的 phncdn 地址不改写
 session.v8=[{frameId:0,url:hls,kind:'HLS'}]
 assert.equal(await send({video:true,url:hls,kind:'HLS'},other),true)
 assert.equal(posted.at(-1).url,hls);assert.equal(posted.at(-1).referer,'https://example.org/')
 console.log('PASS phncdn streams keep browser URL with referer, player qualities listed, page URLs routed to engine')
})().catch(e=>{console.error(e);process.exitCode=1})
