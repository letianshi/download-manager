// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// 空文件：服务器对带范围的请求返回 416 时，改用普通请求；别的错误仍然报错
const fs=require('fs'),path=require('path'),assert=require('assert')
const src=fs.readFileSync(path.join(__dirname,'../Chrome/worker.js'),'utf8'),a=src.indexOf('const blockSize='),b=src.indexOf('let loadingProfile')
let asked=[],plan
const chrome={storage:{local:{get:async()=>({})}}},fetch=async(url,o)=>{asked.push(o.headers.Range||'');const r=plan(o.headers.Range);Object.defineProperty(r,'url',{value:url});return r}
const receiveFile=new Function('chrome','fetch',src.slice(a,b)+';return receiveFile')(chrome,fetch)
const all=async()=>{const out=[];for await(const x of receiveFile({url:'https://a.test/x.bin',size:-1}))out.push(x);return out}
;(async()=>{
 plan=r=>r?new Response('<h1>no</h1>',{status:416,headers:{'content-type':'text/html','content-range':'bytes */0'}}):new Response('',{status:200,headers:{'content-length':'0'}})
 assert.deepStrictEqual(await all(),[{end:true,size:0}]);assert.deepStrictEqual(asked,['bytes=0-0',''])
 plan=r=>r?new Response('',{status:416}):new Response('hello',{status:200});const x=await all();assert.strictEqual(Buffer.from(x[0].data,'base64').toString(),'hello');assert.strictEqual(x[1].size,5)
 plan=()=>new Response('',{status:404});await assert.rejects(all())
 console.log('PASS empty file and servers that refuse ranges')
})().catch(e=>{console.error(e);process.exit(1)})
