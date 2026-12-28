// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// Page⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠-world reader. No request inspection, replay, player changes or account data.
(()=>{
 if(window.top!==window||location.pathname!=='/watch')return
 let active=false
 const original=window.fetch
 function stop(){
  window.removeEventListener('flux-ump-begin',begin)
  if(window.fetch===monitor)window.fetch=original
  active=false
 }
 function monitor(...args){
  if(!active)return Reflect.apply(original,this,args)
  const promise=Reflect.apply(original,this,args)
  promise.then(async r=>{
   if(!active||!r.ok||r.headers.get('content-type')?.split(';')[0]!=='application/vnd.yt-ump')return
   const u=new URL(r.url)
   if(u.protocol!=='https:'||!/(^|\.)googlevideo\.com$/i.test(u.hostname))return
   const id=new URL(location.href).searchParams.get('v')
   const reader=r.clone().body.getReader()
   const parts=[]
   let size=0
   while(active){
    const {done,value}=await reader.read()
    if(done)break
    if((size+=value.length)>32*1024*1024){reader.cancel().catch(()=>{});return}
    parts.push(value)
   }
   if(!active||document.querySelector('video')?.mediaKeys)return
   const data=new Uint8Array(await new Blob(parts).arrayBuffer())
   readUmp(data,({meta,parts})=>{
    if(!active||meta.video!==id||new URL(location.href).searchParams.get('v')!==id)return
    const payload=new Blob(parts)
    window.postMessage({fluxMedia:1,meta,payload},location.origin)
   })
  }).catch(()=>{})
  return promise
 }
 window.fetch=monitor
 function begin(){active=true}
 window.addEventListener('flux-ump-begin',begin,{once:true})
 window.addEventListener('flux-ump-end',stop)
 window.addEventListener('pagehide',stop)
})()
