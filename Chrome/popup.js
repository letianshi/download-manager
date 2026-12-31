// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
fluxTranslate(document.documentElement)
const formats=document.querySelector('#panelFormats'),minimum=document.querySelector('#panelMinKB'),corner=document.querySelector('#panelCorner')
chrome.storage.local.get('panelOptions').then(({panelOptions:v={}})=>{
 formats.value=(v.formats||[]).join(' ');minimum.value=v.min||0;corner.value=v.corner||'right'
})
document.querySelector('#savePanel').onclick=async()=>{
 if(!minimum.reportValidity())return
 const types=formats.value.toLowerCase().split(/[,，;；\s]+/).filter(Boolean).map(t=>t.replace(/^\*?\./,''))
 if(types.some(t=>!/^[a-z0-9]{1,12}$/.test(t))){document.querySelector('#saved').textContent='请检查格式名称';return}
 await chrome.storage.local.set({panelOptions:{formats:[...new Set(types)],min:Number(minimum.value),corner:corner.value}})
 document.querySelector('#saved').textContent='已保存'
}
for(const key of ['sessionSingle','panelMini']){
 const field=document.getElementById(key)
 chrome.storage.local.get(key).then(v=>field.checked=!!v[key])
 field.onchange=()=>chrome.storage.local.set({[key]:field.checked})
}
const pick=document.querySelector('#pickHeight')
chrome.storage.local.get('pickHeight').then(v=>{pick.value=String(v.pickHeight||0);if(!pick.value)pick.value='0'})
pick.onchange=()=>chrome.storage.local.set({pickHeight:Number(pick.value)})
document.querySelector('#resetPos').onclick=()=>chrome.storage.local.set({panelPos:{}})
const overlay=document.querySelector('#overlay')
chrome.storage.local.get('overlay').then(x=>overlay.checked=x.overlay!==false)
overlay.onchange=()=>chrome.storage.local.set({overlay:overlay.checked})
const selectPanel=document.querySelector('#selectPanel')
chrome.storage.local.get('selectPanel').then(x=>selectPanel.checked=x.selectPanel!==false)
selectPanel.onchange=()=>chrome.storage.local.set({selectPanel:selectPanel.checked})
// 把当前网⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠页存成一个文件
for(const [id,pdf,text] of [['#savePage',false],['#savePdf',true],['#saveText',false,true]])document.querySelector(id).onclick=async()=>{
 const note=document.querySelector('#pageNote'),[tab]=await chrome.tabs.query({active:true,currentWindow:true});note.textContent='正在保存网页…'
 const ok=tab.incognito?false:await chrome.tabs.sendMessage(tab.id,{savePage:true,pdf,text:text===true},{frameId:0}).catch(()=>false)
 note.textContent=ok?'已发送至 Download Manager':'不能保存这个网页，请刷新后再试'
}
// 保存多个⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠标签页：选中的（按住 Command 或 Shift 点标签页），或这个窗口的全部
{
 const note=document.querySelector('#tabsNote'),fits=t=>/^https?:/.test(t.url||'')&&!t.incognito,buttons=[document.querySelector('#saveChosen'),document.querySelector('#saveAll')]
 const show=(a,b,end)=>note.textContent=!end?`正在保存，已完成 ${a+b} 个`:b?`已保存 ${a} 个，没有保存 ${b} 个。请先打开或刷新这些标签页`:`已保存 ${a} 个标签页`
 chrome.runtime.onMessage.addListener(m=>{if(Number.isInteger(m.tabsSaved))show(m.tabsSaved,m.tabsFailed)})
 buttons.forEach((b,i)=>b.onclick=async()=>{
  const list=(await chrome.tabs.query(i?{currentWindow:true}:{highlighted:true,currentWindow:true})).filter(fits)
  if(!list.length){note.textContent='没有可以保存的标签页';return}
  buttons.forEach(x=>x.disabled=true);show(0,0)
  const r=await chrome.runtime.sendMessage({saveTabs:list.map(t=>t.id)}).catch(()=>null)
  buttons.forEach(x=>x.disabled=false);if(r)show(r.saved,r.failed,true);else note.textContent='正在保存，请稍后再试'
 })
}
// 正在下载⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的任务：看进度、暂停、继续。小窗口关掉就断开
{
 const box=document.querySelector('#tasks'),rows=new Map(),more=document.createElement('p')
 const size=n=>{const u=['B','KB','MB','GB','TB'];let i=0;while(n>=1000&&i<4){n/=1000;i++}return (i?n.toFixed(n<10?2:n<100?1:0):n)+' '+u[i]}
 let port;try{port=chrome.runtime.connectNative('local.flux.bridge')}catch{}
 port?.onDisconnect.addListener(()=>{void chrome.runtime.lastError;box.hidden=true})
 port?.onMessage.addListener(m=>{
  const list=m.status==='now'&&Array.isArray(m.tasks)?m.tasks:[];box.hidden=!list.length
  for(const [id,r] of rows)if(!list.some(t=>t.id===id)){r.row.remove();rows.delete(id)}
  for(const t of list){
   let r=rows.get(t.id)
   if(!r){
    const row=document.createElement('article'),name=document.createElement('b'),button=document.createElement('button'),bar=document.createElement('progress'),text=document.createElement('small')
    row.append(name,button,bar,text);r={row,name,button,bar,text};rows.set(t.id,r)
    button.onclick=()=>{button.disabled=true;port.postMessage({act:r.busy?'pause':'resume',id:t.id});setTimeout(()=>button.disabled=false,1500)}
   }
   if(r.busy!==t.busy){r.busy=t.busy;r.button.textContent=t.busy?'暂停':'继续';r.button.disabled=false}
   r.name.textContent=r.name.title=t.name;r.bar.setAttribute('aria-label',t.name)
   if(t.total>0){r.bar.max=t.total;r.bar.value=Math.min(t.done,t.total)}else if(t.busy)r.bar.removeAttribute('value');else{r.bar.max=1;r.bar.value=0}
   r.text.textContent=[t.state,t.total>0?size(t.done)+' / '+size(t.total):t.done>0?size(t.done):'',t.busy&&t.speed>0?size(t.speed)+'/s':''].filter(Boolean).join(' · ');r.text.title=r.text.textContent
   box.append(r.row)
  }
  if(m.more>0){more.textContent=`还有 ${m.more} 个`;box.append(more)}else more.remove()
 })
 port?.postMessage({watch:true})
}
const auto=document.querySelector('#auto')
chrome.storage.local.get('auto').then(x=>auto.checked=x.auto!==false)
auto.onchange=()=>chrome.storage.local.set({auto:auto.checked})
chrome.runtime.sendNativeMessage('local.flux.bridge',{ping:true}).then(r=>document.querySelector('#status').textContent=r.status==='ready'?'本机桥接正常 · 按 Option 点击可绕过接管':'找不到 Download Manager 应用，请重新安装').catch(()=>document.querySelector('#status').textContent='没有连上 Download Manager，请先打开一次 Download Manager 应用')
;(async()=>{
 const [tab]=await chrome.tabs.query({active:true,currentWindow:true})
 // 视频面板⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠在此网站被隐藏时，提供恢复入口
 try{
  const host=new URL(tab.url).hostname,{panelSkip=[]}=await chrome.storage.local.get('panelSkip')
  const hit=panelSkip.filter(s=>host===s||host.endsWith('.'+s))
  if(hit.length){
   const b=document.createElement('button');b.textContent='在此网站恢复视频面板'
   b.onclick=async()=>{await chrome.storage.local.set({panelSkip:panelSkip.filter(s=>!hit.includes(s))});b.textContent='已恢复，刷新页面后生效'}
   document.querySelector('#overlay').closest('p').append(' ',b)
  }
 }catch{}
 const key='v'+tab.id,main=document.querySelector('main')
 const list=(await chrome.storage.session.get(key))[key]||[]
 const page=mediaPage(tab.url)
 if(page){
  const playback=document.createElement('p')
  main.append(playback)
  chrome.tabs.sendMessage(tab.id,{playbackInfo:true},{frameId:0}).then(v=>{
   for(const [index,label] of (v?.offered||[]).entries()){
    const button=document.createElement('button')
    button.textContent='网页提供下载 · '+label
    button.onclick=async()=>{
     button.disabled=true
     const ok=await chrome.tabs.sendMessage(tab.id,{downloadSiteFile:true,page,index,label},{frameId:0}).catch(()=>false)
     button.textContent=ok?'已发送至 Download Manager':'链接已变化或发送失败，请重新打开面板'
    }
    main.append(button)
   }
   playback.textContent=v?.paired?'媒体受保护，无法独立下载。':'独立下载 · 无需播放。请在 Download Manager 接收任务后关闭网页。'
  }).catch(()=>{playback.textContent='请刷新视频页后重试。'})
  const lookup=document.createElement('button')
  lookup.textContent='查询独立下载画质'
  main.append(lookup)
  lookup.onclick=async()=>{
   lookup.disabled=true;lookup.textContent='正在查询…'
   const item=await pageOptions(page,tab.id)
   if(item.error){lookup.textContent=item.error+' 点击重试';lookup.disabled=false;return}
   lookup.remove()
   for(const q of [...item.levels,{label:'自动选择最高画质'}]){
    const row=document.createElement('article'),send=document.createElement('button')
    row.textContent=q.label+' · MP4 '
    send.textContent='发送至 Download Manager'
    send.onclick=async()=>{
     send.disabled=true
     const ok=await chrome.runtime.sendMessage({pageDownload:true,pageURL:page,tabId:tab.id,height:q.height}).catch(()=>false)
     send.textContent=ok?'已发送':'发送失败，请重试';send.disabled=false
    }
    row.append(send);main.append(row)
   }
  }
  // Keep⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ detected HLS/DASH choices available independently of page extraction.
 }
 if(!page&&!list.length)main.textContent='请刷新页面并播放视频，再打开此面板。'
 const target=page?null:engineURL(tab.url)
 if(target){
  const box=document.createElement('p'),lookup=document.createElement('button')
  lookup.textContent='向网站查询清晰度';box.append(lookup);main.append(box)
  lookup.onclick=async()=>{
   lookup.disabled=true;lookup.textContent='正在查询…'
   const item=await pageOptions(target,tab.id)
   if(item.error){lookup.textContent=item.error+' 点击重试';lookup.disabled=false;return}
   box.replaceChildren()
   for(const q of [...item.levels,{label:'自动选择最高画质'}]){
    const row=document.createElement('article'),send=document.createElement('button')
    row.textContent=q.label+' · MP4 ';send.textContent='发送至 Download Manager'
    send.onclick=async()=>{
     send.disabled=true
     const ok=await chrome.runtime.sendMessage({pageDownload:true,pageURL:target,tabId:tab.id,height:q.height,title:item.title}).catch(()=>false)
     send.textContent=ok?'已发送':'发送失败，请重试';send.disabled=false
    }
    row.append(send);box.append(row)
   }
  }
 }
 for(const v of list){
  if(page&&v.kind==='视频')continue
  const a=document.createElement('article'),u=new URL(v.url)
  a.textContent=u.hostname+' / '+(u.pathname.split('/').pop()||'video').slice(0,90)
  const f=document.createElement('footer'),b=document.createElement('button')
  f.textContent=v.kind==='视频'?directQuality(v)+' · '+(v.mime||v.kind)+(v.size?' · '+(v.size/1048576).toFixed(1)+' MB':''):v.kind+' · 合并为 MP4'
  b.textContent='复制链接'
  b.onclick=async()=>{await navigator.clipboard.writeText(v.url);b.textContent='已复制'}
  f.append(b)
  {
   const send=document.createElement('button');send.textContent='发送至 Download Manager'
   const quality=document.createElement('select')
   if(v.kind==='HLS'||v.kind==='DASH'){
    quality.add(new Option('自动选择最高画质',''))
    quality.setAttribute('aria-label','视频清晰度')
    a.append(quality)
    fluxChoices(v,tab.id).then(rows=>{for(const q of rows)quality.add(new Option(q.label,String(q.height)))})
   }
   send.onclick=async()=>{
    send.disabled=true
    const ok=await chrome.runtime.sendMessage({video:true,tabId:tab.id,url:v.url,height:Number(quality.value)}).catch(()=>false)
    send.textContent=ok?'已发送至 Download Manager':'发送失败，点击重试'
    send.disabled=false
   }
   if(v.kind==='视频'){
    const browser=document.createElement('button')
    browser.textContent='浏览器'
    browser.title='由 Chrome 使用当前登录状态下载'
    browser.onclick=()=>chrome.downloads.download({url:v.url,saveAs:true}).catch(()=>browser.textContent='未保存')
    f.append(browser)
   }
   f.append(send)
  }
  a.append(f);main.append(a)
 }
})()

chrome.commands.getAll().then(commands=>{
 const info=document.createElement('p')
 info.textContent=commands.filter(x=>['force','bypass'].includes(x.name)).map(x=>x.description+' '+(x.shortcut||'未设置')).join(' · ')
 document.querySelector('main').before(info)
})

;(async()=>{
 const tasks=await chrome.runtime.sendMessage({authTasks:true}).catch(()=>[])
 const section=document.getElementById('authTasks')
 for(const job of tasks||[]){
  const paragraph=document.createElement('p'),button=document.createElement('button')
  paragraph.textContent='请在原网站重新登录 '+job.origin+'，然后继续。断点已保留。'
  button.textContent='已重新登录，继续下载'
  button.onclick=async()=>{
   button.disabled=true
   const ok=await chrome.runtime.sendMessage({authTasks:true,id:job.id}).catch(()=>false)
   button.textContent=ok?'正在验证文件版本…':'请重新打开面板再试'
   button.disabled=!!ok
  }
  section.append(paragraph,button)
 }
})()
