// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// 第 13⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ 轮：跨站请求不带登录状态、会话通道滑动窗口、视频候选排序
const fs=require('node:fs'),vm=require('node:vm'),path=require('node:path'),assert=require('node:assert/strict')
const code=fs.readFileSync(path.join(__dirname,'../Chrome/worker.js'),'utf8')
const size=9*1048576+7,tag='"w1"',bytes=Buffer.alloc(size);for(let i=0;i<size;i++)bytes[i]=i*31%251
let calls=[],live=0,peak=0,slow=-1,slowEnd=0,starts={}
const fetch=async(url,opt)=>{
 calls.push({url,cred:opt.credentials,range:opt.headers.Range})
 const range=opt.headers.Range?.slice(6).split('-').map(Number)
 const [a,b]=range||[0,size-1]
 live++;peak=Math.max(peak,live);starts[a]=Date.now()
 // 第 2 ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠段（1 MiB 起）故意变慢，检验其他段不会被整批等待卡住
 await new Promise(r=>setTimeout(r,a===slow?200:10))
 if(a===slow)slowEnd=Date.now()
 live--
 const r=new Response(bytes.subarray(a,b+1),{status:range?206:200,headers:{etag:tag,'Content-Range':'bytes '+a+'-'+b+'/'+size}})
 Object.defineProperty(r,'url',{value:url});return r
}
const ctx=vm.createContext({fetch,btoa,URL,console,setTimeout,clearTimeout,AbortController})
vm.runInContext(code.slice(code.indexOf('const blockSize'),code.indexOf('async function profileId'))+code.slice(code.indexOf('function videoChoices'),code.indexOf("chrome.runtime.onMessage.addListener((msg,sender,reply)=>{\n if(!msg.videoList")),ctx)
async function collect(payload){
 const out=[];let first=null
 for await(const m of ctx.receiveFile(payload)){if(m.meta)continue;if(m.end)break;out.push(Buffer.from(m.data,'base64'))}
 return Buffer.concat(out)
}
;(async()=>{
 // 1 登录⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠状态：anon 时省略凭据，否则包含
 calls=[];await collect({url:'https://x.test/a.bin',anon:true})
 assert(calls.length>1&&calls.every(c=>c.cred==='omit'),'anon 请求必须省略凭据')
 calls=[];await collect({url:'https://x.test/a.bin'})
 assert(calls.every(c=>c.cred==='include'))
 // 2 滑动⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠窗口：最多 4 个在途；慢段期间后续段继续发出；结果逐字节一致
 calls=[];peak=0;slow=1048576
 const got=await collect({url:'https://x.test/a.bin'})
 assert.deepEqual(got,bytes)
 assert.equal(peak,4,'在途请求峰值应为 4，实际 '+peak)
 const ranges=calls.filter(c=>c.range&&c.range!=='bytes=0-0').map(c=>+c.range.slice(6).split('-')[0])
 assert.deepEqual(ranges,[...Array(10).keys()].map(i=>i*1048576),'区间应按顺序各请求一次')
 // 慢的第 ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠2 段还没完成时，第 6 段（5 MiB 起）已经发出：其余连接没有被它拖住
 assert(starts[5*1048576]<slowEnd,'慢段期间应继续补发后续区间')
 // 3 候选⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠排序：当前播放 > 普通视频（按大小）> 流；非 http 地址剔除
 const list=[{url:'https://v.test/a.m3u8',kind:'HLS'},{url:'https://v.test/small.mp4',kind:'视频',size:10},{url:'https://v.test/big.mp4',kind:'视频',size:99},{url:'blob:https://v.test/x',kind:'视频'}]
 assert.deepEqual(ctx.videoChoices(list,'https://v.test/small.mp4').map(x=>x.url),['https://v.test/small.mp4','https://v.test/big.mp4','https://v.test/a.m3u8'])
 assert.deepEqual(ctx.videoChoices(list,'blob:https://v.test/1').map(x=>x.url),['https://v.test/big.mp4','https://v.test/small.mp4','https://v.test/a.m3u8'])
 assert.equal(ctx.videoChoices([], 'https://v.test/p.mp4')[0].url,'https://v.test/p.mp4')
 console.log('PASS anon credentials, sliding window peak 4 in order, video choices')
})().catch(e=>{console.error(e);process.exitCode=1})
