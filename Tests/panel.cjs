// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
const fs=require('node:fs'),vm=require('node:vm'),path=require('node:path'),assert=require('node:assert/strict')
const src=fs.readFileSync(path.join(__dirname,'../Chrome/worker.js'),'utf8')
const entries=['first','second','iframe','quality'].map((id,i)=>({frameId:i===2?4:0,url:'https://media.test/'+id}))
let listener
const chrome={runtime:{onMessage:{addListener:f=>listener=f}},storage:{session:{get:async()=>({v1:entries})}}}
const from=src.indexOf('function videoChoices')
vm.runInNewContext(src.slice(from,src.indexOf('chrome.runtime.onMessage.addListener',src.indexOf('if(!msg.videoList',from))),{chrome})
;(async()=>{
 const result=await new Promise(reply=>listener({videoList:true,url:entries[0].url,exclude:[entries[1].url]},{tab:{id:1},frameId:0},reply))
 assert.deepEqual(Array.from(result,x=>x.url),[entries[0].url,entries[3].url])
 console.log('PASS separate video sources, iframe isolation, alternate quality')
})().catch(e=>{console.error(e);process.exitCode=1})
const videoContext=vm.createContext({URL,TextEncoder})
vm.runInContext(src.slice(src.indexOf('function titleName'),src.indexOf('chrome.runtime.onMessage.addListener',src.indexOf('function videoPayload'))),videoContext)
const payload=videoContext.videoPayload
const mp4=payload({url:'https://media.test/video.mp4?sig=demo',kind:'视频'},'https://media.test')
assert(mp4.video&&mp4.session&&!mp4.stream&&!mp4.anon&&mp4.name==='video.mp4')
const hls=payload({url:'https://media.test/list.m3u8',kind:'HLS'},'https://another.test')
assert(hls.stream&&!hls.session&&hls.anon&&hls.name==='list.mp4')
assert.throws(()=>payload({url:'file:///tmp/demo.mp4'},'https://media.test'))
assert.throws(()=>payload({url:'https://user:pass@media.test/file'},'https://media.test'))
console.log('PASS native video request, streaming classification, URL checks')
const content=fs.readFileSync(path.join(__dirname,'../Chrome/video.js'),'utf8')
vm.runInContext(content.slice(content.indexOf('function mergeSources'),content.indexOf('function makePanel')),videoContext)
const active='https://test.example/current.mp4'
const choices=videoContext.mergeSources([{url:active,size:55,kind:'视频'}],[
 {src:active,label:'720p'},{src:'https://test.example/alternate.webm',type:'video/webm',label:'1080p'},
 {src:'https://test.example/live',type:'application/x-mpegURL'},{src:'javascript:void(0)'},{src:'data:,x'}
],active)
assert.equal(choices.length,3)
assert.equal(choices[0].size,55)
assert.equal(choices[1].label,'1080p')
assert.equal(choices[2].kind,'HLS')
console.log('PASS declared video variants and unsafe source filtering')
const allowed=videoContext.includedVideo
assert.equal(allowed(choices[0],{min:1}),false)
assert.equal(allowed(choices[0],{formats:['mp4']}),true)
assert.equal(allowed(choices[1],{formats:['mp4']}),false)
assert.equal(allowed(choices[1],{min:200,formats:['webm']}),true)
assert.equal(allowed(choices[2],{min:200,formats:['m3u8']}),true)
console.log('PASS format list and small-file threshold')
const qualitySource=fs.readFileSync(path.join(__dirname,'../Chrome/quality.js'),'utf8')
vm.runInContext(qualitySource,videoContext)
const playlist='#EXTM3U\n#EXT-X-STREAM-INF:NAME="240",RESOLUTION=320x184\na.m3u8\n#EXT-X-STREAM-INF:RESOLUTION=1280x720,NAME="HD"\nb.m3u8\n#EXT-X-STREAM-INF:RESOLUTION=0x0\ninvalid.m3u8'
assert.deepEqual(Array.from(videoContext.fluxQualities(playlist,'HLS'),r=>r.height),[720,184])
const selected=payload({url:'https://media.test/list.m3u8',kind:'HLS'},'https://media.test',720)
assert.equal(selected.quality,720)
assert.equal(selected.name,'list-720p.mp4')
assert.equal(payload({url:selected.url,kind:'HLS'},'https://media.test','720').quality,undefined)
console.log('PASS quality selector preserves exact height and uses distinct filenames')
const pageURL='https://www.youtube.com/watch?v=aqz-KE-bpKQ'
assert.equal(videoContext.mediaPage(pageURL+'&t=30'),pageURL)
assert.equal(videoContext.mediaPage('https://m.youtube.com/shorts/aqz-KE-bpKQ'),pageURL)
assert.equal(videoContext.mediaPage('https://youtube.com.bad.test/watch?v=aqz-KE-bpKQ'),undefined)
assert.equal(videoContext.mediaPage('https://www.pornhub.com/view_video.php?viewkey=demo123&tracking=1'),'https://www.pornhub.com/view_video.php?viewkey=demo123')
assert.equal(videoContext.directQuality({url:active},{currentSrc:active,videoWidth:1920,videoHeight:1080}),'1080p · 1920×1080')
assert.equal(videoContext.directQuality({url:active+'?height=720'}),'720p')
assert.equal(videoContext.directQuality({url:active}),'清晰度未知')
const full=payload({url:pageURL,kind:'PAGE'},'https://www.youtube.com',720)
assert(full.stream&&!full.session&&full.quality===720)
console.log('PASS page URL validation, page stream selection and direct quality labels')
const workerPage=vm.runInNewContext('('+src.slice(src.indexOf('function mediaPage('),src.indexOf('chrome.runtime.onMessage.addListener',src.indexOf('function mediaPage(')))+')',{URL})
for(const parse of [workerPage,videoContext.mediaPage]){
 for(const url of ['https://www.youtube-nocookie.com/embed/aqz-KE-bpKQ?autoplay=1','https://youtu.be/aqz-KE-bpKQ?t=3'])assert.equal(parse(url),pageURL)
 for(const url of ['https://www.pornhub.com/embed/demo123','https://www.pornhub.com/video/show?viewkey=demo123'])assert.equal(parse(url),'https://www.pornhub.com/view_video.php?viewkey=demo123')
 for(const url of ['https://youtu.be/aqz-KE-bpKQ/x','https://youtube-nocookie.com.bad.test/embed/aqz-KE-bpKQ','https://bad.test@www.pornhub.com/embed/demo123','https://www.pornhub.com/embed/demo123%2Fx'])assert.equal(parse(url),undefined)
}
console.log('PASS embedded players and short URLs, consistent validation across worker and menu')
const siteLink=(href,visible=true)=>({href,innerText:'HD 720p',download:'',getClientRects:()=>visible?[{}]:[],closest:()=>null})
const doc={querySelectorAll:()=>[siteLink('/authorized/movie.mp4'),siteLink('/authorized/movie.mp4'),siteLink('/hidden.mp4',false),siteLink('/seg.mp4?range=0'),siteLink('https://other.example/movie.mp4'),siteLink('javascript:void(0)'),siteLink('/redirect')]}
const offered=videoContext.siteDownloads(doc,pageURL)
assert.equal(offered.length,1)
assert.equal(offered[0].label,'720p')
assert.equal(offered[0].url,'https://www.youtube.com/authorized/movie.mp4')
assert.equal(videoContext.siteDownloads(doc,'https://www.youtube.com/').length,0)
console.log('PASS visible download links on recognized pages, no hidden or cross-origin links')
const linked=(obj,meta=[])=>({querySelectorAll:s=>s.startsWith('script')?[{textContent:JSON.stringify(obj)}]:s.startsWith('meta')?meta:[]})
const videoData={'@type':'VideoObject',url:pageURL,contentUrl:'https://media.googlevideo.com/sample.mp4',height:720}
assert.equal(videoContext.independentSources(linked(videoData),pageURL)[0].label,'720p')
for(const bad of ['https://bad.example/f.mp4','https://media.googlevideo.com/chunk-1.mp4','https://media.googlevideo.com/f.mp4?range=0-999',pageURL]){
 assert.equal(videoContext.declaredFiles(linked({...videoData,contentUrl:bad}),pageURL).length,0)
}
assert.equal(videoContext.declaredFiles(linked({...videoData,url:'https://youtu.be/AAAAAAAAAAA'}),pageURL).length,0)
const ph='https://cn.pornhub.com/view_video.php?viewkey=demo123'
assert.equal(videoContext.declaredFiles(linked({},[{content:'https://cdn.phncdn.com/video.m3u8'}]),ph)[0].kind,'HLS')
console.log('PASS standalone file metadata, CDN scope, wrong video and fragments rejected')
