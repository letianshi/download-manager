// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// 直播间：抖音从播放器组件、斗鱼从播放器自己的请求读到播放地址；其他网站不启用；FLV 直播和普通 FLV 文件分得开；文件名不用编号
const fs=require('node:fs'),vm=require('node:vm'),path=require('node:path'),assert=require('node:assert/strict')
const read=f=>fs.readFileSync(path.join(__dirname,'../Chrome',f),'utf8')
function page(hostname,video,answer){
 const on={},posts=[],w={addEventListener:(t,f)=>{(on[t]??=[]).push(f)},postMessage:m=>posts.push(m)}
 const reply={ok:true,clone:()=>({json:async()=>answer}),headers:{get:()=>'text/html'},body:{}};w.fetch=async()=>reply
 const c=vm.createContext({window:w,URL,TextDecoder,TextEncoder,setInterval(){},sessionStorage:{getItem:()=>null,removeItem(){}},location:{hostname,pathname:'/1',href:'https://'+hostname+'/1',origin:'https://'+hostname},document:{baseURI:'https://'+hostname+'/1',addEventListener(){},getElementById:()=>null,querySelectorAll:()=>video?[video]:[]}})
 w.window=w;vm.runInContext(read('sniff.js'),c)
 return {w,ask:()=>{posts.length=0;for(const f of on.message||[])f({source:w,data:{fluxRoom:1}});return posts.find(x=>x.room)?.room}}
}
const plain=x=>JSON.parse(JSON.stringify(x))
;(async()=>{
 const H='https://pull-hls.douyincdn.com/stage/a',store={roomStore:{roomInfo:{room:{title:'云游',stream_url:{hls_pull_url_map:{SD1:H+'_ld.m3u8?s=1',FULL_HD1:H+'.m3u8?s=1',HD1:H+'_hd.m3u8?s=1',ORIGIN:H+'x.m3u8'}}}}}}
 let f={memoizedProps:{value:{store}},return:null};for(let i=0;i<40;i++)f={memoizedProps:{a:1},return:f}
 const v={clientWidth:9,clientHeight:9,parentElement:null,__reactFiber$x:f}
 assert.deepEqual(plain(page('live.douyin.com',v).ask()),{title:'云游',rows:[{name:'FULL HD',url:H+'.m3u8?s=1'},{name:'HD',url:H+'_hd.m3u8?s=1'},{name:'SD',url:H+'_ld.m3u8?s=1'}]})
 assert.deepEqual(plain(page('live.douyin.com',null).ask()),{title:'',rows:[]},'没有播放器时不出错')
 const d=page('www.douyu.com',null,{data:{room_id:1,rtmp_url:'https://hw.douyucdn2.cn/live/',rtmp_live:'1.flv?k=1'}});assert.deepEqual(plain(d.ask().rows),[])
 await d.w.fetch('https://www.douyu.com/lapi/live/getH5PlayV1/1',{method:'POST'});await new Promise(r=>setTimeout(r,5));assert.deepEqual(plain(d.ask().rows),[{name:'',url:'https://hw.douyucdn2.cn/live/1.flv?k=1'}])
 assert.equal(page('www.example.com',v).ask(),undefined,'其他网站不启用')
 // 收到的地址只认这两家的直播服务器
 const src=read('capture.js'),i=src.indexOf('function playerRoom('),say=[],hear=[],win={addEventListener:(t,f)=>hear.push(f),removeEventListener(){},postMessage:m=>say.push(m)}
 const k=vm.createContext({window:win,URL,Set,Promise,setTimeout,clearTimeout,location:{origin:'https://live.douyin.com'}});vm.runInContext(src.slice(i,src.indexOf('\n}\n',i)+3),k)
 const got=vm.runInContext('playerRoom()',k);hear[0]({source:win,data:{flux:1,room:{title:' 标题 ',rows:[{name:'HD',url:H+'.m3u8?1'},{name:'HD',url:H+'.m3u8?2'},{name:'x<',url:'https://a.douyucdn2.cn/live/2.xs'},{name:'HD',url:'https://evil.test/a.m3u8'},{name:'HD',url:'https://douyincdn.com.evil.test/a.flv'},{name:'HD',url:'file:///a.flv'},{name:'HD',url:H+'.mp4'}]}}})
 assert.deepEqual(plain(await got),{title:'标题',rows:[{name:'HD',url:H+'.m3u8?1',kind:'HLS'},{name:'',url:'https://a.douyucdn2.cn/live/2.xs',kind:'FLV'}]})
 // 发给应用
 const w=read('worker.js'),c=vm.createContext({URL,TextEncoder}),cut=n=>{const i=w.indexOf('function '+n);return w.slice(i,w.indexOf('\n}\n',i)+3)};vm.runInContext(['titleName','samePlayer','videoPayload'].map(cut).join('\n'),c)
 const p=c.videoPayload({url:'https://a.douyucdn2.cn/live/2.xs?k=1',kind:'FLV',live:true},'https://www.douyu.com',undefined,'某主播');assert(p.stream===true&&p.name==='某主播.mp4',JSON.stringify(p))
 for(const [n,t] of[['auth_master_playlist.mp4','标题.mp4'],['1798769851447_ArK4Ps_1798769909202.mp4','标题.mp4'],['cont-1808520-16086090-hd.mp4','标题.mp4'],['c4b3f2.mp4','标题.mp4'],['mov_bbb.mp4','mov_bbb.mp4'],['facade.mp4','facade.mp4'],['Trip 2024.mp4','Trip 2024.mp4']])assert.equal(c.titleName(n,'标题'),t,n)
 // 响应头：没有总长度的 FLV 才是直播
 assert(w.includes("(mime==='video/x-flv'||/\\.flv$/i.test(path))&&!header('content-length')&&!header('content-range')?'FLV'"))
 console.log('PASS 直播间地址、FLV 识别和命名')
})().catch(e=>{console.error(e);process.exit(1)})
