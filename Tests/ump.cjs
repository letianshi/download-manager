// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
const fs=require('node:fs'),vm=require('node:vm'),assert=require('node:assert/strict'),path=require('node:path')
const load=name=>fs.readFileSync(path.join(__dirname,'../Chrome/'+name+'.js'),'utf8')
const c=vm.createContext({TextDecoder,Blob})
vm.runInContext(load('ump')+'\n'+load('ump-client').split('const umpState')[0],c)
function n(i){
 if(i<128)return [i]
 if(i<16384)return [128+i%64,i>>6]
 if(i<2097152)return [192+i%32,(i>>5)&255,i>>13]
 return [240,i&255,(i>>8)&255,(i>>16)&255,i>>>24]
}
const part=(t,b)=>[...n(t),...n(b.length),...b]
const header=id=>part(20,[8,id,18,11,...Buffer.from('aqz-KE-bpKQ'),24,251,1,72,1,88,0,96,25,112,3])
const media=Uint8Array.from([...part(90,Array(130).fill(0)),...header(1),...header(2),...part(21,[1,1,2]),...part(21,[2,9,9,9]),...part(21,[1,3]),...part(22,[1]),...part(22,[2])])
const rows=[]
c.readUmp(media,row=>rows.push(row))
assert.equal(rows.length,2);assert.equal(rows[0].total,3)
assert.equal(rows[0].meta.video,'aqz-KE-bpKQ')
assert.equal(rows[0].meta.itag,251)
assert.deepEqual(Array.from(rows[0].parts.flatMap(p=>Array.from(p))),[1,2,3])
assert.throws(()=>c.readUmp(media.slice(0,-1),()=>{}),/short/)
const broken=[]
c.readUmp(Uint8Array.from([...header(1),...part(21,[1,3]),...part(22,[1])]),r=>broken.push(r))
assert.equal(broken.length,0)
const t=new Map([[0,{init:true,payload:new Blob(['i'])}],[2,{payload:new Blob(['b']),start:1000,duration:1000}]])
assert.equal(c.umpTrack(t,2000),null)
t.set(1,{payload:new Blob(['a']),start:0,duration:1000})
assert.equal(c.umpTrack(t,2000).size,3)
assert.equal(c.umpTrack(t,2500),null)
t.get(2).start=1300
assert.equal(c.umpTrack(t,2300),null)
console.log('PASS UMP multiplexed records, incomplete segments, ordering and time gaps')
