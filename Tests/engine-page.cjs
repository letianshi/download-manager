// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// 交给引擎⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的网页：找对帖子、只接受同主机 https、诊断信息不含链接参数和标题
const fs=require('node:fs'),vm=require('node:vm'),path=require('node:path'),assert=require('node:assert/strict')
const read=f=>fs.readFileSync(path.join(__dirname,'../Chrome',f),'utf8')
const c=vm.createContext({URL});vm.runInContext(read('quality.js'),c)
const box=(hrefs,parent,tag='DIV')=>({tagName:tag,parentElement:parent,querySelectorAll:()=>hrefs.map(href=>({href}))})
const v=p=>({parentElement:p}),X='https://x.com'
assert.equal(c.enginePageFor(v(null),X+'/a/status/12?s=20#t'),X+'/a/status/12?s=20')
assert.equal(c.enginePageFor(v(box([],box([X+'/bob/status/77',X+'/bob/status/77/photo/1',X+'/bob']))),X+'/home'),X+'/bob/status/77')
assert.equal(c.enginePageFor(v(box([X+'/a/status/1',X+'/b/status/2'],null,'ARTICLE')),X+'/home'),undefined)
assert.equal(c.enginePageFor(v(box(['https://evil.test/a/status/1'])),X+'/home'),X+'/home')
assert.equal(c.enginePageFor(v(null),X+'/'),undefined)
assert.equal(c.enginePageFor(v(box(['https://www.instagram.com/reel/AbC_1/?x=1'])),'https://www.instagram.com/explore/'),'https://www.instagram.com/reel/AbC_1')
const w=read('worker.js'),k=vm.createContext({URL,TextEncoder})
const cut=n=>{const i=w.indexOf('function '+n);return w.slice(i,w.indexOf('\n}\n',i)+3)}
vm.runInContext(['signedLink','titleName','videoPayload','enginePage','pagePayload'].map(cut).join('\n'),k)
assert.equal(k.enginePage('https://a.test/v/1#x','https://a.test/home'),'https://a.test/v/1')
for(const bad of ['http://a.test/v','https://b.test/v','https://u:p@a.test/v','https://a.test:8/v','https://a.test/','https://a.test/v?token=1','x'])assert.equal(k.enginePage(bad,'https://a.test/home'),undefined,bad)
const p=k.pagePayload('https://a.test/v/1',720,'../标题/一:二');assert.equal(p.name,'_标题_一_二-720p.mp4');assert.equal(p.quality,720);assert(p.stream&&!p.session)
const s=read('video.js'),d=vm.createContext({allVideos:()=>[],URL,Map,Date,Number,Math,Set,window:{},document:{querySelectorAll:()=>[]},location:{hostname:'a.test',pathname:'/watch/SecretUser99/x'},chrome:{runtime:{getManifest:()=>({version:'t'})}},fluxLists:new Map([['u',{kind:'HLS',url:'https://cdn.test/p/a.m3u8?token=SECRET',text:'#EXTM3U'}]])})
d.window.top=d.window
vm.runInContext(s.slice(s.indexOf('const engineSeen'),s.indexOf('function makePanel')),d)
const t=d.diagnosticText({currentSrc:'https://cdn.test/f.mp4?token=SECRET',videoWidth:1,videoHeight:1,duration:3,readyState:4})
assert(!/SECRET|token|a\.m3u8|SecretUser/.test(t),t);assert(t.includes('a.test/watch/*/x')&&t.includes('HLS@cdn.test'))
console.log('PASS 引擎网页识别、同主机校验、文件名和诊断信息脱敏')
