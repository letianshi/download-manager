// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// 视频下载面板：
// - 视频⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠开始播放后出现在播放器右上角；
// - 可以拖到别处，位置按网站记住；
// - 先显⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠示可选画质、格式以及已知大小；
// - 可以隐藏本页面板，或把当前网站加入不显示列表。
const revision='6c7473fb00aff6741f8c'
const panels=new Map()
const panelResize=new ResizeObserver(()=>schedule())
let panelOptions={},mini=false,enabled=true,skipSites=[],positions={},hiddenHere=/^flux-part:/.test(window.name)
const site=location.hostname
const say=s=>typeof fluxSay==='function'?fluxSay(s):s
// 面板的书⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠写方向跟界面语言走，不跟网页走
const direction=typeof fluxMessage==='function'&&fluxMessage('@@bidi_dir')==='rtl'?'rtl':'ltr'
// YouTube 分段快取时同时开几个小播放器
let partCount=3
// 点击后直接下载不超过这个高度的最高一档；0 表示每次选择。点右侧的箭头总会列出全部
let pickHeight=0
const validPick=n=>[480,720,1080,1440,2160,16384].includes(n)?n:0
const validCount=n=>Number.isInteger(n)&&n>=1&&n<=6?n:3
chrome.storage.local.get(['overlay','panelSkip','panelPos','panelMini','panelOptions','partCount','pickHeight']).then(v=>{
 partCount=validCount(v.partCount);pickHeight=validPick(v.pickHeight)
 panelOptions=v.panelOptions||{};mini=v.panelMini===true;enabled=v.overlay!==false;skipSites=v.panelSkip||[];positions=v.panelPos||{};sync()
})
chrome.storage.onChanged.addListener((d,area)=>{
 if(area!=='local')return
 if(d.panelOptions){
  panelOptions=d.panelOptions.newValue||{}
  for(const p of panels.values())p.menu.hidden=true
 }
 if(d.pickHeight)pickHeight=validPick(d.pickHeight.newValue)
 if(d.partCount)partCount=validCount(d.partCount.newValue)
 if(d.panelMini)mini=d.panelMini.newValue===true
 if(d.overlay)enabled=d.overlay.newValue!==false
 if(d.panelSkip)skipSites=d.panelSkip.newValue||[]
 if(d.panelPos)positions=d.panelPos.newValue||{}
 sync()
})
const skipped=()=>skipSites.some(s=>site===s||site.endsWith('.'+s))
const panelCSS=`
:host{all:initial}
.bar{display:flex;align-items:center;gap:6px;height:26px;padding:0 4px 0 6px;background:linear-gradient(#fdfdfd,#e4ebf3);border:1px solid #8ea4bd;border-radius:3px;box-shadow:0 1px 4px #0004;font:12px -apple-system,system-ui,sans-serif;color:#1d2f45;cursor:pointer;user-select:none;white-space:nowrap}
.bar.mini:not(.feedback) .label{display:none}
.bar:hover{background:linear-gradient(#fff,#d6e6f7);border-color:#5d86b3}
.bar.drag{cursor:grabbing}
svg{width:16px;height:16px;flex:none}
.more{font-size:9px;color:#4c6480;padding:0 2px}
.close{width:16px;height:16px;line-height:15px;text-align:center;border-radius:2px;color:#6b7f96;font-size:13px;visibility:hidden}
.bar:hover .close{visibility:visible}
.close:hover{background:#c9d6e5;color:#1d2f45}
.menu{max-height:min(50vh,340px);overflow:auto;position:absolute;top:29px;right:0;min-width:250px;max-width:420px;background:#fff;border:1px solid #8ea4bd;box-shadow:0 3px 10px #0004;font:12px -apple-system,system-ui,sans-serif;color:#1d2f45;padding:3px 0}
.item{display:flex;justify-content:space-between;gap:14px;padding:5px 10px;cursor:pointer;white-space:nowrap}
.item:hover{background:#3875d7;color:#fff}
.item small{color:inherit;opacity:.7;overflow:hidden;text-overflow:ellipsis;max-width:180px}
.note{padding:5px 10px;color:#6b7f96;white-space:normal}
.sep{height:1px;background:#dde3ea;margin:3px 0}
`
const icon='<svg viewBox="0 0 16 16"><circle cx="8" cy="8" r="7.3" fill="#2f8f3a"/><path d="M8 3.2v6.2M5 7l3 3 3-3" stroke="#fff" stroke-width="1.9" fill="none" stroke-linecap="round" stroke-linejoin="round"/><path d="M4.4 12h7.2" stroke="#fff" stroke-width="1.6" stroke-linecap="round"/></svg>'
function mb(n){return !(n>0)?'':n<1048576?Math.max(1,Math.round(n/1024))+' KB':n>=1073741824?(n/1073741824).toFixed(1)+' GB':(n/1048576).toFixed(n<10485760?1:0)+' MB'}
function postName(v){
 if(!/^(?:\(\d+\+?\)\s*)?(?:微博正文(?: - 微博)?|微博|Instagram|X|Home ?\/ ?X|Facebook|Threads)$/i.test(document.title.trim()))return
 for(let el=v,i=0;el&&i<25;el=el.parentElement,i++){
  const box=[...el.querySelectorAll('[class*=wbtext],[data-testid=tweetText],h1')].find(x=>x.innerText?.trim().length>1)
  if(box)return box.innerText.replace(/\s+/g,' ').trim().slice(0,80)
  if(el.localName==='article')return
 }
}
function describe(x,v){
 const tail=(()=>{try{return decodeURIComponent(new URL(x.url).pathname.split('/').pop()||'')}catch{return ''}})()
 if(x.player)return [x.label+' · MP4','播放器视频流']
 if(x.kind==='HLS'||x.kind==='DASH')return [pathSize(x.url)?pathSize(x.url)+' · MP4':x.kind+' 流 · 合并为 MP4',twimgId(x.url)&&/\/(?:avc1|hvc1|hevc|av01)\//.test(x.url)?'仅画面，刷新网页可取完整视频':x.seconds>0?'时长 '+clock(x.seconds):tail]
 const type=(x.mime||'').startsWith('video/')?x.mime.slice(6).toUpperCase():(tail.split('.').pop()||'视频').toUpperCase()
 const dims=directQuality(x,v)
 return [[type,dims,mb(x.size)].filter(Boolean).join(' · '),tail]
}
function mergeSources(list,sources,current){
 const entries=new Map(list.map(x=>[x.url,x]))
 for(const source of sources){
  if(!source.src)continue
  let u
  try{u=new URL(source.src)}catch{continue}
  if(!/^https?:$/.test(u.protocol)||u.username||u.password||u.href.length>16000)continue
  const mime=(source.type||'').split(';')[0].trim().toLowerCase()
  const kind=/mpegurl/.test(mime)||/\.m3u8$/i.test(u.pathname)?'HLS':/dash\+xml/.test(mime)||/\.mpd$/i.test(u.pathname)?'DASH':'视频'
  if(kind==='视频'&&mime&&!mime.startsWith('video/'))continue
  const existing=entries.get(u.href)
  const raw=(source.label||'').trim().slice(0,36)
  const label=/^\d{3,4}$/.test(raw)?raw+'p':raw
  entries.set(u.href,{url:u.href,kind,mime,...existing,label,declared:true})
 }
 return [...entries.values()].sort((a,b)=>Number(b.url===current)-Number(a.url===current)||Number(!!b.declared)-Number(!!a.declared)).slice(0,30)
}
function includedVideo(x,options){
 const types=options.formats||[]
 const stream=x.kind==='HLS'||x.kind==='DASH'||x.kind==='FLV'
 if(!stream&&x.size>0&&x.size<1024*(options.min||0))return false
 if(!types.length)return true
 if(stream)return types.includes(x.kind.toLowerCase())||types.includes(x.kind==='HLS'?'m3u8':x.kind==='FLV'?'flv':'mpd')
 const ext=/\.([a-z0-9]+)$/i.exec(new URL(x.url).pathname)?.[1]?.toLowerCase()
 const mime=x.mime?.split('/')[1]?.toLowerCase()
 return types.includes(ext)||types.includes(mime)||types.includes(({quicktime:'mov','x-matroska':'mkv','x-msvideo':'avi',ogg:'ogv'})[mime])
}
let theater=null
function leaveTheater(){
 if(!theater)return
 const {video,styles,controls}=theater
 theater=null
 if(video.matches(':popover-open'))video.hidePopover()
 video.removeAttribute('popover')
 for(const [key,value,priority] of styles)video.style.setProperty(key,value,priority)
 video.controls=controls
 schedule()
}
async function expandVideo(video){
 if(document.fullscreenElement){await document.exitFullscreen();return}
 if(theater){leaveTheater();return}
 try{await video.requestFullscreen();return}catch{}
 if(!video.isConnected||video.hasAttribute('popover')||!video.showPopover)return
 const style={position:'fixed',top:'0',left:'0',width:'100vw',height:'100vh','max-width':'none','max-height':'none',margin:'0',padding:'0',border:'0',background:'black','object-fit':'contain',transform:'none'}
 theater={video,styles:Object.keys(style).map(k=>[k,video.style.getPropertyValue(k),video.style.getPropertyPriority(k)]),controls:video.controls}
 try{
  video.popover='manual'
  for(const [key,value] of Object.entries(style))video.style.setProperty(key,value,'important')
  video.controls=true
  video.showPopover()
  schedule()
 }catch{leaveTheater()}
}
const engineSeen=new Map(),diagnosis={}
async function engineOptions(url){
 const old=engineSeen.get(url)
 if(old&&Date.now()-old.t<300000)return old.item
 const item=await pageOptions(url)
 if(!item.error){engineSeen.set(url,{t:Date.now(),item});if(engineSeen.size>20)engineSeen.delete(engineSeen.keys().next().value)}
 return item
}
const hostOf=raw=>{try{return new URL(raw).hostname}catch{return '?'}}
// 只写网站⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠主机名、路径形状和播放器状态；不含 Cookie、完整链接、标题
function diagnosticText(v){
 const shape=location.pathname.split('/').map(p=>!p||/^[a-z]{1,12}$/.test(p)?p:'*').join('/')
 const lists=typeof fluxLists==='undefined'?[]:[...fluxLists.values()]
 const src=v.currentSrc
 return ['Download Manager 诊断 '+chrome.runtime.getManifest().version,
  '时间 '+new Date().toISOString().slice(0,16),
  '网站 '+location.hostname+shape+(window===window.top?'':'（嵌入框架）'),
  '播放器 '+(src.startsWith('blob:')?'blob':src?hostOf(src):v.srcObject?'srcObject':'无')+' '+v.videoWidth+'×'+v.videoHeight+' 时长 '+(Number.isFinite(v.duration)?Math.round(v.duration):v.duration)+' 状态 '+v.readyState+(v.error?' 错误 '+v.error.code:''),
  '加密 '+(diagnosis.locked?'是':'否')+' · 页面视频 '+document.querySelectorAll('video').length+'+'+(allVideos().length-document.querySelectorAll('video').length)+' · 框架 '+document.querySelectorAll('iframe').length,
  '清单 '+lists.length+' · 总清单 '+lists.filter(x=>x.text.includes('#EXT-X-STREAM-INF')).length+' · 来源 '+([...new Set(lists.map(x=>x.kind+'@'+hostOf(x.url)))].slice(0,8).join(', ')||'无'),
  '候选 '+([...new Set(diagnosis.candidates||[])].slice(0,8).join(', ')||'无')+' · 被设置过滤 '+(diagnosis.filtered||0),
  '引擎 '+(diagnosis.engine||'未查询')+' · 清晰度 '+(diagnosis.sharp?'有':'无')+(diagnosis.problem?' · '+diagnosis.problem:''),
  '边播边存 '+(typeof fluxCapture==='undefined'?'不可用':fluxCapture.status||(fluxCapture.active?'进行中 '+fluxCapture.percent+'%':'未使用'))].join('\n')
}
async function copyReport(v){
 const text=typeof fluxSayReport==='function'?fluxSayReport(diagnosticText(v)):diagnosticText(v)
 try{await navigator.clipboard.writeText(text);return true}catch{}
 const t=document.createElement('textarea')
 t.value=text;t.style.cssText='position:fixed;opacity:0';document.documentElement.append(t);t.select()
 const ok=document.execCommand('copy');t.remove();return ok
}
function makePanel(v){
 const holder=document.createElement('flux-video-panel')
 holder.style.cssText='direction:'+direction+';all:initial;position:fixed;z-index:2147483647;display:none'
 const root=holder.attachShadow({mode:'closed'})
 root.innerHTML=`<style>${panelCSS}</style><div class="bar" title="${say('Download Manager：下载此视频')}">${icon}<span class="label">${say('下载此视频')}</span><span class="more">▼</span><span class="close" title="${say('隐藏面板')}">✕</span></div><div class="menu" hidden></div>`
 const bar=root.querySelector('.bar'),label=root.querySelector('.label'),menu=root.querySelector('.menu'),close=root.querySelector('.close')
 function accessible(el,name){
  el.tabIndex=0
  el.setAttribute('role','button')
  el.setAttribute('aria-label',say(name))
  el.addEventListener('keydown',e=>{
   if(!e.isTrusted||e.repeat||!['Enter',' '].includes(e.key))return
   e.preventDefault();e.stopPropagation()
   if(el===bar){if(menu.hidden)choose();else menu.hidden=true}
   else{menu.hidden=true;bar.focus();el.activateChoice()}
  })
 }
 accessible(bar,'下载此视频')
 // 结果用旁白念出来
 const live=document.createElement('div');live.setAttribute('role','status');live.style.cssText='position:absolute;width:1px;height:1px;overflow:hidden;clip-path:inset(50%)';root.append(live)
 bar.addEventListener('click',e=>{
  if(!e.isTrusted||e.detail!==0||e.composedPath().includes(close))return
  if(menu.hidden)choose();else menu.hidden=true
 })
 bar.setAttribute('aria-haspopup','menu');bar.setAttribute('aria-expanded','false')
 new MutationObserver(()=>bar.setAttribute('aria-expanded',String(!menu.hidden))).observe(menu,{attributes:true,attributeFilter:['hidden']})
 const p={v,holder,bar,menu,label}
 let timer
 function flash(text){clearTimeout(timer);bar.classList.add('feedback');label.textContent=say(text);live.textContent=say(text);sync();timer=setTimeout(()=>{label.textContent=say('下载此视频');bar.classList.remove('feedback');sync()},2500)}
 let picks=[]
 function entry(text,detail,run,before){
  const h=Number(/^(\d{3,4})p\b/.exec(text)?.[1]);if(h)picks.push({h,run})
  const row=document.createElement('div');row.className='item'
  const a=document.createElement('span');a.textContent=say(text);row.append(a)
  if(detail){const b=document.createElement('small');b.textContent=say(detail);row.append(b)}
  row.activateChoice=run;accessible(row,text);if(detail)row.setAttribute('aria-label',say(text)+', '+say(detail))
  row.addEventListener('click',e=>{if(!e.isTrusted)return;e.stopPropagation();menu.hidden=true;run()})
  if(before)before.before(row);else menu.append(row)
  return row
 }
 function openMenu(){
  menu.hidden=false
  menu.style.top='29px';menu.style.right='0px'
  const r=menu.getBoundingClientRect()
  if(r.left<0)menu.style.right=(r.left-4)+'px'
  if(r.bottom>innerHeight&&r.top>innerHeight/2)menu.style.top=(-r.height-2)+'px'
 }
 function note(text){const n=document.createElement('div');n.className='note';n.textContent=say(text);menu.append(n)}
 async function send(x){
  const ok=await chrome.runtime.sendMessage(x.kind==='TRACKS'?{trackDownload:true,id:x.id,height:x.height,codec:x.codec,video:x.video,audio:x.audio,title:document.title.replace(/_哔哩哔哩_bilibili$/,'')}:x.kind==='PAGE'?{pageDownload:true,pageURL:x.url,height:x.height,title:x.title}:{video:true,url:x.url,kind:x.kind,mime:x.mime,height:x.height,title:x.title||postName(v),live:x.live===true}).catch(()=>false)
  flash(ok?'已发送到 Download Manager':'发送失败，请检查 Download Manager')
 }
 let generation=0
 // 按记住的清晰度直接开始；没有合适的就列出来让用户选
 function pickNow(all){
  if(!pickHeight||all||menu.hidden)return false
  const best=picks.filter(x=>x.h<=pickHeight).sort((a,b)=>b.h-a.h)[0]
  if(!best)return false
  menu.hidden=true;best.run();return true
 }
 async function choose(more){
  if(typeof fluxCapture!=='undefined'&&fluxCapture.active)return captureMenu()
  const request=++generation
  const stale=()=>request!==generation||menu.hidden||v.currentSrc!==current||!v.isConnected||page!==mediaPage(location.href)
  const sources=el=>[el.currentSrc,el.src,...Array.from(el.querySelectorAll('source'),s=>s.src)].filter(Boolean)
  const own=new Set(sources(v))
  const exclude=allVideos().filter(el=>el!==v).flatMap(sources).filter(url=>!own.has(url))
  const current=v.currentSrc
  const page=mediaPage(location.href)
  const capturable=()=>!v.mediaKeys&&!inShadow(v)&&(/^blob:/.test(current)||v.srcObject&&!(v.srcObject instanceof MediaStream))
  const split=!!page?.startsWith('https://www.youtube.com/')&&location.hostname==='www.youtube.com'&&typeof startParts==='function'&&Number.isFinite(v.duration)&&v.duration>0
  const report=ok=>{if(!ok)flash('无法启动，请重试')}
  const height=()=>Math.min(v.videoWidth,v.videoHeight)
  const capture=()=>entry('边播边存','静音快进，存完自动停',()=>startCapture(height()).then(report))
  // YouTube 多半不给独立下载，先给出可用的办法，不必等查询结束
  const first=!!page?.startsWith('https://www.youtube.com/')&&capturable()
  menu.replaceChildren();picks=[]
  if(page&&v.videoHeight&&v.videoWidth)note('当前播放 '+v.videoHeight+'p · '+v.videoWidth+'×'+v.videoHeight)
  const status=document.createElement('div')
  if(first&&split){
   // YouTube 没有可直接下载的文件：按所选画质分段快取，不影响观看
   const levels=await playerLevels()
   if(request!==generation||v.currentSrc!==current||page!==mediaPage(location.href))return
   const id=new URL(page).searchParams.get('v')
   for(const h of levels.length?levels:[height()])entry(h+'p · MP4','分段快取',()=>startParts(id,v.duration,h,partCount).then(report))
   entry('小播放器数量：'+partCount+' 个','点此更改',countMenu)
   note('在页面左下角分段取，存完在 Download Manager 确认。')
   openMenu();pickNow(more);return
  }
  if(first)capture()
  status.className='note';status.textContent=say('正在检查播放器来源…');menu.append(status)
  openMenu()
  if(page&&!first)note('独立下载 · 无需保持播放')
  // 直播没有⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠总时长。先看播放器自己拿到的地址，再看浏览器收到的直播流；交给应用边播边录
  if(!page&&!v.mediaKeys&&!Number.isFinite(v.duration)&&/(^|\.)(?:douyin|douyu)\.com$/.test(location.hostname)&&typeof playerRoom==='function'){
   const room=await playerRoom()
   if(stale())return
   if(room.rows.length){
    menu.replaceChildren();const title=room.title||document.title
    room.rows.forEach((x,i)=>entry(i?x.name+' · MP4':'自动选择最高画质','直播',()=>send({...x,live:true,title})))
    openMenu();return
   }
  }
  const player=page?playerSources(document,location.href):[]
  // 播放器已列出各档地址时不必再让引擎匿名查询页面，部分视频对匿名请求只返回跳转
  const probe=page&&!player.length?pageOptions(page):null
  const detected=await chrome.runtime.sendMessage({videoList:true,url:current,exclude}).catch(()=>[])||[]
  if(stale())return
  if(!page&&!v.mediaKeys&&typeof pageVideo==='function'&&(telegram||!more)){
   if(heldBack(v)){menu.replaceChildren();note('发布者不允许保存这个视频，Download Manager 不会下载。');openMenu();return}
   const file=await pageVideo(current,detected)
   if(stale())return
   if(file||telegram)menu.replaceChildren()
   if(file){
    const ext=(pageTypes[file.type]||'mp4').toUpperCase()
    entry((v.videoHeight?height()+'p':'完整视频')+' · '+ext,mb(file.size)||'完整视频',async()=>flash(await sendPageFile(file,current,document.title)?'已发送到 Download Manager':'发送失败，请检查 Download Manager'))
    note('下载完成前，请不要关闭或刷新这个网页。')
    if(!telegram)entry('查询更多清晰度','向网站查询',()=>choose(true))
   }else if(telegram){
    note('没有检测到可下载的视频地址。请先播放视频，或刷新页面后重试。')
    if(capturable())capture()
   }
   if(file||telegram){openMenu();if(file)pickNow(more);return}
  }
  const declared=Array.from(v.querySelectorAll('source[src]'),s=>({src:s.src,type:s.type,label:s.getAttribute('label')||s.getAttribute('data-quality')||s.getAttribute('data-res')||s.getAttribute('size')||''}))
  const candidates=mergeSources(detected,declared,current)
  if(page)for(const link of independentSources(document,location.href)){
   if(!link.player&&!candidates.some(x=>x.url===link.url))candidates.unshift(link)
  }
  if(player.length){
   const rest=candidates.filter(x=>!/\.phncdn\.com$/.test(new URL(x.url).hostname))
   candidates.splice(0,candidates.length,...player,...rest)
  }
  const merged=mergeLists(candidates,typeof fluxLists==='undefined'?[]:fluxLists.values(),current)
  candidates.splice(0,candidates.length,...ownVideo(merged.list,v))
  const list=candidates.filter(x=>includedVideo(x,panelOptions)&&(!page||x.kind==='HLS'||x.kind==='DASH'||(x.declared||x.url===current)&&!/[?&]range=/i.test(x.url)&&(x.publicMedia||!/(^|\.)googlevideo\.com$/i.test(new URL(x.url).hostname))))
  // 正在播放⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的就是完整文件时，不再列出嗅探到的、说不清是什么的零散媒体
  if(v.videoHeight&&list.some(x=>x.url===current))for(let i=list.length-1;i>=0;i--){
   const x=list[i]
   if(x.kind==='视频'&&x.url!==current&&directQuality(x,v)==='清晰度未知')list.splice(i,1)
  }
  // Coub 网页放的是无声文件，声音另放；央视网页流的画面是打乱的，存下来会花屏。两者都由网页解析
  const mute=/(^|\.)(?:coub|cctv|cntv)\.(?:com|cn)$/.test(location.hostname)
  if(mute)list.splice(0,list.length)
  const viaPage=!page&&engineFirst.test(location.hostname)
  if(viaPage)for(let i=list.length-1;i>=0;i--)if(list[i].kind==='HLS'||list[i].kind==='DASH')list.splice(i,1)
  // FLV ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠直播：网页会换地址重连，只列最新的一条
  const airing=list.filter(x=>x.kind==='FLV')
  for(let i=list.length-1;i>=0;i--)if(list[i].kind==='FLV')list.splice(i,1)
  const streams=list.filter(x=>!x.player&&(x.kind==='HLS'||x.kind==='DASH')).slice(0,4)
  const tasks=streams.map(x=>fluxChoices(x))
  status.textContent=say('正在检查可选画质…')
  const currentVideo=()=>current===v.currentSrc&&v.isConnected&&page===mediaPage(location.href)
  function pick(selected){
   if(currentVideo())send(selected)
   else flash('视频已切换，请重新选择')
  }
  let found=0,sharp=false,reason=''
  if(airing.length){found++;sharp=true;entry((v.videoHeight?height()+'p':'自动选择最高画质')+' · MP4','直播',()=>pick({...airing[0],live:true,title:document.title}))}
  const loose=[]
  function showStream(x,levels){
   if(stale())return
   if(levels.length){
    sharp=true
    for(const q of levels)entry(q.label+' · MP4',x.kind==='PAGE'?'完整视频':x.kind,()=>pick({...x,height:q.height}))
    entry('自动选择最高画质',x.kind==='PAGE'?'完整视频':x.kind,()=>pick(x))
   }else{
    const [a,b]=describe(x,v)
    // 播放器用 blob 时，嗅探到的单个文件多半只是画面或声音的一部分
    const partial=/^blob:/.test(current)&&x.kind==='视频'&&!x.declared&&!x.player
    if(partial&&x.size>0&&x.size<262144)return
    const row=entry(a,partial?'可能只有画面或声音':b,()=>pick(x))
    if(partial)loose.push(row)
    if(x.url===current&&v.videoHeight)sharp=true
   }
   found++
   openMenu()
  }
  // B 站：⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠直接用播放器已取得的各档地址，包含登录后才有的 4K、8K
  let tracks={rows:[]}
  if(/(^|\.)bilibili\.com$/.test(location.hostname)&&typeof playerTracks==='function'&&!v.mediaKeys)tracks=trackRows(await playerTracks(),v.duration)
  if(stale())return
  if(tracks.rows.length){
   // 未登录时播放器只有低画质，仍请引擎查询有没有更高的
   sharp=parseInt(tracks.rows[0].label)>=1080;found++
   list.splice(0,list.length)
   for(const q of tracks.rows)entry(q.label+' · MP4',mb(q.size)?'约 '+mb(q.size):'完整视频',()=>pick(q))
   openMenu()
  }
  // 抖音、TikTok：网页会预先加载前后多条视频，嗅探到的多是分离的画面和声音。只列当前视频的完整文件
  if(!page&&clipSite.test(location.hostname)&&typeof playerPost==='function'&&!v.mediaKeys){
   const post=await playerPost(v);let rows=postRows(post,v.duration)
   if(!rows.length&&heldPost(post)){
    status.textContent=say('正在从视频页取下载地址…');openMenu()
    rows=postRows(await chrome.runtime.sendMessage({clipPost:post.id}).catch(()=>null),v.duration)
   }
   if(stale())return
   if(rows.length){
    sharp=true;found++
    list.splice(0,list.length)
    for(const q of rows)entry(q.label+' · MP4',mb(q.size)||'完整视频',()=>pick(q))
    openMenu()
   }else if(/^blob:/.test(current))for(let i=list.length-1;i>=0;i--)if(list[i].kind==='视频'&&!list[i].declared)list.splice(i,1)
  }
  const late=[]
  for(const x of list)if(!streams.includes(x)){if(!x.player&&(x.kind==='HLS'||x.kind==='DASH'))late.push(x);else showStream(x,[])}
  const jobs=tasks.map((task,i)=>task.then(rows=>showStream(streams[i],rows)))
  let problem=''
  if(probe)jobs.push(probe.then(item=>{
   if(stale())return
   if(item.levels)showStream(item,item.levels)
   else problem=item.error
  }))
  await Promise.allSettled(jobs)
  if(stale())return
  for(const x of late)showStream(x,[])
  const locked=merged.locked||tracks.locked||!!v.mediaKeys
  // 没有读到⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠清晰度：请引擎匿名解析这个网页，结果排在最前
  const ask=!page&&!locked&&(!sharp||more===true)?enginePageFor(v,location.href):null
  if(ask){
   status.textContent=say('正在向网站查询清晰度…')
   const item=await engineOptions(ask)
   if(stale())return
   const same=!(item.seconds>0&&Number.isFinite(v.duration)&&v.duration>0)||Math.abs(item.seconds-v.duration)<=Math.max(3,v.duration*0.03)
   if(item.error)reason=item.error
   else if(!same)reason='网页上的主视频和正在播放的不是同一段，可能在播广告。'
   else if(tracks.rows.length&&!item.levels.some(q=>parseInt(q.label)>parseInt(tracks.rows[0].label)))reason=''
   else{
    const x={kind:'PAGE',url:item.url,title:/^\S+ video #/.test(item.title)?document.title:item.title},top=status
    for(const q of item.levels)if(!tracks.rows.length||parseInt(q.label)>parseInt(tracks.rows[0].label))entry(q.label+' · MP4','完整视频',()=>pick({...x,height:q.height}),top)
    entry('自动选择最高画质','完整视频',()=>pick(x),top)
    found++
    for(const row of loose)row.remove()
   }
   diagnosis.engine=item.status||(same?'ready':'other')
  }
  status.remove()
  if(problem&&first&&!found)note('YouTube 要求登录，独立下载不可用。请用上面的「边播边存」。')
  else if(problem){
   note(problem)
   if(!found)note('Download Manager 检测不到完整文件或可用画质清单。')
   entry('重新查询画质','',()=>choose())
  }else if(!found)note(locked?'此视频受版权保护，Download Manager 不会下载。':candidates.length?'当前格式或大小设置已过滤所有来源。':'没有检测到可下载的视频地址。请先播放视频，或刷新页面后重试。')
  if((!found||loose.length===found||more===true)&&reason&&!locked)note(reason)
  if(!page&&!ask&&!locked&&list.some(x=>x.url===current)&&enginePageFor(v,location.href))entry('查询更多清晰度','向网站查询',()=>choose(true))
  if(!first&&!locked&&!airing.length&&capturable())capture()
  Object.assign(diagnosis,{found,sharp,locked,candidates:candidates.map(x=>x.kind+'@'+hostOf(x.url)),filtered:candidates.length-list.length,problem})
  if(!found||!sharp&&diagnosis.engine!=='ready')entry('复制诊断信息','不含 Cookie 和链接',()=>copyReport(v).then(ok=>flash(ok?'已复制':'复制失败')))
  openMenu();pickNow(more)
 }
 function countMenu(){
  menu.replaceChildren()
  for(let n=1;n<=6;n++)entry((n===partCount?'✓ ':'')+n+' 个',n===3?'默认':'',()=>{partCount=n;chrome.storage.local.set({partCount:n});choose()})
  note('网速够时，开得越多通常越快，但更占内存和网速。如果画质下降、反复重取，请调少。短视频会自动少开。')
  openMenu()
 }
 // 边播边存进行中：面板显示进度，菜单只提供停止
 function captureMenu(){
  menu.replaceChildren()
  note('已保存 '+fluxCapture.percent+'%'+(mb(fluxCapture.bytes)?' · '+mb(fluxCapture.bytes):''))
  note(fluxCapture.gap?'还缺 '+clock(fluxCapture.gap[0])+' 到 '+clock(fluxCapture.gap[1])+'，稍后会自动回到这一段补上。':'正在快进取数据，请不要关闭或刷新页面。')
  entry('停止保存','不保留已保存的部分',stopCapture)
  openMenu()
 }
 p.capture=()=>{
  if(typeof fluxCapture==='undefined'||!fluxCapture.active&&!fluxCapture.status)return
  if(fluxCapture.active){bar.classList.add('feedback');label.textContent=say(fluxCapture.ad?'边播边存 · 等待广告结束':'边播边存 '+fluxCapture.percent+'%')}
  else{flash(fluxCapture.status);if(!fluxCapture.status.startsWith('正在'))fluxCapture.status=''}
 }
 close.addEventListener('click',e=>{
  if(!e.isTrusted)return
  e.stopPropagation()
  ++generation
  menu.replaceChildren()
  entry(document.fullscreenElement||theater?'退出全屏':'全屏播放','不可用时铺满网页',()=>expandVideo(v))
  entry(mini?'恢复完整面板':'使用迷你面板','所有网站',()=>chrome.storage.local.set({panelMini:!mini}))
  entry('复制诊断信息','不含 Cookie 和链接',()=>copyReport(v).then(ok=>flash(ok?'已复制':'复制失败')))
  entry('隐藏此面板','仅本页',()=>{hiddenHere=true;sync()})
  entry('在此网站不再显示',site,()=>{
   if(!skipped())chrome.storage.local.set({panelSkip:[...skipSites,site]})
  })
  openMenu()
 })
 // 按下后移⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠动超过 4 像素视为拖动，否则视为点击
 let start=null,moved=false
 bar.addEventListener('pointerdown',e=>{
  if(!e.isTrusted||e.button!==0||e.composedPath().includes(close))return
  const r=holder.getBoundingClientRect()
  start={x:e.clientX,y:e.clientY,left:r.left,top:r.top};moved=false
  bar.setPointerCapture(e.pointerId)
 })
 function follow(e){
  if(!moved&&Math.hypot(e.clientX-start.x,e.clientY-start.y)<4)return
  moved=true;bar.classList.add('drag');menu.hidden=true
  holder.style.left=Math.max(0,Math.min(innerWidth-holder.offsetWidth,start.left+e.clientX-start.x))+'px'
  holder.style.top=Math.max(0,Math.min(innerHeight-holder.offsetHeight,start.top+e.clientY-start.y))+'px'
 }
 bar.addEventListener('lostpointercapture',()=>{start=null;bar.classList.remove('drag')})
 bar.addEventListener('pointermove',e=>{if(start)follow(e)})
 bar.addEventListener('pointerup',e=>{
  if(!start)return
  follow(e)  // 快速拖动时最后一次移动可能被合并，按松开时的坐标定位
  const wasMoved=moved;start=null;moved=false;bar.classList.remove('drag')
  if(wasMoved){
   const r=v.getBoundingClientRect(),h=holder.getBoundingClientRect()
   positions={...positions,[site]:{dx:Math.round(r.right-h.right),dy:Math.round(h.top-r.top)}}
   chrome.storage.local.set({panelPos:positions})
  }else if(e.isTrusted&&!e.composedPath().includes(close)){
   if(menu.hidden)choose(e.composedPath().some(n=>n.classList?.contains('more'))?'all':undefined);else menu.hidden=true
  }
 })
 return p
}
addEventListener('keydown',e=>{
 if(e.key!=='Escape')return
 const open=[...panels.values()].filter(p=>!p.menu.hidden)
 for(const p of open){const inside=document.activeElement===p.holder||p.holder.getRootNode().activeElement===p.holder;p.menu.hidden=true;if(inside)p.bar.focus()}
 if(!open.length)leaveTheater()
},true)
addEventListener('pagehide',leaveTheater)
// 点击面板以外的地方收起菜单
addEventListener('pointerdown',e=>{
 for(const p of panels.values())if(!e.composedPath().includes(p.holder))p.menu.hidden=true
},true)
// 有的播放⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠器（如 archive.org、Reddit）把视频放在影子结构里，普通查询和页面级事件都看不到。
// 逐个元素检查较慢，因此限制频率：两次扫描至少间隔 800 毫秒，且扫描耗时不超过总时间约 2%
const shadows=new Set()
let shadowTimer=0,shadowPause=800
const inShadow=v=>typeof ShadowRoot!=='undefined'&&v.getRootNode?.() instanceof ShadowRoot
const allVideos=()=>[...document.querySelectorAll('video'),...[...shadows].flatMap(r=>r.host.isConnected?[...r.querySelectorAll('video')]:[])]
function holds(outer,v){for(let n=v;n;n=n.parentNode||n.host)if(n===outer)return true;return false}
const mediaEvents=['loadedmetadata','play','playing','pause','emptied']
function findShadows(){
 shadowTimer=0
 if(document.hidden||!enabled||hiddenHere||skipped())return
 const since=performance.now(),had=shadows.size
 for(const r of shadows)if(!r.host.isConnected)shadows.delete(r)
 const walk=root=>{for(const el of root.querySelectorAll('*')){
  if(!(el instanceof HTMLElement)||el.localName==='flux-video-panel')continue
  const r=chrome.dom?.openOrClosedShadowRoot?chrome.dom.openOrClosedShadowRoot(el):el.openOrClosedShadowRoot??el.shadowRoot
  if(!r||r instanceof ShadowRoot===false)continue
  if(!shadows.has(r)){
   shadows.add(r)
   if(!watched.has(r)){watched.add(r);pageChanges.observe(r,{childList:true,subtree:true});for(const n of mediaEvents)r.addEventListener(n,schedule,{passive:true,capture:true})}
  }
  walk(r)
 }}
 walk(document)
 shadowPause=Math.max(800,(performance.now()-since)*50)
 if(shadows.size!==had)schedule()
}
const watched=new WeakSet()
const lookDeeper=()=>{if(!shadowTimer)shadowTimer=setTimeout(findShadows,shadowPause)}
function sync(){
 if(theater&&(!theater.video.isConnected||!theater.video.matches(':popover-open')||document.fullscreenElement))leaveTheater()
 for(const [v,p] of panels)if(!v.isConnected){panelResize.unobserve(v);p.holder.remove();panels.delete(v)}
 const off=!enabled||hiddenHere||skipped()||document.hidden
 for(const v of allVideos()){
  let p=panels.get(v)
  const r=v.getBoundingClientRect()
  const playing=!v.paused||v.currentTime>0
  const show=!off&&((playing&&!!(v.currentSrc||v.srcObject))||!!mediaPage(location.href))&&r.width>=220&&r.height>=120&&r.bottom>30&&r.top<innerHeight&&r.right>60&&r.left<innerWidth&&getComputedStyle(v).visibility!=='hidden'
  if(!show){if(p)p.holder.style.display='none';continue}
  if(!p){p=makePanel(v);panels.set(v,p);panelResize.observe(v);p.capture()}
  // Full⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠screen video cannot render child controls. A manual popover joins the top layer after the video.
  const fs=document.fullscreenElement
  const top=fs===v||theater?.video===v||!!fs&&inShadow(v)&&holds(fs,v)
  const parent=fs&&!top&&fs.contains(v)?fs:document.documentElement
  if((theater&&!top)||(fs&&!top&&!fs.contains(v))){p.holder.style.display='none';continue}
  if(!top&&p.holder.hasAttribute('popover')){
   if(p.holder.matches(':popover-open'))p.holder.hidePopover()
   p.holder.removeAttribute('popover')
  }
  if(p.holder.parentNode!==parent)parent.appendChild(p.holder)
  p.holder.style.display='block'
  if(top&&p.holder.showPopover){
   if(p.holder.popover!=='manual')p.holder.popover='manual'
   Object.assign(p.holder.style,{margin:'0',padding:'0',border:'0',inset:'auto',overflow:'visible',width:'max-content',height:'max-content',background:'transparent'})
   if(!p.holder.matches(':popover-open'))try{p.holder.showPopover()}catch{}
  }
  p.bar.classList.toggle('mini',mini)
  if(p.bar.classList.contains('drag'))continue
  if(p.src!==v.currentSrc){p.menu.hidden=true;p.src=v.currentSrc}
  const pos=positions[site]||{dx:8,dy:8}
  const w=p.holder.offsetWidth||130,h=p.holder.offsetHeight||28
  const left=!positions[site]&&panelOptions.corner==='left'?r.left+8:r.right-pos.dx-w
  p.holder.style.left=Math.max(0,Math.min(innerWidth-w,left))+'px'
  p.holder.style.top=Math.max(0,Math.min(innerHeight-h,r.top+pos.dy))+'px'
 }
}
if(typeof fluxCapture!=='undefined')fluxCapture.changed=()=>{for(const p of panels.values())p.capture()}
let scheduled=false
function schedule(){if(!scheduled){scheduled=true;requestAnimationFrame(()=>{scheduled=false;sync()})}}
const pageChanges=new MutationObserver(()=>{schedule();lookDeeper()})
pageChanges.observe(document.documentElement,{childList:true,subtree:true})
lookDeeper()
document.addEventListener('visibilitychange',lookDeeper)
// 创建影子结构不产生页面变化通知：载入后补查几次，用户点击（例如点播放）后也查一次
for(const s of [2,5,10,20,40])setTimeout(lookDeeper,s*1000)
addEventListener('pointerup',lookDeeper,{passive:true,capture:true})
for(const name of ['scroll','resize','loadedmetadata','play','playing','pause','emptied','visibilitychange','fullscreenchange'])addEventListener(name,schedule,{passive:true,capture:true})

// Leav⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠e script-driven actions, POSTs and redirects in their original tab.
// Match modifier intent to the tab that receives the attachment.
let forceUntil=0
chrome.runtime.onMessage.addListener((m,sender)=>{
 if(sender.id===chrome.runtime.id&&m.armFlux)forceUntil=m.armFlux==='force'?m.until:0
})
let automatic=true
chrome.storage.local.get('auto').then(v=>automatic=v.auto!==false)
chrome.storage.onChanged.addListener((d,a)=>{if(a==='local'&&d.auto)automatic=d.auto.newValue!==false})
window.addEventListener('click',event=>{
 if(!event.isTrusted||event.button!==0||event.metaKey||event.shiftKey||!chrome.runtime.id||chrome.extension.inIncognitoContext)return
 const target=event.composedPath().find(n=>n.matches?.('a[href],button,input[type=submit],[role=button]'))
 if(!target)return
 const gesture=event.altKey?'bypass':event.ctrlKey?'force':null
 function signal(){
  if(gesture)chrome.runtime.sendMessage({gesture}).catch(()=>{})
 }
 if(!target.matches('a[href]')||event.defaultPrevented||target.onclick||target.hasAttribute('ping')||target.hasAttribute('referrerpolicy')||target.relList.contains('noreferrer'))return signal()
 let url,name
 try{
  url=new URL(target.href)
  if(!/^https?:$/.test(url.protocol)||url.username||url.password||url.hash)return
  name=target.download||decodeURIComponent(url.pathname.split('/').pop())
 }catch{return}
 const armed=forceUntil>Date.now()
 forceUntil=0
 if(!automatic&&!gesture&&!armed)return
 const signed=url.search.slice(1).split('&').map(x=>x.split('=')[0]).some(k=>/^(token|sig|signature|x-amz-signature|x-goog-signature|once|ticket|download_token|access_token)$/i.test(k))
 if((url.origin!==location.origin&&!armed&&gesture!=='force'&&!signed)||target.target&&target.target!=='_self'&&!target.hasAttribute('download'))return signal()
 if(!((signed||armed||gesture==='force')&&/\.(txt|zip|csv|pdf|json|bin|xlsx|docx)$/i.test(name))&&!/^[^.][^:/\\\x00-\x1f]*\.(zip|7z|rar|tar|gz|xz|iso)$/i.test(name) &&
   !(target.hasAttribute('download')&&/^[^.][^:/\\\x00-\x1f]*\.(pdf|csv|bin|mp3|mp4|webm|png|jpg|jpeg)$/i.test(name)))return signal()
 event.preventDefault()
 chrome.runtime.sendMessage({direct:true,url:url.href,name,bypass:event.altKey,force:event.ctrlKey}).then(ok=>{
  if(ok===false)location.assign(url.href)
 }).catch(()=>console.warn('Download Manager 连接已断开，请检查下载列表后重试'))
})

// Only⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ the extension worker can ask this isolated content script for a
// same-origin object URL that was already submitted as a Chrome download.
const fluxObjects=new Map()
const pageTypes={'video/mp4':'mp4','video/webm':'webm','video/quicktime':'mov','video/x-matroska':'mkv','video/x-m4v':'m4v'}
chrome.runtime.onMessage.addListener((m,sender,reply)=>{
 if(sender.id!==chrome.runtime.id||sender.tab)return
 if(m.fluxOpen){
  const u=new URL(m.fluxOpen)
  if(u.protocol!=='blob:'||u.origin!==location.origin||location.origin==='null')return
  fetch(u.href).then(r=>r.blob()).then(file=>{
   const key=crypto.randomUUID()
   fluxObjects.set(key,file)
   setTimeout(()=>fluxObjects.delete(key),600000)
   reply({key,size:file.size})
  }).catch(()=>reply(null))
  return true
 }
 if(m.fluxClose){
  fluxObjects.get(m.fluxClose)?.close?.()
  fluxObjects.delete(m.fluxClose)
  if(typeof umpState!=='undefined'&&umpState.key===m.fluxClose){
   umpState.key=null;umpState.status='已结束传输，请在 Download Manager 查看结果'
  }
  return
 }
 if(m.fluxRead){
  const file=fluxObjects.get(m.fluxRead)
  if(!file||!Number.isSafeInteger(m.pos)||m.pos<0)return
  // Fire⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠fox 的内容脚本读不了 arrayBuffer() 的结果，改由浏览器直接给出 base64
  if(file.read){
   file.read(m.pos,262144).then(part=>{
    const read=new FileReader
    read.onload=()=>reply({data:read.result.slice(read.result.indexOf(',')+1),n:part.size})
    read.onerror=()=>reply(null)
    read.readAsDataURL(part)
   },()=>reply(null))
   return true
  }
  const part=file.slice(m.pos,m.pos+262144),read=new FileReader
  read.onload=()=>reply({data:read.result.slice(read.result.indexOf(',')+1),n:part.size})
  read.onerror=()=>reply(null)
  read.readAsDataURL(part)
  return true
 }
})

// 仅响应用户真实的鼠标或键盘选择
let selectEnabled=true
chrome.storage.local.get('selectPanel').then(v=>selectEnabled=v.selectPanel!==false)
chrome.storage.onChanged.addListener((d,a)=>{if(a==='local'&&d.selectPanel)selectEnabled=d.selectPanel.newValue!==false})
// 本页的图⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠片、视频和声音：图片取最大的一档，缩略图链接到原图时取原图，忽略小图标
function mediaList(root=document){
 const out=new Set(),add=u=>{try{u=new URL(u,location.href);if(/^https?:$/.test(u.protocol))out.add(u.href)}catch{}}
 for(const i of root.querySelectorAll('img')){
  if(i.naturalWidth&&(i.naturalWidth<100||i.naturalHeight<100))continue
  const a=i.closest('a[href]');if(a&&/\.(jpe?g|png|webp|gif|avif)$/i.test(a.pathname||'')){add(a.href);continue}
  let best='',top=0
  for(const part of (i.getAttribute('srcset')||'').split(/,\s+/)){const [u,d]=part.trim().split(/\s+/),n=parseFloat(d)||1;if(u&&n>top){top=n;best=u}}
  add(best||i.currentSrc||i.src)
 }
 for(const v of root.querySelectorAll('video,audio'))add(v.currentSrc||v.src||v.querySelector('source[src]')?.src)
 return[...out]
}
function linkList(scope){
 if(scope==='media')return mediaList()
 const sel=getSelection(),out=[]
 for(const a of document.querySelectorAll('a[href]')){
  if(scope==='selected'&&!(sel&&!sel.isCollapsed&&sel.containsNode(a,true)))continue
  if(/^(https?|ftp):/i.test(a.href))out.push(a.href)
 }
 return [...new Set(out)]
}
let selectHost=null,selectRoot=null,selectLinks=[]
function hideSelect(){if(selectHost)selectHost.style.display='none'}
function showSelect(x,y,links){
 if(!selectHost){
  selectHost=document.createElement('flux-select-panel')
  selectHost.style.cssText='direction:'+direction+';all:initial;position:fixed;z-index:2147483647;display:none'
  selectRoot=selectHost.attachShadow({mode:'closed'})
  selectRoot.innerHTML=`<style>${panelCSS}</style><div class="bar" title="Download Manager">${icon}<span class="label"></span></div>`
  selectRoot.querySelector('.bar').addEventListener('click',async e=>{
   if(!e.isTrusted)return
   e.stopPropagation()
   const ok=await chrome.runtime.sendMessage({batch:true,urls:selectLinks}).catch(()=>false)
   selectRoot.querySelector('.label').textContent=say(ok?'已发送到 Download Manager':'发送失败，请检查 Download Manager')
   setTimeout(hideSelect,1500)
  })
  document.documentElement.appendChild(selectHost)
 }
 selectLinks=links
 selectRoot.querySelector('.label').textContent=say(`用 Download Manager 下载所选的 ${links.length} 个链接`)
 selectHost.style.display='block'
 selectHost.style.left=Math.max(0,Math.min(innerWidth-260,x+8))+'px'
 selectHost.style.top=Math.max(0,Math.min(innerHeight-32,y+12))+'px'
}
function checkSelection(e){
 if(!e.isTrusted||!selectEnabled||chrome.extension.inIncognitoContext)return
 if(selectHost&&e.composedPath().includes(selectHost))return
 setTimeout(()=>{
  const links=linkList('selected')
  if(links.length>=2)showSelect(e.clientX??innerWidth/2,e.clientY??innerHeight/2,links);else hideSelect()
 },0)
}
addEventListener('mouseup',checkSelection,true)
addEventListener('keyup',e=>{if(e.shiftKey||e.key==='Shift'||((e.metaKey||e.ctrlKey)&&e.key==='a'))checkSelection(e)},true)
addEventListener('scroll',hideSelect,{passive:true,capture:true})
document.addEventListener('selectionchange',()=>{const s=getSelection();if(!s||s.isCollapsed)hideSelect()})
chrome.runtime.onMessage.addListener((m,sender,reply)=>{
 if(sender.id!==chrome.runtime.id||sender.tab||!m.collectLinks)return
 reply(linkList(m.collectLinks))
})

let lastOffered=[]
// Only report playback metadata to the extension. Never forward media URLs here.
chrome.runtime.onMessage.addListener((m,sender,reply)=>{
 if(sender.id!==chrome.runtime.id||!sender.url?.startsWith(chrome.runtime.getURL(''))||!m.playbackInfo)return
 const videos=allVideos().filter(v=>v.currentSrc)
 const v=videos.sort((a,b)=>Number(a.paused)-Number(b.paused)||b.clientWidth*b.clientHeight-a.clientWidth*a.clientHeight)[0]
 lastOffered=independentSources(document,location.href)
 const offered=lastOffered.map(x=>offerLabel(x))
 if(!v)return reply({offered})
 reply({offered,width:v.videoWidth,height:v.videoHeight,paused:v.paused,ready:v.readyState,paired:!!v.mediaKeys,
  source:v.currentSrc.startsWith('blob:')?'blob':/^https?:/.test(v.currentSrc)?'http':'other',
  variants:v.querySelectorAll('source[src]').length})
})

chrome.runtime.onMessage.addListener((m,sender,reply)=>{
 if(!m.downloadSiteFile||sender.id!==chrome.runtime.id||sender.url!==chrome.runtime.getURL('popup.html'))return
 if(!m.page||m.page!==mediaPage(location.href)||!Number.isInteger(m.index))return reply(false)
 const x=independentSources(document,location.href)[m.index]
 if(!x||x.url!==lastOffered[m.index]?.url||m.label!==offerLabel(x))return reply(false)
 chrome.runtime.sendMessage({video:true,url:x.url,kind:x.kind,mime:x.mime}).then(reply,()=>reply(false))
 return true
})
