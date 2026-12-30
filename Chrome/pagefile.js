// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// 有的网站⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠（如 Telegram 网页版）由网页自己取得并拼出视频，地址只在这个网页里有效，别的程序打不开。
// 用户点击⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠下载后，由网页环境（sniff.js）分段读取，再经 fluxRead 逐块交给 Download Manager，不整个放进内存。
const pieceSize=1048576,telegram=location.hostname==='web.telegram.org'
const pageFiles=new Set()
function pagePull(url,from,to){
 return new Promise((ok,no)=>{
  const id=crypto.randomUUID()
  const end=(f,x)=>{removeEventListener('message',hear);clearTimeout(t);f(x)}
  const hear=e=>{
   const m=e.data
   if(e.source!==window||m?.flux!==1||m.pulled!==id)return
   if(m.body?.size>0&&m.at===from&&Number.isSafeInteger(m.total)&&m.total>0)end(ok,m)
   else end(no,Error('pull '+m.status))
  }
  const t=setTimeout(()=>end(no,Error('pull timeout')),60000)
  addEventListener('message',hear)
  window.postMessage({fluxPull:id,url,from,to},location.origin)
 })
}
async function pageFile(url){
 const first=await pagePull(url,0,65535),size=first.total,type=String(first.type||'').split(';')[0].toLowerCase()
 if(!/^(?:video|audio)\/|^application\/octet-stream$/.test(type))throw Error('not media')
 const parts=new Map();let closed=false
 async function piece(i){
  const end=Math.min(size,(i+1)*pieceSize),out=[]
  for(let at=i*pieceSize,miss=0;at<end;){
   let m
   try{m=await pagePull(url,at,end-1)}
   catch(e){
    if(closed||++miss>5)throw e
    await new Promise(r=>setTimeout(r,500*2**miss));continue
   }
   if(m.total!==size)throw Error('size changed')
   // 网页每次⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠给的长度不固定：多了截掉，少了接着取
   const b=m.body.size>end-at?m.body.slice(0,end-at):m.body
   out.push(b);at+=b.size;miss=0
  }
  return new Blob(out)
 }
 const file={size,type,async read(pos,n){
  const now=Math.floor(pos/pieceSize),last=Math.ceil(size/pieceSize)
  for(const i of parts.keys())if(i<now)parts.delete(i)
  for(let i=now;i<Math.min(last,now+4);i++)if(!parts.has(i)){const p=piece(i);p.catch(()=>{});parts.set(i,p)}
  const at=pos-now*pieceSize
  return (await parts.get(now)).slice(at,at+n)
 },close(){closed=true;parts.clear();pageFiles.delete(file)}}
 return file
}
// 发布者关⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠闭了保存和转发时，Telegram 会给内容加上这些标记，这里同样不下载
function heldBack(v){
 if(!telegram)return false
 if(v.closest('.no-forwards'))return true
 for(let n=v.parentElement,i=0;n&&i<3;n=n.parentElement,i++)if(n.querySelector(':scope > .protector'))return true
 return false
}
// 正在播放⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的内容只存在于这个网页时返回可读取的文件，否则返回空，照常处理
async function pageVideo(src,detected){
 try{
  if(src.startsWith('blob:')){
   // 边下边播⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的地址读不出来，会直接失败；能读出来的就是完整文件
   const file=await (await fetch(src)).blob()
   return file.size?file:null
  }
  const u=new URL(src)
  if(u.origin!==location.origin||!navigator.serviceWorker?.controller||detected.some(x=>x.url===src&&x.mime))return null
  if(!telegram&&await chrome.runtime.sendMessage({reachable:src}).catch(()=>true))return null
  return await pageFile(src)
 }catch{return null}
}
async function sendPageFile(file,src,title){
 const key=crypto.randomUUID();let name=''
 try{name=JSON.parse(decodeURIComponent(new URL(src).pathname.split('/').pop())).fileName}catch{}
 fluxObjects.set(key,file)
 if(file.read)pageFiles.add(file)
 const ok=await chrome.runtime.sendMessage({pageFile:true,key,size:file.size,type:file.type,name:typeof name==='string'?name:'',title:telegram?'':title}).catch(()=>false)
 if(!ok){fluxObjects.delete(key);file.close?.()}
 return ok
}
addEventListener('beforeunload',e=>{if(pageFiles.size)e.preventDefault()})
// 右键菜单⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠：先问网页能不能自己读出来
chrome.runtime.onMessage.addListener((m,sender,reply)=>{
 if(sender.id!==chrome.runtime.id||sender.tab||typeof m.pageMedia!=='string')return
 ;(async()=>{
  const v=allVideos().find(x=>x.currentSrc===m.pageMedia)
  if(!v)return false
  if(v.mediaKeys||heldBack(v))return telegram
  const file=await pageVideo(m.pageMedia,[])
  return !!file&&(await sendPageFile(file,m.pageMedia,document.title),true)
 })().then(reply,()=>reply(false))
 return true
})
