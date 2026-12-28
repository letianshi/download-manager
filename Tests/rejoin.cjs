// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// 第 14⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ 轮：浏览器或 Flux 重启后，扩展按资料标识找回保存的会话断点并续传。
// 运行真实⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的 Source/bridge.py（临时目录），由本测试扮演 Flux 一侧，扩展代码为真实的 Chrome/worker.js。
const fs=require('node:fs'),os=require('node:os'),vm=require('node:vm'),path=require('node:path'),cp=require('node:child_process'),assert=require('node:assert/strict')
const root=fs.mkdtempSync(path.join(os.tmpdir(),'flux-rejoin-'))
const host=path.join(root,'host.py')
let src=fs.readFileSync(path.join(__dirname,'../Source/bridge.py'),'utf8')
src=src.replace("Path.home()/'Library/Application Support/FluxLocal'",'Path('+JSON.stringify(root)+')')
 .split("subprocess.run(['/usr/bin/pgrep','-x','Flux'],stdout=subprocess.DEVNULL).returncode").join('0')
fs.writeFileSync(host,src)
const size=6*1048576+5,offset=2*1048576,tag='"r1"',start='https://site.test/files/big.bin',cdn='https://cdn.test/big.bin'
const body=Buffer.alloc(size);for(let i=0;i<size;i++)body[i]=(i*13+7)%251
let hot=false,rules=[],expired=false,etag=tag,calls=[]
const fetch=async(url,opt)=>{
 calls.push({url,range:opt.headers.Range,ifr:opt.headers['If-Range'],cred:opt.credentials})
 if(hot&&!rules.some(x=>x.condition.requestDomains[0]===new URL(url).hostname&&x.action.requestHeaders[0].value==='https://page.test/')){const r=new Response(null,{status:403});Object.defineProperty(r,'url',{value:cdn});return r}
 if(expired)return new Response(null,{status:401})
 const [a,b]=opt.headers.Range.slice(6).split('-').map(Number)
 const r=new Response(body.subarray(a,b+1),{status:206,headers:{etag,'Content-Range':`bytes ${a}-${b}/${size}`}})
 Object.defineProperty(r,'url',{value:cdn});return r
}
function frame(obj){const b=Buffer.from(JSON.stringify(obj));const h=Buffer.alloc(4);h.writeUInt32LE(b.length);return Buffer.concat([h,b])}
function reader(stream,onMsg){let buf=Buffer.alloc(0);stream.on('data',d=>{buf=Buffer.concat([buf,d]);while(buf.length>=4){const n=buf.readUInt32LE(0);if(buf.length<4+n)break;onMsg(JSON.parse(buf.subarray(4,4+n)));buf=buf.subarray(4+n)}})}
const event=()=>{const fs=[];return {addListener:f=>fs.push(f),fire:(...a)=>fs.forEach(f=>f(...a))}}
const profile='0b7e3c3a-6a3e-4c55-9c0e-2b6f2a1d9e11'
const chrome={
 declarativeNetRequest:{getSessionRules:async()=>rules,updateSessionRules:async o=>{rules=rules.filter(x=>!(o.removeRuleIds||[]).includes(x.id)).concat(o.addRules||[])}},
 runtime:{id:'x',onMessage:event(),onInstalled:event(),onStartup:event(),
  connectNative(){
   const p=cp.spawn('python3',['-I',host]),port={onMessage:event(),onDisconnect:event(),postMessage:o=>p.stdin.write(frame(o)),disconnect:()=>p.kill()}
   reader(p.stdout,m=>port.onMessage.fire(m));p.on('exit',()=>port.onDisconnect.fire());return port},
  sendNativeMessage(h,msg){return new Promise(res=>{const p=cp.spawn('python3',['-I',host]);reader(p.stdout,m=>{res(m);p.kill()});p.stdin.write(frame(msg))})}},
 commands:{onCommand:event()},contextMenus:{onClicked:event()},
 downloads:{onCreated:event(),onChanged:event()},
 storage:{local:{get:async()=>({profile}),set:async()=>{}},session:{get:async()=>({}),set:async()=>{},remove:async()=>{}}},
 tabs:{onRemoved:event()},webNavigation:{onBeforeNavigate:event()},webRequest:{onHeadersReceived:event(),onBeforeRedirect:event()},action:{setBadgeText:async()=>{}}
}
const ctx=vm.createContext({chrome,URL,AbortController,console,crypto,fetch,btoa,setTimeout,Response,clearTimeout})
vm.runInContext(fs.readFileSync(path.join(__dirname,'../Chrome/worker.js'),'utf8'),ctx)
const sleep=ms=>new Promise(r=>setTimeout(r,ms))
async function until(f,ms=15000){const t=Date.now();while(Date.now()-t<ms){if(f())return true;await sleep(50)}return false}
function job(id,state,anon=false,extra={}){
 const d=path.join(root,id);fs.mkdirSync(d,{recursive:true})
 fs.writeFileSync(path.join(d,'session.json'),JSON.stringify({size,tag,offset,profile,anon,url:start,...extra}))
 fs.writeFileSync(path.join(d,'session.part'),body.subarray(0,offset))
 const items=fs.existsSync(path.join(root,'items.json'))?JSON.parse(fs.readFileSync(path.join(root,'items.json'))):[]
 items.push({id,url:start,browser:true,state});fs.writeFileSync(path.join(root,'items.json'),JSON.stringify(items))
}
const inbox=f=>path.join(root,'Inbox',f)
;(async()=>{
 fs.mkdirSync(path.join(root,'Inbox'))
 // 1 正常⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠续传：重连 → Flux 请求数据 → 扩展从断点按 If-Range 续传 → 结果与原文件一致
 const A='A1B2C3D4-0000-4000-8000-000000000001'
 job(A,'会话中断，已保存断点')
 await ctx.resumeSaved()
 assert(await until(()=>fs.existsSync(inbox(A+'.rejoin'))),'桥接程序应通知 Flux 重新接入')
 fs.writeFileSync(inbox(A+'.need'),'')          // Flux 开始这个任务
 assert(await until(()=>fs.existsSync(inbox(A+'.ready'))),'应生成完整文件')
 assert.deepEqual(fs.readFileSync(inbox(A+'.ready')),body)
 assert.equal(calls[0].range,`bytes=${offset}-${offset+1048575}`)
 assert(calls.every(c=>c.ifr===tag&&c.cred==='include'))
 assert(!fs.existsSync(path.join(root,A,'session.json')),'完成后应清除断点记录')
 const items=JSON.parse(fs.readFileSync(path.join(root,'items.json')));items[0].file='/done';fs.writeFileSync(path.join(root,'items.json'),JSON.stringify(items))
 // 2 服务⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠器文件已变化：拒绝拼接，保留原断点，不生成成品
 const B='A1B2C3D4-0000-4000-8000-000000000002'
 etag='"r2"';calls=[]
 job(B,'会话中断，已保存断点',true)
 await ctx.resumeSaved()
 assert(await until(()=>fs.existsSync(inbox(B+'.rejoin'))))
 fs.writeFileSync(inbox(B+'.need'),'')
 assert(await until(()=>fs.existsSync(inbox(B+'.error'))||!fs.existsSync(inbox(B+'.watch'))),'应报错')
 // 结束后不⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠得残留标记，否则 Flux 会一直等待已经退出的桥接进程
 assert(await until(()=>![A,B].some(x=>fs.existsSync(inbox(x+'.watch'))||fs.existsSync(inbox(x+'.lock')))),'不得残留 .watch/.lock')
 assert(calls.length&&calls.every(c=>c.cred==='omit'))
 assert(!fs.existsSync(inbox(B+'.ready')),'不得生成成品')
 assert.deepEqual(fs.readFileSync(path.join(root,B,'session.part')),body.subarray(0,offset),'断点数据不得被改写')
 // 3 其他⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠浏览器资料的断点不会被接走
 const C='A1B2C3D4-0000-4000-8000-000000000003'
 job(C,'会话中断，已保存断点')
 const other=JSON.parse(fs.readFileSync(path.join(root,C,'session.json')));other.profile='ffffffff-ffff-4fff-8fff-ffffffffffff'
 fs.writeFileSync(path.join(root,C,'session.json'),JSON.stringify(other))
 const r=await chrome.runtime.sendNativeMessage('x',{pending:true,profile})
 assert(!r.ids.includes(C))
 const D='A1B2C3D4-0000-4000-8000-000000000004'
 job(D,'会话中断，已保存断点')
 expired=true
 ctx.connect({reconnect:D,profile}).catch(()=>{})
 assert(await until(()=>fs.existsSync(inbox(D+'.rejoin'))))
 fs.writeFileSync(inbox(D+'.need'),'')
 assert(await until(()=>fs.existsSync(path.join(root,D,'session.auth'))&&!fs.existsSync(inbox(D+'.watch'))))
 const stalled=await chrome.runtime.sendNativeMessage('x',{pending:true,profile})
 assert(!stalled.ids.includes(D))
 assert.equal(stalled.auth[0].id,D)
 assert.equal(stalled.auth[0].origin,'site.test')
 const blocked=await chrome.runtime.sendNativeMessage('x',{reconnect:D,profile})
 assert.equal(blocked.status,'handled')
 assert.equal(fs.statSync(path.join(root,D,'session.part')).size,offset)
 expired=false;etag=tag;calls=[]
 ctx.connect({reconnect:D,profile,reauthorize:true}).catch(()=>{})
 assert(await until(()=>fs.existsSync(inbox(D+'.rejoin'))))
 fs.writeFileSync(inbox(D+'.need'),'')
 assert(await until(()=>fs.existsSync(inbox(D+'.ready'))))
 assert.deepEqual(fs.readFileSync(inbox(D+'.ready')),body)
 assert.equal(calls[0].range,`bytes=${offset}-${offset+1048575}`)
 assert(!fs.existsSync(path.join(root,D,'session.auth')))
 console.log('PASS expired credentials stop auto retry, explicit reauthorization resumes correctly')
 console.log('PASS rejoin after restart, entity change keeps checkpoint, no stale markers, profile isolation')
 // 防盗链服⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠务器：断点里记下的来源网站在重启后仍可用；不带引号的版本标识不发 If-Range
 const E='A1B2C3D4-0000-4000-8000-000000000005'
 hot=true;etag='2gOi0pOglx0866';calls=[]
 job(E,'会话中断，已保存断点',true,{page:'https://page.test/',tag:'"flux-raw:2gOi0pOglx0866"'})
 ctx.connect({reconnect:E,profile}).catch(()=>{})
 assert(await until(()=>fs.existsSync(inbox(E+'.rejoin'))))
 fs.writeFileSync(inbox(E+'.need'),'')
 assert(await until(()=>fs.existsSync(inbox(E+'.ready'))),'应附上来源续传')
 assert.deepEqual(fs.readFileSync(inbox(E+'.ready')),body)
 assert(calls.every(c=>c.ifr===undefined&&c.cred==='omit'))
 console.log('PASS hotlink referer survives restart, raw validator')
 fs.rmSync(root,{recursive:true,force:true});process.exit(0)
})().catch(e=>{console.error(e);process.exit(1)})
