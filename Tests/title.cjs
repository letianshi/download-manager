// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// 随机编号⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠或通用文件名改用网页标题，正常文件名保持不变
const fs=require('node:fs'),vm=require('node:vm'),path=require('node:path'),assert=require('node:assert/strict')
const src=fs.readFileSync(path.join(__dirname,'../Chrome/worker.js'),'utf8'),k=vm.createContext({URL,TextEncoder})
vm.runInContext(src.slice(src.indexOf('function titleName'),src.indexOf('// 视频页交给引擎')),k)
const n=k.titleName
for(const x of ['65964648-6b9a-11eb-90a1-fade0dfb67f8.mp4','2gOi0pOglx0866DkFKGc01041204xuxH0E020.mp4','index.mp4','master.mp4','1234567_890.mp4'])assert.equal(n(x,'(12) 写春联/教程 - 知乎'),'写春联_教程 - 知乎.mp4',x)
for(const x of ['Big_Buck_Bunny_4K.webm','my-holiday-2024.mp4','lecture01.mp4','Understanding.mp4'])assert.equal(n(x,'标题'),x,x)
assert.equal(n('index.mp4',''),'index.mp4');assert.equal(n('index.mp4','微博正文 - 微博'),'index.mp4');assert.equal(n('index.mp4','../../x'),'_.._x.mp4')
const p=k.videoPayload({url:'https://c.test/a/index.m3u8',kind:'HLS'},'https://p.test',720,'😀'.repeat(90))
assert(Buffer.byteLength(p.name)<=230&&p.name.endsWith('-720p.mp4')&&p.name.startsWith('😀'));console.log('PASS title names')
