// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit
import Network
import IOKit.ps

// 使用手机⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠热点时先停下，以及只在连着 VPN 时下载
let meterNote="正在使用手机热点或低数据模式，换网络后自动继续",tunnelNote="没有连接 VPN，连上后自动继续",powerNote="正在使用电池，接上电源后自动继续",tunnelLimit="打开“只在连接 VPN 时下载”后，不能录制直播或只下载片段"
// 内置的 ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠Python 只认 /etc/ssl/cert.pem，那份比系统的旧，新签发机构的网站会连不上。这里把系统信任的根证书存一份给它用
enum Roots{
 static let file:String?={
  var l:CFArray?;guard SecTrustCopyAnchorCertificates(&l)==errSecSuccess,let all=l as? [SecCertificate],all.count>50 else{return nil}
  let to=root.appendingPathComponent("roots.pem"),t=all.map{"-----BEGIN CERTIFICATE-----\n"+(SecCertificateCopyData($0) as Data).base64EncodedString(options:.lineLength64Characters).replacingOccurrences(of:"\r\n",with:"\n")+"\n-----END CERTIFICATE-----\n"}.joined()
  return (try? t.write(to:to,atomically:true,encoding:.utf8)) != nil ? to.path:nil
 }()
}
final class Gate:ObservableObject{
 static let shared=Gate()
 // 因为这里⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的原因停下的，原因消失后要自动继续
 static func mine(_ s:String)->Bool{[meterNote,tunnelNote,powerNote].contains(s)}
 struct Via:Equatable{var name:String,address:String}
 @Published private(set) var reason:String?
 private var held=Set<UUID>(),via:Via?
 // 下载进程⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠在别的线程读取，所以另存一份
 private static let lock=NSLock();private static var now:(on:Bool,name:String,address:String)=(false,"","")
 static var strict:Bool{lock.lock();defer{lock.unlock()};return now.on}
 private static var bound:String?{lock.lock();defer{lock.unlock()};return now.on ? (now.name.isEmpty ? "none":now.name):nil}
 // 把连接绑⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠在 VPN 的接口上，VPN 断开后连不出去。经过本机代理时由代理程序决定出口
 static func curl(_ route:String)->[String]{
  guard let b=bound else{return[]}
  if let h=URL(string:route)?.host,h=="localhost" || h=="::1" || h.hasPrefix("127."){return[]}
  return ["--interface",b]
 }
 static var address:String?{lock.lock();defer{lock.unlock()};return now.on ? (now.address.isEmpty ? "127.0.0.2":now.address):nil}
 static var aria:[String]{bound.map{["--interface="+$0]} ?? []}
 static var env:[String:String]{ProcessInfo.processInfo.environment.merging(extra){_,b in b}}
 static var extra:[String:String]{var e=Roots.file.map{["SSL_CERT_FILE":$0]} ?? [:];if let b=bound{e["FLUX_IF"]=b};return e}
 func note(_ id:UUID)->String?{held.remove(id)==nil ? nil:reason ?? "等待中"}
 private var costly=false,anyway=false,low=false,looked=Date.distantPast
 // 测试实例⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠里从文件读：第一个词是 battery 或 ac，第二个是电量
 private static let meter=isolated ? ProcessInfo.processInfo.environment["FLUX_TEST_POWER"]:nil
 static func power()->(battery:Bool,level:Int){
  if let f=meter{let w=((try? String(contentsOfFile:f,encoding:.utf8)) ?? "").split(whereSeparator:\.isWhitespace);return(w.first=="battery",w.count>1 ? Int(w[1]) ?? 100:100)}
  guard let i=IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),IOPSGetProvidingPowerSourceType(i)?.takeUnretainedValue() as String?==kIOPSBatteryPowerValue,let l=IOPSCopyPowerSourcesList(i)?.takeRetainedValue() as? [CFTypeRef] else{return(false,100)}
  for s in l{if let d=IOPSGetPowerSourceDescription(i,s)?.takeUnretainedValue() as? [String:Any],let n=d[kIOPSCurrentCapacityKey] as? Int,let m=d[kIOPSMaxCapacityKey] as? Int,m>0{return(true,100*n/m)}}
  return(true,100)
 }
 func seen(_ p:NWPath){let c=p.status == .satisfied && (p.isExpensive || p.isConstrained);DispatchQueue.main.async{if c != self.costly{self.costly=c;self.anyway=false}}}
 // 去往公网⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的数据从哪个接口出去。UDP 的 connect 只查路由，不发送数据
 static func path()->Via?{
  let fd=socket(AF_INET,SOCK_DGRAM,0);guard fd>=0 else{return nil};defer{close(fd)}
  var a=sockaddr_in();a.sin_len=UInt8(MemoryLayout<sockaddr_in>.size);a.sin_family=sa_family_t(AF_INET);a.sin_port=UInt16(53).bigEndian;inet_pton(AF_INET,"1.1.1.1",&a.sin_addr)
  var n=socklen_t(MemoryLayout<sockaddr_in>.size)
  guard withUnsafePointer(to:&a,{$0.withMemoryRebound(to:sockaddr.self,capacity:1){connect(fd,$0,n)}})==0,withUnsafeMutablePointer(to:&a,{$0.withMemoryRebound(to:sockaddr.self,capacity:1){getsockname(fd,$0,&n)}})==0 else{return nil}
  var list:UnsafeMutablePointer<ifaddrs>?;guard getifaddrs(&list)==0 else{return nil};defer{freeifaddrs(list)}
  for p in sequence(first:list,next:{$0?.pointee.ifa_next}){
   guard let i=p?.pointee,let b=i.ifa_addr,b.pointee.sa_family==UInt8(AF_INET),b.withMemoryRebound(to:sockaddr_in.self,capacity:1,{$0.pointee.sin_addr.s_addr})==a.sin_addr.s_addr else{continue}
   var s=[CChar](repeating:0,count:64);inet_ntop(AF_INET,&a.sin_addr,&s,64);return Via(name:String(cString:i.ifa_name),address:String(cString:s))
  }
  return nil
 }
 // 测试实例⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠里可以把某个接口当作 VPN
 private static let pretend=isolated ? ProcessInfo.processInfo.environment["FLUX_TEST_TUNNEL"].map{[$0]} ?? []:[]
 static func tunnel(_ v:Via?)->Via?{v.flatMap{x in (["utun","ppp","ipsec","tun","tap","wg"]+pretend).contains{x.name.hasPrefix($0)} ? x:nil}}
 var strict:Bool{model.prefs.vpnOnly==true}
 var shut:Bool{strict && via==nil}
 func go(){anyway=true;tick()}
 func tick(){
  if Date().timeIntervalSince(looked)>(isolated ? 0.5:5){looked=Date();let p=model.prefs.battery==nil ? (false,100):Self.power(),l=Power.low(p.0,p.1,model.prefs.battery);if l != low{low=l;anyway=false}}
  let old=via;via=strict ? Self.tunnel(Self.path()):nil
  Self.lock.lock();Self.now=(strict,via?.name ?? "",via?.address ?? "");Self.lock.unlock()
  let now=shut ? tunnelNote:!strict && model.prefs.saver==true && costly && !anyway ? meterNote:low && !anyway ? powerNote:nil
  // VPN ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠换了出口：旧连接绑在旧地址上，全部重新连接
  let moved=strict && old != nil && via != nil && old != via
  if now != reason{
   reason=now
   if now != nil{for (id,w) in model.active where now != powerNote || model.items.first(where:{$0.id==id})?.state.contains("正在录制直播") != true{held.insert(id);w.stop()};if shut{Seeds.shared.stopAll();model.discardPreview()}}
  }else if moved{Seeds.shared.stopAll();model.restart(Array(model.active.keys))}
  var changed=false
  for i in model.items.indices where model.active[model.items[i].id]==nil && model.items[i].file==nil{
   let s=model.items[i].state
   if let now{if s != now,s=="等待中" || Self.mine(s),(model.items[i].scheduled ?? .distantPast)<=Date(){model.items[i].state=now;changed=true}}
   else if Self.mine(s){model.items[i].state="等待中";model.items[i].scheduled=nil;changed=true}
  }
  if changed{model.save()}
 }
}
struct GateHint:View{
 @ObservedObject var g=Gate.shared
 var body:some View{
  if let r=g.reason{HStack(spacing:6){Image(systemName:g.shut ? "lock.shield":r==powerNote ? "battery.25percent":"personalhotspot").accessibilityHidden(true);Text(tr(r)).lineLimit(1);if !g.shut{Button("仍然下载"){g.go()}.buttonStyle(.link)}}.foregroundStyle(.orange)}
 }
}
struct GateOptions:View{
 @ObservedObject var m:Model
 var body:some View{
  Toggle("用手机热点或低数据模式时暂停下载",isOn:Binding(get:{m.prefs.saver==true},set:{m.prefs.saver=$0}))
  Picker("用电池时",selection:Binding(get:{m.prefs.battery ?? 0},set:{m.prefs.battery=$0>0 ? $0:nil})){Text("照常下载").tag(0);Text("暂停下载").tag(100);ForEach([50,30,20,10],id:\.self){Text(tr("电量低于 \($0)% 时暂停")).tag($0)}}.fixedSize()
  Toggle("只在连接 VPN 时下载，断开就停止",isOn:Binding(get:{m.prefs.vpnOnly==true},set:{m.prefs.vpnOnly=$0}))
  if m.prefs.vpnOnly==true{Text("只管 Download Manager 自己的下载。浏览器的流量，以及把网址换成 IP 地址的查询，仍按系统设置走。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)}
 }
}
// 已经下载⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠过同一个文件时，在下载前提醒
extension Model{
 var already:Item?{
  guard page=="下载文件信息",editing==nil,let u=url else{return nil}
  let want=incoming?.expected ?? 0,name=filename.lowercased()
  return items.first{x in
   guard x.id != incoming?.id,let f=x.file,fm.fileExists(atPath:f.path) else{return false}
   if x.url==u{return true}
   guard x.total>0,x.name.lowercased()==name || f.lastPathComponent.lowercased()==name || x.url.lastPathComponent.lowercased()==name else{return false}
   return want>0 ? x.total==want:bytes(x.total)==probed
  }
 }
}
struct SeenHint:View{
 @ObservedObject var m:Model
 var body:some View{
  if let x=m.already,let f=x.file{HStack{Image(systemName:"checkmark.circle").accessibilityHidden(true);Text("已经下载过这个文件").help(f.path);Button("打开文件夹"){NSWorkspace.shared.activateFileViewerSelecting([f])};Spacer()}.foregroundStyle(.orange)}
 }
}
// 最近三分⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠钟的速度曲线，只存在内存里
final class Speeds{
 static let shared=Speeds()
 private(set) var list=[UUID:[Int64]]();private var at=Date.distantPast
 func tick(){
  guard Date().timeIntervalSince(at)>=1 else{return};at=Date()
  for (id,_) in model.active{if let x=model.items.first(where:{$0.id==id}){list[id,default:[]].append(x.speed);if list[id]!.count>180{list[id]!.removeFirst()}}}
  for id in list.keys where !model.items.contains(where:{$0.id==id && $0.file==nil}){list[id]=nil}
 }
}
struct CurveLine:Shape{
 let list:[Int64],high:Double,area:Bool;var wide=false
 func path(in r:CGRect)->Path{
  let step=r.width/(wide ? 1:179),from=r.width-Double(list.count-1)*step;var p=Path()
  for (i,v) in list.enumerated(){let q=CGPoint(x:from+Double(i)*step,y:r.height*(1-Double(v)/high));if i==0{p.move(to:q)}else{p.addLine(to:q)}}
  if area{p.addLine(to:CGPoint(x:r.width,y:r.height));p.addLine(to:CGPoint(x:from,y:r.height));p.closeSubpath()}
  return p
 }
}
struct SpeedCurve:View{
 @ObservedObject var m:Model
 let id:UUID
 var body:some View{
  TimelineView(.periodic(from:.now,by:1)){_ in
   let l=Speeds.shared.list[id] ?? []
   if l.count>2,let top=l.max(),top>0,let x=m.items.first(where:{$0.id==id}){
    let cap=x.stream==true ? nil:m.cap(x).map{Int64($0)<<20},high=Double(max(top,cap ?? 0))*1.1
    VStack(alignment:.leading,spacing:3){
     // 用普通图⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠形画：Canvas 会启动显卡渲染，多占约 180 MB 内存
     ZStack{
      CurveLine(list:l,high:high,area:true).fill(Color.blue.opacity(0.15));CurveLine(list:l,high:high,area:false).stroke(Color.blue,lineWidth:1.5)
      if let cap{CurveLine(list:[cap,cap],high:high,area:false,wide:true).stroke(Color.orange,style:StrokeStyle(lineWidth:1,dash:[4,3]))}
     }.frame(height:54).background(Color.paper).border(Color.track).environment(\.layoutDirection,.leftToRight)
     HStack{Text("最近 3 分钟");Spacer();Text("最高");Text(verbatim:tr(bytes(top)+"/秒"))}.font(.caption).foregroundStyle(.secondary)
    }.accessibilityElement(children:.ignore).accessibilityLabel(tr("传输速度")).accessibilityValue(tr(bytes(l.last ?? 0)+"/秒"))
   }
  }
 }
}
// 连不上时⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠逐步检查，说明卡在哪一步、可以怎么办
final class Checkup:ObservableObject{
 static let shared=Checkup()
 struct Step:Identifiable{let id=UUID();var name:String,ok:Bool?,detail=""}
 @Published var steps=[Step]()
 @Published var verdict=""
 @Published var busy=false
 @Published var host=""
 private var turn=0
 func look(_ x:Item){
  guard ["http","https","ftp"].contains(x.url.scheme?.lowercased() ?? ""),let h=x.url.host else{return}
  turn+=1;let mine=turn,route=model.prefs.route(x.url);host=h;steps=[];verdict="";busy=true;model.page="检查连接"
  DispatchQueue.global().async{
   let say={(s:Step) in DispatchQueue.main.async{if self.turn==mine{self.steps.append(s)}}}
   let v=Self.run(x.url,x.referer,route,say)
   DispatchQueue.main.async{if self.turn==mine{self.verdict=v;self.busy=false}}
  }
 }
 func stop(){turn+=1;busy=false}
 private static func curl(_ u:String,_ route:String,_ more:[String]=[])->(code:Int,http:Int,linked:Bool){
  let r=FileTools.run(URL(fileURLWithPath:"/usr/bin/curl"),["-q","-sL","--proto","=http,https,ftp","--connect-timeout","10","-m","20","-r","0-0","--max-filesize","1000000","-o","/dev/null","-w","%{http_code} %{time_connect}"]+(route.isEmpty ? []:["--proxy",route])+more+["--",u],["PATH":"/usr/bin:/bin"],limit:30)
  let p=String(decoding:r.out,as:UTF8.self).split(separator:" ");return (Int(r.code),p.first.flatMap{Int($0)} ?? 0,(p.last.flatMap{Double($0)} ?? 0)>0)
 }
 // 换一个肯⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠定在线的网址再试，分清是这个网站的问题还是本机网络的问题
 private static func others(_ route:String)->Bool?{
  let r=FileTools.run(URL(fileURLWithPath:"/usr/bin/curl"),["-q","-s","--proto","=http","--connect-timeout","8","-m","12"]+(route.isEmpty ? []:["--proxy",route])+["http://captive.apple.com/hotspot-detect.html"],["PATH":"/usr/bin:/bin"],limit:15)
  return r.code != 0 ? nil:String(decoding:r.out.prefix(4000),as:UTF8.self).contains("Success")
 }
 static func run(_ u:URL,_ referer:String?,_ route:String,_ say:(Step)->Void)->String{
  let h=u.host ?? "",out=Gate.path()
  say(Step(name:"网络",ok:out != nil,detail:[out?.name,Gate.tunnel(out)==nil ? nil:"VPN"].compactMap{$0}.joined(separator:" · ")))
  if out==nil{return "这台 Mac 没有连上网络。请检查 Wi-Fi 或网线。"}
  if !route.isEmpty{say(Step(name:"代理",ok:nil,detail:route))}
  func elsewhere(_ site:String)->String{switch others(route){case true?:return site;case false?:return "这个网络要先登录或同意条款。请在浏览器里打开任意网页完成登录。";default:return route.isEmpty ? "其他网站也连不上，是网络、VPN 或防火墙的问题。":"连不上代理服务器。请检查代理地址，或关闭代理。"}}
  if route.isEmpty{
   var hint=addrinfo(),list:UnsafeMutablePointer<addrinfo>?;hint.ai_socktype=SOCK_STREAM
   let ok=getaddrinfo(h,nil,&hint,&list)==0;if ok{freeaddrinfo(list)}
   say(Step(name:"查找网站地址（DNS）",ok:ok,detail:h));if !ok{return elsewhere("找不到这个网站。网址可能写错，或者网站已关闭；也可以换一个 DNS 再试。")}
  }
  let r=curl(u.absoluteString,route,referer.map{["-e",$0]} ?? [])
  if [5,97].contains(r.code){say(Step(name:"连接网站",ok:false,detail:route));return "连不上代理服务器。请检查代理地址，或关闭代理。"}
  if [6,7].contains(r.code) || (r.code==28 && !r.linked){say(Step(name:"连接网站",ok:false));return elsewhere("只有这个网站连不上，它可能暂时关闭，或在你的网络里被屏蔽。请稍后再试，或换一个网络。")}
  say(Step(name:"连接网站",ok:true))
  if u.scheme?.lowercased()=="https"{
   if [51,60].contains(r.code){say(Step(name:"安全连接",ok:false));return "网站的安全证书无效。请先核对 Mac 的日期和时间；公司或学校的网络、杀毒软件也会造成这种情况。"}
   if r.code==35{say(Step(name:"安全连接",ok:false));return elsewhere("只有这个网站连不上，它可能暂时关闭，或在你的网络里被屏蔽。请稍后再试，或换一个网络。")}
   say(Step(name:"安全连接",ok:true))
  }
  if [28,52,55,56].contains(r.code),r.http==0{say(Step(name:"网站的回答",ok:false));return "网站正忙、出了故障，或限制了访问次数。请稍后再试。"}
  if u.scheme?.lowercased()=="ftp"{let ok=r.code==0 || r.code==63;say(Step(name:"网站的回答",ok:ok));return ok ? "连接正常，可以继续下载。":r.code==67 ? "网站要求登录，或不允许访问这个文件。":"网址已失效。请回到原网页重新取得下载地址。"}
  let c=r.http;say(Step(name:"网站的回答",ok:(200..<300).contains(c),detail:c>0 ? "HTTP \(c)":""))
  switch c{
  case 200..<300:return "连接正常，可以继续下载。"
  case 401,403,407:return "网站要求登录，或不允许访问这个文件。"
  case 429,500...:return "网站正忙、出了故障，或限制了访问次数。请稍后再试。"
  default:return "网址已失效。请回到原网页重新取得下载地址。"
  }
 }
}
struct CheckupPage:View{
 @ObservedObject var m:Model
 @ObservedObject var c=Checkup.shared
 var body:some View{
  VStack(alignment:.leading,spacing:10){
   Text(verbatim:c.host).foregroundStyle(.secondary).textSelection(.enabled)
   VStack(alignment:.leading,spacing:8){ForEach(c.steps){s in
    HStack{Image(systemName:s.ok==nil ? "info.circle":s.ok==true ? "checkmark.circle.fill":"xmark.circle.fill").foregroundStyle(s.ok==nil ? Color.secondary:s.ok==true ? .green:.red).accessibilityLabel(tr(s.ok==false ? "有问题":"正常"));Text(tr(s.name));Spacer();Text(verbatim:s.detail).foregroundStyle(.secondary).lineLimit(1).truncationMode(.middle)}
   };if c.busy{ProgressView().controlSize(.small)}}.frame(maxWidth:.infinity,minHeight:120,alignment:.topLeading).padding(10).background(Color.paper).border(Color.track)
   if !c.verdict.isEmpty{Text(tr(c.verdict)).bold().fixedSize(horizontal:false,vertical:true)}
   HStack{Spacer();Button("关闭"){c.stop();m.page=""}.keyboardShortcut(.cancelAction)}
  }
 }
}
