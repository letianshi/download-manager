// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// 右键“下载本页的图片和视频”：取最大的图、原图链接，忽略小图标和非网络地址
const fs=require('fs'),path=require('path'),vm=require('vm'),assert=require('assert')
const s=fs.readFileSync(path.join(__dirname,'../Chrome/video.js'),'utf8'),a=s.indexOf('function mediaList'),b=s.indexOf('function linkList')
const c=vm.createContext({URL,Set,location:{href:'https://site.example/a/'},document:{}});vm.runInContext(s.slice(a,b),c)
const img=(o,link)=>({naturalWidth:800,naturalHeight:600,src:'',currentSrc:'',getAttribute:()=>o.srcset||null,closest:()=>link?{href:link,pathname:new URL(link).pathname}:null,...o})
const root={querySelectorAll:q=>q==='img'?[img({src:'/one.jpg'}),img({src:'/icon.png',naturalWidth:32}),img({src:'s.jpg',srcset:'s.jpg 400w, /m,w_9/l.jpg 1600w, m.jpg 800w'}),img({src:'t.jpg'},'https://site.example/full/t.PNG'),img({src:'u.jpg'},'https://site.example/page'),img({src:'data:image/png;base64,AA'}),img({src:'/one.jpg'})]
 :[{currentSrc:'blob:https://x/1',querySelector:()=>null},{src:'',querySelector:()=>({src:'https://cdn.example/v.mp4'})}]}
assert.deepStrictEqual([...c.mediaList(root)],['https://site.example/one.jpg','https://site.example/m,w_9/l.jpg','https://site.example/full/t.PNG','https://site.example/a/u.jpg','https://cdn.example/v.mp4'])
console.log('PASS 本页图片和视频')
