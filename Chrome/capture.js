// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// 隔离环境⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠，尽早运行：接收 sniff.js 的消息。消息可能被网页伪造，只当作数据校验后使用。
const fluxLists=new Map()
const fluxCapture={active:false,percent:0,bytes:0,gap:null,status:'',changed:()=>{}}
window.addEventListener('message',ev=>{
 const m=ev.data
 if(ev.source!==window||m?.flux!==1)return
 if(m.list){
  if(!['HLS','DASH'].includes(m.list)||typeof m.url!=='string'||m.url.length>16000||!/^https?:\/\//i.test(m.url)||typeof m.text!=='string'||m.text.length>1048576)return
  fluxLists.delete(m.url)
  fluxLists.set(m.url,{url:m.url,kind:m.list,text:m.text,final:typeof m.final==='string'?m.final:undefined})
  // 信息流里⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠每个视频有总清单、画面、声音三份；留少了总清单会先被挤掉，清晰度就丢了
  let chars=0
  for(const x of fluxLists.values())chars+=x.text.length
  while(fluxLists.size>1&&(fluxLists.size>240||chars>16e6)){
   const [k,x]=fluxLists.entries().next().value
   chars-=x.text.length;fluxLists.delete(k)
  }
  return
 }
 if(!fluxCapture.active||typeof m.capture!=='string')return
 const end=status=>{fluxCapture.active=false;fluxCapture.status=status;fluxCapture.changed()}
 if(m.capture==='state'){
  fluxCapture.percent=Number.isFinite(m.percent)?m.percent:0
  fluxCapture.bytes=Number.isFinite(m.bytes)?m.bytes:0
  fluxCapture.ad=m.ad===true
  fluxCapture.gap=Array.isArray(m.gap)&&m.gap.every(Number.isFinite)?m.gap:null
  fluxCapture.changed()
 }else if(m.capture==='protected')end('视频受版权保护，已停止且未保存')
 else if(m.capture==='limit')end('视频超过 2 GB，已停止')
 else if(m.capture==='moved')end('页面已切换到别的视频，已停止')
 else if(m.capture==='stopped')end('已停止')
 else if(m.capture==='done'){
  if(!whole(m))return end('保存失败，请重试')
  deliver(m.info,m.payload)
 }
})
function whole(m){
 const size=m.info?.tracks?.reduce?.((n,t)=>n+t.size,0)
 return m.payload instanceof Blob&&m.payload.size>0&&size===m.payload.size
}
function deliver(info,payload,from){
 const end=status=>{fluxCapture.active=false;fluxCapture.status=status;fluxCapture.changed()}
 const size=payload.size
  const key=crypto.randomUUID()
  fluxCapture.percent=100;fluxCapture.gap=null
  fluxCapture.sending=true
  end('正在发送到 Download Manager')
  // 短视频可⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠能在 video.js 加载之前就存完，等它就绪再发送
  return objectsReady().then(ready=>{
   if(!ready)return false
   fluxObjects.set(key,payload)
   return chrome.runtime.sendMessage({capExport:true,key,size,info,...from})
  }).catch(()=>false).then(ok=>{
   if(!ok&&typeof fluxObjects!=='undefined')fluxObjects.delete(key)
   fluxCapture.sending=false
   fluxCapture.status=ok?'已发送，请在 Download Manager 确认保存':'发送失败，请重试';fluxCapture.changed()
   return ok
  })
}
async function objectsReady(){
 for(let i=0;i<600;i++){
  if(typeof fluxObjects!=='undefined')return true
  await new Promise(r=>setTimeout(r,100))
 }
 return false
}
// 用户点击⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠「边播边存」：先由后台登记本标签和框架，再刷新，从头保存
async function startCapture(height){
 if(!await chrome.runtime.sendMessage({capArm:true}).catch(()=>false))return false
 try{sessionStorage.setItem('flux-capture',JSON.stringify({t:Date.now(),height}))}catch{return false}
 location.reload()
 return true
}
// 向网页环⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠境询问播放器画质；没有回应时返回空列表
function playerLevels(){
 return new Promise(done=>{
  const end=x=>{removeEventListener('message',hear);clearTimeout(t);done(x)}
  const hear=e=>{if(e.source===window&&e.data?.flux===1&&Array.isArray(e.data.levels))end([...new Set(e.data.levels.filter(h=>Number.isInteger(h)&&h>0&&h<=4320))].sort((a,b)=>b-a).slice(0,9))}
  const t=setTimeout(()=>end([]),500)
  addEventListener('message',hear)
  window.postMessage({fluxLevels:1},'*')
 })
}
// 向网页环⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠境询问 B 站播放器收到的媒体地址；没有回应时返回空列表
function playerTracks(){
 return new Promise(done=>{
  const end=x=>{removeEventListener('message',hear);clearTimeout(t);done(x)}
  const hear=e=>{if(e.source===window&&e.data?.flux===1&&Array.isArray(e.data.tracks))end(e.data.tracks.slice(0,12))}
  const t=setTimeout(()=>end([]),500)
  addEventListener('message',hear)
  window.postMessage({fluxTracks:1},'*')
 })
}
// YouTube：不刷新页面，在角落开几个同源小播放器，各取一段，再按时间合并
let fluxParts=null
async function startParts(id,duration,height,count=3){
 if(fluxParts||fluxCapture.active||!/^[\w-]{11}$/.test(id)||!(duration>0)||!Number.isFinite(duration))return false
 const ask=x=>chrome.runtime.sendMessage(x).catch(()=>false)
 if(!await ask({capArm:true})||!await ask({capStart:true}))return false
 // 小播放器⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠只认 60 秒内的标记，所以每次新开都更新
 const mark=()=>sessionStorage.setItem('flux-parts',JSON.stringify({t:Date.now(),height}))
 try{mark()}catch{return false}
 // 每段至少⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ 15 秒，太短时打开播放器的时间反而更长
 const n=duration<45?1:Math.max(1,Math.min(6,Number.isInteger(count)?count:3,Math.floor(duration/15))),from={title:document.title.slice(0,200),page:location.href},parts=[]
 let made=0,again=0
 const queue=[]
 // 重取排队⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠进行，避免互相抢带宽又被降画质
 const redo=(lo,hi)=>{again++;queue.push([lo,hi]);next()}
 const next=()=>{while(queue.length&&parts.filter(x=>!x.result).length<2)add(...queue.shift())}
 const box=document.createElement('div')
 box.style.cssText='position:fixed;left:8px;bottom:8px;z-index:2147483000;display:flex;flex-wrap:wrap;gap:4px;max-width:calc(100vw - 16px);pointer-events:none'
 // 画质降低⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠后重取的次数有限；用完后接受较低画质，由桥接统一重新编码
 const LIMIT=15
 function add(lo,hi){
  try{mark()}catch{}
  const holder=document.createElement('div'),frame=document.createElement('iframe')
  holder.style.cssText='width:160px;height:110px;overflow:hidden;border-radius:4px;background:#000'
  frame.style.cssText='width:480px;height:330px;border:0;transform:scale(.3334);transform-origin:0 0'
  frame.allow='autoplay';frame.tabIndex=-1;frame.setAttribute('aria-hidden','true')
  frame.name='flux-part:'+(made++)+':'+lo+':'+hi+':'+(again<LIMIT?1:0)
  frame.src=location.origin+'/watch?v='+id+'&t='+Math.max(0,Math.floor(lo)-1)+'s'
  holder.append(frame);box.append(holder)
  parts.push({frame,holder,lo,hi,bytes:0,percent:0,ad:false,moved:Date.now(),result:null})
 }
 for(let i=0;i<n;i++)add(i?Math.floor(duration*i/n):0,i+1<n?Math.floor(duration*(i+1)/n):'end')
 fluxCapture.active=true;fluxCapture.percent=0;fluxCapture.bytes=0;fluxCapture.gap=null;fluxCapture.ad=false
 document.documentElement.append(box);fluxCapture.changed()
 const close=()=>{clearInterval(watch);removeEventListener('message',hear);box.remove();fluxParts=null;try{sessionStorage.removeItem('flux-parts')}catch{}}
 const end=status=>{close();fluxCapture.active=false;fluxCapture.status=status;fluxCapture.changed()}
 // 分段取不⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠成时改用刷新页面、单个播放器的方式
 const retreat=()=>{end('分段取数据失败，改为单段重试');startCapture(height)}
 function hear(ev){
  const m=ev.data,p=m?.flux===1&&ev.origin===location.origin&&parts.find(x=>x.frame.contentWindow===ev.source)
  if(!p||p.result||typeof m.capture!=='string')return
  if(m.capture==='state'){
   if(Number.isFinite(m.bytes)&&m.bytes!==p.bytes||m.ad===true){p.bytes=m.bytes;p.moved=Date.now()}
   p.percent=Number.isFinite(m.percent)?m.percent:0;p.ad=m.ad===true
   const span=x=>(x.hi==='end'?duration:x.hi)-x.lo
   fluxCapture.percent=Math.min(99,Math.floor(parts.reduce((s,x)=>s+(x.result?100:x.percent)*span(x),0)/duration))
   fluxCapture.bytes=parts.reduce((s,x)=>s+x.bytes,0);fluxCapture.ad=parts.every(x=>x.ad||x.result)
   fluxCapture.changed()
   if(fluxCapture.bytes>2*1024**3)end('视频超过 2 GB，已停止')
  }else if(m.capture==='low'){
   if(!(m.upto>p.lo))return
   const lo=p.lo
   p.lo=m.upto;p.moved=Date.now();redo(lo,m.upto)
  }else if(m.capture==='done'){
   const short=Number.isFinite(m.upto)&&m.upto>=p.lo,rest=p.hi
   if(short){
    // 刚开始就⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠降低的段没有可用数据，整段重取
    if(m.upto-p.lo<1||!whole(m)){drop(p);redo(p.lo,rest)}
    else{p.hi=m.upto;p.result=keep(m);redo(m.upto,rest)}
    return
   }
   if(!whole(m))return retreat()
   p.result=keep(m)
   next()
   if(queue.length||!parts.every(x=>x.result))return
   // 某段从头⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠到尾都是较低画质：整段重取
   const top=Math.max(...parts.map(x=>x.result.area))
   const poor=parts.filter(x=>x.result.area<top*0.9)
   if(poor.length&&again<LIMIT){for(const x of poor)drop(x);for(const x of poor)redo(x.lo,x.hi);return}
   parts.sort((a,b)=>a.lo-b.lo)
   merge()
  }else if(m.capture==='protected')end('视频受版权保护，已停止且未保存')
  else if(m.capture==='limit')end('视频超过 2 GB，已停止')
  else retreat()
 }
 const keep=m=>({info:m.info,payload:m.payload,area:Number(m.area)||0})
 function drop(p){p.holder.remove();parts.splice(parts.indexOf(p),1)}
 function merge(){
  const kind=t=>String(t.mime).split(';')[0].trim().toLowerCase(),kinds=parts[0].result.info.tracks.map(kind)
  const tracks=[],blobs=[]
  for(const k of kinds){
   const track={mime:'',size:0,marks:[]}
   for(const {result:{info,payload}} of parts){
    let at=0
    const same=info.tracks.filter(t=>kind(t)===k)
    if(info.tracks.length!==kinds.length||same.length!==1)return retreat()
    for(const t of info.tracks){
     if(t===same[0]){
      track.mime||=t.mime
      for(const x of t.marks)track.marks.push({...x,at:x.at+track.size})
      track.size+=t.size;blobs.push(payload.slice(at,at+t.size))
     }
     at+=t.size
    }
   }
   tracks.push(track)
  }
  // 小播放器⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠保留到发送结束：数据仍由它们所在的页面持有
  clearInterval(watch)
  deliver({ms:Math.max(...parts.map(x=>x.result.info.ms)),tracks},new Blob(blobs),from).finally(close)
 }
 const watch=setInterval(()=>{if(parts.some(x=>!x.result&&Date.now()-x.moved>45000))retreat()},2000)
 addEventListener('message',hear)
 fluxParts={stop:()=>end('已停止')}
 return true
}
// 当前直播⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠间的播放地址，没有就返回空
function playerRoom(){
 return new Promise(done=>{
  const end=x=>{clearTimeout(t);window.removeEventListener('message',hear);done(x)},t=setTimeout(()=>end({rows:[]}),600)
  function hear(e){
   const m=e.source===window&&e.data?.flux===1&&e.data.room
   if(!m||!Array.isArray(m.rows))return
   const seen=new Set(),rows=[]
   for(const x of m.rows.slice(0,8)){
    let u;try{u=new URL(x?.url)}catch{continue}
    if(!/^https?:$/.test(u.protocol)||u.username||u.password||u.href.length>8000||!/(^|\.)(?:douyincdn\.com|douyinliving\.com|douyucdn\d*\.(?:cn|com)|edgesrv\.com)$/.test(u.hostname)||!/\.(?:m3u8|flv|xs)$/i.test(u.pathname)||seen.has(u.pathname))continue
    seen.add(u.pathname);rows.push({name:/^[A-Z ]{0,8}$/.test(x.name)?x.name:'',url:u.href,kind:/\.m3u8$/i.test(u.pathname)?'HLS':'FLV'})
   }
   end({title:typeof m.title==='string'?m.title.trim():'',rows})
  }
  window.addEventListener('message',hear);window.postMessage({fluxRoom:1},location.origin)
 })
}
// 抖音、TikTok：询问这个播放器正在放的是哪条视频、有哪些完整文件
function playerPost(v){
 return new Promise(done=>{
  const end=x=>{removeEventListener('message',hear);clearTimeout(t);done(x)}
  const hear=e=>{if(e.source===window&&e.data?.flux===1&&'post' in e.data)end(e.data.post)}
  const t=setTimeout(()=>end(null),500)
  addEventListener('message',hear)
  v.dispatchEvent(new CustomEvent('flux-post',{bubbles:true,composed:true}))
 })
}
chrome.runtime.onMessage.addListener((m,sender,reply)=>{
 if(sender.id!==chrome.runtime.id||typeof m.clipPost!=='string'||location.pathname!=='/video/'+m.clipPost)return
 ;(async()=>{for(const v of document.querySelectorAll('video')){const x=await playerPost(v);if(x?.id===m.clipPost&&x.files?.length)return x}return null})().then(reply,()=>reply(null))
 return true
})
// 数据还在⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠这个网页里：关闭、刷新或离开前先提醒。分段小播放器自己的跳转不提醒
if(!/^flux-part:/.test(window.name))window.addEventListener('beforeunload',ev=>{if(fluxCapture.active||fluxCapture.sending)ev.preventDefault()})
function stopCapture(){if(fluxParts)return fluxParts.stop();window.postMessage({fluxStop:1},'*')}
chrome.runtime.sendMessage({capStart:true}).then(ok=>{if(ok){fluxCapture.active=true;fluxCapture.changed()}}).catch(()=>{})
