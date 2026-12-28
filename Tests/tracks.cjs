// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// B 站播⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠放器地址：时长匹配、8K 与编码选择、受保护内容、伪造地址，以及后台再次校验
const fs=require('node:fs'),vm=require('node:vm'),path=require('node:path'),assert=require('node:assert/strict')
const read=f=>fs.readFileSync(path.join(__dirname,'../Chrome',f),'utf8')
const c=vm.createContext({URL});vm.runInContext(read('quality.js'),c)
const H='https://upos-sz-a.bilivideo.com/x/',t=(id,w,h,codecs,name,extra)=>({id,width:w,height:h,codecs,bandwidth:8e6,urls:[H+name+'.m4s?sign=S',...(extra||[])]})
const audio=[{id:30232,codecs:'mp4a.40.2',bandwidth:1e5,urls:[H+'a1.m4s']},{id:30280,codecs:'mp4a.40.2',bandwidth:2e5,urls:[H+'a2.m4s']}]
const play={locked:false,seconds:3910,audio,video:[t(127,7680,4320,'av01.0','k8av'),t(127,7680,4320,'hev1.1','k8hevc',['https://x.mcdn.bilivideo.cn:8082/k.m4s','https://evil.test/k.m4s']),t(125,3840,2160,'hev1.2','hdr'),t(120,3840,2160,'avc1.6','k4'),t(80,1920,1080,'avc1.6','p')]}
const rows=c.trackRows([{...play,seconds:15},play],3910.4).rows
assert.equal(rows.map(x=>x.label).join('|'),'4320p 8K · 7680×4320|2160p HDR · 3840×2160|2160p 4K · 3840×2160|1080p · 1920×1080')
assert.equal(rows[0].codec,'hev1');assert.equal(rows[0].video.length,1);assert(rows[0].video[0].includes('k8hevc'));assert(rows[0].audio[0].includes('a2'))
assert.equal(c.trackRows([play],200).rows.length,0)
assert.equal(c.trackRows([{...play,locked:true}],3910).locked,true)
assert.equal(c.trackRows([{...play,video:[t(127,7680,4320,'hev1','k')].map(x=>({...x,urls:['http://a.bilivideo.com/k.m4s','https://bilivideo.com.evil.test/k.m4s']}))}],3910).rows.length,0)
assert.equal(c.trackRows('x',1).rows.length,0);assert.equal(c.trackRows([null,{}],3910).rows.length,0)
const w=read('worker.js'),k=vm.createContext({URL,TextEncoder}),cut=n=>{const i=w.indexOf('function '+n);return w.slice(i,w.indexOf('\n}\n',i)+3)}
vm.runInContext(['titleName','samePlayer','videoPayload','pagePayload','trackPayload'].map(cut).join('\n'),k)
const m={id:127,height:4320,codec:'hev1',video:[...rows[0].video],audio:[...rows[0].audio],title:'风景'},P='https://www.bilibili.com/video/BV1/?spm=1&p=2'
const p=k.trackPayload(m,P)
assert.equal(p.url,'https://www.bilibili.com/video/BV1/?p=2#flux-q127');assert.equal(p.name,'风景-4320p.mp4');assert(p.tracks.hevc&&p.stream&&!p.session)
for(const [bad,page] of [[{...m,video:['https://evil.test/a.m4s']},P],[{...m,audio:['https://a.bilivideo.com:8082/a.m4s']},P],[{...m,video:[]},P],[m,'https://evil.test/video/1'],[{...m,id:'1'},P]])assert.throws(()=>k.trackPayload(bad,page))
console.log('PASS B 站 8K 画质、时长匹配、受保护检测和地址校验')
