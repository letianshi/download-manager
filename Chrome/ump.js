// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// UMP ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠wire framing and MediaHeader fields. Only expose the three media records.
function readUmp(bytes,emit){
 let p=0
 function number(){
  if(p>=bytes.length)throw Error('short prefix')
  const b=bytes[p++],n=b<128?0:b<192?1:b<224?2:b<240?3:4
  if(p+n>bytes.length)throw Error('short size')
  let v=n===4?0:b&(127>>n)
  for(let j=0;j<n;j++)v+=bytes[p++]*2**((n===4?0:7-n)+8*j)
  return v
 }
 function header(b){
  let i=0
  const h={}
  function integer(){
   let x=0
   for(let shift=0;shift<70&&i<b.length;shift+=7){
    const a=b[i++];x+=(a&127)*2**shift
    if(!(a&128))return x
   }
   throw Error('invalid integer')
  }
  while(i<b.length){
   const k=integer(),field=k>>>3
   switch(k&7){
    case 0:h[field]=integer();break
    case 1:i+=8;break
    case 2:{
     const n=integer()
     if(field===2&&n===11)h.video=new TextDecoder().decode(b.subarray(i,i+n))
     i+=n;break
    }
    case 5:i+=4;break
    default:throw Error('invalid header')
   }
   if(i>b.length)throw Error('short field')
  }
  return {id:h[1]??0,video:h.video,itag:h[3],init:!!h[8],num:h[9]??0,start:h[11]??0,duration:h[12],length:h[14],offset:h[17]??0,compressed:!!h[7]}
 }
 const open=new Map()
 while(p<bytes.length){
  const type=number(),n=number()
  if(n>bytes.length-p)throw Error('short record')
  const b=bytes.subarray(p,p+n);p+=n
  if(type===20){
   const meta=header(b)
   if(!meta.compressed&&meta.offset===0&&meta.video&&Number.isInteger(meta.itag))
    open.set(meta.id,{meta,parts:[],total:0})
   else open.delete(meta.id)
  }
  if((type===21||type===22)&&b.length&&open.has(b[0])){
   const seg=open.get(b[0])
   if(type===21){seg.parts.push(b.subarray(1));seg.total+=n-1}
   else{
    open.delete(b[0])
    if(seg.total&&(!seg.meta.length||seg.total===seg.meta.length))emit(seg)
   }
  }
 }
}
