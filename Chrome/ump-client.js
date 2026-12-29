// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// Isol⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ated world. One explicit action covers one reload, one video and one tab.
function umpTrack(parts,ms){
 const init=parts.get(0)
 if(!init?.init||!(ms>0))return null
 const data=[init.payload]
 let end=0
 for(let i=1;i<parts.size;i++){
  const x=parts.get(i)
  if(!x||x.init||!Number.isSafeInteger(x.start)||!Number.isSafeInteger(x.duration)||x.duration<=0||Math.abs(x.start-end)>100)return null
  data.push(x.payload);end=x.start+x.duration
 }
 return Math.abs(ms-end)<=150?new Blob(data):null
}
const umpState={running:false,status:'',stop:()=>{}}
;(()=>{
 const id=new URL(location.href).searchParams.get('v')
 if(!/^[\w-]{11}$/.test(id||'')||location.pathname!=='/watch'||chrome.extension.inIncognitoContext)return
 const tracks=new Map()
 const audio=[140,251,250,249,139]
 const heights={160:144,133:240,134:360,135:480,136:720,137:1080,298:720,299:1080,278:144,242:240,243:360,244:480,247:720,248:1080,302:720,303:1080,394:144,395:240,396:360,397:480,398:720,399:1080}
 let total=0,timer,started=false
 function finish(status){
  clearInterval(timer)
  window.removeEventListener('message',receive)
  window.dispatchEvent(new Event('flux-ump-end'))
  tracks.clear()
  umpState.running=false;umpState.status=status
 }
 umpState.stop=()=>finish('已停止')
 function receive(ev){
  if(ev.source!==window||ev.origin!==location.origin||ev.data?.fluxMedia!==1)return
  const {meta:m,payload}=ev.data
  if(!m||m.video!==id||!(payload instanceof Blob)||!Number.isSafeInteger(m.num)||m.num<0||m.num>20000||!(audio.includes(m.itag)||Object.hasOwn(heights,m.itag)))return
  if(m.length!==undefined&&payload.size!==m.length)return
  if(!tracks.has(m.itag))tracks.set(m.itag,new Map())
  const t=tracks.get(m.itag)
  if(t.has(m.num))return
  if((total+=payload.size)>768*1024*1024)return finish('分段超过 768 MB，已停止')
  t.set(m.num,{...m,payload})
 }
 async function tick(){
  const player=document.querySelector('video')
  if(new URL(location.href).searchParams.get('v')!==id||player?.mediaKeys)return finish('视频已切换或受保护，已停止')
  if(!player||!umpState.running)return
  const ms=Math.round(player.duration*1000)
  umpState.status='播放分段 '+Math.floor(total/1048576)+' MB · '+[...tracks].map(([k,t])=>(heights[k]?heights[k]+'p':'音频')+' '+t.size).join(' / ')
  if(!Number.isFinite(ms)||ms<=0)return
  let a,v,q
  for(const k of audio)if(tracks.has(k)&&(a=umpTrack(tracks.get(k),ms)))break
  if(a)for(const [k,t] of tracks)if(heights[k]&&(v=umpTrack(t,ms))){q=heights[k];break}
  if(!a||!v){
   if(player.ended)finish('缺少完整同画质分段，请固定播放器画质并从头重试')
   return
  }
  const blob=new Blob([v,a]),key=crypto.randomUUID()
  finish('正在发送至 Mac Download Manager')
  fluxObjects.set(key,blob)
  umpState.key=key
  const ok=await chrome.runtime.sendMessage({umpExport:true,id,key,height:q,split:v.size,size:blob.size,ms}).catch(()=>false)
  if(!ok)fluxObjects.delete(key)
  umpState.status=ok?'请在 Mac Download Manager 确认保存':'发送失败，请重新开始'
 }
 chrome.runtime.onMessage.addListener((m,sender,reply)=>{
  if(sender.id!==chrome.runtime.id||!sender.url?.startsWith(chrome.runtime.getURL('')))return
  if(m.umpStatus)reply({status:umpState.status,running:umpState.running,bytes:total,tracks:[...tracks].map(([k,t])=>[k,t.size,t.has(0),t.get(1)?.duration])})
  if(m.umpStop){umpState.stop();reply(true)}
 })
 chrome.runtime.sendMessage({umpStart:id}).then(ok=>{
  if(!ok||started){window.dispatchEvent(new Event('flux-ump-end'));return}
  started=true;umpState.running=true;umpState.status='等待从头播放'
  window.addEventListener('message',receive)
  window.dispatchEvent(new Event('flux-ump-begin'))
  timer=setInterval(tick,1500)
  window.addEventListener('pagehide',()=>finish(''),{once:true})
 }).catch(()=>{})
})()
