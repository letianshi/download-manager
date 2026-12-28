// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// 伪装成图⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠片的 HLS 清单：扩展应识别为 HLS 并以流任务提交；普通图片、带参数的缩略图请求不识别
const fs=require('node:fs'),vm=require('node:vm'),path=require('node:path'),assert=require('node:assert/strict')
const any=new Proxy(function(){},{get:(t,k)=>k==='then'?undefined:any,apply:()=>any})
const wrap=o=>new Proxy(o,{get:(t,k)=>k in t?t[k]:any})
const heads=[],hops=[],msgs=[],session={},posted=[]
const port={onMessage:{addListener(f){port.reply=f}},onDisconnect:{addListener(){}},disconnect(){},postMessage(m){posted.push(m);setImmediate(()=>port.reply({status:'accepted'}))}}
const area=o=>({get:async k=>typeof k==='string'?{[k]:o[k]}:{...o},set:async v=>Object.assign(o,v),remove:async k=>{delete o[k]}})
const chrome=wrap({webRequest:wrap({onHeadersReceived:{addListener:f=>heads.push(f)},onBeforeRedirect:{addListener:f=>hops.push(f)}}),
 storage:wrap({session:area(session),local:area({profile:'7c1d9e2a-3b4f-4a6c-8d0e-1f2a3b4c5d6e'})}),
 action:{setBadgeText:async()=>{}},
 runtime:wrap({id:'x',getURL:p=>'chrome-extension://x/'+p,onMessage:{addListener:f=>msgs.push(f)},connectNative:()=>port})})
vm.runInContext(fs.readFileSync(path.join(__dirname,'../Chrome/worker.js'),'utf8'),vm.createContext({chrome,URL,URLSearchParams,console,setTimeout,clearTimeout,setInterval,clearInterval,crypto,TextEncoder,TextDecoder,AbortController,AbortSignal,navigator:{},fetch:async()=>{throw Error('no net')}}))
const hit=(url,type,mime,id='1')=>{for(const f of heads)f({tabId:3,frameId:0,url,type,statusCode:200,method:'GET',requestId:id,responseHeaders:[{name:'content-type',value:mime}]})}
;(async()=>{
 const u='https://rou.video/api/hls/cmxyeydzy0004mup826jisadc'
 // 实际网站⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠：固定地址先 302 到另一域名的 index.png；LIVE=1 时用网站真实的跳转和类型
 const hop=(url,redirectUrl,id)=>{for(const f of hops)f({tabId:3,frameId:0,url,redirectUrl,type:'xmlhttprequest',statusCode:302,method:'GET',requestId:id})}
 let to='https://cdn.example.org/hls/a/a-720/index.png?v=6&exp=1&auth=x',mime='image/png'
 if(process.env.LIVE){
  const r=await fetch(u,{redirect:'manual'});assert.equal(r.status,302);to=new URL(r.headers.get('location'),u).href
  const g=await fetch(to,{method:'GET'});mime=g.headers.get('content-type');console.log('真实跳转',new URL(to).host+new URL(to).pathname,g.status,mime)
 }
 hop(u,to,'9');hit(to,'xmlhttprequest',mime,'9')
 hop(u+'?kind=thumbs','https://cdn.example.org/hls/a/thumbs/thumbnail.png','10')
 hit(u+'?kind=thumbs','xmlhttprequest','image/png')
 hit('https://v2.example.org/hls/a/a-720/C-000.png','xmlhttprequest','image/png')
 hit('https://example.org/hls/cover','image','image/png')
 await new Promise(r=>setTimeout(r,50))
 assert.equal((session.v3||[]).map(x=>x.kind+' '+x.url).join(),'HLS '+u)
 const page='https://rou.video/v/cmxyeydzy0004mup826jisadc',sender={tab:{id:3,url:page,incognito:false},frameId:0,url:page}
 const ok=await new Promise(res=>{for(const f of msgs)if(f({video:true,url:u,kind:'HLS'},sender,res)===true)return;res()})
 assert.equal(ok,true);const p=posted.at(-1)
 assert.equal(p.url,u);assert.equal(p.stream,true);assert.equal(p.session,false);assert.equal(p.name,'cmxyeydzy0004mup826jisadc.mp4')
 fs.writeFileSync(process.env.OUT||'/dev/null',JSON.stringify(p))
 console.log('PASS image-disguised playlist detected and sent as stream');process.exit(0)
})().catch(e=>{console.error(e);process.exit(1)})
