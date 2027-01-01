// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// 网页环境⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠，尽早运行。只读查看脚本收到的数据，不改请求、不改响应、不读取账号数据。
// 1. 按⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠内容识别播放清单：数据开头是 HLS 或 DASH 清单就登记，不看类型和后缀。
// 2. 边⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠播边存：仅当用户在面板中点击并刷新后启用，保存播放器交给浏览器的媒体数据。
(()=>{
 const post=(data)=>{try{window.postMessage({flux:1,...data},'*')}catch{}}
 const pageFetch=window.fetch
 // 只取本站⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠地址，网页自己本来就能取；结果由 pagefile.js 核对
 window.addEventListener('message',async e=>{
  const m=e.data
  if(e.source!==window||typeof m?.fluxPull!=='string')return
  let status=0
  try{
   const u=new URL(m.url,location.href)
   if(u.origin!==location.origin||!Number.isSafeInteger(m.from)||!Number.isSafeInteger(m.to))throw 0
   const r=await pageFetch.call(window,u.href,{headers:{Range:'bytes='+m.from+'-'+m.to}})
   status=r.status
   const c=/^bytes (\d+)-\d+\/(\d+)$/.exec(r.headers.get('content-range')||'')
   if(status!==206||!c){r.body?.cancel();throw 0}
   post({pulled:m.fluxPull,status,at:+c[1],total:+c[2],type:r.headers.get('content-type')||'',body:await r.blob()})
  }catch{post({pulled:m.fluxPull,status})}
 })
 const absolute=u=>{try{return new URL(typeof u==='string'?u:u?.url||String(u),document.baseURI).href}catch{}}
 const ascii=(b,n=b.length)=>{let s='';for(let i=0;i<Math.min(n,b.length);i++)s+=String.fromCharCode(b[i]);return s}
 const isImage=b=>(b[0]===0x89&&b[1]===0x50&&b[2]===0x4e&&b[3]===0x47)||(b[0]===0xff&&b[1]===0xd8&&b[2]===0xff)||(b[0]===0x47&&b[1]===0x49&&b[2]===0x46&&b[3]===0x38)||(b[0]===0x42&&b[1]===0x4d)||(ascii(b,4)==='RIFF')
 function listKind(b){
  const s=ascii(b,2048).replace(/^\u00ef\u00bb\u00bf/,'').trimStart()
  if(s.startsWith('#EXTM3U'))return 'HLS'
  if(/^(?:<\?xml[^>]*>\s*)?(?:<!--[\s\S]*?-->\s*)*<MPD[\s>]/.test(s))return 'DASH'
 }
 // 图片外壳⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠：PNG 的 roUd 数据块，或清单直接接在图片数据后面
 async function peel(b){
  if(b[0]===0x89){
   const v=new DataView(b.buffer,b.byteOffset,b.byteLength)
   for(let p=8;p+12<=b.length;){
    const n=v.getUint32(p)
    if(p+12+n>b.length)break
    if(ascii(b.subarray(p+4,p+8))==='roUd'&&n){
     const body=b.subarray(p+9,p+8+n)
     if(!(b[p+8]&1))return body
     return new Uint8Array(await new Response(new Blob([body]).stream().pipeThrough(new DecompressionStream('deflate'))).arrayBuffer())
    }
    p+=n+12
   }
  }
  const at=ascii(b,262144).indexOf('#EXTM3U')
  return at>0?b.subarray(at):null
 }
 async function inspect(b,url,final){
  let kind=listKind(b)
  if(!kind&&isImage(b)){b=await peel(b).catch(()=>null);kind=b&&listKind(b)}
  if(!kind||!/^https?:/.test(url||''))return
  post({list:kind,url,final:final&&final!==url?final:undefined,text:new TextDecoder().decode(b.subarray(0,1048576))})
 }
 const skip=/^(?:text\/(?:html|css|javascript)|application\/(?:x-)?javascript|font\/|video\/|audio\/(?!(?:x-)?mpegurl))/i
 async function sample(r,url){
  const reader=r.body.getReader(),parts=[]
  let size=0,limit=64
  try{
   for(;;){
    const {done,value}=await reader.read()
    if(done)break
    parts.push(value);size+=value.length
    if(limit===64&&size>=64){
     const head=new Uint8Array(await new Blob(parts).arrayBuffer())
     limit=listKind(head)||isImage(head)||/^\s*(?:<\?xml|<!--)/.test(ascii(head,64))?2097152:0
    }
    if(size>=limit&&limit!==64)break
   }
  }finally{reader.cancel().catch(()=>{})}
  if(limit&&size)await inspect(new Uint8Array(await new Blob(parts).arrayBuffer()),url,r.url)
 }
 // B 站：⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠高画质只发给网页里已登录的播放器。只记播放器收到的媒体地址，不碰 Cookie 和请求内容
 const bili=/(^|\.)bilibili\.com$/.test(location.hostname),plays=[]
 const leaf=u=>{try{return new URL(u).pathname.split('/').pop()}catch{}}
 const playURL=u=>{try{const x=new URL(u);return /(^|\.)bilibili\.com$/.test(x.hostname)&&/\/playurl$/.test(x.pathname)}catch{return false}}
 function keepPlay(j){
  try{
   const d=[j?.data,j?.result,j?.data?.video_info,j?.result?.video_info].find(x=>x?.dash?.video?.length)
   if(!d)return
   const urls=x=>[x.baseUrl||x.base_url,...(x.backupUrl||x.backup_url||[])].filter(u=>typeof u==='string').slice(0,4)
   const row=x=>({id:x.id,width:x.width,height:x.height,codecs:String(x.codecs||''),bandwidth:x.bandwidth,urls:urls(x)})
   const locked=!!(d.is_drm||d.drm_tech_type||d.dash.video.some(x=>x.bilidrm_uri||x.bilidrmUri||x.widevine_pssh||x.widevinePssh))
   const play={locked,seconds:Number(d.dash.duration)||d.timelength/1000||0,video:d.dash.video.slice(0,60).map(row),audio:(d.dash.audio||[]).slice(0,8).map(row)}
   play.names=new Set(play.video.flatMap(x=>x.urls.map(leaf)))
   plays.push(play);if(plays.length>12)plays.shift()
  }catch{}
 }
 let playing
 const touch=u=>{if(bili&&/\.m4s(?:\?|$)/.test(u||'')){const n=leaf(u);const p=plays.findLast(x=>x.names.has(n));if(p)playing=p}}
 if(bili)window.addEventListener('message',e=>{
  if(e.source!==window||e.data?.fluxTracks!==1)return
  if(!plays.length)keepPlay(window.__playinfo__)
  const all=playing?[playing,...plays.filter(x=>x!==playing).reverse()]:[...plays].reverse()
  post({tracks:all.map(({names,...x})=>x)})
 })
 // 抖音、TikTok：播放器组件自带这个视频的各档完整文件。只在用户打开菜单时读取当前播放器对应的一条，不碰账号数据
 const clips=/(^|\.)(?:douyin|tiktok)\.com$/.test(location.hostname)
 const postId=v=>{
  const mark=v.closest('[data-e2e-vid]')?.getAttribute('data-e2e-vid')
  if(/^\d{10,25}$/.test(mark||''))return mark
  for(let e=v;e;e=e.parentElement){const m=/^xgwrapper-\d+-(\d{10,25})$/.exec(e.id||'');if(m)return m[1]}
 }
 const isPost=x=>Array.isArray(x?.video?.bitRateList)||Array.isArray(x?.video?.bitrateInfo)
 function postOf(v){
  const id=postId(v)||/\/video\/(\d{10,25})/.exec(location.pathname)?.[1],fits=x=>isPost(x)&&(!id||String(x.awemeId||x.id)===id)
  let el=v,key
  for(let i=0;el&&i<12&&!key;i++){key=Object.keys(el).find(k=>k.startsWith('__reactFiber$'));if(!key)el=el.parentElement}
  let f=key&&el[key]
  for(let i=0;f&&i<80;i++,f=f.return){
   const p=f.memoizedProps
   if(!p||typeof p!=='object')continue
   for(const k of Object.keys(p).slice(0,200)){const x=p[k];if(x&&typeof x==='object'&&fits(x))return x}
  }
  const text=document.getElementById('__UNIVERSAL_DATA_FOR_REHYDRATION__')?.textContent
  if(id&&text&&text.length<8e6){const x=JSON.parse(text).__DEFAULT_SCOPE__?.['webapp.video-detail']?.itemInfo?.itemStruct;if(fits(x))return x}
 }
 function packPost(x){
  const link=u=>typeof u==='string'?u:u?.src
  const files=x.video.bitRateList?x.video.bitRateList.slice(0,80).filter(b=>b?.format==='mp4').map(b=>({width:b.width,height:b.height,codec:b.isH265===0||b.isH265===false?'h264':b.isH265===1||b.isH265===true?'h265':'',fps:b.fps,size:Number(b.dataSize),urls:(Array.isArray(b.playAddr)?b.playAddr:[]).slice(0,4).map(link)}))
   :x.video.bitrateInfo.slice(0,80).map(b=>({width:b?.PlayAddr?.Width,height:b?.PlayAddr?.Height,codec:/^h26[45]/.exec(b?.CodecType||'')?.[0]||'',fps:b?.FPS,size:Number(b?.PlayAddr?.DataSize),urls:(b?.PlayAddr?.UrlList||[]).slice(0,4)}))
  // 抖音的时⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠长是毫秒，TikTok 是秒
  return {id:String(x.awemeId||x.id||''),seconds:x.video.bitRateList?x.video.duration/1000:Number(x.video.duration),title:String(x.desc||'').slice(0,200),files}
 }
 if(clips)window.addEventListener('flux-post',e=>{
  let found=null
  try{const v=e.composedPath()[0],x=v?.tagName==='VIDEO'&&postOf(v);if(x)found=packPost(x)}catch{}
  post({post:found})
 },true)
 const douyu=/(^|\.)douyu\.com$/.test(location.hostname),rooms=/(^|\.)douyin\.com$/.test(location.hostname)
 let roomPlay
 const keepRoom=j=>{const d=j?.data;if(typeof d?.rtmp_url==='string'&&typeof d.rtmp_live==='string'&&d.rtmp_live&&/^https?:/.test(d.rtmp_url))roomPlay={room:String(d.room_id||''),url:d.rtmp_url.replace(/\/$/,'')+'/'+d.rtmp_live}}
 const roomURL=u=>{try{return /\/getH5Play(?:V\d+)?\/\d+$/.test(new URL(u).pathname)}catch{return false}}
 function roomOf(){
  const v=[...document.querySelectorAll('video')].sort((a,b)=>b.clientWidth*b.clientHeight-a.clientWidth*a.clientHeight)[0]
  let el=v,key
  for(let i=0;el&&i<12&&!key;i++){key=Object.keys(el).find(k=>k.startsWith('__reactFiber$'));if(!key)el=el.parentElement}
  let f=key&&el[key]
  for(let i=0;f&&i<120;i++,f=f.return){
   const r=f.memoizedProps?.value?.store?.roomStore?.roomInfo
   if(r?.room?.stream_url||r?.web_stream_url)return r
  }
 }
 if(douyu||rooms)window.addEventListener('message',e=>{
  if(e.source!==window||e.data?.fluxRoom!==1)return
  let rows=[],title=''
  try{
   if(douyu&&roomPlay)rows=[{name:'',url:roomPlay.url}]
   else if(rooms){
    const r=roomOf(),m=[r?.room?.stream_url,r?.web_stream_url].map(x=>x?.hls_pull_url_map).find(x=>x&&Object.keys(x).length)||{}
    title=String(r?.room?.title||'').slice(0,200)
    rows=[['FULL_HD1','FULL HD'],['HD1','HD'],['SD1','SD'],['SD2','LD']].filter(([k])=>typeof m[k]==='string').map(([k,name])=>({name,url:m[k]}))
   }
  }catch{}
  post({room:{title,rows}})
 })
 const nativeFetch=window.fetch
 if(nativeFetch)window.fetch=function(...args){
  const promise=Reflect.apply(nativeFetch,this,args)
  try{
   const method=String(args[1]?.method||args[0]?.method||'GET').toUpperCase(),url=absolute(args[0])
   touch(url)
   if(douyu&&roomURL(url))promise.then(r=>r.ok&&r.clone().json().then(keepRoom)).catch(()=>{})
   if(method==='GET'&&url)promise.then(r=>{
    if(bili&&r.ok&&playURL(url))return r.clone().json().then(keepPlay)
    if(!r.ok||!r.body||r.bodyUsed||r.type==='opaque'||skip.test(r.headers.get('content-type')||''))return
    return sample(r.clone(),url)
   }).catch(()=>{})
  }catch{}
  return promise
 }
 const X=window.XMLHttpRequest?.prototype
 if(X){
  const open=X.open,send=X.send,info=new WeakMap()
  X.open=function(method,url,...rest){
   try{info.set(this,{method:String(method).toUpperCase(),url:absolute(url)})}catch{}
   return Reflect.apply(open,this,[method,url,...rest])
  }
  X.send=function(...args){
   const x=info.get(this)
   touch(x?.url)
   if(douyu&&roomURL(x?.url))this.addEventListener('load',()=>{try{if(this.status===200)keepRoom(this.responseType==='json'?this.response:JSON.parse(this.responseText))}catch{}},{once:true})
   if(x?.method==='GET')this.addEventListener('load',()=>{
    try{
     if(bili&&playURL(x.url)){
      if(this.status===200)keepPlay(this.responseType==='json'?this.response:JSON.parse(this.responseText))
      return
     }
     if(this.status<200||this.status>299||skip.test(this.getResponseHeader('content-type')||''))return
     let b
     if(this.responseType===''||this.responseType==='text'){
      const s=this.responseText
      if(!/^\s*(?:\ufeff)?(?:#EXTM3U|<\?xml|<!--|<MPD)/.test(s.slice(0,64)))return
      b=new TextEncoder().encode(s.slice(0,1048576))
     }else if(this.responseType==='arraybuffer'&&this.response)b=new Uint8Array(this.response,0,Math.min(2097152,this.response.byteLength)).slice()
     else return
     inspect(b,x.url,this.responseURL).catch(()=>{})
    }catch{}
   },{once:true})
   return Reflect.apply(send,this,args)
  }
 }

 // 面板询问⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ YouTube 播放器有哪些画质
 const heights={tiny:144,small:240,medium:360,large:480,hd720:720,hd1080:1080,hd1440:1440,hd2160:2160,highres:4320}
 window.addEventListener('message',e=>{
  if(e.source!==window||e.data?.fluxLevels!==1)return
  let have=[]
  try{have=document.querySelector('#movie_player')?.getAvailableQualityLevels?.()||[]}catch{}
  post({levels:have.map(q=>heights[q]).filter(Boolean)})
 })

 // ----⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ 边播边存 ----
 // 分段取：⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠由 capture.js 建立的同源小播放器，框架名写明自己负责的时间范围
 let part=null
 try{
  const m=window!==window.top&&/^flux-part:(\d+):([\d.]+):([\d.]+|end):([01])$/.exec(window.name)
  if(m)part={index:+m[1],lo:+m[2],hi:m[3]==='end'?Infinity:+m[3],strict:m[4]==='1'}
 }catch{}
 let armed=false,wanted=0
 try{
  const key=part?'flux-parts':'flux-capture',v=JSON.parse(sessionStorage.getItem(key)||'null')
  if(!part)sessionStorage.removeItem(key)
  armed=!!v&&Date.now()-v.t<60000
  wanted=Number(v?.height)||0
 }catch{}
 const classes=[window.MediaSource,window.ManagedMediaSource].filter(Boolean)
 if(!armed||!classes.length||!window.SourceBuffer)return
 const send=data=>{if(!part)return post(data);try{window.parent.postMessage({flux:1,part:part.index,...data},location.origin)}catch{}}
 const LIMIT=2*1024**3,sources=[],owner=new WeakMap()
 let total=0,over=false,timer
 // 记住每个⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ MediaSource 接到哪个播放地址，用来区分片头广告和正片
 const links=new Map(),make=URL.createObjectURL
 URL.createObjectURL=function(o){
  const u=Reflect.apply(make,this,arguments)
  if(!over&&classes.some(C=>o instanceof C))links.set(u,o)
  return u
 }
 const player=()=>[...document.querySelectorAll('video')].filter(v=>v.currentSrc||v.srcObject).sort((a,b)=>b.clientWidth*b.clientHeight-a.clientWidth*a.clientHeight)[0]
 // YouTube 播放器在广告期间带这两个标记
 const advert=v=>!!v?.closest('.ad-showing,.ad-interrupting')
 const place=()=>location.pathname+'?'+(new URLSearchParams(location.search).get('v')||'')
 // 静音快进⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠：播放器会按播放位置提前取数据，快进后只受网速限制。结束时恢复原状
 let fast=null,jumped=0
 function hurry(v){
  if(fast?.v!==v){calm();fast={v,rate:v.playbackRate,muted:v.muted}}
  // 按缓冲余⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠量调速：冲过未取到的部分会让播放器跳段
  let ahead=0
  const now=v.currentTime,b=v.buffered
  for(let i=0;i<b.length;i++)if(b.start(i)<=now+0.3&&b.end(i)>now)ahead=b.end(i)-now
  // YouTube 会按倍速估算带宽并降低画质，所以分段取时保持原速，直接跳到缓冲末尾附近
  if(part){
   try{
    v.muted=true
    // 缓冲较少⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的播放器到不了 14 秒，隔 3 秒也往前跳一次
    if(!v.seeking&&(ahead>14||ahead>6&&Date.now()-jumped>3000)){v.currentTime=now+ahead-(ahead>14?8:3);jumped=Date.now()}
   }catch{}
   return
  }
  const rate=Math.max(1,Math.min(16,Math.round(ahead)))
  try{v.muted=true;if(v.playbackRate!==rate)v.playbackRate=rate}catch{}
 }
 function calm(rewind){
  const f=fast;fast=null
  if(!f)return
  try{
   if(rewind){f.v.pause();if(!part)f.v.currentTime=0}
   f.v.playbackRate=f.rate;f.v.muted=f.muted
  }catch{}
 }
 // YouTube 自动画质可能在快进时降低，固定为用户刚才看的那一档
 let pinned=false
 function pin(){
  if(pinned||!wanted)return
  const p=document.querySelector('#movie_player')
  if(typeof p?.setPlaybackQualityRange!=='function')return
  try{
   const q=Object.keys(heights).sort((a,b)=>Math.abs(heights[a]-wanted)-Math.abs(heights[b]-wanted))[0],have=p.getAvailableQualityLevels?.()||[]
   if(!have.length)return
   if(have.includes(q))p.setPlaybackQualityRange(q,q)
  }catch{}
  pinned=true
 }
 const started=Date.now(),home=place(),tries=new Map()
 // 网站可能⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠从上次看到的位置续播，或中途跳过一段：自动回到缺少的位置补上
 function refill(v,gap,lo,hi){
  if(v.paused&&!v.ended&&(part||Date.now()-started<20000))v.play().catch(()=>{})
  if(!gap||v.seeking)return
  const [a,b]=gap,now=v.currentTime
  if(now>=a-1&&now<b&&!v.ended)return
  // 开头缺失⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠立即补；中间缺失等后面都存好或播完再补
  if(a>lo&&!v.ended&&now<hi-1.5&&now<b)return
  const key=Math.round(a),n=tries.get(key)||0
  if(n>=4)return
  tries.set(key,n+1)
  v.currentTime=Math.max(0,a-0.5)
  if(v.paused)v.play().catch(()=>{})
 }
 function finish(state,extra){
  if(over)return
  over=true;clearInterval(timer);calm(state==='done')
  send({capture:state,...extra})
  for(const s of sources)for(const t of s.tracks)t.parts=[]
 }
 // 已覆盖的⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠播放时间：累计每次写入后的缓冲区间，播放器之后清掉也不影响
 function cover(t){
  let r
  try{r=t.sb.buffered}catch{return}
  for(let i=0;i<r.length;i++)if(r.end(i)>t.floor)t.cover.push([Math.max(t.floor,r.start(i)),r.end(i)])
  // 画质升高⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠后的第一批数据已到：之前的低画质范围交给 capture.js 另取
  if(t.risen&&t.cover.length){
   t.risen=false
   const from=part.lo
   part.lo=Math.min(...t.cover.map(x=>x[0]))
   send({capture:'low',upto:part.lo,from})
  }
  t.cover.sort((a,b)=>a[0]-b[0])
  const out=[]
  for(const x of t.cover){
   const last=out.at(-1)
   if(last&&x[0]<=last[1]+0.3)last[1]=Math.max(last[1],x[1])
   else out.push([...x])
  }
  t.cover=out
 }
 for(const C of classes){
  const add=C.prototype.addSourceBuffer
  if(!Object.hasOwn(C.prototype,'addSourceBuffer'))continue
  C.prototype.addSourceBuffer=function(mime){
   const sb=Reflect.apply(add,this,arguments)
   if(!over){
    let s=sources.find(x=>x.ms===this)
    if(!s)sources.push(s={ms:this,tracks:[]})
    const t={sb,mime:String(mime),parts:[],size:0,marks:[],offset:undefined,cover:[],floor:0,risen:false}
    s.tracks.push(t);owner.set(sb,t)
    sb.addEventListener('updateend',()=>{if(!over)cover(t)})
   }
   return sb
  }
 }
 // 初始化段⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠里的画面面积；不是初始化段时返回 0
 function area(data){
  const u=new Uint8Array(data.buffer||data,data.byteOffset||0,Math.min(data.byteLength,4000)),two=i=>u[i]*256+u[i+1]
  if(ascii(u.subarray(4,8))==='ftyp'){
   for(let i=8;i+32<u.length;i++)if(/^(?:avc[13]|hvc1|hev1|av01|vp09)$/.test(ascii(u.subarray(i,i+4)))&&two(i+28)&&two(i+30))return two(i+28)*two(i+30)
  }else if(u[0]===0x1a&&u[1]===0x45){
   let w=0,h=0
   for(let i=4;i+3<u.length;i++){
    if(!w&&u[i]===0xb0&&u[i+1]===0x82)w=two(i+2)
    else if(w&&!h&&u[i]===0xba&&u[i+1]===0x82)h=two(i+2)
   }
   return w*h
  }
  return 0
 }
 let best=0
 // 画质中途⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠降低：只交出降低前的部分，由 capture.js 另开播放器从断点重取
 function lowered(t,data){
  const n=/^video/.test(t.mime)?area(data):0
  if(!n)return false
  if(n>=best*0.9){
   // 开头是低⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠画质、随后升高：丢掉低画质画面，只保留升高后的部分
   if(part?.strict&&best&&n>best*1.1&&(t.size||t.risen)){
    t.floor=Math.max(t.floor,...t.cover.map(x=>x[1]))
    if(t.floor<part.hi-1){
     t.mime=t.marks.findLast(x=>x.mime)?.mime||t.mime
     total-=t.size;t.parts=[];t.size=0;t.marks=[];t.offset=undefined;t.cover=[];t.risen=true
    }
   }
   best=Math.max(best,n);return false
  }
  if(!part?.strict)return false
  const s=sources.find(x=>x.tracks.includes(t)),tracks=s.tracks.filter(x=>x.size)
  const upto=Math.min(...s.tracks.map(x=>x.cover.find(([a,b])=>a<=part.lo+0.1&&b>part.lo)?.[1]??part.lo))
  finish('done',{upto:Math.max(part.lo,upto-0.05),...packed(s.ms.duration,tracks)})
  return true
 }
 const packed=(end,tracks)=>({area:best,info:{ms:Math.round(end*1000),tracks:tracks.map(t=>({mime:t.mime,size:t.size,marks:t.marks}))},payload:new Blob(tracks.flatMap(t=>t.parts))})
 const S=SourceBuffer.prototype,append=S.appendBuffer,abort=S.abort,change=S.changeType
 S.appendBuffer=function(data){
  const t=owner.get(this)
  if(!t||over||lowered(t,data))return Reflect.apply(append,this,arguments)
  const offset=this.timestampOffset,copy=new Blob([data])
  const result=Reflect.apply(append,this,arguments)
  if(offset!==t.offset){t.offset=offset;t.marks.push({at:t.size,offset})}
  t.parts.push(copy);t.size+=copy.size;total+=copy.size
  if(total>LIMIT)finish('limit')
  return result
 }
 S.abort=function(){
  const t=owner.get(this)
  if(t&&!over&&t.size&&t.marks.at(-1)?.at!==t.size)t.marks.push({at:t.size,offset:this.timestampOffset}),t.offset=this.timestampOffset
  return Reflect.apply(abort,this,arguments)
 }
 if(change)S.changeType=function(mime){
  const t=owner.get(this),r=Reflect.apply(change,this,arguments)
  if(t&&!over)t.marks.push({at:t.size,offset:this.timestampOffset,mime:String(mime)})
  return r
 }
 document.addEventListener('encrypted',()=>finish('protected'),true)
 // 两段交界⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠处不留余量，保证下一段从包含交界点的分段开始
 function gaps(list,lo,hi,end){
  const out=[]
  let at=lo
  for(const [a,b] of list){
   if(b<=lo)continue
   if(a>=hi)break
   if(a-at>(at>lo?0.35:lo?0.05:1))out.push([at,a])
   at=Math.max(at,b)
  }
  if(hi-at>(hi===end?1:0.05))out.push([at,hi])
  return out
 }
 let grown=0,grownAt=0
 timer=setInterval(()=>{
  if([...document.querySelectorAll('video')].some(v=>v.mediaKeys))return finish('protected')
  if(total&&place()!==home)return finish('moved')
  const v=player()
  pin()
  if(part&&v){v.muted=true;if(v.paused&&!v.ended)v.play().catch(()=>{})}
  if(advert(v)){calm();return send({capture:'state',bytes:total,percent:0,ad:true})}
  const current=v&&(links.get(v.currentSrc)||v.srcObject)
  const ready=sources.filter(x=>x.tracks.some(t=>t.size)&&Number.isFinite(x.ms.duration)&&x.ms.duration>0)
  const s=ready.find(x=>x.ms===current)||(sources.some(x=>x.ms===current)?undefined:ready.sort((a,b)=>b.ms.duration-a.ms.duration)[0])
  if(!s)return send({capture:'state',bytes:total,percent:0})
  if(s.ms===current)hurry(v)
  const end=s.ms.duration,tracks=s.tracks.filter(t=>t.size)
  const lo=part?part.lo:0,hi=Math.min(end,part?part.hi:end)
  const missing=tracks.map(t=>gaps(t.cover,lo,hi,end))
  if(total!==grown){grown=total;grownAt=Date.now()}
  const worst=Math.max(...missing.map(m=>m.reduce((n,[a,b])=>n+b-a,0)))
  // 片尾可能⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠只写入了半个分段，等数据停下来再结束
  if(worst>0||tracks.some(t=>t.sb.updating)||hi===end&&Date.now()-grownAt<800){
   const gap=missing.flat().sort((a,b)=>a[0]-b[0])[0]
   if(s.ms===current)refill(v,gap,lo,hi)
   return send({capture:'state',bytes:total,percent:Math.min(99,Math.floor(100*(1-worst/(hi-lo)))),gap})
  }
  finish('done',packed(end,tracks))
 },250)
 window.addEventListener('message',e=>{if(e.source===window&&e.data?.fluxStop===1)finish('stopped')})
 window.addEventListener('pagehide',()=>finish('stopped'))
 send({capture:'state',bytes:0,percent:0})
})()
