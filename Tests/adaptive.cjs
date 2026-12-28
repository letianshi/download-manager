// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// Dete⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠rministic Range responses in memory, no test server or external requests.
const fs=require('node:fs'),path=require('node:path'),vm=require('node:vm'),assert=require('node:assert/strict')
const s=fs.readFileSync(path.join(__dirname,'../Chrome/worker.js'),'utf8')
const MB=1048576,total=512*MB+9,url='https://example.invalid/asset',tag='"sample"'
async function check(slow){
 const start=total-35*MB-1,ranges=[]
 let clock=0
 const fetch=async(_,o)=>{
  const [a,b]=o.headers.Range.slice(6).split('-').map(Number)
  ranges.push([a,b])
  const headers={etag:tag,'content-range':'bytes '+a+'-'+b+'/'+total}
  const r=new Response(new Uint8Array(b-a+1),{status:206,headers})
  if(slow)clock+=4000
  Object.defineProperty(r,'url',{value:url})
  return r
 }
 const c=vm.createContext({btoa:()=>'',fetch,Date:{now:()=>clock},URL,AbortController,setTimeout,clearTimeout})
 vm.runInContext(s.slice(s.indexOf('const blockSize'),s.indexOf('async function profileId')),c)
 let end=0
 for await(const msg of c.receiveFile({url},null,null,{offset:start,tag,size:total}))if(msg.end)end=msg.size
 assert.equal(end,total)
 let next=start
 for(const [a,b] of ranges){assert.equal(a,next);assert(b>=a&&b<total);next=b+1}
 assert.equal(next,total)
 const lens=ranges.map(([a,b])=>b-a+1)
 if(slow)assert(lens.slice(4).every(n=>n<=MB))
 else assert(lens.includes(4*MB))
 console.log(slow?'slow':'fast',lens.map(n=>n/MB))
}
check(false).then(()=>check(true)).catch(e=>{console.error(e);process.exitCode=1})
