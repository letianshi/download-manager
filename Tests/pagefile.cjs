// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// 只在网页里存在的视频（Telegram 网页版等）：分段读取、长短不一的回复、出错重试、禁止保存、只读本站
const fs=require('node:fs'),vm=require('node:vm'),path=require('node:path'),assert=require('node:assert/strict'),crypto=require('node:crypto')
const read=f=>fs.readFileSync(path.join(__dirname,'../Chrome',f),'utf8')
const body=crypto.randomBytes(3*1048576+12345)
function page(hostname,answer){
 const on=[],asked=[],sent=[],origin='https://'+hostname
 let self;const w={addEventListener:(t,f)=>{if(t==='message')on.push(f)},removeEventListener:(t,f)=>{const i=on.indexOf(f);if(i>=0)on.splice(i,1)},postMessage:data=>queueMicrotask(()=>{for(const f of [...on])f({source:self,data})}),
  fetch:async(url,o)=>{const m=/^bytes=(\d+)-(\d+)$/.exec(o?.headers?.Range);asked.push([url,m&&+m[1],m&&+m[2]]);return answer(+m[1],+m[2],asked.length)}}
 const c=vm.createContext(Object.assign(w,{window:w,URL,Blob,Response,Headers,TextDecoder,TextEncoder,crypto:globalThis.crypto,queueMicrotask,clearTimeout,setTimeout:(f,n)=>setTimeout(f,n>=60000?n:Math.min(n,5)),setInterval(){},sessionStorage:{getItem:()=>null,removeItem(){}},
  navigator:{serviceWorker:{controller:{}}},location:{hostname,origin,pathname:'/',href:origin+'/'},document:{baseURI:origin+'/',title:'t',addEventListener(){},getElementById:()=>null},
  chrome:{runtime:{id:'x',onMessage:{addListener(){}},sendMessage:async m=>{sent.push(m);return m.reachable?w.reach:true}}},fluxObjects:new Map()}))
 self=vm.runInContext('window',c);vm.runInContext(read('sniff.js'),c);vm.runInContext(read('pagefile.js'),c)
 return {run:x=>vm.runInContext(x,c),asked,sent,w,on}
}
const part=(s,t,total=body.length,type='video/mp4')=>new Response(body.subarray(s,t+1),{status:206,headers:{'content-range':`bytes ${s}-${t}/${total}`,'content-type':type}})
const last=body.length-1
async function all(p,url){
 p.w.url=url;const file=await p.run('pageVideo(url,[])');assert(file,'应能读取');assert.equal(file.size,body.length)
 const out=[];for(let at=0;at<file.size;at+=262144)out.push(Buffer.from(await (await file.read(at,262144)).arrayBuffer()))
 assert(Buffer.concat(out).equals(body),'内容应逐字节一致');return file
}
process.on('exit',c=>{if(!c&&!finished){console.error('没有跑完');process.exitCode=1}})
let finished=false
;(async()=>{
 const T='https://web.telegram.org'
 // 每次最多 512 KB，且每隔几次报错
 let p=page('web.telegram.org',(s,t,n)=>n%5===0?new Response('',{status:500}):part(s,Math.min(t,s+524287,last)))
 await all(p,T+'/a/progressive/document1');assert(!p.sent.length)
 // 不管要多少都给一整块，会多出来
 p=page('web.telegram.org',s=>part(s,Math.min(s+1048575,last)));const f=await all(p,T+'/k/stream/x')
 // 中途换了文件或一直出错时要失败，不能拼出坏文件
 p=page('web.telegram.org',(s,t)=>part(s,Math.min(t,last),s?body.length+1:body.length));p.w.url=T+'/a/progressive/2';let file=await p.run('pageVideo(url,[])')
 await assert.rejects(file.read(1048576,262144))
 p=page('web.telegram.org',(s,t)=>s?new Response('',{status:500}):part(s,Math.min(t,last)));p.w.url=T+'/a/progressive/3';file=await p.run('pageVideo(url,[])');await assert.rejects(file.read(1048576,262144))
 // 返回网页、返回的位置不对，都不算视频
 for(const a of[()=>new Response('<html>',{status:200,headers:{'content-type':'text/html'}}),(s,t)=>part(s,t,body.length,'text/html'),(s,t)=>part(s+1,t+1)]){p=page('web.telegram.org',a);p.w.url=T+'/a/progressive/4';assert.equal(await p.run('pageVideo(url,[])'),null)}
 // 其他网站：服务器上有这个文件就照常下载；没有才从网页读。别的网站的地址从不读取
 p=page('video.example',(s,t)=>part(s,Math.min(t,last)));p.w.url='https://video.example/v/1';p.w.reach=true;assert.equal(await p.run('pageVideo(url,[])'),null);assert.equal(p.asked.length,0)
 p.w.reach=false;await all(p,'https://video.example/v/1');const before=p.asked.length
 p.w.url='https://other.example/v/1';assert.equal(await p.run('pageVideo(url,[])'),null)
 await assert.rejects(p.run("pagePull('https://other.example/v/1',0,9)"));assert.equal(p.asked.length,before)
 p.w.reach=false;p.w.navigator.serviceWorker.controller=null;p.w.url='https://video.example/v/1';assert.equal(await p.run('pageVideo(url,[])'),null)
 // 发布者禁止保存
 const node=(mark,up)=>({parentElement:up||null,querySelector:s=>mark&&s===':scope > .protector'?{}:null}),video=(parent,closed)=>({parentElement:parent,closest:s=>closed&&s==='.no-forwards'?{}:null})
 p=page('web.telegram.org');for(const [v,want] of[[video(node(false,node(true))),true],[video(node(false),true),true],[video(node(false,node(false))),false]]){p.w.v=v;assert.equal(p.run('heldBack(v)'),want)}
 p=page('video.example');p.w.v=video(node(true),true);assert.equal(p.run('heldBack(v)'),false)
 // 离开网页时停掉的文件不再提醒；文件名取自 K 版地址
 p=page('web.telegram.org');p.w.file={size:9,type:'video/mp4',read(){}};p.w.src=T+'/k/stream/'+encodeURIComponent('{"fileName":"假期.mp4"}')
 assert.equal(await p.run('sendPageFile(file,src,"t")'),true);assert.equal(p.sent[0].name,'假期.mp4');assert.equal(p.sent[0].title,'');assert.equal(p.run('pageFiles.size'),1)
 // 保存的网页超过一段时，交出第一段后还要继续传，不能当成没有接手
 assert(read('worker.js').includes("['accepted','handled'].includes(await bridge({url:origin+'/#flux-file-'"))
 finished=true;console.log('PASS 网页里的视频');process.exit()
})().catch(e=>{console.error(e);process.exit(1)})
