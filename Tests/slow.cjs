// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// 第 18⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ 轮：慢速分段期间发保活帧；停滞的分段请求被中止并重试，最终内容一致
const fs=require('node:fs'),vm=require('node:vm'),path=require('node:path'),assert=require('node:assert/strict')
const code=fs.readFileSync(path.join(__dirname,'../Chrome/worker.js'),'utf8')
const size=6*1048576+3,tag='"s1"',bytes=Buffer.alloc(size);for(let i=0;i<size;i++)bytes[i]=i*7%253
let mode='slow',hung=0,calls=0
const fetch=async(url,opt)=>{
 calls++
 const range=opt.headers.Range.slice(6).split('-').map(Number),[a,b]=range
 const body=bytes.subarray(a,b+1)
 const headers={etag:tag,'Content-Range':'bytes '+a+'-'+b+'/'+size}
 let stream
 if(a===0&&b===0){stream=body}
 else if(mode==='slow'&&a===0){
  // 首段每 ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠40 ms 发 64 KiB：总时长远超保活间隔，但从不超过停滞阈值
  let i=0;stream=new ReadableStream({async pull(c){if(i>=body.length)return c.close();await new Promise(r=>setTimeout(r,40));c.enqueue(body.subarray(i,i+65536));i+=65536}})
 }else if(mode==='hang'&&a===1048576&&hung++===0){
  // 第二段第⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠一次只发一小块就挂住，必须被 idle 计时器中止
  // 与真实 ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠fetch 一致：请求被中止时正文流报错
  stream=new ReadableStream({start(c){c.enqueue(body.subarray(0,1000));opt.signal.addEventListener('abort',()=>c.error(new DOMException('aborted','AbortError')))},pull(){return new Promise(()=>{})}})
 }else stream=body
 const r=new Response(stream,{status:206,headers})
 Object.defineProperty(r,'url',{value:url});return r
}
const ctx=vm.createContext({fetch,btoa,URL,console,setTimeout,clearTimeout,AbortController})
vm.runInContext(code.slice(code.indexOf('const blockSize'),code.indexOf('async function profileId')),ctx)
vm.runInContext('pulse.beat=60;pulse.idle=300',ctx)
async function collect(){
 const out=[];let alive=0
 for await(const m of ctx.receiveFile({url:'https://x.test/s.bin'})){if(m.meta)continue;if(m.alive){alive++;continue};if(m.end)break;out.push(Buffer.from(m.data,'base64'))}
 return {data:Buffer.concat(out),alive}
}
;(async()=>{
 let r=await collect()
 assert(r.data.equals(bytes),'慢速内容一致');assert(r.alive>=3,'慢速首段期间应发保活帧，实际 '+r.alive)
 mode='hang';calls=0;const t=Date.now()
 r=await collect()
 assert(r.data.equals(bytes),'停滞后重试内容一致');assert(hung===2,'停滞分段应重试一次')
 console.log('PASS slow head piece keepalive ('+r.alive+' beats in hang run), stalled piece aborted and retried in '+(Date.now()-t)+' ms')
})().catch(e=>{console.error(e);process.exit(1)})
