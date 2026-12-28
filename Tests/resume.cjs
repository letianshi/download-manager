// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// Simu⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠late the response boundaries that must never mix different representations.
const fs=require('node:fs'),vm=require('node:vm'),path=require('node:path'),assert=require('node:assert/strict')
const code=fs.readFileSync(path.join(__dirname,'../Chrome/worker.js'),'utf8')
const original='https://test.invalid/start',cdn='https://cdn.invalid/file',size=5*1048576+43,tag='"v1"'
const bytes=Buffer.alloc(size,23)
let change=false,calls=[]
const fetch=async (url,opt)=>{
 const h=opt.headers
 calls.push([url,h.Range,h['If-Range']])
 const range=h.Range?.slice(6).split('-').map(Number)
 const [a,b]=range||[0,bytes.length-1]
 const r=new Response(bytes.subarray(a,b+1),{status:range?206:200,headers:{etag:change?'"v2"':tag,'Content-Range':'bytes '+a+'-'+b+'/'+size}})
 Object.defineProperty(r,'url',{value:cdn})
 return r
}
const ctx=vm.createContext({fetch,btoa,URL,console,setTimeout,clearTimeout,AbortController})
vm.runInContext(code.slice(code.indexOf('function signedLink'),code.indexOf('chrome.contextMenus.onClicked'))+code.slice(code.indexOf('const blockSize'),code.indexOf('async function profileId')),ctx)
;(async()=>{
 const g=ctx.receiveFile({url:original})
 const meta=(await g.next()).value.meta
 assert.equal(meta.endpoint,cdn)
 const first=(await g.next()).value
 await g.return()
 const prefix=Buffer.from(first.data,'base64')
 const offset=prefix.length
 calls=[]
 const result=[prefix]
 for await(const m of ctx.receiveFile({url:cdn},null,null,{size,tag,offset})){
  if(!m.end)result.push(Buffer.from(m.data,'base64'))
 }
 assert.equal(calls[0][1],'bytes='+offset+'-'+(offset+1048575))
 assert(calls.every(x=>x[2]===tag&&x[0]===cdn))
 assert.deepEqual(Buffer.concat(result),bytes)
 change=true
 await assert.rejects(ctx.receiveFile({url:cdn},null,null,{size,tag,offset}).next(),/range changed/)
 calls=[]
 for await(const m of ctx.receiveFile({url:original,single:true}))if(m.end)assert.equal(m.size,size)
 assert.equal(calls.length,1);assert.equal(calls[0][1],undefined)
 assert(ctx.signedLink(new URL(cdn+'?X-Amz-Signature=fixture')))
 console.log('PASS cross-origin, resume offset, entity change rejection, one-shot')
})().catch(e=>{console.error(e);process.exitCode=1})
