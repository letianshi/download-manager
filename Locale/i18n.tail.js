// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// 诊断信息⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠由固定短词和数值拼成，供反馈问题时使用，中文以外一律显示英文
const fluxReport={'边播边存':'Save while playing','被设置过滤':'hidden by settings','页面视频':'page videos','（嵌入框架）':' (embedded frame)','播放器':'Player','清晰度':'quality','总清单':'master lists','未查询':'not checked','进行中':'running','未使用':'not used','不可用':'unavailable','诊断':'diagnostics','时间':'Time','网站':'Site','时长':'length','状态':'state','错误':'error','加密':'Protected','框架':'frames','清单':'Lists','来源':'source','候选':'Candidates','引擎':'Engine','是':'yes','否':'no','有':'yes','无':'none'}
let fluxPatterns
const fluxMessage=k=>{try{return chrome.i18n.getMessage(k)}catch{return ''}}
const fluxOriginal=()=>['','zh_CN'].includes(fluxMessage('lang')||'')
// 文字按 ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠Chrome 写，装在同类浏览器里时换成那个浏览器的名字
const fluxBrand=(()=>{try{if(/\bFirefox\//.test(navigator.userAgent))return 'Firefox';const b=(navigator.userAgentData?.brands||[]).map(x=>x.brand);return b.includes('Microsoft Edge')?'Microsoft Edge':b.includes('Brave')?'Brave':b.includes('Opera')?'Opera':''}catch{return ''}})()
const fluxSay=s=>{const t=fluxPhrase(s);return fluxBrand&&typeof t==='string'?t.replace(/\bChrom\p{L}*/gu,fluxBrand):t}
function fluxPhrase(s){
 if(typeof s!=='string'||!/[\u3000-\uffef]/.test(s)||fluxOriginal())return s
 const at=fluxKeys.indexOf(s)
 if(at>=0)return fluxMessage('s'+at)||s
 if(s.includes(' · '))return s.split(' · ').map(fluxSay).join(' · ')
 fluxPatterns||=fluxKeys.flatMap((k,i)=>k.includes('{}')?[[new RegExp('^'+k.split('{}').map(x=>x.replace(/[.*+?^${}()|[\]\\]/g,'\\$&')).join('(.+?)')+'$'),fluxMessage('s'+i)]]:[])
 for(const [r,out] of fluxPatterns){const m=out&&r.exec(s);if(m){let i=0;return out.replaceAll('{}',()=>fluxSay(m[++i]))}}
 return s
}
function fluxSayReport(s){
 if(fluxOriginal())return s
 return s.split('\n').map(l=>l.split(/( · | )/).map(w=>Object.hasOwn(fluxReport,w)?fluxReport[w]:w.replace('（嵌入框架）',fluxReport['（嵌入框架）'])).join('')).map(l=>l.split(' · ').map(fluxSay).join(' · ')).join('\n')
}
// 弹窗：现⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠有和之后变化的文字都翻译
function fluxTranslate(root){
 if(fluxOriginal()&&!fluxBrand)return
 root.dir=fluxMessage('@@bidi_dir')||'ltr'
 const text=n=>{const t=n.data.trim(),x=fluxSay(t);if(x!==t)n.data=n.data.replace(t,()=>x)}
 const node=n=>{
  if(n.nodeType===3){if(!/^(STYLE|SCRIPT)$/.test(n.parentNode?.nodeName))text(n);return}
  if(n.nodeType!==1)return
  for(const a of ['title','placeholder','aria-label']){const v=n.getAttribute(a);if(v){const x=fluxSay(v);if(x!==v)n.setAttribute(a,x)}}
  n.childNodes.forEach(node)
 }
 node(root)
 new MutationObserver(list=>{for(const m of list){if(m.type==='childList')m.addedNodes.forEach(node);else node(m.target)}}).observe(root,{subtree:true,childList:true,characterData:true,attributes:true,attributeFilter:['title','placeholder','aria-label']})
}
