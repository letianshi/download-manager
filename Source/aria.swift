// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import Foundation
import Network

// 小型 H⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠TTP 服务：每个连接只处理一个请求，头部最多 16 KB，内容最多 64 KB，10 秒内收完
enum Web{
 struct Request{var method="",path="",head=[String:String](),body=Data()}
 static func serve(_ c:NWConnection,_ q:DispatchQueue,most:Int=65536,_ run:@escaping(Request)->Void){c.start(queue:q);q.asyncAfter(deadline:.now()+10){c.cancel()};read(c,Data(),most,run)}
 private static func read(_ c:NWConnection,_ got:Data,_ most:Int,_ run:@escaping(Request)->Void){
  c.receive(minimumIncompleteLength:1,maximumLength:65536){d,_,end,e in
   var all=got;if let d{all.append(d)}
   guard let split=all.range(of:Data("\r\n\r\n".utf8)) else{
    if all.count>16384 || end || e != nil{c.cancel()}else{read(c,all,most,run)};return
   }
   let lines=String(decoding:all[all.startIndex..<split.lowerBound],as:UTF8.self).components(separatedBy:"\r\n"),first=lines[0].split(separator:" ").map(String.init)
   var head=[String:String]();for l in lines.dropFirst(){let p=l.split(separator:":",maxSplits:1);if p.count==2{head[p[0].lowercased()]=p[1].trimmingCharacters(in:.whitespaces)}}
   let n=Int(head["content-length"] ?? "0") ?? -1,body=Data(all[split.upperBound...])
   guard first.count==3,(0...most).contains(n) else{return reply(c,400,Data())}
   if body.count<n{if end || e != nil{c.cancel()}else{read(c,all,most,run)};return}
   run(Request(method:first[0],path:first[1],head:head,body:Data(body.prefix(n))))
  }
 }
 static func reply(_ c:NWConnection,_ code:Int,_ body:Data,_ type:String="application/json"){
  let name=[200:"OK",400:"Bad Request",401:"Unauthorized",404:"Not Found"][code] ?? "Error"
  let h="HTTP/1.1 \(code) \(name)\r\nContent-Type: \(type); charset=utf-8\r\nContent-Length: \(body.count)\r\nX-Time: \(Int(Date().timeIntervalSince1970))\r\nCache-Control: no-store\r\nX-Content-Type-Options: nosniff\r\nX-Frame-Options: DENY\r\nReferrer-Policy: no-referrer\r\nContent-Security-Policy: default-src 'none'; style-src 'unsafe-inline'; script-src 'unsafe-inline'; connect-src 'self'; base-uri 'none'; form-action 'none'\r\nConnection: close\r\n\r\n"
  c.send(content:Data(h.utf8)+body,completion:.contentProcessed{_ in c.cancel()})
 }
}
// 按 ar⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ia2 公开的 JSON-RPC 接口接收任务，方便已有的脚本和扩展。默认关闭，只监听 127.0.0.1:6800，必须带密钥
// 能添加、⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠查看、暂停和继续；不能删除、改设置或指定保存位置
final class AriaServer{
 static let shared=AriaServer()
 static let port:UInt16=6800
 private var listener:NWListener?,key="";private let queue=DispatchQueue(label:"flux.aria")
 var failed:(Bool)->Void={_ in}
 func apply(_ on:Bool,_ secret:String){
  key=secret
  guard on else{listener?.cancel();listener=nil;return}
  guard listener==nil else{return}
  let o=NWParameters.tcp;o.allowLocalEndpointReuse=true;o.requiredLocalEndpoint = .hostPort(host:.ipv4(.loopback),port:NWEndpoint.Port(rawValue:Self.port)!)
  guard let l=try? NWListener(using:o) else{failed(true);return}
  listener=l
  l.stateUpdateHandler={s in DispatchQueue.main.async{if case .failed=s{self.listener?.cancel();self.listener=nil;self.failed(true)}else if case .ready=s{self.failed(false)}}}
  l.newConnectionHandler={c in Web.serve(c,self.queue){r in
   guard r.method=="POST",r.path=="/jsonrpc",let j=try? JSONSerialization.jsonObject(with:r.body) else{return Web.reply(c,404,Data("{}".utf8))}
   DispatchQueue.main.async{
    let out:Any,code:Int
    if let l=j as? [Any]{out=l.prefix(50).map{self.answer($0 as? [String:Any] ?? [:])};code=200}
    else{let a=self.answer(j as? [String:Any] ?? [:]);out=a;code=a["error"]==nil ? 200:400}
    let d=(try? JSONSerialization.data(withJSONObject:out,options:.withoutEscapingSlashes)) ?? Data()
    self.queue.async{Web.reply(c,code,d)}
   }
  }}
  l.start(queue:queue)
 }
 struct Refusal:Error{var text:String;init(_ s:String){text=s}}
 private func answer(_ q:[String:Any])->[String:Any]{
  var r:[String:Any]=["jsonrpc":"2.0","id":q["id"] ?? NSNull()]
  do{r["result"]=try call(q["method"] as? String ?? "",q["params"] as? [Any] ?? [])}
  catch{r["error"]=["code":1,"message":(error as? Refusal)?.text ?? "Error"]}
  return r
 }
 // 逐字节比⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠完再下结论，不因为前几位对了就更慢
 private func allowed(_ s:Any?)->Bool{
  guard let s=s as? String,s.hasPrefix("token:"),!key.isEmpty else{return false}
  let a=Array(s.utf8.dropFirst(6)),b=Array(key.utf8);return a.count==b.count && zip(a,b).reduce(0){$0 | ($1.0 ^ $1.1)}==0
 }
 private static func gid(_ x:Item)->String{String(x.id.uuidString.replacingOccurrences(of:"-",with:"").lowercased().prefix(16))}
 private static func find(_ v:Any?)throws->Item{
  guard let g=(v as? String)?.lowercased(),g.count>=4 else{throw Refusal("Invalid GID")}
  let l=model.items.filter{gid($0).hasPrefix(g)};guard l.count==1 else{throw Refusal("GID \(g) is not found")};return l[0]
 }
 private static func state(_ x:Item)->String{x.file != nil ? "complete":model.active[x.id] != nil ? "active":x.waiting ? "waiting":x.state.hasPrefix("已暂停") ? "paused":"error"}
 private static func status(_ x:Item,_ keys:Any?)->[String:Any]{
  let s=state(x),total="\(x.total)",done="\(x.file != nil ? x.total:x.done)",path=(x.file ?? (x.folder ?? downloads).appendingPathComponent(x.name))
  var r:[String:Any]=["gid":gid(x),"status":s,"totalLength":total,"completedLength":done,"uploadLength":"0","downloadSpeed":"\(x.speed)","uploadSpeed":"0","connections":s=="active" ? "\(x.count)":"0","dir":path.deletingLastPathComponent().path,"numPieces":"0","pieceLength":"0",
   "files":[["index":"1","path":path.path,"length":total,"completedLength":done,"selected":"true","uris":[["uri":x.url.absoluteString,"status":"used"]]]]]
  if s=="error"{r["errorCode"]="1";r["errorMessage"]=trBrowser(x.status)}
  if let k=keys as? [String],!k.isEmpty{r=r.filter{k.contains($0.key)}}
  return r
 }
 private func call(_ m:String,_ raw:[Any])throws->Any{
  if m=="system.multicall"{
   guard let l=raw.first as? [[String:Any]],l.count<=100 else{throw Refusal("Invalid parameters")}
   return l.map{q->Any in
    let n=q["methodName"] as? String ?? "";guard n != "system.multicall" else{return ["code":1,"message":"Recursive system.multicall forbidden."]}
    do{return [try call(n,q["params"] as? [Any] ?? [])]}catch{return ["code":1,"message":(error as? Refusal)?.text ?? "Error"]}
   }
  }
  if m=="system.listMethods"{return Self.methods}
  if m=="system.listNotifications"{return [String]()}
  guard allowed(raw.first) else{throw Refusal("Unauthorized")}
  let p=Array(raw.dropFirst()),arg={(i:Int)->Any? in p.indices.contains(i) ? p[i]:nil}
  func page(_ l:[Item])->[Any]{let a=max(0,arg(0) as? Int ?? 0),n=min(1000,max(0,arg(1) as? Int ?? 100));return l.dropFirst(a).prefix(n).map{Self.status($0,arg(2))}}
  func act(_ on:Bool)throws->String{
   let x=try Self.find(arg(0));guard x.file==nil else{throw Refusal("GID \(Self.gid(x)) cannot be changed now")}
   if on{model.wake([x])}else{model.pause([x])};return Self.gid(x)
  }
  switch m{
  case "aria2.addUri":
   guard let l=arg(0) as? [String],let first=l.first else{throw Refusal("The parameter at 0 has wrong type.")}
   let o=arg(1) as? [String:Any] ?? [:],heads=(o["header"] as? [String]) ?? (o["header"] as? String).map{[$0]} ?? []
   let from=(o["referer"] as? String) ?? heads.first{$0.lowercased().hasPrefix("referer:")}.map{$0.dropFirst(8).trimmingCharacters(in:.whitespaces)}
   guard let id=model.addRemote(first,false,name:o["out"] as? String,referer:from,mirrors:Array(l.dropFirst().prefix(8))),let x=model.items.first(where:{$0.id.uuidString==id}) else{throw Refusal("No URI to download.")}
   return Self.gid(x)
  case "aria2.tellStatus":return Self.status(try Self.find(arg(0)),arg(1))
  case "aria2.tellActive":return model.items.filter{Self.state($0)=="active"}.map{Self.status($0,arg(0))}
  case "aria2.tellWaiting":return page(model.items.filter{["waiting","paused"].contains(Self.state($0))})
  case "aria2.tellStopped":return page(model.items.filter{["complete","error"].contains(Self.state($0))})
  case "aria2.getFiles":return Self.status(try Self.find(arg(0)),nil)["files"]!
  case "aria2.getUris":return [["uri":try Self.find(arg(0)).url.absoluteString,"status":"used"]]
  case "aria2.pause","aria2.forcePause":return try act(false)
  case "aria2.unpause":return try act(true)
  case "aria2.pauseAll","aria2.forcePauseAll":model.pauseAll();return "OK"
  case "aria2.unpauseAll":model.wake(model.items.filter{$0.file==nil && $0.state=="已暂停"});return "OK"
  case "aria2.getGlobalStat":
   let s=model.items.map{Self.state($0)},n={(l:[String]) in "\(s.filter(l.contains).count)"}
   return ["downloadSpeed":"\(model.items.reduce(0){$0+$1.speed})","uploadSpeed":"0","numActive":n(["active"]),"numWaiting":n(["waiting","paused"]),"numStopped":n(["complete","error"]),"numStoppedTotal":n(["complete","error"])]
  case "aria2.getVersion":return ["version":"1.37.0","enabledFeatures":["HTTPS","BitTorrent"]] as [String:Any]
  case "aria2.getGlobalOption","aria2.getOption":return ["dir":model.prefs.directory,"max-concurrent-downloads":"\(model.limit)","split":"\(model.connections)"]
  default:throw Refusal(Self.methods.contains(m) ? "Error":"Download Manager does not allow \(m.prefix(60))")
  }
 }
 private static let methods=["addUri","tellStatus","tellActive","tellWaiting","tellStopped","getFiles","getUris","pause","forcePause","unpause","pauseAll","forcePauseAll","unpauseAll","getGlobalStat","getVersion","getGlobalOption","getOption"].map{"aria2."+$0}+["system.multicall","system.listMethods","system.listNotifications"]
}
