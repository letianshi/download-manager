// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// 把网页的⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠正文取出来，写成 Markdown。扩展和应用共用这一段；只读网页，不改网页，也不联网
function pageText(doc,address){
 const LEAVE=/^(SCRIPT|STYLE|NOSCRIPT|TEMPLATE|NAV|ASIDE|FOOTER|FORM|BUTTON|INPUT|SELECT|TEXTAREA|IFRAME|OBJECT|EMBED|SVG|CANVAS|VIDEO|AUDIO|DIALOG)$/i
 const NOISE=/(^|[-_ ])(comments?|share|sharing|social|related|recommend\w*|promo\w*|advert\w*|ads?|cookie\w*|consent|newsletter|subscribe|sidebar|breadcrumbs?|toolbar|pagination)([-_ ]|$)/i
 const BLOCK=/^(ADDRESS|ARTICLE|BLOCKQUOTE|BODY|CENTER|DD|DETAILS|DIV|DL|DT|FIELDSET|FIGCAPTION|FIGURE|H[1-6]|HEADER|HGROUP|HR|LI|MAIN|OL|P|PRE|SECTION|SUMMARY|TABLE|UL)$/i
 const view=doc.defaultView,words=n=>(n.textContent||'').replace(/\s+/g,' ').trim().length,hidden=new Map()
 const linked=n=>[...n.querySelectorAll('a')].reduce((s,a)=>s+words(a),0)
 const skip=n=>{
  if(hidden.has(n))return hidden.get(n)
  let x=LEAVE.test(n.tagName)||n.hidden||n.getAttribute('aria-hidden')==='true'||/^(navigation|complementary|contentinfo|search|dialog)$/.test(n.getAttribute('role')||'')
  if(!x&&view){const s=view.getComputedStyle(n);x=s.display==='none'||s.visibility==='hidden'}
  hidden.set(n,x);return x
 }
 const out=n=>{for(let p=n;p&&p!==doc.body;p=p.parentElement)if(skip(p))return true;return false}
 // 段落越多⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠、越长、链接越少，越可能是正文
 const score=new Map()
 for(const p of doc.querySelectorAll('p,pre,blockquote,li,td,dd')){
  const n=words(p);if(n<25||out(p))continue
  const s=(1+Math.min(n/100,6))*(1-Math.min(1,linked(p)/n));let up=p.parentElement
  for(let k=1;up&&k<=3;up=up.parentElement,k++)score.set(up,(score.get(up)||0)+s/(k===1?1:k*2))
 }
 let root=null,best=0
 for(const [n,s] of score){const v=s*(NOISE.test(n.className+' '+n.id)?.3:1);if(v>best){best=v;root=n}}
 // 正文常被⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠分在几块里：外面如果就是文章本身，取整篇
 for(let p=root?.parentElement;p&&p!==doc.body;p=p.parentElement)if(/^(ARTICLE|MAIN)$/.test(p.tagName)||p.getAttribute('role')==='main'){if(linked(p)<words(p)*.5)root=p;if(p.tagName==='ARTICLE')break}
 root=root||doc.querySelector('article,main,[role=main]')||doc.body
 if(!root)return ''
 const whole=words(root)||1
 const link=u=>{try{const x=new URL(u,address||doc.baseURI);return /^(https?|mailto):$/.test(x.protocol)?x.href.replace(/[()\s]/g,c=>'%'+c.charCodeAt(0).toString(16).toUpperCase()):''}catch{return ''}}
 const plain=s=>s.replace(/[\\`*_[\]<>]/g,c=>'\\'+c)
 const line=s=>s.replace(/^(\s*)([#+-])(?=\s|#)/gm,'$1\\$2').replace(/^(\s*\d+)([.)])(?=\s)/gm,'$1\\$2')
 const mark=(s,m)=>{const t=s.trim();return t?s.match(/^\s*/)[0]+m+t+m+s.match(/\s*$/)[0]:s}
 const fence=(s,least)=>'`'.repeat(Math.max(least,...(s.match(/`+/g)||[]).map(x=>x.length+1)))
 function inline(n){
  let s=''
  for(const c of n.childNodes){
   if(c.nodeType===3){s+=plain(c.data.replace(/\s+/g,' '));continue}
   if(c.nodeType!==1||skip(c))continue
   const t=c.tagName.toUpperCase()
   if(t==='BR')s+='  \n'
   else if(t==='IMG'){const u=link(c.currentSrc||c.getAttribute('src')||'');if(u&&!((c.width||99)<40&&(c.height||99)<40))s+='!['+plain((c.alt||'').replace(/\s+/g,' '))+']('+u+')'}
   else if(t==='CODE'||t==='KBD'||t==='SAMP'){const x=c.textContent.replace(/\s+/g,' ').trim();if(x){const f=fence(x,1);s+=f+(x[0]==='`'||x.endsWith('`')?' '+x+' ':x)+f}}
   else if(t==='A'){const x=inline(c),h=(c.getAttribute('href')||'').trim(),u=h&&h[0]!=='#'?link(h):'';s+=x.trim()&&u?x.match(/^\s*/)[0]+'['+x.trim().replace(/\s*\n\s*/g,' ')+']('+u+')'+x.match(/\s*$/)[0]:x}
   else if(t==='STRONG'||t==='B')s+=mark(inline(c),'**')
   else if(t==='EM'||t==='I')s+=mark(inline(c),'*')
   else if(t==='DEL'||t==='S')s+=mark(inline(c),'~~')
   else s+=(BLOCK.test(t)?' ':'')+inline(c)+(BLOCK.test(t)?' ':'')
  }
  return s
 }
 const tidy=s=>line(s.replace(/[ \t]+/g,' ').replace(/ ?\n ?/g,'\n').replace(/([^\n])\n/g,'$1  \n').trim())
 const pad=(s,first,rest)=>s.split('\n').map((x,i)=>i?(x?rest+x:''):first+x).join('\n')
 function list(n,tight){
  let k=Number(n.getAttribute('start'))||1;const own=[]
  for(const c of n.children){if(skip(c))continue;const b=blocks(c);if(!b.length)continue;const m=n.tagName==='OL'?(k++)+'. ':'- ';own.push(pad(b.join(b.length>1&&!/^(- |\d+\. )/.test(b[1])?'\n\n':'\n'),m,' '.repeat(m.length)))}
  return own.join('\n')
 }
 function table(n){
  const rows=[...n.rows||[]].filter(r=>!skip(r)).map(r=>[...r.cells].flatMap(c=>[inline(c).replace(/\s+/g,' ').trim().replace(/\|/g,'\\|'),...Array(Math.min(20,Math.max(1,c.colSpan||1))-1).fill('')]))
  const wide=Math.max(0,...rows.map(r=>r.length));if(!wide)return[]
  // 用来排版的表格按普通内容写
  if(wide===1||n.querySelector('table'))return [...n.rows].flatMap(r=>[...r.cells]).flatMap(blocks)
  const row=r=>'| '+Array.from({length:wide},(_,i)=>r[i]||'').join(' | ')+' |'
  return [[row(rows[0]),'|'+' --- |'.repeat(wide),...rows.slice(1).map(row)].join('\n')]
 }
 function blocks(n){
  const all=[];let run=''
  const end=()=>{const t=tidy(run);run='';if(t)all.push(t)}
  for(const c of n.childNodes){
   if(c.nodeType===3){run+=plain(c.data.replace(/\s+/g,' '));continue}
   if(c.nodeType!==1||skip(c))continue
   const t=c.tagName.toUpperCase()
   if(NOISE.test(c.className+' '+c.id)&&words(c)<whole*.4)continue
   if(!BLOCK.test(t)&&!c.querySelector('p,div,ul,ol,table,pre,h1,h2,h3,h4,blockquote,section')){const box={childNodes:[c]};run+=inline(box);continue}
   end()
   if(/^H[1-6]$/.test(t)){const x=inline(c).replace(/\s+/g,' ').trim();if(x)all.push('#'.repeat(Number(t[1]))+' '+x)}
   else if(t==='P'||t==='SUMMARY'||t==='DT'||t==='FIGCAPTION'){run=inline(c);end()}
   else if(t==='UL'||t==='OL'){const x=list(c);if(x)all.push(x)}
   else if(t==='BLOCKQUOTE'){const x=blocks(c).join('\n\n');if(x)all.push(x.split('\n').map(l=>l?'> '+l:'>').join('\n'))}
   else if(t==='PRE'){const x=c.textContent.replace(/\n$/,'');if(x.trim()){const f=fence(x,3),k=/(?:^|\s)lang(?:uage)?-([\w+#.-]{1,20})/.exec(c.className+' '+(c.querySelector('code')?.className||''));all.push(f+(k?k[1]:'')+'\n'+x+'\n'+f)}}
   else if(t==='TABLE')all.push(...table(c))
   else if(t==='HR')all.push('---')
   else all.push(...blocks(c))
  }
  end();return all
 }
 const meta=(...l)=>{for(const q of l){const e=doc.querySelector(q),v=(e?.getAttribute('content')||e?.getAttribute('datetime')||'').replace(/\s+/g,' ').trim();if(v)return v}return ''}
 const body=blocks(root),title=(meta('meta[property="og:title"]')||doc.title||'').replace(/\s+/g,' ').trim(),from=link(address||doc.querySelector('link[rel=canonical]')?.getAttribute('href')||'')
 if(!body.length)return ''
 // 正文里已经有同样的大标题就不再写一遍
 const same=s=>s.replace(/[\\#*_\s]/g,''),top=body.findIndex(b=>/^# /.test(b)),has=top>=0&&top<4&&(same(title).includes(same(body[top]))||same(body[top]).includes(same(title)))
 const head=has?body.splice(top,1)[0]:title?'# '+plain(title):'',author=meta('meta[name=author]'),day=/^\d{4}-\d\d-\d\d/.exec(meta('meta[property="article:published_time"]','time[datetime]'))?.[0]||''
 const info=[/^http/.test(from)?'<'+from+'>':'',/^http/.test(author)?'':plain(author),day].filter(Boolean).join(' · ')
 return [head,info,...body].filter(Boolean).join('\n\n')+'\n'
}
