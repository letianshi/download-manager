// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// 把当前网⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠页存成一个网页文件：样式、图片和字体都放进文件里，不带脚本，打开时不联网。
// 按现在看⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠到的样子保存，所以登录后才能看到的内容也会在文件里
const PAGE_MOST=80*1048576
function pageData(body,type){
 return new Promise((ok,no)=>{const r=new FileReader;r.onload=()=>ok('data:'+type+';base64,'+r.result.slice(r.result.indexOf(',')+1));r.onerror=no;r.readAsDataURL(body)})
}
async function snapshot(){
 const cache=new Map(),until=Date.now()+45000;let room=PAGE_MOST,busy=0;const line=[]
 const enter=()=>busy<8?(busy++,Promise.resolve()):new Promise(r=>line.push(r)),leave=()=>{const n=line.shift();if(n)n();else busy--}
 // 先由网页⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠自己取（用得上浏览器已有的缓存），跨网站读不到时交给扩展
 async function load(url,text){
  if(Date.now()>until||room<=0)return null
  await enter()
  try{
   let b
   try{const r=await fetch(url,{credentials:new URL(url).origin===location.origin?'same-origin':'omit',signal:AbortSignal.timeout(15000)});if(r.ok)b=await r.blob()}catch{}
   if(!b){
    if(!/^https?:/.test(url))return null
    const m=await chrome.runtime.sendMessage({asset:url}).catch(()=>null);if(!m)return null
    b=new Blob([Uint8Array.from(atob(m.data),c=>c.charCodeAt(0))],{type:m.type})
   }
   if(b.size>8388608||b.size>room)return null
   const type=(b.type||'').split(';')[0].toLowerCase();if(!text&&/html|script|json/.test(type))return null
   room-=b.size
   return text?await b.text():await pageData(b,/^[a-z]+\/[a-z0-9.+-]+$/.test(type)?type:'application/octet-stream')
  }catch{return null}finally{leave()}
 }
 const get=(url,text)=>{const k=(text?'t':'d')+url;if(!cache.has(k))cache.set(k,load(url,text));return cache.get(k)}
 const full=(u,base)=>{try{return new URL(u,base).href}catch{return ''}}
 // 样式里引⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠用的图片、字体和其他样式一起放进来
 async function css(s,base,deep=0){
  const out=[];let at=0
  for(const m of s.matchAll(/@import\s+(?:url\(\s*)?["']?([^"')\s;]+)["']?\s*\)?([^;]*);|url\(\s*(?:"([^"]*)"|'([^']*)'|([^"')\s]+))\s*\)/gi)){
   out.push(s.slice(at,m.index));at=m.index+m[0].length
   if(m[1]!==undefined){
    const u=full(m[1],base),t=deep<4&&/^https?:/.test(u)?get(u,true):null
    out.push((async()=>{const x=await t;if(!x)return '';const y=await css(x,u,deep+1),q=m[2].trim();return q?`@media ${q}{${y}}`:y})())
   }else{
    const u=m[3]??m[4]??m[5]
    if(/^(data:|#)/i.test(u)){out.push(m[0]);continue}
    out.push(get(full(u,base)).then(d=>d?`url("${d}")`:'url("data:,")'))
   }
  }
  out.push(s.slice(at));return (await Promise.all(out)).join('')
 }
 const rules=x=>{try{return [...x.cssRules].map(r=>r.cssText).join('\n')}catch{return null}}
 const style=(t,media)=>{const e=document.implementation.createHTMLDocument('').createElement('style');e.textContent=t.replace(/<\/style/gi,'<\\/style');if(media)e.setAttribute('media',media);return e}
 const jobs=[],doc=document.implementation.createHTMLDocument('')
 function copy(n){
  if(n.nodeType===3)return doc.createTextNode(n.data)
  if(n.nodeType!==1)return null
  const tag=n.localName
  if(/^(script|noscript|template|base|object|embed|applet|frame|frameset|flux-.*)$/.test(tag))return null
  if(tag==='meta'&&(n.httpEquiv||/^(charset)$/i.test(n.getAttributeNames()[0]||'')))return null
  if(tag==='link'){
   if(!/\bstylesheet\b/i.test(n.rel)||!n.href||n.disabled||!n.sheet)return null
   const e=style('',n.media),own=rules(n.sheet)
   jobs.push((async()=>{const t=own??await get(n.href,true);if(t)e.textContent=(await css(t,n.href)).replace(/<\/style/gi,'<\\/style')})());return e
  }
  if(tag==='style'){const e=style('',n.getAttribute('media')),t=(n.sheet&&rules(n.sheet))||n.textContent;jobs.push(css(t,document.baseURI).then(x=>{e.textContent=x.replace(/<\/style/gi,'<\\/style')}));return e}
  if(tag==='iframe'||tag==='video'||tag==='audio'){
   // 视频和嵌⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠入的网页不放进文件，留下同样大小的位置
   const b=n.getBoundingClientRect(),e=doc.createElement('div'),poster=tag==='video'&&n.poster?full(n.poster,document.baseURI):''
   if(b.width<2||b.height<2)return null
   e.setAttribute('style',`display:inline-block;max-width:100%;width:${Math.round(b.width)}px;height:${Math.round(b.height)}px;background:#8883 center/cover no-repeat`)
   if(poster)jobs.push(get(poster).then(d=>{if(d)e.style.backgroundImage=`url("${d}")`}))
   return e
  }
  if(tag==='source'&&n.parentNode?.localName==='picture')return null
  const e=n.namespaceURI==='http://www.w3.org/1999/xhtml'?doc.createElement(tag):doc.createElementNS(n.namespaceURI,n.tagName)
  for(const a of n.attributes){
   if(/^on|^(srcset|sizes|integrity|nonce|crossorigin|ping|srcdoc|action|formaction|loading|autofocus)$/i.test(a.name))continue
   try{
    if(/^(href|xlink:href)$/i.test(a.name)){
     if(tag==='use'||tag==='image'&&/^data:/i.test(a.value)||a.value.startsWith('#')){if(a.value.startsWith('#')||/^data:/i.test(a.value))e.setAttribute(a.name,a.value)}
     else if(tag==='image')jobs.push(get(full(a.value,document.baseURI)).then(d=>{if(d)e.setAttribute('href',d)}))
     else{const u=full(a.value,document.baseURI);if(/^(https?|mailto|tel|ftp):/i.test(u))e.setAttribute(a.name,u)}
    }else if(a.name==='style')jobs.push(css(a.value,document.baseURI).then(x=>e.setAttribute('style',x)))
    else if(a.name!=='src'&&a.name!=='poster'&&a.name!=='data')e.setAttribute(a.name,a.value)
   }catch{}
  }
  if(tag==='img'||tag==='input'&&n.type==='image'){
   const u=n.currentSrc||n.src||full(n.dataset?.src||'',document.baseURI)
   if(tag==='img'&&!e.hasAttribute('width')&&n.clientWidth&&!n.complete)e.setAttribute('width',n.clientWidth)
   if(u)jobs.push((/^data:/i.test(u)?Promise.resolve(u):get(u)).then(d=>{if(d)e.setAttribute('src',d)}))
  }
  if(tag==='canvas'){const i=doc.createElement('img');for(const a of ['class','id','style'])if(n.hasAttribute(a))i.setAttribute(a,n.getAttribute(a));try{i.src=n.toDataURL()}catch{}i.setAttribute('width',n.clientWidth);i.setAttribute('height',n.clientHeight);return i}
  // 填过的内⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠容按现在的样子保存，密码除外
  if(tag==='input'&&!/^(password|hidden|file)$/.test(n.type)){e.setAttribute('value',n.value);if(n.checked)e.setAttribute('checked','');else e.removeAttribute('checked')}
  else if(tag==='input'&&n.type!=='submit')e.removeAttribute('value')
  if(tag==='textarea'){e.textContent=n.value;return e}
  if(tag==='option'){if(n.selected)e.setAttribute('selected','');else e.removeAttribute('selected')}
  if(tag==='details'&&n.open)e.setAttribute('open','')
  // 只取网页⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠自己加的，不取浏览器内部的（例如 Firefox 里 SVG 的 use）
  const shadow=!/-|^(?:article|aside|blockquote|body|div|footer|h[1-6]|header|main|nav|p|section|span)$/.test(n.localName)?null:typeof chrome!=='undefined'&&chrome.dom?.openOrClosedShadowRoot?(()=>{try{return chrome.dom.openOrClosedShadowRoot(n)}catch{return null}})():n.openOrClosedShadowRoot||n.shadowRoot
  if(shadow){
   const t=doc.createElement('template');t.setAttribute('shadowrootmode','open')
   sheets(shadow,t.content);for(const c of shadow.childNodes){const x=copy(c);if(x)t.content.append(x)}
   e.append(t)
  }
  for(const c of n.childNodes){const x=copy(c);if(x)e.append(x)}
  return e
 }
 function sheets(root,to){for(const x of root.adoptedStyleSheets||[]){const t=rules(x),e=style('');if(t){to.append(e);jobs.push(css(t,document.baseURI).then(y=>{e.textContent=y.replace(/<\/style/gi,'<\\/style')}))}}}
 const root=copy(document.documentElement),head=root.querySelector('head')||root.insertBefore(doc.createElement('head'),root.firstChild)
 sheets(document,head)
 // 只允许文⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠件里自带的内容，不运行脚本，也不联网
 const meta=doc.createElement('meta');meta.setAttribute('http-equiv','Content-Security-Policy');meta.setAttribute('content',"default-src 'none'; img-src data:; font-src data:; style-src 'unsafe-inline'; base-uri 'none'; form-action 'none'")
 const set=doc.createElement('meta');set.setAttribute('charset','utf-8');head.prepend(set,meta)
 await Promise.all(jobs)
 const from=(location.origin+location.pathname).replace(/--/g,'%2D%2D')
 return new Blob(['<!DOCTYPE html>\n<!-- '+from+' -->\n'+root.outerHTML],{type:'text/html'})
}
let savingPage=false
// 只要正文
function pageWords(){const s=pageText(document,location.href);return s.length>20?new Blob([s],{type:'text/markdown'}):null}
chrome.runtime.onMessage.addListener((m,sender,reply)=>{
 if(sender.id!==chrome.runtime.id||m.savePage!==true||savingPage||chrome.extension.inIncognitoContext)return
 savingPage=true
 ;(async()=>{
  const file=m.text===true?pageWords():await snapshot(),key=crypto.randomUUID();if(!file)return false;fluxObjects.set(key,file)
  // 网页已经⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠存好就算完成；用户在 Download Manager 里确认或取消要等很久，不用等
  const sent=chrome.runtime.sendMessage({pageFile:true,page:true,pdf:m.pdf===true,quiet:m.quiet===true,key,size:file.size,type:file.type,name:'',title:document.title||location.hostname}).catch(()=>false).then(ok=>{if(!ok)fluxObjects.delete(key);return ok===true})
  return m.quiet===true?await sent:true
 })().then(reply,()=>reply(false)).finally(()=>{savingPage=false})
 return true
})
