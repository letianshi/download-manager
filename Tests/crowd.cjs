// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// 需要登录的下载：网站限制同时连接数时用 403 拒绝多出来的，不能当成登录失效；登录真的失效要尽快说出来。一次性链接在应用没启动成功时交还给浏览器
const fs=require('node:fs'),vm=require('node:vm'),path=require('node:path'),assert=require('node:assert/strict')
const code=fs.readFileSync(process.env.DM_TEST_WORKER||path.join(__dirname,'../Chrome/worker.js'),'utf8')
const size=12*1048576+7,bytes=Buffer.alloc(size);for(let i=0;i<size;i++)bytes[i]=i*31%251
// most：最多几条；lag：断开后多久才算空出来；until：发出这么多段以后登录失效
function site({most=99,lag=0,until=1e9}){
 const s={now:0,no:0,sent:0,top:0}
 s.fetch=async(url,opt)=>{
  const [a,b]=opt.headers.Range.slice(6).split('-').map(Number),probe=b-a<2
  const reply=(body,status,headers={})=>{const r=new Response(body,{status,headers});Object.defineProperty(r,'url',{value:url});return r}
  if(!probe&&(s.now>=most||s.sent>=until)){s.no++;return reply('',403)}
  if(!probe){s.now++;s.sent++;s.top=Math.max(s.top,s.now);await new Promise(r=>setTimeout(r,60));setTimeout(()=>s.now--,lag)}
  return reply(bytes.subarray(a,b+1),206,{etag:'"w1"','Content-Range':'bytes '+a+'-'+b+'/'+size})
 }
 return s
}
async function load(s,resume){
 const ctx=vm.createContext({fetch:s.fetch,btoa,URL,console,setTimeout,clearTimeout,AbortController})
 vm.runInContext(code.slice(code.indexOf('const blockSize'),code.indexOf('async function profileId')),ctx)
 const out=[],t=Date.now();let error
 try{for await(const m of ctx.receiveFile({url:'https://x.test/a.bin'},undefined,undefined,resume))if(m.data)out.push(Buffer.from(m.data,'base64'))}catch(e){error=e}
 return {got:Buffer.concat(out),error,ms:Date.now()-t}
}
// 一次性链接：ask 表示桥接程序已经让扩展去请求了，这时不能再请求第二次
async function click(ask){
 const event=()=>({addListener(f){this.fire=f}}),saved=[],on=[]
 const chrome={runtime:{id:'x',getURL:p=>p,getManifest:()=>({version:'1'}),onMessage:{addListener:f=>on.push(f)},onInstalled:event(),sendNativeMessage:async()=>({}),
   connectNative(){const p={onDisconnect:event(),onMessage:event(),postMessage(o){if(o.url)setTimeout(async()=>{if(ask)await p.onMessage.fire({status:'read'});p.onDisconnect.fire()},5)},disconnect(){}};return p}},
  commands:{onCommand:event()},contextMenus:{onClicked:event()},downloads:{onCreated:event(),onChanged:event(),download:async o=>saved.push(o.url)},
  storage:{local:{get:async()=>({}),set:async()=>{}},session:{get:async()=>({}),set:async()=>{},remove:async()=>{}}},tabs:{onRemoved:event()},webNavigation:{onCommitted:event()},webRequest:{onHeadersReceived:event(),onBeforeRedirect:event()},action:{setBadgeText:async()=>{}}}
 const ctx=vm.createContext({chrome,URL,AbortController,console,crypto,btoa,clearTimeout,setTimeout,fetch:async()=>{throw Error('断开')}});vm.runInContext(code,ctx)
 const sender={tab:{id:1,url:'https://x.test/p'},url:'https://x.test/p',frameId:0}
 await new Promise(r=>on.forEach(f=>f({direct:true,url:'https://x.test/a.zip?token=1',name:'a.zip'},sender,r)))
 return saved
}
;(async()=>{
 const two=site({most:2,lag:30}),slow=site({most:3,lag:1300}),gone=site({until:5}),out=site({until:0})
 const [a,b,c,d,e,f]=await Promise.all([load(two),load(slow),load(gone),load(out,{offset:0,size,tag:'"w1"'}),click(false),click(true)])
 assert(!a.error,'只准 2 条时失败：'+a.error?.status);assert.deepEqual(a.got,bytes);assert(two.top<=2&&two.no<12,JSON.stringify(two))
 assert(!b.error,'断开得慢时失败：'+b.error?.status);assert.deepEqual(b.got,bytes);assert(slow.no<20,JSON.stringify(slow))
 assert(c.error?.auth===true&&c.ms<12000,'登录中途失效要报告 '+c.ms);assert(gone.no<24,JSON.stringify(gone))
 assert(d.error?.auth===true&&d.ms<2500,'一开始就失效要马上报告 '+d.ms)
 assert.deepEqual(e,['https://x.test/a.zip?token=1'],'应用没启动成功，点击丢了');assert.deepEqual(f,[],'一次性链接被请求了两次')
 console.log('PASS 限制连接数的登录下载、登录失效和一次性链接')
})().catch(e=>{console.error(e.message);process.exit(1)})
