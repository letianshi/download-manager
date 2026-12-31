// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit
import Network

// 在电视和⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠平板上看：同一 Wi-Fi 里的播放器用 WebDAV 读取下载好的视频和音乐。默认关闭，只读，要密码
final class Shelf:ObservableObject{
 static let shared=Shelf()
 static let port:UInt16=isolated ? ProcessInfo.processInfo.environment["FLUX_TEST_SHELF"].flatMap(UInt16.init) ?? 47823:47823,user="dm"
 private let file=root.appendingPathComponent("shelf.json"),queue=DispatchQueue(label:"flux.shelf")
 private var listener:NWListener?,open=0
 private(set) var word=""
 @Published var problem=false
 private init(){word=((try? JSONDecoder().decode([String:String].self,from:Data(contentsOf:file)))?["password"]) ?? "";if word.count<10{renew()}}
 func renew(){
  // 要在电视⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠上用遥控器输入，所以只用小写字母和数字，也不用容易看错的
  let letters=Array("abcdefghjkmnpqrstuvwxyz23456789");var g=SystemRandomNumberGenerator();word=String((0..<12).map{_ in letters.randomElement(using:&g)!})
  guard let d=try? JSONEncoder().encode(["password":word]) else{return}
  let tmp=file.appendingPathExtension("new");try? fm.removeItem(at:tmp);if fm.createFile(atPath:tmp.path,contents:d,attributes:[.posixPermissions:0o600]){_=rename(tmp.path,file.path)};objectWillChange.send()
 }
 func apply(){
  guard model.prefs.shelf==true else{listener?.cancel();listener=nil;return};guard listener==nil else{return}
  let o=NWParameters.tcp;o.allowLocalEndpointReuse=true;o.prohibitedInterfaceTypes=[.cellular]
  guard let l=try? NWListener(using:o,on:NWEndpoint.Port(rawValue:Self.port)!) else{problem=true;return}
  listener=l;l.stateUpdateHandler={s in DispatchQueue.main.async{if case .failed=s{self.listener?.cancel();self.listener=nil;self.problem=true}else if case .ready=s{self.problem=false}}}
  l.newConnectionHandler={self.serve($0)};l.start(queue:queue)
 }
 var link:String?{Control.address.map{"http://\($0):\(Self.port)/"}}
 static let beside=["srt","vtt","ass","ssa","lrc"]
 private static func plays(_ f:URL)->Bool{["视频","音乐"].contains(classify(f.lastPathComponent)) || beside.contains(f.pathExtension.lowercased())}
 // 只列出下⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠载列表里的视频和音乐，以及它们旁边同名的字幕。名字重复时加编号
 static func list()->[String:[(name:String,file:URL)]]{
  var out=[String:[(name:String,file:URL)]]()
  for x in model.items where x.hush != true{
   guard let f=x.file,fm.fileExists(atPath:f.path) else{continue};var d:ObjCBool=false;_=fm.fileExists(atPath:f.path,isDirectory:&d);let kind=d.boolValue ? x.kind:classify(f.lastPathComponent)
   guard ["视频","音乐"].contains(kind) else{continue};let base=f.lastPathComponent,stem=(base as NSString).deletingPathExtension;var name=base,k=1;let shelf=tr(kind),have=Set((out[shelf] ?? []).map(\.name))
   while have.contains(name){k+=1;name=d.boolValue ? base+" (\(k))":stem+" (\(k))."+(base as NSString).pathExtension};out[shelf,default:[]].append((name,f))
   if !d.boolValue{let one=(name as NSString).deletingPathExtension;for s in Studio.beside(f){out[shelf]!.append((one+"."+s.lastPathComponent.dropFirst(stem.count+1),s))}}
  }
  return out
 }
 // 地址对应⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的内容：nil 表示没有
 static func find(_ p:[String],_ all:[String:[(name:String,file:URL)]])->(me:Dav.Node,file:URL?,kids:[Dav.Node])?{
  func node(_ path:[String],_ name:String,_ f:URL?)->Dav.Node{
   let a=f.flatMap{try? fm.attributesOfItem(atPath:$0.path)},dir=f==nil || a?[.type] as? FileAttributeType == .typeDirectory
   return Dav.Node(path:"/"+path.map(Dav.escape).joined(separator:"/")+(dir && !path.isEmpty ? "/":""),name:name,size:dir ? 0:(a?[.size] as? NSNumber)?.int64Value ?? 0,folder:dir,date:a?[.modificationDate] as? Date ?? Date(timeIntervalSince1970:1_700_000_000),type:dir ? "":Cast.type(f!.pathExtension))
  }
  guard let first=p.first else{return (node([],"Download Manager",nil),nil,all.keys.sorted().map{node([$0],$0,nil)})}
  guard let l=all[first] else{return nil};if p.count==1{return (node(p,first,nil),nil,l.map{node([first,$0.name],$0.name,$0.file)})}
  guard let one=l.first(where:{$0.name==p[1] || $0.name.precomposedStringWithCanonicalMapping==p[1].precomposedStringWithCanonicalMapping})?.file else{return nil}
  let top=one.resolvingSymlinksInPath().path;let f=p.dropFirst(2).reduce(one){$0.appendingPathComponent($1)}.resolvingSymlinksInPath()
  guard f.path==top || f.path.hasPrefix(top+"/"),fm.fileExists(atPath:f.path) else{return nil};let me=node(p,p.last!,f)
  guard me.folder else{return p.count==2 || plays(f) ? (me,f,[]):nil}
  let kids=((try? fm.contentsOfDirectory(at:f,includingPropertiesForKeys:[.isDirectoryKey,.isSymbolicLinkKey],options:.skipsHiddenFiles)) ?? []).filter{let v=try? $0.resourceValues(forKeys:[.isDirectoryKey,.isSymbolicLinkKey]);return v?.isSymbolicLink != true && (v?.isDirectory==true || plays($0))}
  return (me,nil,kids.sorted{$0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending}.map{node(p+[$0.lastPathComponent],$0.lastPathComponent,$0)})
 }
 private func serve(_ c:NWConnection){
  // 只理会同⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠一网络里的设备
  guard case let .hostPort(h,_)=c.endpoint,open<48 else{c.cancel();return};let ip:String;switch h{case .ipv4(let a):ip="\(a)";case .ipv6(let a):ip="\(a)";default:c.cancel();return};guard Dav.near(ip) else{c.cancel();return}
  open+=1;var over=false
  c.stateUpdateHandler={s in switch s{case .cancelled,.failed:if !over{over=true;self.open-=1};c.cancel();default:break}}
  var got=false;c.start(queue:queue);queue.asyncAfter(deadline:.now()+10){if !got{c.cancel()}}
  func read(_ old:Data){c.receive(minimumIncompleteLength:1,maximumLength:16384){d,_,end,e in
   let all=old+(d ?? Data());guard let r=all.range(of:Data("\r\n\r\n".utf8)) else{if all.count>16384 || end || e != nil{c.cancel()}else{read(all)};return}
   let l=String(decoding:all[all.startIndex..<r.lowerBound],as:UTF8.self).components(separatedBy:"\r\n"),first=l[0].split(separator:" ").map(String.init)
   var h=[String:String]();for x in l.dropFirst(){let p=x.split(separator:":",maxSplits:1);if p.count==2{h[p[0].lowercased()]=p[1].trimmingCharacters(in:.whitespaces)}}
   // 列目录的⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠请求带一小段内容，读完再回答
   let more=Int(h["content-length"] ?? "0") ?? 0,have=all.distance(from:r.upperBound,to:all.endIndex);guard more>=0,more<=65536 else{c.cancel();return};if have<more,!end,e==nil{read(all);return}
   got=true;guard first.count==3 else{return self.say(c,"400 Bad Request",Data(),"text/plain",false)};self.route(c,first[0],first[1],h)
  }}
  read(Data())
 }
 private func head(_ s:String,_ type:String,_ n:Int64,_ more:String="")->Data{Data("HTTP/1.1 \(s)\r\nContent-Type: \(type)\r\nContent-Length: \(n)\r\nDate: \(Dav.stamp(Date()))\r\n\(more)Cache-Control: no-store\r\nX-Content-Type-Options: nosniff\r\nReferrer-Policy: no-referrer\r\nContent-Security-Policy: default-src 'none'; media-src 'self'; style-src 'unsafe-inline'\r\nConnection: close\r\n\r\n".utf8)}
 private func say(_ c:NWConnection,_ s:String,_ b:Data,_ type:String,_ bare:Bool,_ more:String=""){c.send(content:head(s,type,Int64(b.count),more)+(bare ? Data():b),completion:.contentProcessed{_ in c.cancel()})}
 private func route(_ c:NWConnection,_ method:String,_ path:String,_ h:[String:String]){
  let allow="Allow: OPTIONS, GET, HEAD, PROPFIND\r\n",mine=Data((Self.user+":"+word).utf8).base64EncodedString()
  guard Dav.same(String((h["authorization"] ?? "").dropFirst(6)),mine),(h["authorization"] ?? "").lowercased().hasPrefix("basic ") else{
   // 猜密码的要等一等
   queue.asyncAfter(deadline:.now()+(h["authorization"]==nil ? 0:1)){self.say(c,"401 Unauthorized",Data(),"text/plain",false,"WWW-Authenticate: Basic realm=\"Download Manager\", charset=\"UTF-8\"\r\n")};return
  }
  if method=="OPTIONS"{return say(c,"200 OK",Data(),"text/plain",false,"DAV: 1\r\nMS-Author-Via: DAV\r\n"+allow)}
  guard ["GET","HEAD","PROPFIND"].contains(method) else{return say(c,"405 Method Not Allowed",Data(),"text/plain",false,allow)}
  guard let p=Dav.split(path) else{return say(c,"404 Not Found",Data(),"text/plain",method=="HEAD")}
  DispatchQueue.main.async{let all=Self.list();self.queue.async{
   guard let r=Self.find(p,all) else{return self.say(c,"404 Not Found",Data(),"text/plain",method=="HEAD")}
   if method=="PROPFIND"{return self.say(c,"207 Multi-Status",Dav.xml([r.me]+(h["depth"]=="0" ? []:r.kids)),"application/xml; charset=utf-8",false,"DAV: 1\r\n")}
   if let f=r.file{return self.send(c,f,h["range"],method=="HEAD")}
   self.say(c,"200 OK",Self.page(r.me,r.kids),"text/html; charset=utf-8",method=="HEAD")
  }}
 }
 private func send(_ c:NWConnection,_ f:URL,_ range:String?,_ bare:Bool){
  guard let i=try? FileHandle(forReadingFrom:f),let end=try? i.seekToEnd() else{return say(c,"404 Not Found",Data(),"text/plain",bare)}
  let n=Int64(end);guard let (a,b)=Cast.range(range,n) else{c.send(content:head("416 Range Not Satisfiable","text/plain",0,"Content-Range: bytes */\(n)\r\n"),completion:.contentProcessed{_ in c.cancel()});return}
  let part=range != nil && !(a==0 && b==n && range?.contains(",")==true);var left=b-a;try? i.seek(toOffset:UInt64(a))
  func next(){
   guard left>0,let d=try? i.read(upToCount:Int(min(left,1<<19))),!d.isEmpty else{try? i.close();c.send(content:nil,contentContext:.finalMessage,isComplete:true,completion:.contentProcessed{_ in c.cancel()});return}
   left-=Int64(d.count);c.send(content:d,completion:.contentProcessed{e in if e != nil{try? i.close();c.cancel()}else{next()}})
  }
  c.send(content:head(part ? "206 Partial Content":"200 OK",Cast.type(f.pathExtension),b-a,"Accept-Ranges: bytes\r\n"+(part ? "Content-Range: bytes \(a)-\(b-1)/\(n)\r\n":"")),completion:.contentProcessed{e in if bare || e != nil{try? i.close();c.cancel()}else{next()}})
 }
 // 用浏览器⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠打开时看到的列表
 private static func page(_ me:Dav.Node,_ l:[Dav.Node])->Data{
  Data(("<!doctype html><html lang=\"\(language)\" dir=\"\(rightToLeft ? "rtl":"ltr")\"><meta charset=utf-8><meta name=viewport content=\"width=device-width,initial-scale=1\"><title>Download Manager</title><style>:root{color-scheme:light dark}body{font:18px system-ui;margin:0 auto;max-width:760px;padding:20px}h1{font-size:22px}a{display:block;padding:14px 0;border-top:1px solid #8884;color:inherit;text-decoration:none;overflow-wrap:anywhere}</style><h1>\(Dav.safe(me.name))</h1>"+(me.path=="/" ? "":"<a href=\"../\">←</a>")+l.map{"<a href=\"\(Dav.safe($0.path))\">\(Dav.safe($0.name))\($0.folder ? " ›":"")</a>"}.joined()).utf8)
 }
}
struct ShelfPage:View{
 @ObservedObject var m:Model
 @ObservedObject var s=Shelf.shared
 private func row(_ k:LocalizedStringKey,_ v:String)->some View{GridRow{Text(k);Text(verbatim:v).font(.system(size:14,design:.monospaced)).textSelection(.enabled);Button("复制"){NSPasteboard.general.clearContents();NSPasteboard.general.setString(v,forType:.string)}}}
 var body:some View{
  VStack(alignment:.leading,spacing:12){
   Toggle("让同一 Wi-Fi 里的设备播放下载好的视频和音乐",isOn:Binding(get:{m.prefs.shelf==true},set:{m.prefs.shelf=$0;m.storePrefs();s.apply()}))
   Text("在电视、平板或手机的播放器里（例如 VLC、Infuse、Kodi）添加 WebDAV 服务器，填下面的地址、用户名和密码。只能看，不能改或删。").foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   if m.prefs.shelf==true{
    if s.problem{Text("连接失败，请稍后再试").foregroundStyle(.red)}
    else if let u=s.link{Grid(alignment:.leading,horizontalSpacing:14,verticalSpacing:8){row("地址",u);row("用户名",Shelf.user);row("密码",s.word)}.padding(10).background(Color.paper).environment(\.layoutDirection,.leftToRight);Button("换一个密码"){s.renew()}}
    else{Text("请先连接 Wi-Fi")}
   }
   Text("内容没有加密传送，请只在信任的网络使用。Mac 睡眠时看不了。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   HStack{Spacer();Button("关闭"){m.page=""}.keyboardShortcut(.cancelAction)}
  }
 }
}
