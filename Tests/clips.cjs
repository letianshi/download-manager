// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// 抖音、T⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ikTok：从播放器组件取当前视频的完整文件，每种尺寸一行；预加载的其他视频、分离的画面和伪造地址不出现
const fs=require('node:fs'),vm=require('node:vm'),path=require('node:path'),assert=require('node:assert/strict')
const read=f=>fs.readFileSync(path.join(__dirname,'../Chrome',f),'utf8')
function page(hostname,pathname,json){
 const on={},posts=[]
 const w={addEventListener:(t,f)=>{(on[t]??=[]).push(f)},postMessage:m=>posts.push(m)}
 const c=vm.createContext({window:w,URL,TextDecoder,TextEncoder,setInterval(){},sessionStorage:{getItem:()=>null,removeItem(){}},location:{hostname,pathname},document:{baseURI:'https://'+hostname,addEventListener(){},getElementById:()=>json?{textContent:json}:null}})
 w.window=w;vm.runInContext(read('sniff.js'),c)
 return {ask:v=>{posts.length=0;for(const f of on['flux-post']||[])f({composedPath:()=>[v]});return posts.at(-1)?.post},on}
}
// 组件树：⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠视频外面若干层才有数据，且夹着另一条视频
const video=(items,mark,id)=>{
 let f=null;for(const x of [...items].reverse())f={memoizedProps:x,return:f}
 const box={id:id||'',parentElement:null,__reactFiber$ab:f}
 return {tagName:'VIDEO',id:'',parentElement:box,closest:()=>mark?{getAttribute:()=>mark}:null}
}
const D='https://v26-web.douyinvod.com/h/t/video/tos/cn/x/',dy=(f,w,h,isH265,dataSize,n,fps=30)=>({format:f,width:w,height:h,isH265,dataSize,fps,playAddr:[{src:D+n+'/?a=1'}]})
const A='7722730583666773284',B='7710262095526333732'
const one={awemeId:A,desc:'七十个字',video:{duration:1798550,bitRateList:[dy('mp4',1080,1920,1,900,'hevc'),dy('mp4',1080,1920,0,1500,'full'),dy('dash',1080,1920,0,1400,'media-video-avc1'),dy('mp4',720,1280,0,700,'mid'),dy('mp4',720,1280,0,600,'low'),dy('mp4',2160,3840,1,3000,'k4',60),dy('mp4',576,1024,2,300,'vvc')]}}
const two={awemeId:B,desc:'别的',video:{duration:9000,bitRateList:[dy('mp4',576,1024,0,5,'other')]}}
const q=vm.createContext({URL,Math,Number});vm.runInContext(read('quality.js'),q)
const d=page('www.douyin.com','/jingxuan'),got=d.ask(video([null,{a:1},{modal:two},{item:one}],A))
const rows=q.postRows(got,1798.5)
assert.deepEqual(Array.from(rows,x=>x.label),['2160p 60 帧 · 2160×3840','1080p · 1080×1920','720p · 720×1280'])
assert.deepEqual(Array.from(rows,x=>x.url.split('/x/')[1]),['k4/?a=1','full/?a=1','mid/?a=1']);assert.equal(rows[1].size,1500);assert.equal(rows[0].title,'七十个字')
assert.equal(q.postRows(got,60).length,0,'时长不符时不列出');assert.equal(d.ask(video([{modal:two}],A)),null,'编号不符时不列出')
assert.equal(d.ask({tagName:'DIV'}),null);assert.equal(q.postRows(null,1).length,0);assert.equal(q.postRows({files:'x'},1).length,0)
// TikT⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ok：编号在播放器容器上；组件没有数据时读视频页自带的数据
const T='https://v16-webapp-prime.tiktok.com/video/tos/a/',tt=(w,h,CodecType,DataSize,n)=>({CodecType,PlayAddr:{Width:w,Height:h,DataSize:String(DataSize),UrlList:['https://www.tiktok.com/aweme/v1/play/?x=1',T+n+'/?tk=1']}})
const post={id:A,desc:'hi',video:{duration:15,bitrateInfo:[tt(1080,1920,'h265_hvc1',9587895,'a'),tt(720,1280,'h265_hvc1',4,'b'),tt(720,1280,'h264',9,'c'),tt(576,1024,'bytevc2',3,'d')]}}
const check=x=>{const r=q.postRows(x,15.3);assert.deepEqual(Array.from(r,x=>x.label+' '+x.size+' '+x.url),['1080p · 1080×1920 9587895 '+T+'a/?tk=1','720p · 720×1280 9 '+T+'c/?tk=1'])}
check(page('www.tiktok.com','/foryou').ask(video([{item:post}],null,'xgwrapper-0-'+A)))
check(page('www.tiktok.com','/@a/video/'+A,JSON.stringify({__DEFAULT_SCOPE__:{'webapp.video-detail':{itemInfo:{itemStruct:post}}}})).ask(video([],null)))
assert.equal(page('www.example.com','/').on['flux-post'],undefined,'其他网站不启用')
for(const u of ['http://v26-web.douyinvod.com/video/tos/a','https://douyinvod.com.evil.test/video/tos/a','https://a@v.douyinvod.com/video/tos/a','https://v.douyinvod.com/video/tos/a/media-audio-und-mp4a/','https://www.tiktok.com/aweme/v1/play/'])assert.equal(q.clipURL(u),undefined,u)
// 发给 F⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠lux：完整文件、不带 Cookie、用视频标题命名
const w=read('worker.js'),k=vm.createContext({URL,TextEncoder}),cut=n=>{const i=w.indexOf('function '+n);return w.slice(i,w.indexOf('\n}\n',i)+3)}
vm.runInContext(['titleName','samePlayer','videoPayload'].map(cut).join('\n'),k)
const p=k.videoPayload(rows[1],'https://www.douyin.com',undefined,rows[1].title);assert.equal(p.name,'七十个字.mp4');assert(p.anon&&p.session&&!p.stream)
const anon=(u,o)=>k.videoPayload({url:u,kind:'视频',mime:'video/mp4'},o).anon
assert.equal(anon(T+'a/','https://www.tiktok.com'),false);for(const [u,o] of [[T+'a/','https://evil.test'],['https://v16.tiktokcdn.com/video/tos/a/','https://www.tiktok.com'],['https://www.tiktok.com.evil.test/video/tos/a/','https://www.tiktok.com'],['https://m.tiktok.com/api/x','https://www.tiktok.com'],[D+'a/','https://www.douyin.com']])assert.equal(anon(u,o),true,u)
console.log('PASS 抖音与 TikTok 只列当前视频的完整文件和真实清晰度')
