// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
const revision='6c7473fb00aff6741f8c'
const host='local.flux.bridge'
chrome.runtime.onInstalled.addListener(()=>{
 chrome.runtime.sendNativeMessage(host,{ping:true,installed:chrome.runtime.getManifest().version}).catch(()=>{})
 chrome.contextMenus.removeAll(()=>{
  chrome.contextMenus.create({id:'flux',title:chrome.i18n?.getMessage('menuLink')||'用 Download Manager 下载',contexts:['link','video','audio','image'],targetUrlPatterns:['https://*/*','http://*/*']})
  chrome.contextMenus.create({id:'single',title:chrome.i18n?.getMessage('menuSingle')||'Download Manager 单次请求下载（一次性链接）',contexts:['link'],targetUrlPatterns:['https://*/*','http://*/*']})
  chrome.contextMenus.create({id:'selected',title:chrome.i18n?.getMessage('menuSelected')||'用 Download Manager 下载所选链接',contexts:['selection']})
  chrome.contextMenus.create({id:'all',title:chrome.i18n?.getMessage('menuAll')||'用 Download Manager 下载全部链接',contexts:['page']})
  chrome.contextMenus.create({id:'page',title:chrome.i18n?.getMessage('menuPage')||'用 Download Manager 保存这个网页',contexts:['page']})
  chrome.contextMenus.create({id:'pdf',title:chrome.i18n?.getMessage('menuPdf')||'用 Download Manager 把这个网页存成 PDF',contexts:['page']})
  chrome.contextMenus.create({id:'text',title:chrome.i18n?.getMessage('menuText')||'用 Download Manager 把正文存成文字',contexts:['page']})
  chrome.contextMenus.create({id:'media',title:chrome.i18n?.getMessage('menuMedia')||'用 Download Manager 下载本页的图片和视频',contexts:['page','image']})
 })
})
function handoff(tab,url){
 if(/^https?:\/\//i.test(url)) return chrome.tabs.update(tab,{url:'fluxlocal://add?url='+encodeURIComponent(url)})
}

function signedLink(u){
 return [...u.searchParams.keys()].some(k=>/^(token|sig|signature|x-amz-signature|x-goog-signature|once|ticket|download_token|access_token)$/i.test(k))
}
chrome.contextMenus.onClicked.addListener((info,tab)=>{
 if(['all','selected','media'].includes(info.menuItemId)){
  if(tab.incognito)return
  return chrome.tabs.sendMessage(tab.id,{collectLinks:info.menuItemId},{frameId:0}).then(list=>sendBatch(tab.id,list,info.menuItemId==='media'?originOf(tab.url):'')).catch(()=>{})
 }
 if(['page','pdf','text'].includes(info.menuItemId)){if(!tab.incognito)chrome.tabs.sendMessage(tab.id,{savePage:true,pdf:info.menuItemId==='pdf',text:info.menuItemId==='text'},{frameId:0}).catch(()=>{});return}
 if(info.menuItemId!=='single'){
  if(info.mediaType==='video'&&!info.linkUrl&&!tab.incognito)return chrome.tabs.sendMessage(tab.id,{pageMedia:info.srcUrl},{frameId:info.frameId||0}).catch(()=>false).then(ok=>ok||handoff(tab.id,info.srcUrl))
  return handoff(tab.id,info.linkUrl||info.srcUrl)
 }
 if(tab.incognito||!info.linkUrl)return
 const u=new URL(info.linkUrl)
 if(!/^https?:$/.test(u.protocol)||u.username||u.password)return
 let name=u.pathname.split('/').pop()||'download.bin'
 try{name=decodeURIComponent(name)}catch{}
 if(!eligible(name.includes('.')?name:name+'.bin'))return
 bridge({url:u.href,name:name.includes('.')?name:name+'.bin',single:true,direct:true,force:true,size:-1}).catch(()=>{})
})
// 选中多个⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠链接或整页链接交给 Download Manager 的批量下载确认
function batchLinks(urls){
 const seen=new Set()
 for(const u of Array.isArray(urls)?urls:[]){if(typeof u==='string'&&/^(https?|ftp):\/\//i.test(u)&&u.length<4096)seen.add(u.split('#')[0])}
 return [...seen].slice(0,500)
}
async function sendBatch(tabId,urls,from){
 const list=batchLinks(urls)
 if(!list.length)return false
 await chrome.tabs.update(tabId,{url:'fluxlocal://batch?urls='+encodeURIComponent(list.join('\n'))+(from?'&from='+encodeURIComponent(from):'')})
 return true
}
chrome.runtime.onMessage.addListener((msg,sender,reply)=>{
 if(!msg.batch||!sender.tab||sender.tab.incognito)return
 sendBatch(sender.tab.id,msg.urls).then(reply,()=>reply(false))
 return true
})
function eligible(name){
 return name && !name.startsWith('.') && !/[:/\\\x00-\x1f]/.test(name) && /\.[^ .]+$/.test(name) &&
  !/\.(dmg|pkg|app|exe|msi|crx|command|sh|bat|scr|ps1|jar)$/i.test(name)
}
const blockSize=256*1024
// beat：等待按序分段时向桥接发送保活帧的间隔；idle：单个分段请求多久收不到字节就中止重试
const pulse={beat:15000,idle:30000}
function base64(bytes){
 let s=''
 for(let i=0;i<bytes.length;i+=16384)s+=String.fromCharCode(...bytes.subarray(i,i+16384))
 return btoa(s)
}
// 防盗链：部分视频服务器没有来源网站就返回 403。只在被拒后，为本扩展自己发往该主机的请求附上来源网站
// （只有协⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠议和域名，与浏览器播放时跨站发送的内容一致）。任务结束即撤销，不影响网页自己的请求
const lent=new Map()
let lending
// 从哪个网页点的下载。链接过期时，应用可以打开它让用户重新点一次。只记网址，不带 # 后面的部分
function cleanPage(raw){
 try{const u=new URL(raw);u.hash='';return /^https?:$/.test(u.protocol)&&!u.username&&!u.password&&u.href.length<=2000?u.href:''}catch{return ''}
}
async function pageFrom(referrer){
 // 网站常常只给出域名；当前标签页是同一个网站时，用它的完整网址
 try{const [tab]=await chrome.tabs.query({active:true,lastFocusedWindow:true});if(tab&&!tab.incognito&&originOf(tab.url)===originOf(referrer))return cleanPage(tab.url)}catch{}
 return cleanPage(referrer)
}
function originOf(raw){
 try{const u=new URL(raw);return /^https?:$/.test(u.protocol)&&u.origin.length<300?u.origin+'/':undefined}catch{}
}
function lendReferer(host,referer,signal){
 const net=chrome.declarativeNetRequest
 lending=(lending??net.getSessionRules().then(rules=>net.updateSessionRules({removeRuleIds:rules.map(r=>r.id)}))).catch(()=>{}).then(async()=>{
  if(signal?.aborted)return
  const old=lent.get(host),id=old?.id??Math.max(0,...[...lent.values()].map(x=>x.id))+1
  await net.updateSessionRules({removeRuleIds:[id],addRules:[{id,action:{type:'modifyHeaders',requestHeaders:[{header:'referer',operation:'set',value:referer}]},condition:{requestDomains:[host],initiatorDomains:[new URL(chrome.runtime.getURL('')).hostname],resourceTypes:['xmlhttprequest','other']}}]})
  lent.set(host,{id,users:(old?.users||0)+1})
  const back=()=>{lending=lending.catch(()=>{}).then(async()=>{
   const now=lent.get(host)
   if(!now||--now.users>0)return
   lent.delete(host);await net.updateSessionRules({removeRuleIds:[now.id]})
  })}
  signal?.aborted?back():signal?.addEventListener('abort',back,{once:true})
 })
 return lending
}
async function* receiveFile(payload,signal,blob,resume){
 let pos=resume?.offset||0
 if(blob){
  while(pos<blob.size){
   // 网页取得⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠慢时先报平安，免得桥接以为扩展已经断开
   const asked=chrome.tabs.sendMessage(blob.tab,{fluxRead:blob.key,pos},{frameId:blob.frame||0});asked.catch(()=>{})
   let part
   for(;;){
    let timer
    part=await Promise.race([asked,new Promise(r=>{timer=setTimeout(()=>r(0),pulse.beat)})]).finally(()=>clearTimeout(timer))
    if(part!==0)break
    if(blob.close)yield {alive:true}
   }
   if(!part?.data||part.n!==Math.min(blockSize,blob.size-pos))throw Error('blob unavailable')
   yield {pos,data:part.data};pos+=part.n
  }
 }else{
  let endpoint=payload.url
  const get=(headers,sig)=>fetch(endpoint,{credentials:payload.anon?'omit':'include',redirect:'follow',referrerPolicy:'no-referrer',cache:'no-store',signal:sig,headers})
  let referred
  const request=async(headers,sig=signal)=>{
   let r=await get(headers,sig)
   if(r.status===403&&payload.page&&!payload.single&&typeof lendReferer==='function'&&!(payload.page.startsWith('https:')&&!r.url.startsWith('https:'))){
    referred??=Promise.all([...new Set([endpoint,r.url].map(x=>new URL(x).hostname))].map(h=>lendReferer(h,payload.page,signal))).then(()=>true,()=>false)
    await r.body?.cancel()
    if(await referred)r=await get(headers,sig)
   }
   const html=/text\/html|application\/xhtml/i.test(r.headers.get('content-type')||'')
   if(!r.ok||html||(endpoint.startsWith('https:')&&!r.url.startsWith('https:'))){
    const auth=!payload.anon&&([401,403].includes(r.status)||((html||r.status===404)&&!!headers.Range&&headers.Range!=='bytes=0-0'&&headers.Range!=='bytes=0-1'&&![429,500,502,503,504].includes(r.status)))
    const retry=[408,429,500,502,503,504].includes(r.status)
    const after=r.headers.get('retry-after')
    const wait=after?(Number.isFinite(+after)?1000*Number(after):Date.parse(after)-Date.now()):0
    await r.body?.cancel()
    throw Object.assign(Error('invalid response'),{auth,retry,status:r.status,wait})
   }
   return r
  }
  const validator=res=>{
   const etag=res.headers.get('etag')
   // 有的服务器返回不带引号的标识，不能用于 If-Range，但每段都返回同一标识时仍可判断版本
   if(etag&&/^[\w.:\/+=-]{8,200}$/.test(etag))return '"flux-raw:'+etag+'"'
   if(etag)return /^"[^"\r\n]*"$/.test(etag)?etag:null
   const lm=res.headers.get('last-modified'),dt=res.headers.get('date')
   if(!lm||new Date(lm).toUTCString()!==lm||!((dt?Date.parse(dt):Date.now())-Date.parse(lm)>=60000))return null
   return lm
  }
  let r,tag,size,pinned=resume?null:undefined
  if(resume){
   tag=resume.tag;size=resume.size
   if(pos<0||pos>size||!Number.isSafeInteger(pos))throw Error('bad offset')
  }else{
   let whole=false
   r=await request(payload.single?{}:{Range:'bytes=0-0'}).catch(e=>{if(e.status!==416)throw e;whole=true;return request({})})
   if(!whole&&!payload.single&&r.status===200&&r.headers.get('content-length')==='0'){
    await r.body?.cancel()
    r=await request({Range:'bytes=0-1'})
   }
   if(r.url)endpoint=r.url
   tag=validator(r)
   size=Number(/^bytes 0-[01]\/(\d+)$/.exec(r.headers.get('content-range')||'')?.[1])
   if(r.status===206)await r.body?.cancel()
  }
  if(resume||(!payload.single&&r.status===206&&tag&&size>=4194304&&!r.headers.get('content-encoding'))){
   if(!resume)yield {meta:{tag,size,endpoint}}
   if(payload.size>0&&payload.size!==size)throw Error('size changed')
   const limit=typeof chrome==='undefined'?4:((await chrome.storage.local.get('sessionSingle')).sessionSingle?1:4)
   const ceiling=size>=536870912?8388608:size>=134217728?4194304:1048576
   // Scale the next range to the measured throughput. Keep the write order stable.
   let span=Math.min(ceiling,2097152),parallel=limit,successes=0,most=limit,active=0,refused=0,lively=false
   function throttle(){
    parallel=Math.max(1,Math.floor(parallel/2));successes=0
    span=Math.max(1048576,span/2)
   }
   const byDate=!tag.startsWith('"'),raw=tag.startsWith('"flux-raw:')
   async function piece(a,b=Math.min(size,a+span)-1){
    let denied=0
    for(let attempt=0;attempt<5;attempt++){
     // 每次请求⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠单独可中止：连续 pulse.idle 毫秒收不到字节就视为网络停滞，按可重试错误处理
     const ctl=new AbortController(),stop=()=>ctl.abort()
     signal?.addEventListener('abort',stop)
     let stalled=false,timer
     const arm=()=>{clearTimeout(timer);timer=setTimeout(()=>{stalled=true;ctl.abort()},pulse.idle)}
     try{
      arm()
      const part=await request({Range:'bytes='+a+'-'+b,...(raw?{}:{[byDate?'If-Unmodified-Since':'If-Range']:tag})},ctl.signal)
      if(pinned===null)pinned=part.url
      if(part.url!==(pinned??endpoint)||part.status!==206||validator(part)!==tag||part.headers.get('content-range')!=='bytes '+a+'-'+b+'/'+size||part.headers.get('content-encoding')){
       await part.body?.cancel()
       throw Error('range changed')
      }
      lively=true
      const bytes=new Uint8Array(b-a+1),reader=part.body.getReader()
      let got=0
      for(;;){
       const {done,value}=await reader.read()
       if(done)break
       if(got+value.length>bytes.length)throw Error('long read')
       bytes.set(value,got);got+=value.length;arm()
      }
      if(got!==bytes.length)throw new TypeError('short read')
      return bytes
     }
     catch(e){
      const err=stalled&&!signal?.aborted?new TypeError('stalled'):e
      // 别的段都正常，只有这一段被拒：网站可能限制了连接数。少开一条，等一会儿再试；只剩自己还一直被拒，才算登录失效
      if(err.status===403&&!signal?.aborted&&!stopped&&denied<3&&(lively||active>1)){
       most=Math.max(1,Math.min(most,active-refused-1));parallel=Math.min(parallel,most);refused++
       await new Promise(resolve=>setTimeout(resolve,1000*2**denied)).finally(()=>{refused--})
       if(stopped||signal?.aborted||!lively)throw err
       if(active-refused<2)denied++
       attempt--;continue
      }
      if(signal?.aborted||attempt===4||(!err.retry&&!(err instanceof TypeError)))throw err
      if(stalled||err.status===429||err.status===503)throttle()
      await new Promise(resolve=>setTimeout(resolve,Math.max(1000*2**attempt,err.wait||0)))
      if(stopped||signal?.aborted)throw err
     }
     finally{clearTimeout(timer);signal?.removeEventListener('abort',stop)}
    }
   }
   // 滑动窗口：任意一段完成就补发下一段，最多 4 个请求在途；
   // 已完成但⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠还没按顺序写出的数据最多 8 段，大文件最多 4 段，按顺序交付
   let stopped=false
   if(resume&&byDate&&pos>0){
    const from=Math.max(0,pos-65536)
    const boundary=await piece(from,pos-1)
    yield {boundary:base64(boundary)}
   }
   const inflight=[]
   let next=pos,peak=0
   const fill=()=>{
    while(!stopped&&active<parallel&&inflight.length<(ceiling>1048576?4:8)&&next<size){
     active++;peak=Math.max(peak,active)
     const start=next,since=Date.now()
     const tail=ceiling>1048576?Math.max(1048576,Math.ceil((size-start)/parallel/1048576)*1048576):span
     next=Math.min(size,start+Math.min(span,tail))
     const p=piece(start,next-1).then(bytes=>{
      const elapsed=Date.now()-since
      if(elapsed>3500)span=Math.max(1048576,span/2)
      else if(elapsed<850&&bytes.length>=span)span=Math.min(ceiling,2*span)
      if(++successes>=8&&parallel<most){parallel++;successes=0}
      return bytes
     },e=>{stopped=true;throw e}).finally(()=>{active--;fill()})
     p.catch(()=>{})
     inflight.push(p)
    }
   }
   try{
    fill()
    while(inflight.length){
     // 按序的下一段还没完成时，每 pulse.beat 毫秒发一次保活帧；桥接的 60 秒无消息超时只用于发现扩展已失联
     let timer
     const beat=new Promise(resolve=>{timer=setTimeout(()=>resolve(null),pulse.beat)})
     const bytes=await Promise.race([inflight[0],beat]).finally(()=>clearTimeout(timer))
     if(bytes===null){yield {alive:true};continue}
     inflight.shift()
     fill()
     for(let i=0;i<bytes.length;i+=blockSize){
      const slice=bytes.subarray(i,i+blockSize)
      yield {pos,data:base64(slice),peak};pos+=slice.length
     }
    }
   }finally{stopped=true}
  }else{
   if(!payload.single&&r.status===206)r=await request({})
   if(r.status!==200)throw Error('invalid response')
   const reader=r.body.getReader()
   const buffer=new Uint8Array(blockSize)
   let used=0
   for(;;){
    const {done,value}=await reader.read()
    if(done)break
    for(let i=0;i<value.length;){
     const n=Math.min(blockSize-used,value.length-i)
     buffer.set(value.subarray(i,i+n),used);used+=n;i+=n
     if(used===blockSize){yield {pos,data:base64(buffer)};pos+=used;used=0}
    }
   }
   if(used){yield {pos,data:base64(buffer.subarray(0,used))};pos+=used}
  }
 }
 yield {end:true,size:pos}
}
let loadingProfile
async function profileId(){
 if(!loadingProfile)loadingProfile=readProfile().finally(()=>{loadingProfile=null})
 return loadingProfile
}
async function readProfile(){
 let {profile}=await chrome.storage.local.get('profile')
 if(!/^[a-f0-9-]{36}$/.test(profile||'')){profile=crypto.randomUUID();await chrome.storage.local.set({profile})}
 return profile
}
// 会话下载带上资料标识，桥接程序据此在 Download Manager 任务目录里保存可续传的断点
async function bridge(payload,blob){
 if(!blob&&!payload.single&&!payload.profile)payload={...payload,profile:await profileId()}
 return connect(payload,blob)
}
// 浏览器或⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ Download Manager 重启后，把本资料保存过断点的会话任务重新接上
chrome.runtime.onMessage.addListener((m,sender,reply)=>{
 if(!m.authTasks||sender.url!==chrome.runtime.getURL('popup.html'))return
 ;(async()=>{
  const profile=await profileId()
  const out=await chrome.runtime.sendNativeMessage(host,{pending:true,profile})
  if(!m.id)return out.auth||[]
  if(!(out.auth||[]).some(x=>x.id===m.id))return false
  connect({reconnect:m.id,profile,reauthorize:true}).catch(()=>{})
  return true
 })().then(reply,()=>reply(false))
 return true
})
let links=0
// 应用更新后，扩展文件夹会换成新版本；没有传输时重新载入自己，每个版本只试一次
async function refreshSelf(latest){
 const manifest=chrome.runtime.getManifest?.(),mine=manifest?.version
 // Firefox 不从文件夹更新扩展，重新载入没有用
 if(manifest?.browser_specific_settings)return false
 if(!mine||!/^\d+(\.\d+){1,2}$/.test(latest||'')||latest===mine||links)return false
 if((await chrome.storage.local.get('reloadedFor')).reloadedFor===latest)return false
 const all=await chrome.storage.session.get(null)
 if(Object.entries(all).some(([k,v])=>k.startsWith('cap:')&&v?.doc&&v.expires>Date.now()))return false
 await chrome.storage.local.set({reloadedFor:latest})
 if(links){await chrome.storage.local.remove('reloadedFor');return false}
 chrome.runtime.reload();return true
}
async function resumeSaved(){
 const profile=await profileId()
 const r=await chrome.runtime.sendNativeMessage(host,{pending:true,profile,installed:chrome.runtime.getManifest?.().version}).catch(()=>null)
 if(r?.latest&&!r.ids?.length&&await refreshSelf(r.latest).catch(()=>false))return
 for(const id of r?.ids||[])connect({reconnect:id,profile}).catch(()=>{})
}
chrome.runtime.onStartup?.addListener(()=>{resumeSaved()})
chrome.runtime.onInstalled.addListener(()=>{resumeSaved()})
chrome.alarms?.create('flux-resume',{periodInMinutes:1})
chrome.alarms?.onAlarm.addListener(a=>{if(a.name==='flux-resume')resumeSaved()})
function connect(payload,blob){
 return new Promise((resolve,reject)=>{
  const port=chrome.runtime.connectNative(host),controller=new AbortController()
  let over=false;links++;const done=()=>{if(!over){over=true;links--}}
  let stream,endpoint
  // 网页离开⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠后可能被浏览器冻结保留，读取请求既不返回也不报错，所以要自己看着
  if(blob?.close){
   const lost=()=>{controller.abort();stop();try{port.postMessage({error:true,auth:false,status:0})}catch{}}
   const moved=d=>{if(d.tabId===blob.tab&&(d.frameId===0||d.frameId===blob.frame))lost()},shut=id=>{if(id===blob.tab)lost()}
   const stop=()=>{chrome.webNavigation.onCommitted.removeListener(moved);chrome.tabs.onRemoved.removeListener(shut)}
   chrome.webNavigation.onCommitted.addListener(moved);chrome.tabs.onRemoved.addListener(shut)
   controller.signal.addEventListener('abort',stop,{once:true})
  }
  port.onMessage.addListener(async m=>{
   if(m.status==='accepted'&&payload.video){resolve('accepted');return}
   if(['read','next','restart','reopen'].includes(m.status)){
    try{
     if(m.status==='restart'||m.status==='reopen'){
      // reopen：桥接程序从保存的断点重新打开；restart：Download Manager 暂停后继续
      if(m.status==='reopen'){endpoint=m.url;payload={...payload,anon:m.anon!==false,page:originOf(m.page)}}
      await stream?.return()
      stream=receiveFile({...payload,url:endpoint},controller.signal,blob,m)
     }
     stream??=receiveFile(payload,controller.signal,blob)
     const next=await stream.next()
     if(next.value.meta){endpoint=next.value.meta.endpoint;delete next.value.meta.endpoint}
     port.postMessage(next.value)
     if(payload.force&&payload.session&&next.value.data)resolve('handled')
    }catch(e){controller.abort();try{port.postMessage({error:true,auth:e.auth===true,status:e.status||0})}catch{}}
    return
   }
   controller.abort()
   if(blob&&(payload.ump||payload.capture||blob.close))chrome.tabs.sendMessage(blob.tab,{fluxClose:blob.key},{frameId:blob.frame||0}).catch(()=>{})
   done();resolve(m.status);port.disconnect()
  })
  port.onDisconnect.addListener(()=>{
   done();controller.abort()
   if(blob&&(payload.ump||payload.capture||blob.close))chrome.tabs.sendMessage(blob.tab,{fluxClose:blob.key},{frameId:blob.frame||0}).catch(()=>{})
   reject(Object.assign(Error(chrome.runtime.lastError?.message||'disconnected'),{asked:!!stream}))
  })
  port.postMessage(payload)
 })
}
// Only short-lived routing metadata, never cookies, request bodies or auth headers.
const routes=new Map(), gestures=new Map(), redirects=new Map()
function remember(map,key,value){
 const now=Date.now()
 for(const [id,x] of map)if(x.until<now)map.delete(id)
 if(map.size>=160)map.delete(map.keys().next().value)
 const entry={...value,until:now+15000}
 map.set(key,entry)
 if(typeof setTimeout==='function')setTimeout(()=>{if(map.get(key)===entry)map.delete(key)},15100)
}
function pick(map,key){
 const x=map.get(key)
 map.delete(key)
 return x?.until>Date.now()?x:null
}
let modes=Promise.resolve()
function serialMode(fn){
 const result=modes.then(fn)
 modes=result.catch(()=>{})
 return result
}
chrome.commands?.onCommand.addListener(mode=>{
 if(!['force','bypass'].includes(mode))return
 serialMode(async()=>{
  const until=Date.now()+15000
  await chrome.storage.session.set({nextFlux:{mode,until}})
  const [tab]=await chrome.tabs.query?.({active:true,lastFocusedWindow:true})||[]
  if(tab?.id)chrome.tabs.sendMessage(tab.id,{armFlux:mode,until}).catch(()=>{})
  await chrome.action.setBadgeText({text:mode==='force'?'GO':'OFF'})
  setTimeout(async()=>{
   if((await chrome.storage.session.get('nextFlux')).nextFlux?.until===until){
    await chrome.action.setBadgeText({text:''})
   }
  },15050)
 })
})
function nextMode(){
 return serialMode(async()=>{
  const {nextFlux}=await chrome.storage.session.get('nextFlux')
  if(!nextFlux)return
  await chrome.storage.session.remove('nextFlux')
  await chrome.action.setBadgeText({text:''})
  if(nextFlux.until>Date.now())return nextFlux.mode
 })
}
const httpFilter={urls:['http://*/*','https://*/*']}
chrome.webRequest.onBeforeRedirect?.addListener(d=>{
 if(d.incognito||d.tabId<0)return
 const prev=pick(redirects,d.requestId)
 remember(redirects,d.requestId,{hosts:[...(prev?.hosts||[]),new URL(d.url).hostname].slice(-12),post:prev?.post||d.method!=='GET'})
 trackDisguised(d)
},httpFilter)
function trackResponse(d,header){
 if(d.incognito||!d.requestId)return
 const prev=pick(redirects,d.requestId)
 if(!prev && !['main_frame','sub_frame'].includes(d.type) && !/attachment/i.test(header('content-disposition')))return
 const from=d.initiator||d.originUrl,origin=from?.startsWith('http')?new URL(from).hostname:''
 remember(routes,d.url,{tab:d.tabId,post:prev?.post||d.method!=='GET',hosts:[...(prev?.hosts||[]),origin].filter(Boolean)})
}
chrome.runtime.onMessage.addListener((msg,sender)=>{
 if(sender.tab&&!sender.tab.incognito&&['force','bypass'].includes(msg.gesture)){
  remember(gestures,sender.tab.id,{mode:msg.gesture})
 }
})

// A tr⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠usted, ordinary same-origin file click can be handled before Chrome
// creates a download. Browser fallback is extension-owned, so take skips it.
chrome.runtime.onMessage.addListener((msg,sender,reply)=>{
 if(!msg.direct||!sender.tab||sender.tab.incognito)return
 ;(async()=>{
  const u=new URL(msg.url)
  if(!/^https?:$/.test(u.protocol)||u.username||u.password||!eligible(msg.name))throw Error('invalid link')
  const armed=await nextMode()
  const mode=msg.bypass?'bypass':msg.force?'force':armed
  const force=mode==='force'
  let status
  if(mode!=='bypass' && (force||(await chrome.storage.local.get('auto')).auto!==false)){
   const single=signedLink(u)
   const cross=u.origin!==new URL(sender.url).origin
   if(cross&&!force&&!single)throw Error('let browser navigate')
   // 网页可以在任意跨站链接上加 token 参数；只有用户强制接管时才带目标站点的登录状态
   const anon=cross&&!force
   try{status=await bridge({url:u.href,name:msg.name,size:-1,direct:true,force,single,anon,session:force||cross||single,page:originOf(sender.url),from:sender.tab?.incognito?'':cleanPage(sender.tab?.url),hosts:[new URL(sender.url).hostname]})}catch(e){if(single&&e?.asked)status='handled'} // 已经请求过的一次性链接不能再请求一次
  }
  if(!['complete','handled'].includes(status))await chrome.downloads.download({url:u.href})
  reply(true)
 })().catch(()=>reply(false))
 return true
})
// Chro⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠me can announce filename and safety changes after a routing decision.
// Never consume a second shortcut, replay a POST or reopen a bypassed download.
const busy=new Set(),pending=new Set(),decided=new Set()
async function take(id){
 if(decided.has(id))return
 if(busy.has(id)){pending.add(id);return}
 busy.add(id)
 let paused=false,attempted=false
 try{
  const [d]=await chrome.downloads.search({id})
  if(!d||d.incognito||d.byExtensionId||d.paused||d.state!=='in_progress'||d.danger!=='safe')return
  const url=d.finalUrl||d.url,name=(d.filename||'').split('/').pop()
  if(!/^https?:\/\//i.test(url)||!eligible(name))return
  const u=new URL(url)
  // Telegram 网页版的下载由网页自己生成，只有浏览器能完成
  if(u.username||u.password||u.hostname==='web.telegram.org')return
  if(decided.size>=1024)decided.delete(decided.values().next().value)
  decided.add(id)
  const route=pick(routes,url)||pick(routes,d.url)
  const gesture=route&&pick(gestures,route.tab)
  const armed=await nextMode()
  const mode=gesture?.mode||armed
  if(mode==='bypass'||route?.post||signedLink(u)||signedLink(new URL(d.url)))return
  const force=mode==='force'
  if(!force&&(await chrome.storage.local.get('auto')).auto===false)return
  const hosts=[...(route?.hosts||[])]
  for(const addr of [d.url,d.referrer])if(/^https?:/.test(addr))hosts.push(new URL(addr).hostname)
  attempted=true
  await chrome.downloads.pause(id)
  paused=true
  const status=await bridge({url,name,size:d.totalBytes,force,session:force,page:originOf(d.referrer),from:d.incognito?'':await pageFrom(d.referrer),hosts})
  if(['complete','handled'].includes(status)){
   paused=false
   await chrome.downloads.cancel(id)
  }
 }catch(e){console.warn('Download Manager 接管失败',e?.message)}
 finally{if(paused)await chrome.downloads.resume(id).catch(()=>{});busy.delete(id);if(pending.delete(id)&&!attempted)take(id)}
}
chrome.downloads.onCreated.addListener(d=>take(d.id))
chrome.downloads.onChanged.addListener(d=>{if(d.filename||d.finalUrl||d.danger?.current==='safe')take(d.id)})
let chain=Promise.resolve()
function enqueue(fn){chain=chain.then(fn).catch(console.warn)}
// 换了网页⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠才清空。点下载链接不会离开网页，所以要等真的换过去；直接打开的视频留着
function clearTab(id,keep){enqueue(async()=>{
 const key='v'+id,left=keep?((await chrome.storage.session.get(key))[key]||[]).filter(x=>x.url===keep&&x.frameId===0):[]
 if(left.length)await chrome.storage.session.set({[key]:left});else await chrome.storage.session.remove(key)
 await chrome.action.setBadgeText({tabId:id,text:left.length?String(left.length):''}).catch(()=>{})
})}
chrome.tabs.onRemoved.addListener(id=>{clearTab(id);chrome.storage.session.remove('ump:'+id).catch(()=>{})})
chrome.webNavigation.onCommitted.addListener(d=>{if(d.frameId===0)clearTab(d.tabId,d.url)})
function recordVideo(d,kind,mime,size){
 if(d.url.startsWith('https://web.telegram.org/'))return // 只在那个网页里有效
 const key='v'+d.tabId
 enqueue(async()=>{
  const list=(await chrome.storage.session.get(key))[key]||[]
  if(list.some(x=>x.url===d.url&&x.frameId===d.frameId))return
  list.unshift({frameId:d.frameId,url:d.url,kind,mime,size})
  // Preserve recent playlists even when the player has requested many chunks.
  if(list.length>40){
   const keep=new Set(list.filter(x=>x.kind==='HLS'||x.kind==='DASH').slice(0,12))
   let slots=40-keep.size
   for(const row of list)if(!keep.has(row)&&slots>0){keep.add(row);slots--}
   for(let i=list.length-1;i>=0;i--)if(!keep.has(list[i]))list.splice(i,1)
  }
  await chrome.storage.session.set({[key]:list})
  await chrome.action.setBadgeText({tabId:d.tabId,text:String(list.length)})
 })
}
const disguisedList=path=>/\/hls\/(?:[^/]+\/)*(?:index|master|playlist)\.(?:png|jpe?g|gif|webp)$/i.test(path)
const disguisedHops=new Set()
// 固定地址 /hls/<编号> 跳转到图片形式的清单：登记跳转前的地址，跳转后的地址带时效令牌
function trackDisguised(d){
 if(d.type!=='xmlhttprequest'||d.url.length>16000)return
 const from=new URL(d.url)
 let to
 try{to=new URL(d.redirectUrl)}catch{return}
 if(from.search||!/\/hls\/[\w-]+$/i.test(from.pathname)||!disguisedList(to.pathname))return
 disguisedHops.add(d.requestId)
 if(disguisedHops.size>200)disguisedHops.delete(disguisedHops.values().next().value)
 recordVideo(d,'HLS','application/vnd.apple.mpegurl',0)
}
chrome.webRequest.onHeadersReceived.addListener(d=>{
 if(d.tabId<0||d.url.length>16000||d.statusCode<200||d.statusCode>=300)return
 const header=k=>d.responseHeaders.find(h=>h.name.toLowerCase()===k)?.value||''
 trackResponse(d,header)
 const mime=header('content-type').split(';')[0].toLowerCase()
 const path=new URL(d.url).pathname
 if(/\.(m4s|ts|cmfv|cmfa)$/i.test(path)||/mp2t/.test(mime))return
 // 部分网站⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠把播放清单套在图片里返回。经跳转取得的已在跳转时登记，这里只处理直接返回的
 const disguised=d.type==='xmlhttprequest'&&mime.startsWith('image/')&&!disguisedHops.has(d.requestId)&&(/\/hls\/[\w-]+$/i.test(path)&&!new URL(d.url).search||disguisedList(path))
 const kind=disguised||/mpegurl/.test(mime)||/\.m3u8$/i.test(path)?'HLS':/dash\+xml/.test(mime)||/\.mpd$/i.test(path)?'DASH':(mime==='video/x-flv'||/\.flv$/i.test(path))&&!header('content-length')&&!header('content-range')?'FLV':mime.startsWith('video/')||/\.(mp4|webm|mov|mkv|m4v|avi|flv)$/i.test(path)?'视频':null
 if(!kind)return
 recordVideo(d,kind,mime,Number(header('content-range').split('/')[1]||header('content-length')))
},{urls:['http://*/*','https://*/*']},['responseHeaders'])
// 视频面板：只有一个候选时直接发送，多个时由面板列出供选择
function videoChoices(list,current){
 const cur=typeof current==='string'&&/^https?:\/\//i.test(current)?current:null
 const out=list.filter(x=>/^https?:\/\//i.test(x.url))
 if(cur&&!out.some(x=>x.url===cur))out.unshift({url:cur,kind:'视频'})
 const rank=x=>x.url===cur?0:(out.length>12 ? x.kind==='HLS'||x.kind==='DASH' : x.kind==='视频')?1:2
 return out.sort((a,b)=>rank(a)-rank(b)||(b.size||0)-(a.size||0)).slice(0,12).map(({url,kind,mime,size})=>({url,kind,mime,size}))
}
chrome.runtime.onMessage.addListener((msg,sender,reply)=>{
 if(!msg.videoList||!sender.tab||sender.tab.incognito)return
 const exclude=new Set(Array.isArray(msg.exclude)?msg.exclude:[])
 chrome.storage.session.get('v'+sender.tab.id).then(v=>reply(videoChoices((v['v'+sender.tab.id]||[]).filter(x=>x.frameId===sender.frameId&&!exclude.has(x.url)),msg.url)),()=>reply([]))
 return true
})
// 网址里的文件名是随机编号或通用名时，改用网页标题
function titleName(name,title){
 const dot=name.lastIndexOf('.'),stem=dot>0?name.slice(0,dot):name,ext=dot>0?name.slice(dot):''
 const odd=/^(?:index|master|playlist|manifest|chunklist|prog_index|video|media|stream|play|live|movie|file|main|hls|output|source|default)$/i.test(stem)||/^[a-z]+[_-](?:master[_-])?(?:playlist|manifest|chunklist)$/i.test(stem)||/^[\d_-]+$/.test(stem)||/\d{10,}/.test(stem)||/\d{7,}\D+\d{7,}/.test(stem)||/^(?=.*\d)[\da-f]{6,}$/i.test(stem)||/[\da-f]{8}-[\da-f]{4}-/i.test(stem)||(stem.match(/[a-z\d]{12,}/gi)||[]).some(x=>/\d/.test(x)&&/[a-z]/i.test(x))
 const text=String(title||'').replace(/^\(\d+\+?\)\s*/,'').replace(/[\\/:\x00-\x1f]/g,'_').replace(/^[.\s]+/,'').trim()
 if(!odd||text.length<2||/^微博正文|^https?_/.test(text))return name
 return [...text].slice(0,50).join('').trim()+ext
}
// TikTok 的媒体服务器与网页同属一个网站，要带访客 Cookie 才给文件（由 Chrome 附带，扩展不读取内容）
function samePlayer(u,origin){
 const o=new URL(origin),own=/(^|\.)tiktok\.com$/
 return o.protocol==='https:'&&u.protocol==='https:'&&!u.port&&own.test(o.hostname)&&own.test(u.hostname)&&u.pathname.startsWith('/video/tos/')
}
function videoPayload(v,origin,height,title){
 const u=new URL(v.url)
 if(!/^https?:$/.test(u.protocol)||u.username||u.password||u.href.length>16000)throw Error('invalid video')
 const stream=v.kind==='PAGE'||v.kind==='HLS'||v.kind==='DASH'||v.kind==='FLV'||/\.(mpd|m3u8)$/i.test(u.pathname)
 let name=u.pathname.split('/').pop()
 try{name=decodeURIComponent(name)}catch{}
 name=(name||'video').replace(/[\\/:\x00-\x1f]/g,'_').replace(/^\.+/,'').slice(0,60)||'video'
 if(stream)name=name.replace(/\.[^.]+$/,'')+'.mp4'
 else if(!/\.(mp4|webm|mov|mkv|avi|m4v|ogv)$/i.test(name))name+=v.mime==='video/webm'?'.webm':'.mp4'
 if(new TextEncoder().encode(name).length>230)name='video.mp4'
 name=titleName(v.live?'live.mp4':name,title)
 const quality=stream&&Number.isInteger(height)&&height>0&&height<=16384?height:undefined
 if(quality)name=name.replace(/\.mp4$/i,'-'+quality+'p.mp4')
 return {url:u.href,name,quality,video:true,stream,force:true,direct:true,session:!stream,anon:origin!==u.origin&&!samePlayer(u,origin),size:-1}
}
// 视频页交给引擎：每次下载或续传都重新解析页面，带上站点要求的请求头和新的时效令牌
// 其他网站⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的视频页：只接受与当前页面同一主机的 https 地址，不含账号信息和一次性签名
function enginePage(raw,base){
 try{
  const u=new URL(raw)
  if(u.protocol!=='https:'||u.username||u.password||u.port||u.href.length>2000||u.hostname!==new URL(base).hostname||u.pathname.length<2||signedLink(u))return
  u.hash=''
  return u.href
 }catch{}
}
function pagePayload(url,height,title){
 const payload=videoPayload({url,kind:'PAGE'},new URL(url).origin,height)
 const name=String(title||'').replace(/[\\/:\x00-\x1f]/g,'_').replace(/^[.\s]+/,'').trim().slice(0,60)
 payload.name=name?name+(payload.quality?'-'+payload.quality+'p':'')+'.mp4':'video-'+url.split('=').pop()+(payload.quality?'-'+payload.quality+'p':'')+'.mp4'
 return payload
}
// phncdn 的视频流有防盗链，没有 Referer 会被拒绝。使用浏览器播放时已取得的地址并附上来源，
// 不改交视频页：部分视频对不带浏览器状态的请求只返回跳转
function pageStream(payload,pageURL){
 const page=mediaPage(pageURL),u=new URL(payload.url)
 if(!payload.stream||!page?.startsWith('https://www.pornhub.com/')||u.protocol!=='https:'||!/\.phncdn\.com$/.test(u.hostname))return payload
 const h=u.pathname.match(/\/(\d{3,4})P_\d+K_/i)?.[1]
 const {quality,...rest}=payload
 return {...rest,name:'video-'+page.split('=').pop()+(h?'-'+h+'p':'')+'.mp4',referer:'https://www.pornhub.com/'}
}
chrome.runtime.onMessage.addListener((msg,sender,reply)=>{
 if(!msg.video)return
 const popup=sender.url===chrome.runtime.getURL('popup.html')
 const tab=popup?msg.tabId:sender.tab?.id
 if(!Number.isInteger(tab)||sender.tab?.incognito)return
 ;(async()=>{
  const key='v'+tab
  const list=(await chrome.storage.session.get(key))[key]||[]
  const v=list.find(x=>x.url===msg.url&&(popup||x.frameId===sender.frameId))
  if(!v&&popup)return false
  const page=popup?await chrome.tabs.get(tab):sender.tab
  if(page.incognito)return false
  const pageURL=(popup||sender.frameId===0)?page.url:sender.url
  const direct=mediaPage(v?.url||msg.url)
  const payload=direct?pagePayload(direct,msg.height):pageStream(videoPayload({...(v||{url:msg.url,kind:msg.kind,mime:msg.mime}),live:msg.live===true},new URL(popup?page.url:sender.url).origin,msg.height,!popup&&typeof msg.title==='string'&&msg.title.trim()?msg.title.slice(0,200):page.title),pageURL)
  // 与浏览器⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠默认行为一致：跨站请求只带来源站点，不带路径；很多视频服务器没有来源会拒绝
  if(payload.stream&&!direct&&!payload.referer){
   const origin=new URL(pageURL).origin
   if(/^https:\/\/[a-z0-9.-]+$/.test(origin))payload.referer=origin+'/'
  }
  if(payload.session)payload.page=originOf(pageURL)
  return await bridge(payload)==='accepted'
 })().then(reply,()=>reply(false))
 return true
})
// 边播边存：一次点击只对应一个标签、一个框架和刷新后的一个文档
chrome.runtime.onMessage.addListener((m,sender,reply)=>{
 if(!m.capArm&&!m.capStart&&!m.capExport)return
 if(!sender.tab||sender.tab.incognito||!sender.documentId)return
 const key='cap:'+sender.tab.id+':'+sender.frameId,origin=new URL(sender.url).origin
 ;(async()=>{
  if(m.capArm){await chrome.storage.session.set({[key]:{origin,expires:Date.now()+60000}});return true}
  const state=(await chrome.storage.session.get(key))[key]
  if(!state||state.origin!==origin||state.expires<Date.now())return false
  if(m.capStart){
   if(state.doc)return false
   await chrome.storage.session.set({[key]:{origin,doc:sender.documentId,expires:Date.now()+21600000}})
   return true
  }
  const info=m.info
  if(state.doc!==sender.documentId||typeof m.key!=='string'||!Number.isSafeInteger(m.size)||m.size<=0||m.size>2*1024**3||!Number.isSafeInteger(info?.ms)||info.ms<=0||!Array.isArray(info.tracks)||!info.tracks.length||info.tracks.length>4||JSON.stringify(info).length>400000)return false
  await chrome.storage.session.remove(key)
  const title=((typeof m.title==='string'&&m.title)||sender.tab.title||'').replace(/[\\/:*?"<>|\x00-\x1f]/g,' ').replace(/\s+/g,' ').replace(/^[. ]+/,'').trim().slice(0,60)||'video'
  let page=new URL(sender.url)
  try{const u=new URL(m.page);if(u.origin===origin)page=u}catch{}
  page.hash='flux-capture-'+m.key.slice(0,8)
  return await bridge({url:page.href,name:title+'.mp4',video:true,session:true,direct:true,force:true,size:-1,capture:info},{tab:sender.tab.id,frame:sender.frameId,key:m.key,size:m.size})==='accepted'
 })().then(reply,()=>reply(false))
 return true
})
// 一次保存多个标签页。在这里进行，关掉弹窗也不会停；一次两个，免得占用太多内存
chrome.runtime.onMessage.addListener((m,sender,reply)=>{
 if(sender.id!==chrome.runtime.id||sender.tab||!Array.isArray(m.saveTabs)||savingTabs)return
 savingTabs=true
 const list=m.saveTabs.filter(Number.isInteger).slice(0,200),awake=setInterval(()=>chrome.runtime.getPlatformInfo?.(()=>{}),20000);let saved=0,failed=0
 const one=async()=>{
  for(let id;(id=list.shift())!==undefined;){
   const tab=await chrome.tabs.get(id).catch(()=>null)
   const ok=tab&&!tab.incognito&&!tab.discarded&&/^https?:/.test(tab.url||'')&&await chrome.tabs.sendMessage(id,{savePage:true,quiet:true},{frameId:0}).catch(()=>false)
   if(ok)saved++;else failed++
   chrome.runtime.sendMessage({tabsSaved:saved,tabsFailed:failed}).catch(()=>{})
  }
 }
 Promise.all([one(),one()]).then(()=>reply({saved,failed}),()=>reply({saved,failed})).finally(()=>{savingTabs=false;clearInterval(awake)})
 return true
})
let savingTabs=false
let clipLine=Promise.resolve()
chrome.runtime.onMessage.addListener((m,sender,reply)=>{
 if(sender.id!==chrome.runtime.id||typeof m.clipPost!=='string'||!/^\d{10,25}$/.test(m.clipPost)||!sender.tab||sender.tab.incognito||!/^https:\/\/(?:www\.)?douyin\.com\//.test(sender.url||''))return
 const go=async()=>{
  const tab=await chrome.tabs.create({url:'https://www.douyin.com/video/'+m.clipPost,active:false,windowId:sender.tab.windowId,index:sender.tab.index+1})
  try{
   await chrome.tabs.update(tab.id,{muted:true}).catch(()=>{})
   for(const end=Date.now()+20000;Date.now()<end;){
    await new Promise(r=>setTimeout(r,400))
    const x=await chrome.tabs.sendMessage(tab.id,{clipPost:m.clipPost},{frameId:0}).catch(()=>null)
    if(x)return x
   }
   return null
  }finally{chrome.tabs.remove(tab.id).catch(()=>{})}
 }
 clipLine=clipLine.then(go,go);clipLine.then(reply,()=>reply(null))
 return true
})
// 内容只在网页里存在：网页分段读出，经这里交给 Download Manager
const pageKinds={'video/mp4':'mp4','video/webm':'webm','video/quicktime':'mov','video/x-matroska':'mkv','video/x-m4v':'m4v'}
function pageFileName(m,now=new Date()){
 const clean=s=>String(s||'').replace(/[\\/:*?"<>|\x00-\x1f]/g,'_').replace(/^[.\s]+/,'').trim()
 const own=clean(m.name).slice(0,120)
 if(m.page===true)return(clean(m.title)||'page').slice(0,90).trim()+(m.type==='text/markdown'?'.md':'.html')
 if(eligible(own)&&/\.(mp4|webm|mov|mkv|m4v|avi|ogv)$/i.test(own))return own
 const two=n=>String(n).padStart(2,'0')
 return ([...clean(m.title)].slice(0,50).join('').trim()||'Telegram '+now.getFullYear()+'-'+two(now.getMonth()+1)+'-'+two(now.getDate())+' '+two(now.getHours())+'.'+two(now.getMinutes())+'.'+two(now.getSeconds()))+'.'+(pageKinds[m.type]||'mp4')
}
chrome.runtime.onMessage.addListener((m,sender,reply)=>{
 if(!m.pageFile&&typeof m.reachable!=='string'&&typeof m.asset!=='string'||!sender.tab||sender.tab.incognito)return
 ;(async()=>{
  const origin=new URL(sender.url).origin
  if(m.reachable){
   const u=new URL(m.reachable)
   if(u.origin!==origin)return true
   const r=await fetch(u.href,{credentials:'include',cache:'no-store',referrerPolicy:'no-referrer',headers:{Range:'bytes=0-0'},signal:AbortSignal.timeout(7000)})
   r.body?.cancel().catch(()=>{})
   return r.ok&&/^(?:video|audio)\/|octet-stream/i.test(r.headers.get('content-type')||'')
  }
  if(typeof m.asset==='string'){
   // 保存网页时，网页自己读不到的图片、字体和样式由这里取，不带登录信息
   const u=new URL(m.asset);if(!/^https?:$/.test(u.protocol))return null
   const r=await fetch(u.href,{credentials:'omit',referrerPolicy:'no-referrer',signal:AbortSignal.timeout(20000)}),type=(r.headers.get('content-type')||'').split(';')[0].trim().toLowerCase()
   if(!r.ok||!/^(?:image|font)\/|^text\/css$|^application\/(?:x-)?font|^application\/octet-stream$/.test(type)||Number(r.headers.get('content-length'))>8388608)return null
   const b=new Uint8Array(await r.arrayBuffer());if(b.length>8388608)return null
   let s='';for(let i=0;i<b.length;i+=32768)s+=String.fromCharCode(...b.subarray(i,i+32768))
   return{type,data:btoa(s)}
  }
  if(!/^[a-f0-9-]{36}$/.test(m.key)||!Number.isSafeInteger(m.size)||m.size<=0)return false
  return ['accepted','handled'].includes(await bridge({url:origin+'/#flux-file-'+m.key,name:pageFileName(m),video:m.page!==true,...(m.page===true&&m.pdf===true?{pdf:true}:{}),...(m.page===true&&m.quiet===true?{quiet:true}:{}),session:true,direct:true,force:true,size:m.size},{tab:sender.tab.id,frame:sender.frameId,key:m.key,size:m.size,close:true}))
 })().then(reply,()=>reply(false))
 return true
})
// Stop⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ the original only after the renderer has pinned the generated file.
chrome.downloads.onDeterminingFilename?.addListener((d,suggest)=>{
 if(d.incognito||d.byExtensionId||d.danger!=='safe'||!d.url.startsWith('blob:'))return
 const name=d.filename.split('/').pop()
 if(!eligible(name)||!/[.](zip|csv|pdf|txt|json|xlsx|docx|png|jpg|webm|mp4)$/i.test(name))return
 ;(async()=>{
  const mode=await nextMode()
  if(mode==='bypass'||(mode!=='force'&&(await chrome.storage.local.get('auto')).auto===false))return
  const [tab]=await chrome.tabs.query({active:true,lastFocusedWindow:true})
  if(!tab?.url||new URL(tab.url).origin!==new URL(d.url).origin)return
  const blob=await chrome.tabs.sendMessage(tab.id,{fluxOpen:d.url},{frameId:0})
  if(!blob?.key)return
  blob.tab=tab.id
  try{
   const status=await bridge({url:new URL(tab.url).origin+'/#flux-file-'+blob.key,name,size:blob.size,session:true,direct:true,force:true},blob)
   if(['complete','handled'].includes(status))await chrome.downloads.cancel(d.id)
  }finally{
   chrome.tabs.sendMessage(tab.id,{fluxClose:blob.key},{frameId:0}).catch(()=>{})
  }
 })().catch(()=>{}).finally(suggest)
 return true
})

chrome.runtime.onMessage.addListener((m,sender,reply)=>{
 if(!m.manifestURL)return
 const fromPopup=sender.url===chrome.runtime.getURL('popup.html')
 const tab=fromPopup?m.tabId:sender.tab?.id
 if(!Number.isInteger(tab)||sender.tab?.incognito)return
 ;(async()=>{
  const key='v'+tab
  const list=(await chrome.storage.session.get(key))[key]||[]
  const item=list.find(x=>x.url===m.manifestURL&&(fromPopup||x.frameId===sender.frameId)&&['HLS','DASH'].includes(x.kind))
  if(!item||!/^https?:\/\//i.test(item.url)||signedLink(new URL(item.url)))return ''
  const r=await fetch(item.url,{credentials:'omit',redirect:'error',referrerPolicy:'no-referrer',signal:AbortSignal.timeout(7000)})
  if(!r.ok||!r.body||Number(r.headers.get('content-length'))>1048576)return ''
  const reader=r.body.getReader(),decoder=new TextDecoder()
  let n=0,body=''
  try{
   while(true){
    const {value,done}=await reader.read()
    if(done)break
    if((n+=value.length)>1048576)return ''
    body+=decoder.decode(value,{stream:true})
   }
   body+=decoder.decode()
   return (item.kind==='DASH'?/<MPD\b/i.test(body):/^\s*#EXTM3U/.test(body))?body:''
  }finally{await reader.cancel().catch(()=>{})}
 })().then(reply,()=>reply(''))
 return true
})
function mediaPage(raw){
 try{
  const u=new URL(raw)
  if(u.protocol!=='https:'||u.username||u.password||u.port)return
  let yt
  if(/^(?:(?:www|m)\.)?youtube\.com$/.test(u.hostname)){
   yt=u.pathname==='/watch'?u.searchParams.get('v'):u.pathname.match(/^\/(?:shorts|embed|live)\/([\w-]{11})\/?$/)?.[1]
  }else if(/^(?:www\.)?youtube-nocookie\.com$/.test(u.hostname)){
   yt=u.pathname.match(/^\/embed\/([\w-]{11})\/?$/)?.[1]
  }else if(u.hostname==='youtu.be'){
   yt=u.pathname.match(/^\/([\w-]{11})\/?$/)?.[1]
  }
  if(yt&&/^[\w-]{11}$/.test(yt))return 'https://www.youtube.com/watch?v='+yt
  if(/^(?:[a-z]{2,3}\.)?pornhub\.com$/.test(u.hostname)){
   const id=['/view_video.php','/video/show'].includes(u.pathname)?u.searchParams.get('viewkey'):u.pathname.match(/^\/embed\/([\w-]{4,80})\/?$/)?.[1]
   if(id&&/^[\w-]{4,80}$/.test(id))return 'https://www.pornhub.com/view_video.php?viewkey='+id
  }
 }catch{}
}
chrome.runtime.onMessage.addListener((m,sender,reply)=>{
 if(!m.pageLevels&&!m.pageDownload)return
 ;(async()=>{
  const popup=sender.url===chrome.runtime.getURL('popup.html')
  const tab=popup?await chrome.tabs.get(m.tabId):sender.tab
  if(!tab||tab.incognito)return false
  const base=(popup||sender.frameId===0)?tab.url:sender.url
  const known=mediaPage(base),url=known||enginePage(m.pageURL,base)
  if(!url||url!==m.pageURL)return false
  if(m.pageLevels)return chrome.runtime.sendNativeMessage(host,{url,mediaLevels:true})
  return await bridge(pagePayload(url,m.height,known?'':m.title))==='accepted'
 })().then(reply,()=>reply(false))
 return true
})

// B 站：画面和声音地址由网页里的播放器取得，Download Manager 不需要登录信息。只接受 B 站页面和它的媒体服务器
function trackPayload(m,page){
 const base=new URL(page),good=raw=>{
  const u=new URL(raw)
  if(u.protocol!=='https:'||u.username||u.password||u.port||u.href.length>4000||!/\.m4s$/.test(u.pathname)||!/(^|\.)(?:bilivideo\.com|bilivideo\.cn|akamaized\.net)$/.test(u.hostname))throw Error('invalid track')
  return u.href
 }
 if(base.protocol!=='https:'||!/(^|\.)bilibili\.com$/.test(base.hostname)||!Number.isInteger(m.id)||m.id<1||m.id>999)throw Error('invalid page')
 if(!Array.isArray(m.video)||!m.video.length||m.video.length>3||!Array.isArray(m.audio)||m.audio.length>3)throw Error('invalid tracks')
 const part=base.searchParams.get('p'),url=base.origin+base.pathname+(/^\d{1,5}$/.test(part||'')?'?p='+part:'')
 const payload=pagePayload(url,m.height,m.title)
 return {...payload,url:url+'#flux-q'+m.id,referer:'https://www.bilibili.com/',tracks:{video:m.video.map(good),audio:m.audio.map(good),hevc:/^h(?:ev|vc)1$/.test(m.codec)}}
}
chrome.runtime.onMessage.addListener((m,sender,reply)=>{
 if(!m.trackDownload||!sender.tab||sender.tab.incognito)return
 ;(async()=>await bridge(trackPayload(m,sender.frameId===0?sender.tab.url:sender.url))==='accepted')().then(reply,()=>reply(false))
 return true
})

chrome.runtime.onMessage.addListener((m,sender,reply)=>{
 if(!m.umpArm&&!m.umpStart&&!m.umpExport)return
 ;(async()=>{
  const popup=sender.url===chrome.runtime.getURL('popup.html')
  const tab=popup?await chrome.tabs.get(m.tabId):sender.tab
  if(!tab||tab.incognito||(!popup&&sender.frameId!==0))return false
  const key='ump:'+tab.id
  const id=m.umpStart||m.id
  const target='https://www.youtube.com/watch?v='+id
  const u=new URL(popup?tab.url:sender.url)
  if(!/^[\w-]{11}$/.test(id)||u.hostname!=='www.youtube.com'||u.pathname!=='/watch'||mediaPage(u.href)!==target)return false
  if(m.umpArm){
   await chrome.storage.session.set({[key]:{id,expires:Date.now()+30000}})
   if(u.href===target)await chrome.tabs.reload(tab.id)
   else await chrome.tabs.update(tab.id,{url:target})
   return true
  }
  const state=(await chrome.storage.session.get(key))[key]
  if(!state||state.id!==id||state.expires<Date.now()||popup)return false
  if(m.umpStart){
   if(state.doc||!sender.documentId)return false
   await chrome.storage.session.set({[key]:{id,doc:sender.documentId,expires:Date.now()+7200000}})
   return true
  }
  if(state.doc!==sender.documentId||!state.doc||!Number.isInteger(m.height)||!Number.isSafeInteger(m.split)||!Number.isSafeInteger(m.ms)||m.ms<=0||!Number.isSafeInteger(m.size)||m.size>768*1024*1024||m.split<=0||m.size<=m.split)return false
  await chrome.storage.session.remove(key)
  const blob={tab:tab.id,key:m.key,size:m.size}
  const payload={url:target+'#flux-'+m.height+'p',name:'video-'+id+'-'+m.height+'p.mp4',video:true,session:true,direct:true,force:true,size:-1,ump:{split:m.split,ms:m.ms,height:m.height}}
  return await bridge(payload,blob)==='accepted'
 })().then(reply,()=>reply(false))
 return true
})
