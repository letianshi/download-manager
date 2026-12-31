// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// Pars⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠e only the representation metadata. Never send the page's cookies to a media tool.
function fluxQualities(text,kind){
 const rows=new Map()
 function add(w,h){
  w=Number(w);h=Number(h)
  if(Number.isInteger(h)&&h>0&&h<=16384&&Number.isInteger(w)&&w>0&&w<=32768)
   rows.set(h,{height:h,width:w,label:Math.min(w,h)+'p · '+w+'×'+h})
 }
 if(kind==='HLS'&&text.trimStart().startsWith('#EXTM3U')){
  for(const line of text.split(/\r?\n/)){
   if(!line.startsWith('#EXT-X-STREAM-INF:'))continue
   const pair=/[:,]\s*RESOLUTION=(\d+)x(\d+)/i.exec(line)
   if(pair)add(pair[1],pair[2])
  }
 }else if(kind==='DASH'&&!/<!DOCTYPE|<!ENTITY/i.test(text)){
  const xml=new DOMParser().parseFromString(text,'application/xml')
  if(xml.documentElement.localName!=='MPD'||xml.getElementsByTagNameNS('*','ContentProtection').length)return []
  for(const el of xml.getElementsByTagNameNS('*','Representation')){
   const get=k=>el.getAttribute(k)||el.parentElement?.getAttribute(k)
   if(!/audio|image/.test(get('mimeType')||get('contentType')||''))add(get('width'),get('height'))
  }
 }
 return [...rows.values()].sort((a,b)=>b.height-a.height)
}
// 从清单内⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠容得出：是否受版权保护、主清单包含的子清单、总时长
function listInfo(item){
 const {text,url,kind}=item,children=new Set()
 if(kind==='DASH')return {children,locked:/<(?:\w+:)?ContentProtection\b/.test(text),seconds:0}
 const base=item.final||url,add=raw=>{try{children.add(new URL(raw,base).href)}catch{}}
 let seconds=0
 const master=text.includes('#EXT-X-STREAM-INF')
 for(const raw of text.split(/\r?\n/)){
  const line=raw.trim()
  if(line.startsWith('#EXTINF:'))seconds+=parseFloat(line.slice(8))||0
  if(!master)continue
  if(line&&!line.startsWith('#'))add(line)
  const uri=/^#EXT-X-(?:MEDIA|I-FRAME-STREAM-INF):.*[:,]URI="([^"]+)"/.exec(line)?.[1]
  if(uri)add(uri)
 }
 const locked=text.split(/\r?\n/).some(l=>/^#EXT-X-(?:SESSION-)?KEY:/.test(l)&&(/METHOD=SAMPLE-AES/.test(l)||/KEYFORMAT="(?!identity")/.test(l)))
 return {children,locked,seconds}
}
function clock(s){
 s=Math.round(s);const h=Math.floor(s/3600),m=Math.floor(s/60)%60,x=String(s%60).padStart(2,'0')
 return h?h+':'+String(m).padStart(2,'0')+':'+x:m+':'+x
}
// 合并网页⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠中按内容识别的清单：去掉主清单已包含的子清单、跳转后的重复地址和受保护的清单
function mergeLists(candidates,lists,current=''){
 const rows=[...lists].reverse().map(x=>({...x,...listInfo(x)}))
 const drop=new Set()
 let locked=false
 for(const x of rows){
  for(const u of x.children)drop.add(u)
  if(x.final)drop.add(x.final)
  if(x.locked){locked=true;drop.add(x.url)}
 }
 const known=new Map(rows.map(x=>[x.url,x]))
 // 总清单本⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠身没有时长，用它包含的子清单补上
 for(const x of rows)if(!x.seconds)for(const u of x.children)x.seconds=Math.max(x.seconds,known.get(u)?.seconds||0)
 const out=candidates.filter(x=>!drop.has(x.url)).map(x=>known.has(x.url)?{...x,kind:known.get(x.url).kind,seconds:known.get(x.url).seconds}:x)
 // 播放器在⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠按清单分段播放时，嗅探到的零散媒体文件只是其中的分段
 if(rows.length&&/^blob:/.test(current))for(let i=out.length-1;i>=0;i--)if(out[i].kind==='视频'&&!out[i].declared)out.splice(i,1)
 const extra=rows.filter(x=>!drop.has(x.url)&&!out.some(y=>y.url===x.url)).map(x=>({url:x.url,kind:x.kind,mime:x.kind,seconds:x.seconds}))
 return {list:[...extra,...out],locked}
}
// 推特同一⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠页有很多视频：地址和封面里都带媒体编号
function twimgId(raw){
 try{
  const u=new URL(raw)
  if(!/(^|\.)twimg\.com$/.test(u.hostname))return
  return u.pathname.match(/^\/(?:ext_tw_video|amplify_video|tweet_video)(?:_thumb)?\/([\w-]+)/)?.[1]
 }catch{}
}
// 只留下属⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠于这个播放器的来源；认不出时把时长相符的排在前面
function ownVideo(list,v){
 const id=twimgId(v.currentSrc)||twimgId(v.poster)
 if(id){
  const seen=new Set()
  return list.filter(x=>{
   const other=twimgId(x.url),path=x.url.split('?')[0]
   if(other&&(other!==id||/\/(?:mp4a|aud)\//.test(path))||seen.has(path))return false
   seen.add(path);return true
  })
 }
 const near=x=>x.seconds>0&&Number.isFinite(v.duration)&&Math.abs(x.seconds-v.duration)<=Math.max(1,v.duration*0.01)
 return list.map((x,i)=>[x,i]).sort((a,b)=>near(b[0])-near(a[0])||a[1]-b[1]).map(x=>x[0])
}
// 分清单里⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠没有画质信息时，从地址中的「宽x高」得出
function pathSize(raw){
 try{
  const m=new URL(raw).pathname.match(/\/(\d{3,5})x(\d{3,5})\//)
  return m?Math.min(m[1],m[2])+'p · '+m[1]+'×'+m[2]:''
 }catch{return ''}
}
async function fluxChoices(item,tabId){
 if(!['HLS','DASH'].includes(item.kind))return []
 const seen=typeof fluxLists==='undefined'?null:fluxLists.get(item.url)
 const text=seen?seen.text:await chrome.runtime.sendMessage({manifestURL:item.url,tabId}).catch(()=>'')
 return text?fluxQualities(text,item.kind):[]
}

function directQuality(x,v){
 if(v&&v.currentSrc===x.url&&v.videoWidth&&v.videoHeight)return Math.min(v.videoWidth,v.videoHeight)+'p · '+v.videoWidth+'×'+v.videoHeight
 if(x.label)return x.label
 const u=new URL(x.url)
 const h=u.searchParams.get('height')||u.searchParams.get('quality')||u.pathname.match(/(?:^|[^\d])(\d{3,4})p(?:\D|$)/i)?.[1]
 return /^\d{3,4}p?$/i.test(h||'')?parseInt(h)+'p':'清晰度未知'
}
async function pageOptions(pageURL,tabId){
 const result=await chrome.runtime.sendMessage({pageLevels:true,pageURL,tabId}).catch(()=>null)
 if(result?.levels?.length||result?.site)return {url:pageURL,kind:'PAGE',levels:result.levels||[],title:result.title,seconds:result.seconds,site:result.site}
 const messages={
  login:'站点要求登录或验证，Download Manager 未获取可下载的画质。',
  redirect:'视频页面发生跳转，链接可能失效或需要登录。',
  denied:'站点拒绝访问视频。',limited:'请求过于频繁，请稍后重试。',
  unsupported:'下载引擎没有适配这个网页。',protected:'此视频受版权保护，Download Manager 不会下载。',
  timeout:'画质查询超时，请稍后重试。',ready:'未找到可合并的音视频格式。'
 }
 return {status:result?.status||'bridge',error:result?(messages[result.status]||'未获取完整视频画质，请检查链接及站点访问权限。'):'没有连上 Download Manager，请先打开一次 Download Manager 应用。'}
}
// 交给引擎⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠解析的网页地址。信息流里先找这个视频所在帖子的链接，否则用当前网页
const postPaths=[
 [/(^|\.)(?:x|twitter)\.com$/,/^\/\w+\/status\/\d+/],
 [/(^|\.)instagram\.com$/,/^\/(?:[\w.]+\/)?(?:p|reel|reels|tv)\/(?!audio)[\w-]+/],
 [/(^|\.)tiktok\.com$/,/^\/@[^/]+\/video\/\d+/],
 [/(^|\.)reddit\.com$/,/^\/(?:r|user)\/[^/]+\/comments\/\w+/],
 [/(^|\.)weibo\.com$/,/^\/\d{6,}\/[A-Za-z0-9]{6,}/],
 [/(^|\.)bilibili\.com$/,/^\/video\/(?:BV\w+|av\d+)/],
 [/(^|\.)facebook\.com$/,/^\/(?:reel\/\d+|[^/]+\/videos\/(?:[^/]+\/)?\d+)/]
]
// B 站播放器给出的画面、声音地址。消息可能被网页伪造：只接受 B 站自己的媒体服务器
function trackURL(raw){
 try{
  const u=new URL(raw)
  if(u.protocol==='https:'&&!u.username&&!u.password&&!u.port&&u.href.length<=4000&&/\.m4s$/.test(u.pathname)&&/(^|\.)(?:bilivideo\.com|bilivideo\.cn|akamaized\.net)$/.test(u.hostname))return u.href
 }catch{}
}
const trackNames={127:'8K',125:'HDR',120:'4K',116:'60 帧',112:'高码率',74:'60 帧'}
// 选出与正⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠在播放的视频时长一致的一组，每档画质取 Mac 最容易播放的编码
function trackRows(plays,duration){
 if(!Array.isArray(plays)||!(duration>0))return {rows:[]}
 const play=plays.find(p=>Math.abs(p?.seconds-duration)<=2&&Array.isArray(p.video)&&Array.isArray(p.audio))
 if(!play)return {rows:[]}
 if(play.locked)return {rows:[],locked:true}
 const clean=x=>[...new Set((Array.isArray(x?.urls)?x.urls:[]).map(trackURL).filter(Boolean))].slice(0,3)
 const audio=play.audio.filter(x=>/^mp4a/.test(x?.codecs)&&clean(x).length).sort((a,b)=>(b.bandwidth||0)-(a.bandwidth||0))[0]
 if(play.audio.length&&!audio)return {rows:[]}
 const order=x=>['avc1','hvc1','hev1','av01'].indexOf(String(x?.codecs).slice(0,4)),best=new Map()
 for(const x of play.video){
  const {id,width:w,height:h}=x||{}
  if(![id,w,h].every(n=>Number.isInteger(n)&&n>0&&n<=16384)||order(x)<0||!clean(x).length)continue
  if(!best.has(id)||order(x)<order(best.get(id)))best.set(id,x)
 }
 const rows=[...best.values()].sort((a,b)=>b.id-a.id).map(x=>({
  kind:'TRACKS',id:x.id,height:x.height,codec:x.codecs.slice(0,4),video:clean(x),audio:audio?clean(audio):[],
  label:Math.min(x.width,x.height)+'p'+(trackNames[x.id]?' '+trackNames[x.id]:'')+' · '+x.width+'×'+x.height,
  size:Math.round(((x.bandwidth||0)+(audio?.bandwidth||0))/8*play.seconds)
 }))
 return {rows}
}
// 抖音、TikTok 各档完整文件。消息可能被网页伪造：只接受这两个网站自己的媒体服务器
const clipSite=/(^|\.)(?:douyin|tiktok)\.com$/
const heldClip=raw=>{try{const u=new URL(raw,'https://www.douyin.com');return /(^|\.)douyinvod\.com$/.test(u.hostname)&&(/-prime\./.test(u.hostname)||u.searchParams.get('tk')==='webid')}catch{return false}}
const heldPost=x=>/^\d{10,25}$/.test(x?.id)&&Array.isArray(x.files)&&x.files.some(f=>Array.isArray(f?.urls)&&f.urls.some(heldClip))
function clipURL(raw){
 if(heldClip(raw))return
 try{
  const u=new URL(raw,'https://www.douyin.com')
  if(u.protocol==='https:'&&!u.username&&!u.password&&!u.port&&u.href.length<=4000&&/\/video\/tos\//.test(u.pathname)&&!/\/media-(?:video|audio)-/.test(u.pathname)&&/(^|\.)(?:douyinvod\.com|zjcdn\.com|tiktok\.com|tiktokcdn(?:-[a-z]{2})?\.com)$/.test(u.hostname))return u.href
 }catch{}
}
// 每种尺寸⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠只留一个：先选 H.264（最容易播放），再选画质最好的
function postRows(post,duration){
 if(!post||!Array.isArray(post.files)||duration>0&&post.seconds>0&&Math.abs(post.seconds-duration)>2)return []
 const best=new Map(),whole=n=>Number.isInteger(n)&&n>0&&n<=16384
 for(const x of post.files.slice(0,80)){
  const url=Array.isArray(x?.urls)?x.urls.map(clipURL).find(Boolean):undefined
  if(!url||!whole(x.width)||!whole(x.height)||!['h264','h265'].includes(x.codec))continue
  const key=Math.min(x.width,x.height),old=best.get(key),size=x.size>0?x.size:0
  if(old&&(old.codec<x.codec||old.codec===x.codec&&old.size>=size))continue
  best.set(key,{url,kind:'视频',mime:'video/mp4',codec:x.codec,size,short:key,title:typeof post.title==='string'?post.title.trim():'',label:key+'p'+(x.fps>=50&&x.fps<=240?' '+Math.round(x.fps)+' 帧':'')+' · '+x.width+'×'+x.height})
 }
 return [...best.values()].sort((a,b)=>b.short-a.short)
}
// 这些网站⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的清单要带浏览器状态才能取，独立下载会被拒绝；改由引擎解析网页
// 这些网站⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的清单地址离开播放器就会被拒绝（niconico 403，VK 400），改为解析网页
const engineFirst=/(^|\.)(?:nicovideo\.jp|vk\.com|vk\.ru|vkvideo\.ru)$/
function engineURL(raw){
 try{
  const u=new URL(raw)
  if(u.protocol!=='https:'||u.username||u.password||u.port||u.pathname.length<2||u.href.length>2000)return
  u.hash=''
  return u.href
 }catch{}
}
function enginePageFor(v,href){
 const here=new URL(href),postPath=postPaths.find(x=>x[0].test(here.hostname))?.[1]
 if(!postPath||postPath.test(here.pathname))return engineURL(href)
 const up=el=>el?.parentElement||el?.getRootNode?.().host
 for(let el=up(v),i=0;el&&i<25;el=up(el),i++){
  const links=new Set()
  for(const a of el.querySelectorAll('a[href]')){
   let u
   try{u=new URL(a.href)}catch{continue}
   const hit=u.hostname===here.hostname&&postPath.exec(u.pathname)
   if(hit)links.add(u.origin+u.pathname.slice(0,hit.index+hit[0].length))
  }
  // 同一层里⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠出现多个帖子，无法确定是哪一个
  if(links.size===1)return engineURL([...links][0])
  if(links.size||el.tagName==='ARTICLE')return
 }
 return engineURL(href)
}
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

// Only⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ use visible download links explicitly provided on a supported video page.
function siteDownloads(doc,href){
 if(!mediaPage(href))return []
 const rows=new Map()
 for(const a of doc.querySelectorAll('a[download][href]')){
  if(!a.getClientRects().length||a.closest('[hidden],[inert],[aria-disabled=true]'))continue
  let u
  try{u=new URL(a.href,href)}catch{continue}
  if(u.origin!==new URL(href).origin||u.username||u.password||u.href.length>16000||u.searchParams.has('range'))continue
  const ext=u.pathname.match(/\.(mp4|webm|mov|m4v)$/i)?.[1]?.toLowerCase()
  if(!ext)continue
  const label=(a.innerText+' '+a.download).match(/\b(\d{3,4})p\b/i)?.[1]
  const x={url:u.href,kind:'视频',mime:'video/'+ext,declared:true}
  x.label=label?label+'p':directQuality(x)
  rows.set(x.url,x)
  if(rows.size===12)break
 }
 return [...rows.values()]
}
// Publ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ic media declarations must belong to the current page. Never use an
// embe⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠d URL or a player page as a file, or combine playback fragments here.
function declaredFiles(doc,href){
 const page=mediaPage(href)
 if(!page)return []
 const rows=new Map(),host=new URL(href).hostname
 function add(raw,label){
  if(typeof raw!=='string'||!raw||rows.size>=12)return
  let u
  try{u=new URL(raw,href)}catch{return}
  if(u.protocol!=='https:'||u.port||u.username||u.password||u.href.length>16000)return
  if(u.hostname!==host&&!(page.includes('pornhub.com/')&&/\.phncdn\.com$/.test(u.hostname))&&!(page.includes('youtube.com/')&&/\.googlevideo\.com$/.test(u.hostname)))return
  if(u.search.slice(1).split('&').map(x=>x.split('=')[0]).some(k=>/^(range|start|end|sq|part|segment|once|ticket|access_token)$/i.test(k)))return
  const ext=u.pathname.match(/\.(mp4|m4v|webm|mov|m3u8|mpd)$/i)?.[1]?.toLowerCase()
  if(!ext||/(?:^|\/)(?:init|segment|chunk|frag|part)[-_]?\d*\./i.test(u.pathname))return
  const kind=ext==='m3u8'?'HLS':ext==='mpd'?'DASH':'视频'
  const item={url:u.href,kind,mime:kind==='视频'?'video/'+ext:kind,declared:true,publicMedia:true}
  const h=String(label??'').match(/^(\d{3,4})p?$/i)
  item.label=h?h[1]+'p':directQuality(item)
  rows.set(item.url,item)
 }
 for(const tag of doc.querySelectorAll('meta[property="og:video"],meta[property="og:video:url"],meta[property="og:video:secure_url"],meta[itemprop="contentUrl"],link[itemprop="contentUrl"]')){
  add(tag.content||tag.href)
 }
 for(const tag of doc.querySelectorAll('script[type="application/ld+json"]')){
  if(tag.textContent.length>524288)continue
  let json
  try{json=JSON.parse(tag.textContent)}catch{continue}
  const nodes=Array.isArray(json)?json:json?.['@graph']||[json]
  if(!Array.isArray(nodes))continue
  for(const node of nodes.slice(0,100)){
   if(node?.['@type']!=='VideoObject')continue
   if(node.url&&mediaPage(node.url)!==page)continue
   if(!node.url&&nodes.length!==1)continue
   add(node.contentUrl,node.height)
   if(Array.isArray(node.encoding))for(const f of node.encoding.slice(0,16))add(f?.contentUrl,f?.height)
  }
 }
 return [...rows.values()]
}
// 播放器在⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠页面脚本中列出的各档视频流。只解析 JSON 文本，不执行脚本。
function playerSources(doc,href){
 if(!mediaPage(href)?.startsWith('https://www.pornhub.com/'))return []
 const rows=new Map()
 for(const tag of doc.querySelectorAll('script:not([src])')){
  const text=tag.textContent
  if(text.length>1048576)continue
  const head=/\bvar\s+flashvars_\d+\s*=\s*(?=\{)/.exec(text)
  if(!head)continue
  const from=head.index+head[0].length
  let depth=0,quoted=false,end=0
  for(let i=from;i<text.length;i++){
   const c=text[i]
   if(quoted){if(c==='\\')i++;else if(c==='"')quoted=false}
   else if(c==='"')quoted=true
   else if(c==='{')depth++
   else if(c==='}'&&--depth===0){end=i+1;break}
  }
  let list
  try{list=JSON.parse(text.slice(from,end)).mediaDefinitions}catch{continue}
  if(!Array.isArray(list))continue
  for(const x of list.slice(0,24)){
   const h=Number(x?.quality)
   if(x?.format!=='hls'||typeof x.videoUrl!=='string'||!Number.isInteger(h)||h<100||h>4320)continue
   let u
   try{u=new URL(x.videoUrl)}catch{continue}
   if(u.protocol!=='https:'||u.port||u.username||u.password||u.href.length>16000||!/\.phncdn\.com$/.test(u.hostname))continue
   rows.set(h,{url:u.href,kind:'HLS',mime:'HLS',declared:true,publicMedia:true,player:true,label:h+'p'})
  }
 }
 return [...rows.entries()].sort((a,b)=>b[0]-a[0]).map(x=>x[1])
}
function independentSources(doc,href){
 const rows=new Map()
 for(const item of [...playerSources(doc,href),...declaredFiles(doc,href),...siteDownloads(doc,href)])rows.set(item.url,item)
 return [...rows.values()].slice(0,16)
}
function offerLabel(x){
 return [x.label,x.kind==='视频'?x.mime.slice(6).toUpperCase():x.kind].join(' · ')
}
