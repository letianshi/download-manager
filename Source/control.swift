// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit
import Network
import CryptoKit
import CoreImage

// 命令行、⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠AI 助手和手机遥控共用的小服务。两者各有开关和密钥，默认都关闭。
// 本机入口⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠只监听 127.0.0.1；手机入口监听局域网。每个请求都用密钥签名，带时间和一次性编号，不能重放。
// 只能查看⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠列表、添加、暂停和继续，不能删除任务、读取文件或修改设置。
struct ControlKeys:Codable{var port=0,key="",phone="",aria:String?}
enum Signing{
 static func random()->String{Data(SymmetricKey(size:.bits256).withUnsafeBytes{Data($0)}).base64EncodedString().replacingOccurrences(of:"+",with:"-").replacingOccurrences(of:"/",with:"_").replacingOccurrences(of:"=",with:"")}
 static func valid(_ mac:String,_ key:String,_ method:String,_ path:String,_ time:String,_ nonce:String,_ body:Data)->Bool{
  guard !key.isEmpty,mac.count==64 else{return false}
  var bytes=[UInt8]();var i=mac.startIndex
  while i<mac.endIndex{let n=mac.index(i,offsetBy:2);guard let b=UInt8(mac[i..<n],radix:16) else{return false};bytes.append(b);i=n}
  return HMAC<SHA256>.isValidAuthenticationCode(bytes,authenticating:Data([method,path,time,nonce,""].joined(separator:"\n").utf8)+body,using:SymmetricKey(data:Data(key.utf8)))
 }
}
final class Control:ObservableObject{
 static let shared=Control()
 static let phonePort:UInt16=47821
 private let file=root.appendingPathComponent("control.json"),queue=DispatchQueue(label:"flux.control")
 private var local:NWListener?,lan:NWListener?,seen=[String:Date]()
 private(set) var keys=ControlKeys()
 @Published var problem=false
 @Published var ariaProblem=false
 @Published var catchProblem=false
 private init(){
  keys=(try? JSONDecoder().decode(ControlKeys.self,from:Data(contentsOf:file))) ?? ControlKeys()
  if keys.key.isEmpty{keys.key=Signing.random()};if keys.phone.isEmpty{keys.phone=Signing.random()}
 }
 private func save(){
  guard let d=try? JSONEncoder().encode(keys) else{return}
  let tmp=file.appendingPathExtension("new");try? fm.removeItem(at:tmp)
  if fm.createFile(atPath:tmp.path,contents:d,attributes:[.posixPermissions:0o600]){_=rename(tmp.path,file.path)}
 }
 // 按开关启动或停止
 func apply(){
  let p=model.prefs
  if p.cli==true,local==nil{
   let o=NWParameters.tcp;o.requiredLocalEndpoint = .hostPort(host:.ipv4(.loopback),port:.any)
   if let l=try? NWListener(using:o){
    local=l
    l.stateUpdateHandler={s in if case .ready=s{DispatchQueue.main.async{self.keys.port=Int(l.port?.rawValue ?? 0);self.save()}}}
    l.newConnectionHandler={self.serve($0,phone:false)};l.start(queue:queue)
   }
  }else if p.cli != true,let l=local{l.cancel();local=nil;keys.port=0;keys.key=Signing.random();save()}
  if p.phone==true,lan==nil{
   let o=NWParameters.tcp;o.allowLocalEndpointReuse=true;o.prohibitedInterfaceTypes=[.cellular]
   if let l=try? NWListener(using:o,on:NWEndpoint.Port(rawValue:Self.phonePort)!){
    lan=l;save()
    l.stateUpdateHandler={s in DispatchQueue.main.async{if case .failed=s{self.lan?.cancel();self.lan=nil;self.problem=true}else if case .ready=s{self.problem=false}}}
    l.newConnectionHandler={self.serve($0,phone:true)};l.start(queue:queue)
   }else{problem=true}
  }else if p.phone != true,let l=lan{l.cancel();lan=nil}
  AriaServer.shared.failed={on in if self.ariaProblem != on{self.ariaProblem=on}}
  if p.aria==true,keys.aria==nil{keys.aria=Signing.random();save()}else if p.aria != true,keys.aria != nil{keys.aria=nil;save()}
  AriaServer.shared.apply(p.aria==true,keys.aria ?? "")
  Catcher.shared.failed={on in if self.catchProblem != on{self.catchProblem=on}}
  Catcher.shared.apply(p.click==true)
 }
 // 换新密钥⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠后，之前扫过码的手机都不能再用
 func forget(){keys.phone=Signing.random();save();objectWillChange.send()}
 static var address:String?{
  var list:UnsafeMutablePointer<ifaddrs>?;guard getifaddrs(&list)==0 else{return nil};defer{freeifaddrs(list)}
  var found=[(String,String)]()
  for p in sequence(first:list,next:{$0?.pointee.ifa_next}){
   guard let i=p?.pointee,let a=i.ifa_addr,a.pointee.sa_family==UInt8(AF_INET),i.ifa_flags & UInt32(IFF_LOOPBACK)==0,i.ifa_flags & UInt32(IFF_UP) != 0 else{continue}
   var h=[CChar](repeating:0,count:64);guard getnameinfo(a,socklen_t(a.pointee.sa_len),&h,64,nil,0,NI_NUMERICHOST)==0 else{continue}
   let n=String(cString:i.ifa_name),s=String(cString:h)
   if n.hasPrefix("en"),!s.hasPrefix("169.254."){found.append((n,s))}
  }
  return found.min{$0.0<$1.0}?.1
 }
 var phoneLink:String?{Self.address.map{"http://\($0):\(Self.phonePort)/#"+keys.phone}}
 static func code(_ s:String)->NSImage?{
  guard let f=CIFilter(name:"CIQRCodeGenerator") else{return nil}
  f.setValue(Data(s.utf8),forKey:"inputMessage");f.setValue("M",forKey:"inputCorrectionLevel")
  guard let o=f.outputImage?.transformed(by:CGAffineTransform(scaleX:6,y:6)) else{return nil}
  let r=NSCIImageRep(ciImage:o),i=NSImage(size:r.size);i.addRepresentation(r);return i
 }
 private func serve(_ c:NWConnection,phone:Bool){Web.serve(c,queue){r in self.route(c,r.method,r.path,r.head,r.body,phone)}}
 private func reply(_ c:NWConnection,_ code:Int,_ body:Data,_ type:String="application/json"){Web.reply(c,code,body,type)}
 private func route(_ c:NWConnection,_ method:String,_ path:String,_ head:[String:String],_ body:Data,_ phone:Bool){
  if phone,method=="GET",path=="/"{return DispatchQueue.main.async{let p=Self.page();self.queue.async{self.reply(c,200,p,"text/html")}}}
  let a=(head["x-flux"] ?? "").split(separator:".").map(String.init),now=Date()
  seen=seen.filter{now.timeIntervalSince($0.value)<700}
  guard a.count==3,let t=Double(a[0]),abs(now.timeIntervalSince1970-t)<300,(16...64).contains(a[1].count),seen[a[1]]==nil,
   Signing.valid(a[2],phone ? keys.phone:keys.key,method,path,a[0],a[1],body) else{return reply(c,401,Data("{}".utf8))}
  seen[a[1]]=now
  let o=(try? JSONSerialization.jsonObject(with:body)) as? [String:Any] ?? [:]
  DispatchQueue.main.async{
   let (code,out)=Self.act(method+" "+path,o,phone),d=(try? JSONSerialization.data(withJSONObject:out,options:.withoutEscapingSlashes)) ?? Data()
   self.queue.async{self.reply(c,code,d)}
  }
 }
 private static func act(_ what:String,_ o:[String:Any],_ phone:Bool)->(Int,[String:Any]){
  func chosen()->[Item]{
   guard let s=o["id"] as? String else{return[]}
   return s=="all" ? model.items.filter{$0.file==nil}:model.items.filter{$0.id.uuidString==s.uppercased()}
  }
  switch what{
  case "GET /api/list":
   // 手机只看⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠最近的；命令行要能找到每一个
   return (200,["items":model.items.prefix(phone ? 200:model.items.count).map{x in
    var r:[String:Any]=["id":x.id.uuidString,"name":x.name,"state":trBrowser(x.status),"done":x.done,"total":x.total,"speed":x.speed,"active":model.active[x.id] != nil,"waiting":x.waiting,"finished":x.file != nil]
    if !phone{r["path"]=x.file?.path;r["url"]=x.url.absoluteString;r["tags"]=x.tags ?? []};return r
   }])
  case "POST /api/add":
   let list=(o["urls"] as? [String] ?? []).prefix(100),video=o["video"] as? Bool==true
   return (200,["added":list.compactMap{model.addRemote($0,video)}])
  case "POST /api/first" where !phone:let l=chosen();if l.count==1{Holds.shared.urgent(l[0])};return (200,["count":l.count==1 ? 1:0])
  case "POST /api/slow" where !phone:
   let n=o["minutes"] as? Int;guard n==nil || (0...10080).contains(n!) else{return (400,[:])};Holds.shared.setSlow(n);return (200,["slow":Holds.slow])
  case "POST /api/pause":let l=chosen();model.pause(l);return (200,["count":l.count])
  case "POST /api/resume":
   let l=chosen().filter{model.active[$0.id]==nil && $0.state != "等待中 · 确认"}
   model.wake(l);return (200,["count":l.count])
  default:return (404,[:])
  }
 }
 private static func page()->Data{
  guard let u=Bundle.main.url(forResource:"remote",withExtension:"html"),var s=try? String(contentsOf:u,encoding:.utf8) else{return Data()}
  for (k,v) in ["add":"添加","pause":"暂停","resume":"继续","all":"全部停止","video":"视频","link":"每行一个 HTTP、HTTPS 或 FTP 链接","expired":"请在 Mac 上重新扫描二维码","offline":"连接失败，请稍后再试"]{
   s=s.replacingOccurrences(of:"{{\(k)}}",with:tr(v).replacingOccurrences(of:"&",with:"&amp;").replacingOccurrences(of:"<",with:"&lt;").replacingOccurrences(of:"\"",with:"&quot;"))
  }
  return Data(s.replacingOccurrences(of:"{{dir}}",with:rightToLeft ? "rtl":"ltr").utf8)
 }
}
extension Model{
 // 命令行和⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠手机添加的任务直接进入当前队列；已有的未完成任务不重复添加
 func wake(_ l:[Item]){
  for x in l where x.file==nil && active[x.id]==nil{if let i=items.firstIndex(where:{$0.id==x.id}){items[i].state="等待中";items[i].scheduled=nil;items[i].queued=true}}
  save();pump()
 }
 func addRemote(_ s:String,_ video:Bool,name:String?=nil,referer:String?=nil,mirrors:[String]=[],sound:String?=nil)->String?{
  guard s.count<16000 else{return nil};let read=Links.read(s),t=read.url,name=name ?? read.name,referer=referer ?? read.referer
  if let g=Magnet(t){addMagnet(g);return items.first{$0.btHash==g.hash}?.id.uuidString}
  guard let u=URL(string:t),["http","https","ftp"].contains(u.scheme?.lowercased() ?? ""),u.host != nil,u.user==nil,u.password==nil else{return nil}
  if let old=items.first(where:{$0.url==u && $0.file==nil}){return old.id.uuidString}
  let raw=u.lastPathComponent.replacingOccurrences(of:"/",with:"_").replacingOccurrences(of:":",with:"_"),stream=video || ["m3u8","mpd"].contains(u.pathExtension.lowercased()) || FileTools.tube(u)
  let given=name.map{Torrent.fileName(($0 as NSString).lastPathComponent)}
  let base=given ?? (stream && raw.utf8.count>200 ? "download":Torrent.name(u))
  var x=Item(url:u,name:stream ? (given.map(Torrent.stem) ?? (base as NSString).deletingPathExtension)+".mp4":base,count:conn(u),speedLimit:rate,stream:stream)
  if stream,prefs.cap != nil || prefs.saveAs != nil || sound != nil{var v=VideoOptions();v.cap=prefs.cap;v.sound=sound ?? prefs.saveAs;x.options=v}
  if let r=referer,r.count<2000,let f=URL(string:r),["http","https"].contains(f.scheme?.lowercased() ?? ""),f.host != nil,f.user==nil{x.referer=r}
  let more=mirrors.compactMap(URL.init(string:)).filter{["http","https"].contains($0.scheme?.lowercased() ?? "") && $0.host != nil && $0.user==nil && $0 != u};if !stream,!more.isEmpty{x.mirrors=more}
  x.queued=true;x.queueName=selectedQueue;if given==nil{arrange(&x)};enqueue(x);return x.id.uuidString
 }
}
struct ControlPage:View{
 @ObservedObject var m:Model
 @ObservedObject var c=Control.shared
 private var tool:String{(Bundle.main.resourceURL ?? Bundle.main.bundleURL).appendingPathComponent("dm").path}
 private func toggle(_ k:WritableKeyPath<Preferences,Bool?>)->Binding<Bool>{Binding(get:{m.prefs[keyPath:k] ?? false},set:{m.prefs[keyPath:k]=$0;m.storePrefs();c.apply()})}
 private func copy(_ s:String)->some View{
  HStack{Text(verbatim:s).font(.system(size:11,design:.monospaced)).lineLimit(1).truncationMode(.middle).textSelection(.enabled);Spacer();Button("复制"){NSPasteboard.general.clearContents();NSPasteboard.general.setString(s,forType:.string)}}.padding(6).background(Color.paper).environment(\.layoutDirection,.leftToRight)
 }
 var body:some View{
  VStack(alignment:.leading,spacing:10){
   Toggle("允许用手机控制 Download Manager",isOn:toggle(\.phone))
   Text("手机和 Mac 连同一个 Wi-Fi，扫码后可以查看、添加、暂停和继续下载。同一网络里的人可能看到文件名，请只在信任的网络使用。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   if m.prefs.phone==true{
    HStack(alignment:.top,spacing:14){
     if c.problem{Text("连接失败，请稍后再试").foregroundStyle(.red)}
     else if let u=c.phoneLink{
      if let i=Control.code(u){Image(nsImage:i).interpolation(.none).resizable().frame(width:170,height:170).padding(8).background(.white)}
      VStack(alignment:.leading,spacing:8){Text("用手机相机扫描二维码");Button("取消所有手机的权限"){c.forget()}}
     }else{Text("请先连接 Wi-Fi")}
    }
   }
   Divider()
   Toggle("允许命令行和 AI 助手控制 Download Manager",isOn:toggle(\.cli))
   Text("只对这台 Mac 上的程序开放，可以查看、添加、暂停和继续下载，不能删除。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   if m.prefs.cli==true{
    copy("'\(tool)' add https://example.org/file.zip")
    Text(verbatim:"MCP · Claude Code");copy("claude mcp add dm -- '\(tool)' mcp")
   }
   Divider()
   Toggle("允许支持 aria2 的脚本和扩展添加下载",isOn:toggle(\.aria))
   if m.prefs.aria==true{
    if c.ariaProblem{Text("6800 端口被占用，请先退出 aria2 再重新打开这个开关").foregroundStyle(.red)}
    else{copy("http://127.0.0.1:\(AriaServer.port)/jsonrpc");copy(c.keys.aria ?? "")}
   }
   Divider()
   Toggle("接收网页上的 Click'n'Load 按钮",isOn:toggle(\.click))
   if m.prefs.click==true,c.catchProblem{Text("9666 端口被占用，请先退出 JDownloader 再重新打开这个开关").foregroundStyle(.red)}
   else{Text("有的网站用这个按钮一次发来很多链接。收到后先列出来，由你确认再下载。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)}
   HStack{Spacer();Button("关闭"){m.page=""}.keyboardShortcut(.cancelAction)}
  }
 }
}
