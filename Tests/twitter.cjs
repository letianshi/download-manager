// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// 推特信息⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠流：只列当前视频，带清晰度；总清单不被挤掉；声音清单不出现
const fs=require('node:fs'),vm=require('node:vm'),path=require('node:path'),assert=require('node:assert/strict')
const read=f=>fs.readFileSync(path.join(__dirname,'../Chrome',f),'utf8')
let hear
const c=vm.createContext({URL,Math,Number,document:{querySelector:()=>null},location:{href:"https://x.com/"},window:{addEventListener:(t,f)=>{if(t==='message')hear=f}},chrome:{runtime:{sendMessage:async()=>false}}})
c.window.window=c.window
vm.runInContext(read('capture.js')+'\n;globalThis.lists=fluxLists',c);vm.runInContext(read('quality.js'),c)
const post=(url,text)=>hear({source:c.window,data:{flux:1,list:'HLS',url,text}})
const media=s=>'#EXTM3U\n#EXTINF:'+s+',\na.m4s\n#EXT-X-ENDLIST'
for(let i=1;i<=40;i++){
 const b='/ext_tw_video/'+(1000+i)+'/pu/pl/',h='https://video.twimg.com'
 post(h+b+'main.m3u8?variant_version=1','#EXTM3U\n#EXT-X-MEDIA:TYPE=AUDIO,GROUP-ID="a",URI="'+b+'mp4a/128000/s.m3u8"\n'+[[480,270],[1280,720],[1920,1080]].map(([w,q])=>'#EXT-X-STREAM-INF:BANDWIDTH=1,RESOLUTION='+w+'x'+q+'\n'+b+'avc1/'+w+'x'+q+'/v.m3u8').join('\n'))
 post(h+b+'avc1/1280x720/v.m3u8',media(40+i));post(h+b+'mp4a/128000/s.m3u8',media(40+i))
}
const menu=v=>c.ownVideo(c.mergeLists([],c.lists.values(),v.currentSrc).list,v)
for(const id of [1001,1040]){
 const r=menu({currentSrc:'blob:https://x.com/1',poster:'https://pbs.twimg.com/ext_tw_video_thumb/'+id+'/pu/img/a.jpg',duration:id-960})
 assert.equal(r.length,1);assert(r[0].url.includes('/'+id+'/pu/pl/main.m3u8'));assert.equal(r[0].seconds,id-960)
 assert.deepEqual(Array.from(c.fluxQualities(c.lists.get(r[0].url).text,'HLS'),x=>x.label),['1080p · 1920×1080','720p · 1280×720','270p · 480×270'])
}
// 总清单缺⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠失时：声音清单不出现，画面清单从地址得出清晰度；别的视频不混入
for(const k of [...c.lists.keys()])if(k.includes('main'))c.lists.delete(k)
const r=menu({currentSrc:'blob:x',poster:'https://pbs.twimg.com/amplify_video_thumb/1007/img/a.jpg',duration:47})
assert.equal(r.length,1);assert.equal(c.pathSize(r[0].url),'720p · 1280×720')
assert.equal(menu({currentSrc:'blob:x',poster:'https://pbs.twimg.com/ext_tw_video_thumb/9/pu/img/a.jpg',duration:47}).length,0)
// 其他网站⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠：不删除，只把时长相符的排前
const g=c.ownVideo([{url:'https://a.test/1',seconds:9},{url:'https://a.test/2',seconds:60}],{currentSrc:'blob:x',poster:'',duration:60})
assert.deepEqual(Array.from(g,x=>x.seconds),[60,9])
assert.equal(c.fluxQualities('#EXTM3U\n#EXT-X-STREAM-INF:RESOLUTION=720x1280\na','HLS')[0].label,'720p · 720×1280')
console.log('PASS 推特信息流只列当前视频并带清晰度，声音清单与其他视频不混入，竖屏标注正确')
