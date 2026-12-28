// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
const fs=require('node:fs'),vm=require('node:vm'),path=require('node:path'),assert=require('node:assert/strict')
const code=fs.readFileSync(path.join(__dirname,'../Chrome/worker.js'),'utf8')
const size=5*1048576,src=Buffer.alloc(size,12),lm='Wed, 10 Jul 2024 11:00:00 GMT'
let changed=false
const fetch=async(url,{headers:h})=>{
 const [a,b]=h.Range.slice(6).split('-').map(Number)
 if(!a&&!b){const empty=new Response(null,{status:200,headers:{'content-length':'0'}});Object.defineProperty(empty,'url',{value:url});return empty}
 if(a||b>1)assert.equal(h['If-Unmodified-Since'],lm)
 const res=new Response(src.subarray(a,b+1),{status:206,headers:{'Content-Range':'bytes '+a+'-'+b+'/'+size,'Last-Modified':changed?'Wed, 10 Jul 2024 12:00:00 GMT':lm}})
 Object.defineProperty(res,"url",{value:url}); return res
}
const ctx=vm.createContext({fetch,URL,btoa,setTimeout,clearTimeout,AbortController})
vm.runInContext(code.slice(code.indexOf('const blockSize'),code.indexOf('async function profileId')),ctx)
async function run(cp){
 const out=[]
 for await(const frame of ctx.receiveFile({url:'https://demo.invalid/file'},null,null,cp))if(frame.data)out.push(Buffer.from(frame.data,'base64'))
 return Buffer.concat(out)
}
;(async()=>{
 const cp={size,tag:lm,offset:1048576}
 assert.deepEqual(await run(),src)
 assert.deepEqual(await run(cp),src.subarray(cp.offset))
 changed=true
 await assert.rejects(run(cp),/range changed/)
 console.log('PASS date validation and changed entity rejection')
})().catch(e=>{console.error(e);process.exitCode=1})
