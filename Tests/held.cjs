// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// 抖音“推荐”页的受限地址：不直接下载，从这个视频自己的页面取普通地址；其他网站和伪造的请求不会打开网页
const fs=require('node:fs'),vm=require('node:vm'),path=require('node:path'),assert=require('node:assert/strict')
const read=f=>fs.readFileSync(path.join(__dirname,'../Chrome',f),'utf8'),q=vm.createContext({URL});vm.runInContext(read('quality.js'),q);q.heldPost=vm.runInContext('heldPost',q);q.heldClip=vm.runInContext('heldClip',q)
const ID='7724244763771292971',at=(h,x='')=>'https://'+h+'/a/b/video/tos/cn/x/y/?a=1'+x,post=(...urls)=>({id:ID,seconds:9,title:'t',files:[{width:1920,height:1080,codec:'h264',size:5,urls}]})
const H=at('v11-web-prime.douyinvod.com','&tk=webid'),P=at('v11-weba.douyinvod.com')
assert.equal(q.postRows(post(H),9).length,0);assert(q.heldPost(post(H)));assert.equal(q.postRows(post(H,P),9)[0].url,P,'有普通地址就用普通地址');assert(!q.heldPost(post(P)))
assert(q.heldClip(at('v3-web.douyinvod.com','&tk=webid')));for(const u of[at('v16-webapp-prime.tiktok.com','&tk=tt_chain_token'),at('v11-web-prime.douyinvod.com.evil.test'),'x:'])assert(!q.heldClip(u),u)
assert(!q.heldPost({...post(H),id:'../x'}));assert(!q.heldPost(null))
const w=read('worker.js'),from=w.indexOf('let clipLine='),code=w.slice(from,w.indexOf('// 内容只在网页里存在：',from));assert(from>0)
function run(msg,sender,answer){
 const log=[];let on;const c=vm.createContext({Date:{now:()=>run.t+=1000},Promise,setTimeout:f=>setImmediate(f),chrome:{runtime:{id:'me',onMessage:{addListener:f=>{on=f}}},tabs:{create:async o=>{log.push(['open',o]);return{id:7}},update:async(i,o)=>{log.push(['mute',o])},sendMessage:async()=>answer(log),remove:async i=>{log.push(['close',i])}}}})
 vm.runInContext(code,c);return new Promise(ok=>{if(on(msg,sender,x=>setImmediate(()=>ok({x,log})))!==true)ok({log})})
}
run.t=0;const me={id:'me',url:'https://www.douyin.com/?recommend=1',tab:{id:1,index:2,windowId:3}}
;(async()=>{
 let n=0,r=await run({clipPost:ID},me,()=>++n<3?null:post(P));assert.equal(r.x.id,ID);assert.deepEqual(r.log.map(x=>x[0]),['open','mute','close']);assert.equal(r.log[0][1].url,'https://www.douyin.com/video/'+ID);assert.equal(r.log[0][1].active,false)
 r=await run({clipPost:ID},me,()=>null);assert.equal(r.x,null);assert.equal(r.log.at(-1)[0],'close','取不到也要关掉')
 for(const [m,s] of[[{clipPost:'1/../x'},me],[{clipPost:ID},{...me,id:'other'}],[{clipPost:ID},{...me,url:'https://www.douyin.com.evil.test/'}],[{clipPost:ID},{...me,tab:{...me.tab,incognito:true}}],[{clipPost:ID},{id:'me',url:me.url}]])assert.deepEqual((await run(m,s,()=>null)).log,[])
 console.log('PASS 抖音推荐页的受限地址')
})().catch(e=>{console.error(e);process.exit(1)})
