// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import QuickLook
import AppKit
import UniformTypeIdentifiers
import Security

let fm = FileManager.default
let revision="6c7473fb00aff6741f8c"
let root = fm.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent("FluxLocal")
let downloads = fm.urls(for:.downloadsDirectory,in:.userDomainMask)[0]
func size(_ url:URL)->Int64 { (try? fm.attributesOfItem(atPath:url.path)[.size] as? NSNumber)?.int64Value ?? 0 }
// 连接数为⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠负时表示桥接正在合并音视频，-1 对应 0%，-100 对应 99%
func phase(_ n:Int)->String { n<0 ? "正在合并 \(-n-1)%":"下载中 · \(n) 连接" }
func bytes(_ n:Int64)->String { n==0 ? "0 KB":ByteCountFormatter.string(fromByteCount:n,countStyle:.file) }
struct Item: Codable, Identifiable {
 var id = UUID()
 var url:URL
 var name:String
 var count:Int
 var total:Int64 = 0
 var done:Int64 = 0
 var speed:Int64 = 0
 var state = "等待中"
 var speedLimit:Int?
 var projectName:String?
 var queueName:String?
 var queue:String{queueName ?? "主下载队列"}
 var queued:Bool?
 var inQueue:Bool {file==nil && (queued ?? (state=="等待中" || state=="已暂停"))}
 var scheduled:Date?
 var stream:Bool?
 var torrent:Bool?
 var mirrors:[URL]?
 var sum:String?
 var head:Bool?
 var options:VideoOptions?
 var zip:[Int64]?, gallery:Bool?
 var select:[Int]?
 var quality:Int?
 var referer:String?
 var tracks:Tracks?
 var sessionSource:Bool?
 var browser:Bool?
 var expected:Int64?
 var file:URL?
 var folder:URL?
 var note:String?
 var category:String?
 var added:Date?
 var finished:Date?
 var attempted:Date?
 var queueRetries:Int?
 var tags:[String]?, cast:Bool?, feed:UUID?
 var set:String?, mark:Mark?, watch:Bool?, looked:Date?, since:Int?, parts:Cut?, pdf:Bool?
 var row:Row?, pack:String?, sent:Bool?
 // 从哪个网页点的下载；不留记录；手动添加的 BT 连接对象
 var from:String?, hush:Bool?, peers:[String]?
 var kind:String {category ?? classify(name)}
 var status:String {file != nil ? Lost.gone.contains(id) ? Lost.note:(state.hasPrefix("已完成 · ") ? state:"已完成"):state=="等待中" && (scheduled ?? .distantPast)>Date() ? "定于 "+Moment.text(scheduled!):state.hasPrefix("下载中") && total>0 ? String(format:"%.2f%%",100*Double(done)/Double(total)):state}
 // 分段视频完成前只有估算值
 var sizeText:String {total>0 ? (stream==true && file==nil ? "约 ":"")+bytes(total):"未知"}
 var eta:Int64 {speed>0 && total>done ? (total-done)/speed : -1}
 var remaining:String {eta<0 ? "":String(format:"%02lld:%02lld:%02lld",eta/3600,eta/60%60,eta%60)}
 var tempRoot:String?
 // 临时目录：普通任务可放到选项指定的位置；浏览器与会话任务固定在 FluxLocal（桥接程序按此路径工作）
 var dir:URL { (tempRoot.map{URL(fileURLWithPath:$0)} ?? root).appendingPathComponent(id.uuidString) }
}
// 网页播放⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠器已取得的画面和声音地址（B 站）。有时效，过期后需回网页重新点击
struct Tracks:Codable,Hashable{
 var video:[String],audio:[String],hevc:Bool
 init?(_ raw:Any?){
  guard let o=raw as? [String:Any],let v=o["video"] as? [String],let a=o["audio"] as? [String],(1...3).contains(v.count),a.count<=3,(v+a).allSatisfy(Tracks.good) else{return nil}
  video=v;audio=a;hevc=o["hevc"] as? Bool ?? false
 }
 static func good(_ s:String)->Bool{
  guard s.count<=4000,let u=URLComponents(string:s),u.scheme=="https",u.user==nil,u.password==nil,u.port==nil,u.path.hasSuffix(".m4s"),let h=u.host?.lowercased() else{return false}
  return ["bilivideo.com","bilivideo.cn","akamaized.net"].contains{h==$0 || h.hasSuffix("."+$0)}
 }
 // 同一文件换了时效地址仍可续传
 var names:[String]{[video,audio].map{URLComponents(string:$0.first ?? "")?.path.components(separatedBy:"/").last ?? ""}}
}
// 按地址保存用户名，密码存入钥匙串
struct SiteLogin:Codable,Hashable{
 var pattern:String
 var user:String
 var account:String{pattern.lowercased()+"\u{1}"+user}
 private var rule:URLComponents?{
  let raw=pattern.contains("://") ? pattern:"https://"+pattern
  guard !raw.contains("\\"),!raw.contains("%"),!raw.contains("?"),!raw.contains("#"),
        !raw.contains(where:{$0.isWhitespace || $0.isNewline}),
        let c=URLComponents(string:raw),["https","ftp","sftp"].contains(c.scheme?.lowercased() ?? ""),
        c.user==nil,c.password==nil,let h=c.host,!h.isEmpty,
        (1...65535).contains(c.port ?? 443),
        !(h.hasPrefix("*.") ? String(h.dropFirst(2)):h).contains("*"),
        !c.path.split(separator:"/").contains(where:{$0=="." || $0==".."}) else{return nil}
  return c
 }
 var valid:Bool{rule != nil}
 func matches(_ u:URL)->Bool{
  guard let r=rule,let scheme=r.scheme?.lowercased(),scheme==u.scheme?.lowercased(),
        let h=r.host?.lowercased(),let host=u.host?.lowercased(),u.user==nil || (scheme=="sftp" && u.user==user),u.password==nil else{return false}
  let port=scheme=="ftp" ? 21:scheme=="sftp" ? 22:443
  guard (r.port ?? port)==(u.port ?? port),
        h.hasPrefix("*.") ? host.hasSuffix(String(h.dropFirst())) : host==h else{return false}
  let path=u.path
  guard !path.contains("\\"),!path.contains("%"),!path.split(separator:"/").contains(where:{$0=="." || $0==".."}) else{return false}
  return r.path.isEmpty || r.path=="/" || path==r.path || path.hasPrefix(r.path.hasSuffix("/") ? r.path:r.path+"/")
 }
}
// 应用状态（队列、分类、列宽等）存于 FluxLocal/state.plist，与 settings.json 同目录：测试实例用 CFFIXED_USER_HOME 时自动隔离。
// 首次运行⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠从旧的 UserDefaults 迁移一次。
let isolated=ProcessInfo.processInfo.environment["CFFIXED_USER_HOME"] != nil
enum StreamSize{
 // 估算点播 HLS 的总大小：读取清单，用 HEAD 询问分段大小。24 段以内逐段相加，更多时均匀抽样并按时长折算。
 // 直播、加密、字节区间和独立音轨返回 0，由进度行估算。
 static func fetch(_ url:URL,_ referer:String?,head:Bool=false)->(text:String,size:Int64,url:URL)?{
  guard ["http","https"].contains(url.scheme?.lowercased()) else{return nil}
  var q=URLRequest(url:url,timeoutInterval:10);if head{q.httpMethod="HEAD"}
  if let referer{q.setValue(referer,forHTTPHeaderField:"Referer")}
  q.setValue("identity",forHTTPHeaderField:"Accept-Encoding")
  let done=DispatchSemaphore(value:0);var out:(String,Int64,URL)?
  session.dataTask(with:q){d,a,_ in
   if let a=a as? HTTPURLResponse,a.statusCode==200,(d?.count ?? 0)<4_000_000{out=(String(decoding:d ?? Data(),as:UTF8.self),a.expectedContentLength,a.url ?? url)}
   done.signal()
  }.resume()
  done.wait();return out
 }
 private static let session:URLSession={
  let c=URLSessionConfiguration.ephemeral;c.httpShouldSetCookies=false;c.httpCookieAcceptPolicy = .never;c.httpMaximumConnectionsPerHost=4
  return URLSession(configuration:c)
 }()
 static func attribute(_ line:String,_ key:String)->String?{
  guard let r=line.range(of:"[:,]"+key+"=(\"[^\"]*\"|[^,]*)",options:.regularExpression) else{return nil}
  return line[r].split(separator:"=",maxSplits:1).last.map{$0.trimmingCharacters(in:CharacterSet(charactersIn:"\""))}
 }
 static func estimate(_ url:URL,_ referer:String?,_ quality:Int?,_ cancelled:()->Bool)->Int64{
  guard url.pathExtension.lowercased()=="m3u8",var page=fetch(url,referer),page.text.hasPrefix("#EXTM3U") else{return 0}
  if page.text.contains("#EXT-X-STREAM-INF"){
   let lines=page.text.split(whereSeparator:\.isNewline).map(String.init)
   var best:(Int,Int,String,Bool)?
   for (i,l) in lines.enumerated() where l.hasPrefix("#EXT-X-STREAM-INF"){
    guard let next=lines[(i+1)...].first(where:{!$0.hasPrefix("#")}) else{continue}
    let h=attribute(l,"RESOLUTION")?.split(separator:"x").last.flatMap{Int($0)} ?? 0,b=attribute(l,"BANDWIDTH").flatMap{Int($0)} ?? 0
    if let quality,h != quality{continue}
    if best==nil || (h,b)>(best!.0,best!.1){best=(h,b,next,attribute(l,"AUDIO") != nil)}
   }
   guard let best,!best.3,let u=URL(string:best.2,relativeTo:page.url)?.absoluteURL,let sub=fetch(u,referer) else{return 0}
   page=sub
  }
  let text=page.text
  guard text.contains("#EXT-X-ENDLIST"),!text.contains("#EXT-X-BYTERANGE"),!text.contains("METHOD=AES"),!text.contains("METHOD=SAMPLE") else{return 0}
  var parts:[(Double,URL)]=[],length=0.0
  for l in text.split(whereSeparator:\.isNewline){
   if l.hasPrefix("#EXTINF:"){length=Double(l.dropFirst(8).prefix{$0 != ","}) ?? 0}
   else if !l.hasPrefix("#"),let u=URL(string:String(l),relativeTo:page.url)?.absoluteURL{parts.append((length,u));length=0}
  }
  guard !parts.isEmpty else{return 0}
  let n=min(24,parts.count),picked=(0..<n).map{parts[$0*parts.count/n]}
  var sizes=[Int64](repeating:0,count:n);let lock=NSLock()
  for start in stride(from:0,to:n,by:4){
   if cancelled(){return 0}
   DispatchQueue.concurrentPerform(iterations:min(4,n-start)){k in
    let v=fetch(picked[start+k].1,referer,head:true)?.size ?? 0;lock.lock();sizes[start+k]=v;lock.unlock()
   }
  }
  guard sizes.allSatisfy({$0>0}) else{return 0}
  let sum=sizes.reduce(0,+)
  if n==parts.count{return sum}
  let some=picked.map(\.0).reduce(0,+),all=parts.map(\.0).reduce(0,+)
  return some>0 ? Int64((Double(sum)*all/some).whole):0
 }
}
final class EngineProgress{
 // 解析下载引擎的进度行「FLUX 已下载 总大小 估算总大小 当前段 总段数」。
 // 分段流没⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠有总大小，按已完成分段估算；视频和音频分开下载时累计。
 private let lock=NSLock()
 private var rest="",base:Int64=0,done:Int64=0,total:Int64=0,known:Int64=0,smooth=0.0,merging=false
 // 已从清单得到的大小，优先于引擎的估算
 func know(_ n:Int64){lock.lock();known=n;lock.unlock()}
 func feed(_ d:Data){
  lock.lock();defer{lock.unlock()}
  rest+=String(decoding:d,as:UTF8.self)
  while let i=rest.firstIndex(where:{$0=="\n" || $0=="\r\n"}){line(String(rest[..<i]));rest=String(rest[rest.index(after:i)...])}
 }
 private func line(_ s:String){
  if s.hasPrefix("[Merger]") || s.hasPrefix("[VideoRemuxer]") || s.hasPrefix("[Fixup"){merging=true;return}
  let f=s.split(separator:" ")
  if f.count==2,f[0]=="FLUXSIZE",let n=Int64(f[1]),n>0{known=n;return}
  guard f.count==6,f[0]=="FLUX",let got=Double(f[1]).map({Int64($0)}) else{return}
  let index=Int(f[4]) ?? 0,count=Int(f[5]) ?? 0
  // 数值大幅回落说明换到了下一条轨道
  if got<(done-base)/2{base=done;total=0;smooth=0}
  done=max(done,base+got)
  if let n=Double(f[2]),n>0{total=base+Int64(n)}
  else if let n=Double(f[3]),n>0{smooth=smooth==0 ? n:smooth*0.9+n*0.1;if index>=min(3,count){total=base+Int64(smooth)}}
  if total>0{total=max(total,done)}
 }
 var now:(done:Int64,total:Int64,merging:Bool){lock.lock();defer{lock.unlock()};return (done,known>0 ? max(known,done):total,merging)}
}
final class Store{
 private let url=root.appendingPathComponent("state.plist")
 private var data:[String:Any]=[:]
 init(){
  if let d=try? Data(contentsOf:url),let p=(try? PropertyListSerialization.propertyList(from:d,format:nil)) as? [String:Any]{data=p;return}
  if !isolated,let id=Bundle.main.bundleIdentifier,let old=UserDefaults.standard.persistentDomain(forName:id){
   data=old.filter{!$0.key.hasPrefix("NS") && !$0.key.hasPrefix("Apple") && !$0.key.hasPrefix("com.apple")};write()
  }
 }
 private func write(){
  try? FileManager.default.createDirectory(at:root,withIntermediateDirectories:true)
  if let d=try? PropertyListSerialization.data(fromPropertyList:data,format:.binary,options:0){try? d.write(to:url,options:.atomic)}
 }
 func object(forKey k:String)->Any?{data[k]}
 func set(_ v:Any,forKey k:String){data[k]=v;write()}
 func removeObject(forKey k:String){data[k]=nil;write()}
 func dictionary(forKey k:String)->[String:Any]?{data[k] as? [String:Any]}
 func array(forKey k:String)->[Any]?{data[k] as? [Any]}
 func stringArray(forKey k:String)->[String]?{data[k] as? [String]}
 func string(forKey k:String)->String?{data[k] as? String}
}
let store=Store()
enum Keychain{
 static let service=isolated ? "local.flux.sitelogin.test":"local.flux.sitelogin"
 static func base(_ account:String)->[String:Any]{[kSecClass as String:kSecClassGenericPassword,kSecAttrService as String:service,kSecAttrAccount as String:account]}
 static func set(_ account:String,_ password:String)->Bool{
  let q=base(account),values=[kSecValueData as String:Data(password.utf8)]
  let result=SecItemUpdate(q as CFDictionary,values as CFDictionary)
  guard result==errSecItemNotFound else{return result==errSecSuccess}
  return SecItemAdd(q.merging(values){_,v in v} as CFDictionary,nil)==errSecSuccess
 }
 static func get(_ account:String)->String?{
  var q=base(account);q[kSecReturnData as String]=true;q[kSecMatchLimit as String]=kSecMatchLimitOne
  var r:CFTypeRef?
  guard SecItemCopyMatching(q as CFDictionary,&r)==errSecSuccess,let d=r as? Data else{return nil}
  return String(data:d,encoding:.utf8)
 }
 static func remove(_ account:String){SecItemDelete(base(account) as CFDictionary)}
}
struct Preferences:Codable{
 var browserSites:String?
 var prefetchBrowser:Bool?
 var limiterOn:Bool?, limiterRate:Int?, ignoreMtime:Bool?
 var scanPath:String?, scanArgs:String?, progressView:String?, doneSound:String?, failSound:String?
 var unpack:Bool?
 var btUpload:Int?
 var textScale:Double?
 var engineAuto:Bool?, saver:Bool?, vpnOnly:Bool?, nearby:Bool?
 var nets:Bool?, perSite:Int?, beside:[String]?, spotlight:Bool?, hook:String?, cast:Bool?, castFeeds:Bool?
 var yield:Bool?, quiet:Bool?, testZip:Bool?, after:[String:String]?, pac:String?, click:Bool?
 var habits:[Habit]?, battery:Int?, menuOnly:Bool?, depot:Depot?
 var shelf:Bool?, honest:Bool?
 var menuProgress:Bool?, whereFrom:Bool?, finderTags:Bool?, watch:String?
 var appearance:String?
 var keepAwake:Bool?, notify:Bool?, cli:Bool?, phone:Bool?
 var rules:[SiteRule]?, plan:SpeedPlan?
 var btSeed:Double?, btTrackers:Bool?, btBlock:Bool?
 var autoResume:Bool?, aria:Bool?, naming:NameRule?, shortcut:String?, updates:Bool?, cap:Int?, saveAs:String?
 var quotaOn:Bool?, quotaMB:Int?, quotaHours:Int?
 var siteLogins:[SiteLogin]?, ftpActive:Bool?, tempDirectory:String?, userAgent:String?, askQueue:Bool?
 var adaptive=true, sound=false, completed=true, clip=false, compact=false, autoClassify=true
 var retries=2, timeout=15, fragments=4
 var proxy="", exceptions="", skipped="", directory=downloads.path
 var extensions="zip 7z rar tar gz xz iso pdf mp3 mp4 mov webm mkv wav flac m4a m4v avi bin csv jpg jpeg png"
 var proxyOK:Bool{
  if proxy.isEmpty{return true}
  guard let u=URL(string:proxy),["http","https","socks5h"].contains(u.scheme),u.host != nil,u.user==nil,u.password==nil else{return false}
  return true
 }
 static var current:Self{(try? JSONDecoder().decode(Self.self,from:Data(contentsOf:root.appendingPathComponent("settings.json")))) ?? Self()}
}
let python=(Bundle.main.resourceURL ?? Bundle.main.bundleURL).appendingPathComponent("python/bin/python3")
func helper(_ name:String)->String{
 (Bundle.main.resourceURL ?? Bundle.main.bundleURL).appendingPathComponent(name+".py").path
}
struct MapState:Decodable{
 let ranges:[[Int64]]
 let active:[Int]
 let speeds:[String:Int64]
 let retries:Int?, average:Int64?
 let splits:Int
 let live:Int64?
 let src:String?, sources:[Origin]?
 // ranges 是已落盘的进度，live 是界面用的实时进度
 var durable:Int64{ranges.reduce(0){$0+($1[1]-$1[0])}}
 var done:Int64{live ?? durable}
 static func read(_ d:URL)->Self?{
  guard let s=try? JSONDecoder().decode(Self.self,from:Data(contentsOf:d.appendingPathComponent("ranges.json"))),s.ranges.allSatisfy({$0.count==3}) else{return nil}
  return s
 }
}
extension Worker{
 func adaptive(_ x:Item,_ total:Int64,_ tag:String?,_ validator:String,_ follow:Bool,_ report:@escaping(Int64,Int64,Int)->Void)throws->URL?{
  let d=x.dir
  let p=Process(),pipe=Pipe()
  p.currentDirectoryURL=d;p.executableURL=python;p.arguments=["-I","-B",helper("transfer")];p.environment=Gate.env
  p.standardInput=pipe;p.standardError=FileHandle.nullDevice
  let via=Dictionary(([x.url]+(x.mirrors ?? [])).map{($0.absoluteString,prefs.route($0))},uniquingKeysWith:{a,_ in a}).filter{!$0.value.isEmpty}
  let cfg:[String:Any]=["ua":x.browser != true ? (prefs.userAgent ?? ""):"","url":x.url.absoluteString,"size":total,"count":connections,"tag":tag ?? "","fresh":tag==nil,"proxies":via,"memory":root.appendingPathComponent("hosts.json").path,"validator":validator,"timeout":prefs.timeout,"retries":prefs.retries,"rate":x.speedLimit ?? 0,"referer":x.referer ?? "","follow":follow,"mirrors":(x.mirrors ?? []).map(\.absoluteString),"nets":via.isEmpty ? Nets.extra(prefs):[]]
  let input=try JSONSerialization.data(withJSONObject:cfg)
  lock.lock()
  if stopped{lock.unlock();throw CancellationError()}
  do{try p.run()}catch{lock.unlock();return nil}
  processes.append(p);lock.unlock()
  try pipe.fileHandleForWriting.write(contentsOf:input);try pipe.fileHandleForWriting.close()
  while p.isRunning {
   if let s=MapState.read(d){report(s.done,total,s.active.count)}
   Thread.sleep(forTimeInterval:0.25)
  }
  try check()
  let file=d.appendingPathComponent("payload")
  switch p.terminationStatus {
  case 10:return nil
  case 11:throw Failure(x.browser==true ? "需要登录，请在 Chrome 中继续":"无权访问，请检查登录状态")
  case 12:throw Failure("文件版本、区间或等待时间异常，请稍后重试")
  case 13:throw Failure("磁盘空间不足，请清理后继续，已保留分段")
  case 14:throw Failure("这个地址的文件与已下载的部分不一致，原来的进度已保留")
  case 0:break
  default:throw Failure("传输中断，已保留分段，请重试")
  }
  guard size(file)==total,MapState.read(d)?.durable==total else{throw Failure("分段不完整")}
  if let expected=x.expected,expected>0,total != expected{throw Failure("浏览器文件大小不匹配")}
  report(total,total,0)
  return try finish(x,file,d)
 }
}
struct Project:Codable{
 var start="",types="zip pdf jpg png webp mp3 mp4",exclude="",folder=downloads.path
 var depth=1,pages=20
 var tree=true
 var offline:Bool?, again:String?
}
struct CrawlResult:Decodable{var index:String?,kept:Int?,resources:Int?,skipped:Int?,links:[String]?,pages:Int?,errors:Int?,error:String?}
extension Model{
 func exportProject(){
  let picker=NSSavePanel();picker.nameFieldStringValue=tr("Download Manager 项目.json")
  if picker.runModal() == .OK,let u=picker.url{
   do{try JSONEncoder().encode(project).write(to:u,options:.atomic)}catch{NSApp.presentError(error)}
  }
 }
 func openSpider(){
  project=(try? JSONDecoder().decode(Project.self,from:Data(contentsOf:root.appendingPathComponent("project.json")))) ?? Project()
  offlinePage=nil;scanStep=0;scanText="";results=[];checked=[];page="站点抓取器"
 }
 func scan(){
  project.again=project.offline==true && refresh ? earlier?.path:nil;let old=project.again
  guard scanProcess==nil,let input=try? JSONEncoder().encode(project) else{return}
  try? input.write(to:root.appendingPathComponent("project.json"),options:.atomic)
  let p=Process(),pipe=Pipe(),output=Pipe()
  p.executableURL=python;p.arguments=["-I","-B",helper("grabber")];p.environment=Gate.env;p.standardInput=pipe;p.standardOutput=output;p.standardError=FileHandle.nullDevice
  offlinePage=nil;scanText=project.offline==true ? "正在保存静态页面和资源…":"正在分析页面…";scanStep=3;results=[];checked=[]
  do{try p.run();scanProcess=p;try pipe.fileHandleForWriting.write(contentsOf:input);try pipe.fileHandleForWriting.close()}catch{scanText=error.localizedDescription;scanProcess=nil;return}
  DispatchQueue.global().async{
   let data=output.fileHandleForReading.readDataToEndOfFile();p.waitUntilExit()
   let result=try? JSONDecoder().decode(CrawlResult.self,from:data)
   DispatchQueue.main.async{[self] in
    guard scanProcess===p else{return}
    scanProcess=nil;results=result?.links ?? [];checked=Set(results)
    scanText=result?.error ?? (result==nil ? "未能读取页面":"已检查 \(result?.pages ?? 0) 页，找到 \(results.count) 个文件，跳过 \(result?.errors ?? 0) 个异常页面")
    if let path=result?.index,let host=URL(string:project.start)?.host,let source=URL(string:project.start){
     let index=URL(fileURLWithPath:path)
     offlinePage=index
     scanText+="。已保存 \(result?.resources ?? 0) 份离线资源，未保存 \(result?.skipped ?? 0) 份。"
     if old != nil{scanText+="\n没有变化的 \(result?.kept ?? 0) 份没有重新下载。"}
     if let i=items.firstIndex(where:{$0.file==index}){items[i].finished=Date();items[i].done=size(index);items[i].total=items[i].done;save();return}
     var x=Item(url:source,name:host+" · "+tr("离线首页"),count:1)
     x.projectName=host;x.category="文档";x.state="已完成";x.file=index;x.done=size(index);x.total=x.done;x.finished=Date();x.added=Date();x.note=tr("离线网站")
     items.insert(x,at:0);save()
    }
   }
  }
 }
 func importLinks(_ later:Bool){
  var list=[Item]()
  for str in results where checked.contains(str){
   guard let u=URL(string:str),let host=u.host else{continue}
   let name=u.lastPathComponent
   guard !name.isEmpty,!name.hasPrefix("."),!name.contains("/"),!name.contains(":"),name.utf8.count<241 else{continue}
   var dir=URL(fileURLWithPath:project.folder)
   if project.tree{
    for c in [host]+Array(u.pathComponents.dropFirst().dropLast()) where !c.isEmpty && !c.hasPrefix(".") && !c.contains("/") && !c.contains(":"){
     dir.appendPathComponent(c,isDirectory:true)
    }
   }
   let media=["m3u8","mpd"].contains(u.pathExtension.lowercased())
   var x=Item(url:u,name:media ? (name as NSString).deletingPathExtension+".mp4":name,count:connections,speedLimit:rate,stream:media)
   x.projectName=host;x.folder=dir;x.category=group(x.name);x.added=Date();x.note=host
   x.queued=true;if later{x.state="已暂停"}
   list.append(x)
  }
  items.insert(contentsOf:list.reversed(),at:0);save();page="";pump()
 }
 func stopScan(){if let p=scanProcess,p.isRunning{p.terminate()};scanProcess=nil}
}
struct Spider:View{
 @ObservedObject var m:Model
 var body:some View{
  VStack(alignment:.leading,spacing:15){
   HStack{Image(systemName:"network").font(.largeTitle).foregroundStyle(.blue);Text(["1. 设置起始页","2. 选择保存位置","3. 设置页面和文件过滤器","4. 选择要下载的文件"][m.scanStep]).font(.headline)}
   switch m.scanStep {
   case 0:
    TextField("https://",text:$m.project.start)
    HStack{
     Button("打开项目…"){
      let picker=NSOpenPanel()
      if picker.runModal() == .OK,let u=picker.url{
       do{
        var project=try JSONDecoder().decode(Project.self,from:Data(contentsOf:u))
        project.pages=max(1,min(200,project.pages));project.depth=max(0,min(5,project.depth))
        project.folder=m.project.folder
        m.project=project
       }catch{NSApp.presentError(error)}
      }
     }
     Button("保存项目…"){m.exportProject()}
    }
    Text("只逛起始页所在的网站，遵守 robots.txt。网页里链接到别处的文件也会列出。项目设置会保存在本机。").foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   case 1:
    HStack{Text(m.project.folder).lineLimit(2);Spacer();Button("浏览…"){if let u=chooseDir(URL(fileURLWithPath:m.project.folder)){m.project.folder=u.path}}}
    Toggle("保留站点目录结构",isOn:$m.project.tree)
    Toggle("抓取时另存离线网站",isOn:Binding(get:{m.project.offline==true},set:{m.project.offline=$0}))
    if m.project.offline==true,m.earlier != nil{Toggle("更新上次保存的网站，只下载有变化的内容",isOn:$m.refresh)}
    if m.project.offline==true,m.earlier==nil || !m.refresh{Text("开始抓取会直接在所选目录创建独立文件夹，保存页面、图片和样式，重写站内链接。其他文件仍需从结果中选择。").foregroundStyle(.secondary)}
   case 2:
    Stepper("跟随链接深度    \(m.project.depth)",value:$m.project.depth,in:0...5)
    Stepper("最多访问    \(m.project.pages) 页",value:$m.project.pages,in:1...200)
    TextField("扩展名，用空格分隔",text:$m.project.types)
    TextField("排除含有以下文字的地址",text:$m.project.exclude)
    Button("保存项目…"){m.exportProject()}
   default:
    Text(m.scanText.replacingOccurrences(of:"。已保存",with:"\n。已保存").components(separatedBy:"\n").map{($0.hasPrefix("没有变化") ? "\n":"")+tr($0)}.joined()).lineLimit(4)
    if let f=m.offlinePage{HStack{Button("打开离线首页"){NSWorkspace.shared.open(f)};Button("打开文件夹"){NSWorkspace.shared.activateFileViewerSelecting([f])};Spacer();Button("完成"){m.page=""}}}
    if m.scanProcess != nil{ProgressView().progressViewStyle(.linear)}
    HStack{Button("全选"){m.checked=Set(m.results)};Button("清空"){m.checked=[]};Spacer();Text("已选 \(m.checked.count) 项")}
    ScrollView{LazyVStack(alignment:.leading){
     ForEach(m.results,id:\.self){s in Toggle(isOn:Binding(get:{m.checked.contains(s)},set:{v in if v{m.checked.insert(s)}else{m.checked.remove(s)}})){Text(s).lineLimit(1).truncationMode(.middle).help(s)}}
    }.frame(maxWidth:.infinity,alignment:.leading).padding(6)}.frame(height:205).background(Color.paper).border(.gray.opacity(0.35))
   }
   Divider()
   HStack{
    Button("上一步"){m.scanStep-=1}.disabled(m.scanStep==0 || m.scanProcess != nil)
    Spacer()
    if m.scanStep<3{
     Button(m.scanStep==2 ? "开始抓取":"下一步"){if m.scanStep==2{m.scan()}else{m.scanStep+=1}}.disabled(!valid).keyboardShortcut(.defaultAction)
    }else{
     Button("稍后下载"){m.importLinks(true)}.disabled(m.checked.isEmpty)
     Button("开始下载"){m.importLinks(false)}.disabled(m.checked.isEmpty)
    }
    Button("取消"){m.stopScan();m.page=""}.keyboardShortcut(.cancelAction)
   }
  }
 }
 var valid:Bool{guard let u=URL(string:m.project.start),u.host != nil,u.user==nil,["http","https"].contains(u.scheme) else{return false};return m.scanStep != 2 || !m.project.types.isEmpty}
}
struct Advanced:View{
 @ObservedObject var m:Model
 var body:some View{
  HStack(spacing:0){
   ForEach(["常规","浏览器","连接","保存至","下载","完成后","代理","站点登录"],id:\.self){label in
    Button{m.tab=label}label:{
     Text(tr(label)).lineLimit(tr(label).contains(where:{$0==" " || $0=="-"}) ? 2:1).multilineTextAlignment(.center).minimumScaleFactor(0.8).padding(.vertical,7).padding(.horizontal,2).frame(maxWidth:.infinity,maxHeight:.infinity).background(m.tab==label ? Color.paper:Color.strip).overlay(alignment:.top){if m.tab==label{Color.blue.frame(height:2)}}
    }.buttonStyle(.plain)
   }
  }.fixedSize(horizontal:false,vertical:true).border(Color.gray.opacity(0.4))
  Group{
   if m.tab=="常规"{
   ScrollView{GeneralOptions(m:m).padding().frame(maxWidth:.infinity,alignment:.leading)}
   }else if m.tab=="浏览器"{
   ScrollView{BrowserOptions(m:m).padding().frame(maxWidth:.infinity,alignment:.leading)}
   }else if m.tab=="连接"{
   ScrollView{VStack(alignment:.leading,spacing:10){
    Picker("最大连接数",selection:$m.connections){ForEach([1,2,4,8,16,32],id:\.self){Text(String($0))}}
    Toggle("自动拆分剩余区间并复用 HTTP 连接",isOn:$m.prefs.adaptive)
    Toggle("网络中断或睡眠后自动继续下载",isOn:Binding(get:{m.prefs.autoResume != false},set:{m.prefs.autoResume=$0}))
    Stepper("连接超时    \(m.prefs.timeout) 秒",value:$m.prefs.timeout,in:5...120,step:5)
    Stepper("重试次数    \(m.prefs.retries)",value:$m.prefs.retries,in:0...10)
    TextField("仅使用单连接的域名，空格分隔",text:$m.prefs.exceptions)
    Related(m:m,pages:[("网站规则…","网站规则"),("分时段限速…","分时段限速")])
    HStack{
     Toggle("下载限额",isOn:Binding(get:{m.prefs.quotaOn ?? false},set:{m.prefs.quotaOn=$0}))
     Text("每");TextField("",value:Binding(get:{m.prefs.quotaHours ?? 1},set:{m.prefs.quotaHours=max(1,$0)}),format:.number).frame(width:40).accessibilityLabel(tr("下载限额"))
     Text("小时最多");TextField("",value:Binding(get:{m.prefs.quotaMB ?? 1000},set:{m.prefs.quotaMB=max(1,$0)}),format:.number).frame(width:70).accessibilityLabel(tr("下载限额"));Text("MB")
    }
    UploadLimit(m:m);Divider();NetOptions(m:m);Divider();GateOptions(m:m)
   }.padding().frame(maxWidth:.infinity,alignment:.leading)}
   }else if m.tab=="保存至"{
   VStack(alignment:.leading,spacing:16){
    Text("默认下载目录")
    HStack{Text(m.prefs.directory).lineLimit(2);Spacer();Button("浏览…"){if let d=chooseDir(URL(fileURLWithPath:m.prefs.directory)){m.prefs.directory=d.path}}}
    Toggle("优先使用各分类记住的目录",isOn:$m.prefs.autoClassify)
    Button("恢复系统下载目录"){m.prefs.directory=downloads.path}
    Text("临时文件目录（仅对之后新建的普通任务生效）")
    HStack{Text(m.prefs.tempDirectory ?? root.path).lineLimit(1).truncationMode(.middle);Spacer()
     Button("浏览…"){if let d=chooseDir(URL(fileURLWithPath:m.prefs.tempDirectory ?? root.path)){m.prefs.tempDirectory=d.path}}
     Button("恢复默认"){m.prefs.tempDirectory=nil}}
    Divider();FolderOptions(m:m)
   }.padding()
   }else if m.tab=="下载"{
   VStack(alignment:.leading,spacing:12){
    Stepper("同时下载    \(m.limit) 个文件",value:$m.limit,in:1...8)
    Picker("普通任务限速",selection:$m.rate){Text("不限速").tag(0);ForEach([1,2,5,10,20,50],id:\.self){Text("\($0) MiB/s")}}
    Stepper("同时下载视频分片数    \(m.prefs.fragments)",value:$m.prefs.fragments,in:1...12)
    Picker("开始下载时的进度窗口",selection:Binding(get:{m.prefs.progressView ?? "显示"},set:{m.prefs.progressView=$0})){ForEach(["显示","最小化","不显示"],id:\.self){Text(tr($0))}}
    TextField("手动添加的下载使用的 User-Agent（留空为默认）",text:Binding(get:{m.prefs.userAgent ?? ""},set:{m.prefs.userAgent=$0.isEmpty ? nil:$0}))
    Toggle("续传时忽略文件修改时间变化",isOn:Binding(get:{m.prefs.ignoreMtime ?? false},set:{m.prefs.ignoreMtime=$0}))
    Text("仅在服务器没有 ETag 时生效。文件内容变化但长度不变时可能拼接出错误文件，默认关闭。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   }.padding()
   }else if m.tab=="完成后"{
   ScrollView{VStack(alignment:.leading,spacing:10){DoneOptions(m:m);Divider();LibraryOptions(m:m)}.padding().frame(maxWidth:.infinity,alignment:.leading)}
   }else if m.tab=="站点登录"{
   VStack(alignment:.leading,spacing:8){
    Text("以下站点通过浏览器登录会话接入 Download Manager").bold()
    TextField("域名，用空格分隔",text:Binding(get:{m.prefs.browserSites ?? ""},set:{m.prefs.browserSites=$0}))
    Text(trBrowser("例如 example.org 包括其子域名。请先在 Chrome 登录。Download Manager 只接收文件内容，不保存浏览器的登录凭据。")).font(.caption)
    Divider()
    Text("账号登录（默认 HTTPS，仅匹配指定主机和端口。子域用 *.example.org，明文 FTP 需写 ftp://）").bold()
    ScrollView{VStack(alignment:.leading,spacing:4){ForEach(m.prefs.siteLogins ?? [],id:\.self){l in HStack{Text(l.pattern).frame(width:220,alignment:.leading);Text(l.user);Spacer();Button("删除"){m.removeSiteLogin(l)}}}}}.frame(height:60)
    HStack{TextField("地址，如 example.org/files",text:$m.newLoginSite);TextField("用户名",text:$m.newLoginUser).frame(width:110);SecureField("密码",text:$m.newLoginPassword).frame(width:110);Button("添加"){m.addSiteLogin()}}
   }.padding()
   }else if m.tab=="代理"{
   VStack(alignment:.leading,spacing:12){
    Text("普通文件代理")
    TextField("http://host:port 或 socks5h://host:port",text:$m.prefs.proxy)
    Text(m.prefs.proxyOK ? "留空使用默认网络。代理不用于视频合并和抓取器。":"地址无效，请勿在代理地址中填写密码。").foregroundStyle(.secondary)
    Toggle("FTP 使用被动模式（PASV）",isOn:Binding(get:{m.prefs.ftpActive != true},set:{m.prefs.ftpActive = !$0}))
    PacField(m:m)
    HStack{Button("使用系统代理设置"){m.useSystemProxy()};Text(tr(m.proxyNote)).font(.caption).foregroundStyle(.secondary)}
   }.padding()
   }
  }.frame(maxWidth:.infinity).frame(height:(translated ? 425:440)*zoom,alignment:.top).background(Color.paper).border(Color.gray.opacity(0.25))
  HStack{Button("恢复默认设置"){m.resetPrefs()}
   Spacer();Button("确定"){
    do{try JSONEncoder().encode(m.prefs).write(to:root.appendingPathComponent("settings.json"),options:.atomic);store.set(m.showTree,forKey:"showTree");m.page=""}catch{NSApp.presentError(error)}
   }.disabled(!m.prefs.proxyOK).keyboardShortcut(.defaultAction)}
 }
}

struct LoginRequired:LocalizedError {var errorDescription:String?{"需要登录，请在 Chrome 中继续"}}
struct Failure:LocalizedError {var errorDescription:String?; init(_ s:String){errorDescription=s}}
class Worker: @unchecked Sendable {
 var staging=false
 var wrapping=false
 var sshLogin:(String,String)?
 var basic:Data?
 var ftpLogin:Data?
 let prefs=Preferences.current
 let lock = NSLock()
 var connections=1
 var stopped=false
 var processes=[Process]()
 var failure:Error?
 func stop(_ error:Error? = nil){
  lock.lock(); defer{lock.unlock()}
  if !stopped { failure=error }
  stopped=true
  for p in processes where p.isRunning {p.terminate();kill(p.processIdentifier,SIGCONT)}
 }
 func check() throws {lock.lock();defer{lock.unlock()};if stopped {throw failure ?? CancellationError()}}
 func curl(_ item:Item,_ args:[String],_ log:URL) throws {
  let p=Process()
  p.executableURL=URL(fileURLWithPath:"/usr/bin/curl")
  let ftp=item.url.scheme?.lowercased()=="ftp"
  p.arguments=["-q","-fsSL","--proto",ftp ? "=ftp":"=https,http","--connect-timeout",String(prefs.timeout),"-Y","1","-y","45"]+Gate.curl(prefs.route(item.url))+args+["--",item.url.absoluteString]
  if ftp && prefs.ftpActive==true{p.arguments?.insert(contentsOf:["--ftp-port","-"],at:1)}
  if item.browser != true,let ua=prefs.userAgent,!ua.isEmpty{p.arguments?.insert(contentsOf:["-A",ua],at:1)}else if Model.archive(item.url){p.arguments?.insert(contentsOf:["-A","DownloadManager/"+version],at:1)}
  if let r=item.referer{p.arguments?.insert(contentsOf:["-e",r],at:1)}
  let route=prefs.route(item.url);if !route.isEmpty{p.arguments?.insert(contentsOf:["--proxy",route],at:1)}
  if let maxRate=item.speedLimit,maxRate>0,!args.contains("0-0"){
   p.arguments?.insert(contentsOf:["--limit-rate",String(maxRate*1048576/max(1,connections))],at:1)
  }
  let input=Pipe()
  if ftp,ftpLogin != nil{p.arguments?.insert(contentsOf:["-K","-"],at:1);p.standardInput=input}
  else if basic != nil{
   guard item.url.scheme?.lowercased()=="https" else{throw Failure("授权下载需要 HTTPS")}
   p.arguments?.insert(contentsOf:["--header","@-","--proto-redir","=https"],at:1)
   p.standardInput=input
  }
  fm.createFile(atPath:log.path,contents:nil)
  let h=try FileHandle(forWritingTo:log); defer{try? h.close()}
  p.standardError=h
  lock.lock()
  if stopped { lock.unlock();throw CancellationError() }
  do {try p.run()} catch {lock.unlock();throw error}
  processes.append(p); lock.unlock()
  if ftp,let ftpLogin{
   try input.fileHandleForWriting.write(contentsOf:ftpLogin);try input.fileHandleForWriting.close()
  }else if let basic{
   try input.fileHandleForWriting.write(contentsOf:basic);try input.fileHandleForWriting.close()
  }
  p.waitUntilExit()
  try check()
  if p.terminationStatus != 0 {throw Failure((try? String(contentsOf:log,encoding:.utf8)) ?? "网络错误")}
 }
 // 桥接进程⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠运行期间在 .lock 上持有排他锁；能拿到共享锁说明它已退出（例如 Chrome 结束了本机连接）
 func bridgeAlive(_ lock:URL)->Bool{
  let fd=Darwin.open(lock.path,O_RDONLY)
  if fd<0{return false}
  defer{Darwin.close(fd)}
  if flock(fd,LOCK_SH|LOCK_NB)==0{flock(fd,LOCK_UN);return false}
  return true
 }
 func sessionFile(_ item:Item,_ report:(Int64,Int64,Int)->Void)throws->URL{
  func signal(_ ext:String)->URL{root.appendingPathComponent("Inbox").appendingPathComponent(item.id.uuidString+"."+ext)}
  let saved=fm.fileExists(atPath:item.dir.appendingPathComponent("session.json").path)
  try? fm.removeItem(at:signal("hold"))
  let tmp=item.dir.appendingPathComponent("session.data")
  if !fm.fileExists(atPath:tmp.path){
   guard fm.fileExists(atPath:signal("watch").path),bridgeAlive(signal("lock")) else{throw Failure(saved ? "会话中断，已保存断点":"请在原网页重新发起此下载")}
   try Data().write(to:signal("need"))
   while !fm.fileExists(atPath:signal("ready").path){
    try check()
    if fm.fileExists(atPath:item.dir.appendingPathComponent("session.auth").path){throw Failure("登录已失效，请在 Chrome 重新登录后从 Download Manager 扩展继续")}
    guard !fm.fileExists(atPath:signal("error").path),fm.fileExists(atPath:signal("watch").path),bridgeAlive(signal("lock")) else{throw Failure(fm.fileExists(atPath:item.dir.appendingPathComponent("session.json").path) ? "会话中断，已保存断点":item.url.fragment?.hasPrefix("flux-file-")==true ? "网页已关闭或刷新，请回到网页重新下载":"无法读取会话文件，请登录后重新点击下载")}
    if let m=try? String(contentsOf:signal("merge"),encoding:.utf8){
     let v=m.split(separator:" ").compactMap{Int64($0)}
     if v.count==2{report(v[1],0,-1-Int(min(99,max(0,v[0]))));Thread.sleep(forTimeInterval:0.3);continue}
    }
    let total=(try? String(contentsOf:signal("total"),encoding:.utf8)).flatMap{Int64($0)}
    let received=max(size(signal("partial")),size(item.dir.appendingPathComponent("session.part")))
    let state=item.dir.appendingPathComponent("resume")
    if total != nil && !fm.fileExists(atPath:state.path){try? "是（验证文件版本）".write(to:state,atomically:true,encoding:.utf8)}
    let metrics=item.dir.appendingPathComponent("metrics.json")
    var peak=1
    if let data=try? Data(contentsOf:metrics),let info=try? JSONSerialization.jsonObject(with:data) as? [String:Any],let n=info["peak"] as? Int{peak=min(4,max(1,n))}
    report(received,total ?? max(0,item.expected ?? 0),min(peak,max(1,Int(((total ?? 0)-received+1048575)/1048576))))
    Thread.sleep(forTimeInterval:0.15)
   }
   try check()
   try fm.moveItem(at:signal("ready"),to:tmp)
  }
  if let n=item.expected,n>0,n != size(tmp){throw Failure("会话文件长度不一致")}
  report(size(tmp),size(tmp),0)
  return try finish(item,tmp,item.dir)
 }
 func fetch(_ item:Item, report:@escaping(Int64,Int64,Int)->Void) throws ->URL {
  if item.torrent==true{return try torrent(item,report)}
  if item.zip != nil{return try zipped(item,report)}
  if item.gallery==true{return try gallery(item,report)}
  if let a=prefs.auto,PacStore.shared.script(a)==nil{throw Failure("无法读取自动代理配置，请检查网址")}
  if let c=item.parts{return try numbered(item,c,report)}
  if item.url.scheme?.lowercased()=="sftp"{return try sftp(item,report)}
  let d=item.dir
  try fm.createDirectory(at:d,withIntermediateDirectories:true)
  if item.sessionSource==true || fm.fileExists(atPath:d.appendingPathComponent("session.json").path) || fm.fileExists(atPath:root.appendingPathComponent("Inbox/"+item.id.uuidString+".need").path) || fm.fileExists(atPath:d.appendingPathComponent("session.data").path){return try sessionFile(item,report)}
  func path(_ s:String)->URL {d.appendingPathComponent(s)}
  func headers(_ key:String)->[String:String] {
   var result=[String:String]()
   for line in ((try? String(contentsOf:path(key),encoding:.isoLatin1)) ?? "").components(separatedBy:"\r\n"){
    if line.hasPrefix("HTTP/"){result=[":status":String(line.split(separator:" ").dropFirst().first ?? "")];continue}
    let a=line.split(separator:":",maxSplits:1)
    if a.count>1 {result[a[0].lowercased()]=a[1].trimmingCharacters(in:.whitespaces)}
   }
   return result
  }
  if item.stream==true {
   if item.options?.wait==true,item.options?.start != true || Self.direct(item.url){
    let plain=Self.direct(item.url),u=plain ? Self.live(item.url,item.referer,item.quality):FileTools.liveSource(item.url,item.options?.cap,engineTools,{(try? self.check()) != nil},notes:d)
    try check()
    if u==nil{let s=FileTools.liveState(item.url,item.referer,engineTools);try check();if s != .over,s != .off || !Self.settled(d){throw Failure("传输中断，已保留分段，请重试")}}
    // 直播已经结束而手里有录好的部分，就用录好的
    if u != nil || !recorded(d).isEmpty{if Gate.strict{throw Failure(tunnelLimit)};var y=item;if !plain{y.referer=item.url.absoluteString};return try record(y,u,report)}
   }
   if item.tracks==nil,let u=Self.live(item.url,item.referer,item.quality){if Gate.strict{throw Failure(tunnelLimit)};return try record(item,u,report)}
   if let f=try rescue(item,report){return f}
   let tmp=path("assembled")
   let p=Process()
   let bin=Bundle.main.executableURL!.deletingLastPathComponent()
   let modules=EngineStore.modules
   p.executableURL=python
   p.environment=["PYTHONPATH":modules.path,"PYTHONDONTWRITEBYTECODE":"1","PATH":"/usr/bin:/bin","HOME":d.path,"PYTHONNOUSERSITE":"1","FLUX_LIVE":"1"].merging(Gate.extra){a,_ in a}
   p.currentDirectoryURL=d
   let selection=item.quality.map{["-f","bv[height=\($0)]+ba/b[height=\($0)]/bv[height=\($0)]"]} ?? []
   var source=["--",item.url.absoluteString]
   if let t=item.tracks{
    // 地址带时效签名，只写进任务目录里仅本人可读的文件，不放进命令行
    let job=path("tracks.json")
    let body=try JSONSerialization.data(withJSONObject:["video":t.video,"audio":t.audio,"hevc":t.hevc,"referer":item.referer ?? "https://www.bilibili.com/"])
    fm.createFile(atPath:job.path,contents:body,attributes:[.posixPermissions:0o600])
    source=["--flux-tracks",job.path]
   }
   defer{for x in ["tracks.json","tracks.json.info"]{try? fm.removeItem(at:path(x))}}
   p.arguments=["-P",bin.appendingPathComponent("../Resources/engine.py").standardizedFileURL.path,"--ignore-config","--no-plugin-dirs","--no-cache-dir","--no-playlist","--print-to-file","%(title)s","title.txt","--progress","--newline","--progress-delta","0.3","--progress-template","download:FLUX %(progress.downloaded_bytes)s %(progress.total_bytes)s %(progress.total_bytes_estimate)s %(progress.fragment_index)s %(progress.fragment_count)s","--no-warnings","--abort-on-unavailable-fragments","--concurrent-fragments",String(Holds.slow ? 1:prefs.fragments),"--ffmpeg-location",bin.appendingPathComponent("ffmpeg").path,"--merge-output-format","mp4","--remux-video","mp4","-o","media.%(ext)s"]+(item.tracks==nil ? selection+(item.options?.args(item.quality) ?? []):[])+(item.referer.map{["--add-headers","Referer:"+$0]} ?? [])+(Holds.slow ? ["--limit-rate","1M"]:[])+["--retry-sleep","fragment:exp=1:8"]+source
   let onAir=item.options?.start==true && FileTools.liveState(item.url,item.referer,engineTools) == .on
   let meter=EngineProgress(),pipe=Pipe()
   pipe.fileHandleForReading.readabilityHandler={h in let b=h.availableData;if b.isEmpty{h.readabilityHandler=nil}else{meter.feed(b)}}
   defer{pipe.fileHandleForReading.readabilityHandler=nil}
   p.standardOutput=pipe
   let logFile=path("engine.log")
   fm.createFile(atPath:logFile.path,contents:nil,attributes:[.posixPermissions:0o600])
   let logHandle=try FileHandle(forWritingTo:logFile)
   defer{try? logHandle.close();try? fm.removeItem(at:logFile)}
   p.standardError=logHandle
   lock.lock()
   if stopped {lock.unlock();throw CancellationError()}
   do{try p.run()}catch{lock.unlock();throw error}
   processes.append(p);lock.unlock();Self.leash(p)
   DispatchQueue.global().async{
    let n=StreamSize.estimate(item.url,item.referer,item.quality){!p.isRunning}
    if n>0{meter.know(n)}
   }
   var named=item.tracks != nil;let rule=prefs.naming?.on==true
   while p.isRunning {
    let m=meter.now
    if !named,size(path("title.txt"))>0{named=true;let t=FileTools.titled(item.name,item.url,d,rule);if t != item.name{DispatchQueue.main.async{if let i=model.items.firstIndex(where:{$0.id==item.id}),model.items[i].name==item.name{model.items[i].name=t}}}}
    if p.isRunning,m.done==0,m.total>0{report(item.done,m.total,1);Thread.sleep(forTimeInterval:0.4);continue}
    report(m.done>0 ? m.done:item.done,m.done>0 && !onAir ? m.total:onAir ? 0:item.total,m.merging ? 0:onAir ? 2:1)
    Thread.sleep(forTimeInterval:0.4)
   }
   try check()
   lock.lock();let ended=onAir && wrapping && size(path("media.mp4"))>0;lock.unlock()
   if p.terminationStatus != 0,!ended{
    // 日志可能含带签名的地址，只用于归类，读完即删
    let log=(try? String(contentsOf:logFile,encoding:.utf8)) ?? ""
    if log.contains("FLUXVPN"){throw Failure(tunnelLimit)}
    if log.contains("FLUXLIVE"){
     if Gate.strict{throw Failure(tunnelLimit)}
     DispatchQueue.main.async{if let i=model.items.firstIndex(where:{$0.id==item.id}){var o=model.items[i].options ?? VideoOptions();o.wait=true;model.items[i].options=o;model.save()}}
     let u=FileTools.liveSource(item.url,item.options?.cap ?? item.quality,engineTools,{(try? self.check()) != nil},notes:d);try check()
     guard let u else{throw Failure("传输中断，已保留分段，请重试")}
     var y=item;y.referer=item.url.absoluteString;return try record(y,u,report)
    }
    if let s=Self.why(log){throw Failure(s)}
    if log.localizedCaseInsensitiveContains("redirection detected"){throw Failure("视频页对 Download Manager 返回跳转，请在网页播放后从浮窗选择画质")}
    if log.range(of:"HTTP Error (403|404|410|412)",options:.regularExpression) != nil{throw Failure("视频地址已失效或被站点拒绝，请回到网页重新点击下载")}
    if log.contains("Unsupported URL") || log.contains("No video formats found") || log.contains("No video could be found"){throw Failure("没有在这个网页里找到视频")}
    if log.contains("HTTP Error 429") || log.contains("HTTP Error 503"){throw Failure("站点限流，请稍后继续")}
   }
   guard p.terminationStatus==0 || ended,size(path("media.mp4"))>0 else{throw Failure("视频合并失败，请检查链接、访问权限或媒体格式")}
   let only=item.options?.sound ?? (item.tracks==nil ? FileTools.voice(path("media.mp4"),ffmpegTool):nil)
   if only==nil,item.options?.cover==true,size(path("media.jpg"))>0{FileTools.cover(path("media.mp4"),path("media.jpg"),ffmpegTool)}
   if let s=only{let a=try FileTools.sound(s,path("media.mp4"),ffmpegTool);if item.options?.cover==true,size(path("media.jpg"))>0{FileTools.cover(a,path("media.jpg"),ffmpegTool)};var y=item;y.name=(item.name as NSString).deletingPathExtension+"."+s;return try finish(y,a,d)}
   try? fm.removeItem(at:tmp)
   try fm.moveItem(at:path("media.mp4"),to:tmp)
   report(size(tmp),size(tmp),1)
   return try finish(item,tmp,d)
  }
  // FTP：⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠单连接下载，已有部分用 REST 续传
  if item.url.scheme?.lowercased()=="ftp"{
   let part=path("ftp.part"),head=path("head")
   try Data().write(to:head)
   try? curl(item,["-I","-o",head.path],path("probe.log"))
   let total=((try? String(contentsOf:head,encoding:.utf8)) ?? "").components(separatedBy:.newlines).compactMap{line->Int64? in
    let a=line.split(separator:":",maxSplits:1);return a.count==2 && a[0].lowercased()=="content-length" ? Int64(a[1].trimmingCharacters(in:.whitespaces)):nil}.first ?? 0
   try (total>0 ? "是（FTP REST）":"否").write(to:path("resume"),atomically:true,encoding:.utf8)
   connections=1
   var args=["-o",part.path]
   if size(part)>0 && (total==0 || size(part)<total){args+=["-C","-"]}else if size(part)>=total && total>0{try? fm.removeItem(at:part)}
   let done=DispatchSemaphore(value:0)
   DispatchQueue.global().async{while done.wait(timeout:.now()+0.4) == .timedOut{report(size(part),total,1)}}
   defer{done.signal()}
   try curl(item,args,path("log0"))
   if total>0 && size(part) != total{throw Failure("FTP 文件长度不一致，已保留已下载部分")}
   let tmp=path("assembled");try? fm.removeItem(at:tmp);try fm.moveItem(at:part,to:tmp)
   report(size(tmp),size(tmp),1)
   return try finish(item,tmp,d)
  }
  try Data().write(to:path("head"))
  try? curl(item,["-r","0-0","--max-filesize","1","-D",path("head").path,"-o","/dev/null"],path("probe.log"))
  try check()
  if ["400","405","416","501"].contains(headers("head")[":status"] ?? ""){
   try Data().write(to:path("head"))
   try? curl(item,["--max-filesize","1","-D",path("head").path,"-o","/dev/null"],path("probe.log"));try check()
  }
  let h=headers("head"), range=h["content-range"] ?? "";Marks.put(item.id,h)
  if ["401","403"].contains(h[":status"] ?? "") || (item.browser == true && (h["content-type"] ?? "").lowercased().contains("text/html")){
   if item.browser==true{return try sessionFile(item,report)};throw Failure("拒绝访问，请检查授权")
  }
  if ["404","410"].contains(h[":status"] ?? ""),item.mirrors?.isEmpty != false{if item.browser==true{return try sessionFile(item,report)};throw Failure("文件不存在")}
  if ["429","503"].contains(h[":status"] ?? ""){throw Failure("服务器繁忙，请稍后继续")}
  let pageTypes=["","htm","html","xhtml","shtml","mht","mhtml"]
  if item.browser != true,(h["content-type"] ?? "").lowercased().contains("text/html"),!pageTypes.contains((item.name as NSString).pathExtension.lowercased()){
   throw Failure("服务器返回了网页而不是文件，链接可能已过期或需要登录")
  }
  let ranged=h[":status"]=="206" && range.hasPrefix("bytes 0-0/") && Int64(range.dropFirst(10)) != nil
  let total=Int64(ranged ? String(range.dropFirst(10)) : h[":status"]=="206" ? "":h["content-length"] ?? "") ?? 0
  let strong=h["etag"].flatMap{$0.hasPrefix("\"") ? $0:nil}
  // 勾选后只有修改时间可用时不以它校验版本（空标识 = 仅按长度续传）
  let tag:String?=strong ?? (prefs.ignoreMtime==true && h["last-modified"] != nil ? "":h["last-modified"])
  let host=item.url.host?.lowercased() ?? ""
  let single=prefs.exceptions.lowercased().split(separator:" ").contains{host==String($0) || host.hasSuffix("."+String($0))}
  let n=ranged && !single ? min(item.count,max(1,Int(total/524288))) : 1
  let lost=(try? String(contentsOf:path("resume"),encoding:.utf8))=="否"
  connections=n
  // 换过地址、有多个地址或已有动态进度时一律走动态传输
  let held=kept(item),wide=held.ranges || held.moved || item.mirrors?.isEmpty==false
  if held.moved,!ranged || tag==nil,!lost{throw Failure("新地址不支持续传，原来的进度已保留")}
  try (ranged && tag != nil ? "是":"否").write(to:path("resume"),atomically:true,encoding:.utf8)
  if basic==nil,ranged,total>0,wide || (prefs.adaptive && n>1 && total>=4194304 && !fm.fileExists(atPath:path("stamp").path)),([item.url]+(item.mirrors ?? [])).map(prefs.route).allSatisfy({$0.isEmpty || $0.hasPrefix("http://") || $0.hasPrefix("socks5h://")}){
   let validator=h["etag"]==tag ? "ETag":"Last-Modified"
   if let f=try adaptive(item,total,tag,validator,wide,report){return f}
  }
  try? fm.removeItem(at:path("ranges.json"));try? fm.removeItem(at:path("payload"))
  let blocks=n>1 ? max(n,min(512,Int(total/524288),n*24)) : 1
  try String(blocks).write(to:path("blocks"),atomically:true,encoding:.utf8)
  let stamp="v3/\(item.url.absoluteString)/\(blocks)/\(total)/\(n)/"+(tag ?? UUID().uuidString)
  let reuse=ranged && (try? String(contentsOf:path("stamp"),encoding:.utf8)) == stamp
  let parts=(0..<blocks).map{path("part\($0)")}
  if !reuse { for i in 0..<512 where fm.fileExists(atPath:path("part\(i)").path){try fm.removeItem(at:path("part\(i)"))} }
  try stamp.write(to:path("stamp"),atomically:true,encoding:.utf8)
  for i in 0..<blocks {try? fm.removeItem(at:path("incoming\(i)"))}
  func update(){report(parts.map(size).reduce(0,+)+(0..<blocks).map{size(path("incoming\($0)"))}.reduce(0,+),total,n)}
  update()
  let queue=OperationQueue();queue.maxConcurrentOperationCount=n
  let group=DispatchGroup()
  for i in 0..<blocks {
   group.enter()
   queue.addOperation{[self] in
    defer{group.leave()}
    let part=parts[i], key="hdr\(i)"
    let lo=total/Int64(blocks)*Int64(i), hi=i==blocks-1 ? total-1 : lo+total/Int64(blocks)-1
    do {
     for attempt in 0...prefs.retries {
      try check()
      let offset=ranged ? size(part):0
      if ranged && offset==hi-lo+1 {break}
      var args=["-D",path(key).path,"-o",part.path]
      if ranged {
       args += ["-r","\(lo+offset)-\(hi)","--max-filesize",String(hi-lo+1-offset)]
       if let tag,!tag.isEmpty {args += ["-H","If-Range: "+tag]}
      }
      let temp=path("incoming\(i)")
      if ranged {args[3]=temp.path}
      try Data().write(to:path(key))
      var err:Error?
      do {try curl(item,args,path("log\(i)"))} catch {err=error}
      if ranged {
       let response=headers(key)
       if response["content-range"] != "bytes \(lo+offset)-\(hi)/\(total)" {
        try? fm.removeItem(at:temp)
        try check()
        if err != nil && attempt<prefs.retries{Thread.sleep(forTimeInterval:Double(attempt+1));continue}
        throw err ?? Failure("服务器分段响应异常，请重新开始")
       }
       if offset==0 && fm.fileExists(atPath:temp.path){
        try? fm.removeItem(at:part)
        try fm.moveItem(at:temp,to:part)
       } else if offset>0 && fm.fileExists(atPath:temp.path){
        let out=try FileHandle(forWritingTo:part); defer{try? out.close()}
        try out.seekToEnd();try copy(temp,out);try fm.removeItem(at:temp)
       }
      }
      try check()
      if err==nil && (ranged ? size(part)==hi-lo+1 : total==0 || size(part)==total){break}
      if attempt==prefs.retries {throw err ?? Failure("文件长度异常")}
      Thread.sleep(forTimeInterval:Double(attempt+1))
     }
    }catch{stop(error)}
   }
  }
  while group.wait(timeout:.now()+0.4) == .timedOut {update()}
  try check();update()
  let tmp=path("assembled")
  try Data().write(to:tmp)
  let out=try FileHandle(forWritingTo:tmp)
  for part in parts {try copy(part,out)}
  try out.close();try check()
  if total>0 && size(tmp) != total {throw Failure("合并长度错误")}
  if let expected=item.expected,expected>0,size(tmp) != expected {throw Failure("浏览器文件大小不匹配")}
  return try finish(item,tmp,d)
 }
 static let outputLock=NSLock()
 func finish(_ item:Item,_ tmp:URL,_ d:URL)throws->URL{
  if staging{try check();return tmp}
  // 网站公布了校验值的先核对，不一致就不放进下载目录
  if let s=item.sum,try FileTools.digest(tmp,s.count) != s{try? fm.removeItem(at:d);throw Failure("文件与校验值不一致，请重新下载")}
  let own=item.stream==true && item.tracks==nil ? FileTools.titled(item.name,item.url,d,prefs.naming?.on==true):item.name
  let title=prefs.honest==true && item.stream==true ? FileTools.honest(own,item.url,{self.prefs.route($0)}):own
  Self.outputLock.lock();defer{Self.outputLock.unlock()}
  try check()
  let quarantine="0083;"+String(Int(Date().timeIntervalSince1970),radix:16)+";Download Manager;"
  guard setxattr(tmp.path,"com.apple.quarantine",quarantine,quarantine.utf8.count,0,0)==0 else {throw Failure("无法写入下载安全标记")}
  let destination=item.folder ?? downloads
  try fm.createDirectory(at:destination,withIntermediateDirectories:true)
  var dest=destination.appendingPathComponent(title)
  var k=1
  while fm.fileExists(atPath:dest.path){
   dest=destination.appendingPathComponent("\(k)-"+title);k+=1
  }
  try fm.moveItem(at:tmp,to:dest)
  try? fm.removeItem(at:d)
  return dest
 }
 func copy(_ url:URL,_ out:FileHandle)throws{
  let input=try FileHandle(forReadingFrom:url);defer{try? input.close()}
  while let data=try input.read(upToCount:1048576), !data.isEmpty {try out.write(contentsOf:data)}
 }
}
class Model:ObservableObject{
 @Published var custom=[String:String]()
 @Published var newGroup=""
 @Published var newTypes=""
 @Published var newFolder=downloads
 @Published var oldGroup=""
 var groups:[String]{categories+custom.keys.sorted()}
 // 可限定「⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠只把以下网站的文件放入此分类」；有网站限定的分类优先匹配
 @Published var customSites=store.dictionary(forKey:"customGroupSites") as? [String:String] ?? [:]
 @Published var newSites=""
 func group(_ name:String,_ url:URL?=nil)->String{
  let suffix=(name as NSString).pathExtension.lowercased(),host=url?.host?.lowercased() ?? ""
  let limited:(String)->Bool={!(self.customSites[$0] ?? "").isEmpty}
  let keys=custom.keys.sorted{a,b in
   if limited(a) != limited(b){return limited(a)}
   return a<b
  }
  for k in keys{
   let exts=(custom[k] ?? "").lowercased().split(separator:" ").map(String.init)
   let sites=(customSites[k] ?? "").lowercased().split(separator:" ").map{$0.hasPrefix("*.") ? String($0.dropFirst(2)):String($0)}
   if exts.isEmpty && sites.isEmpty{continue}
   let extOK=exts.isEmpty || exts.contains(suffix)
   let siteOK=sites.isEmpty || sites.contains{host==$0 || host.hasSuffix("."+$0)}
   if extOK && siteOK{return k}
  }
  return classify(name)
 }
 func editGroup(_ name:String=""){
  oldGroup=name;newGroup=name;newTypes=custom[name] ?? "";newSites=customSites[name] ?? "";newFolder=defaultDir(name);page=name.isEmpty ? "添加分类":"编辑分类"
 }
 func storeGroup(_ removing:Bool){
  if !oldGroup.isEmpty{
   custom[oldGroup]=nil;customSites[oldGroup]=nil
   for i in items.indices where items[i].category==oldGroup{items[i].category=removing ? "常规":newGroup}
   store.removeObject(forKey:"dir-"+oldGroup)
  }
  if !removing{
   custom[newGroup]=newTypes.replacingOccurrences(of:",",with:" ").replacingOccurrences(of:".",with:"")
   let sites=newSites.replacingOccurrences(of:",",with:" ").split(separator:" ").joined(separator:" ")
   customSites[newGroup]=sites.isEmpty ? nil:sites
   store.set(newFolder.path,forKey:"dir-"+newGroup)
  }
  store.set(custom,forKey:"customGroups");store.set(customSites,forKey:"customGroupSites");category="";page="";save()
 }
 @Published var tab="常规"
 @Published var prefs=Preferences.current
 @Published var offlinePage:URL?
 @Published var project=Project()
 static let defaultWidths:[CGFloat]=[202,24,78,78,83,75,123,123,76,265]
 @Published var widths=Model.defaultWidths
 @Published var hiddenColumns=Set<Int>()
 @Published var hiddenTools=Set<String>()
 @Published var labels=true
 var resizeBase:CGFloat?
 func storeLayout(){
  let d=store
  d.set(widths.map{Double($0)},forKey:"widths")
  d.set(Array(hiddenColumns),forKey:"hiddenColumns")
  d.set(Array(hiddenTools),forKey:"hiddenTools")
  d.set(labels,forKey:"toolLabels")
 }
 func resetLayout(){
  widths=Self.defaultWidths;hiddenTools=[];hiddenColumns=[];labels=true;storeLayout()
 }
 func exportLinks(){
  let list=selected.isEmpty ? visible:chosen
  guard !list.isEmpty else{return}
  let panel=NSSavePanel();panel.nameFieldStringValue=tr("Download Manager 下载列表.txt")
  if panel.runModal() == .OK,let file=panel.url{
   do{try list.map{$0.url.absoluteString}.joined(separator:"\n").write(to:file,atomically:true,encoding:.utf8)}catch{NSApp.presentError(error)}
  }
 }
 func loadLinks(){
  let panel=NSOpenPanel();panel.allowedContentTypes=[.plainText]+["meta4","metalink","ef2"].compactMap{UTType(filenameExtension:$0)}
  if panel.runModal() == .OK,let file=panel.url{
   if ["meta4","metalink"].contains(file.pathExtension.lowercased()){addMetalink(file);return}
   if let d=try? Data(contentsOf:file),let s=OldList.text(d),let l=OldList.read(s){loadOld(l);return}
   do{batch=try String(contentsOf:file,encoding:.utf8);page="批量下载"}catch{NSApp.presentError(error)}
  }
 }
 @Published var scanStep=0
 @Published var results=[String]()
 @Published var checked=Set<String>()
 @Published var scanText=""
 @Published var scanProcess:Process?
 @Published var items=[Item]()
 @Published var link=""
 @Published var auth=false
 @Published var login=""
 @Published var password=""
 var authorization=[UUID:Data]()
 var authURL:URL?
 var authValid:Bool{!auth || (url?.scheme?.lowercased()=="https" && !login.isEmpty && !login.contains(":") && !password.isEmpty && login.utf8.count+password.utf8.count<2048)}
 func clearAuth(){auth=false;login="";password="";authURL=nil}
 func siteLogin(_ u:URL)->(SiteLogin,String)?{
  for l in prefs.siteLogins ?? [] where l.matches(u){if let pw=Keychain.get(l.account),(l.user+pw).rangeOfCharacter(from:.controlCharacters)==nil{return (l,pw)}}
  return nil
 }
 @Published var newLoginSite=""
 @Published var newLoginUser=""
 @Published var newLoginPassword=""
 func addSiteLogin(){
  let site=newLoginSite.trimmingCharacters(in:.whitespaces),user=newLoginUser.trimmingCharacters(in:.whitespaces)
  guard !site.isEmpty,!user.isEmpty,!user.contains(":"),!newLoginPassword.isEmpty else{return}
  let l=SiteLogin(pattern:site,user:user)
  func report(_ reason:String){let alert=NSAlert();alert.messageText=tr(reason);alert.runModal()}
  guard l.valid,(user+newLoginPassword).rangeOfCharacter(from:.controlCharacters)==nil else{return report("请输入有效的 HTTPS 域名或 ftp:// 地址，账号密码不能含控制字符")}
  guard Keychain.set(l.account,newLoginPassword) else{return report("钥匙串保存失败，站点设置未更改")}
  var list=(prefs.siteLogins ?? []).filter{$0.pattern.lowercased() != site.lowercased()};list.append(l)
  prefs.siteLogins=list;storePrefs()
  newLoginSite="";newLoginUser="";newLoginPassword=""
 }
 func removeSiteLogin(_ l:SiteLogin){Keychain.remove(l.account);prefs.siteLogins=(prefs.siteLogins ?? []).filter{$0 != l};storePrefs()}
 func associate(_ id:UUID){
  if auth,authURL==url{
   let encoded=Data((login+":"+password).utf8).base64EncodedString()
   authorization[id]=Data(("Authorization: Basic "+encoded+"\n").utf8)
  }
  clearAuth()
 }
 @Published var connections=8
 @Published var limit=3
 @Published var rate=0
 @Published var queueStop=store.object(forKey:"queueStop") as? Date
 @Published var endTime=(store.object(forKey:"queueStop") as? Date) ?? Date().addingTimeInterval(7200)
 @Published var endEnabled=store.object(forKey:"queueStop") != nil
 @Published var when=Date().addingTimeInterval(3600)
 @Published var schedule=false
 @Published var media=false
 @Published var query=""
 @Published var filter=0
 @Published var category=""
 @Published var selected=Set<UUID>()
 @Published var detail=true
 @Published var expanded:Set<Int>=[0,3]
 @Published var anchor:UUID?
 // back：从选项里打开的页面，关掉后回到选项
 var back=false
 @Published var page=""{didSet{if back,page.isEmpty{back=false;page="选项"}}}
 @Published var askBrowser=true
 var pending:[Item]=[]
 var incoming:Item?
 var preview:Worker?
 @Published var staged=""
 func discardPreview(){
  if let w=preview{preview=nil;w.stop()}
  staged=""
 }
 func beginPreview(_ x:Item){
  if let r=Gate.shared.reason{staged=r;return}
  let w=Worker();w.staging=true;preview=w;staged="连接中…";var baseline:Int64=0
  DispatchQueue.global().async{[self] in
   let result=Result{try w.run(x){done,total,n in
    DispatchQueue.main.async{
     guard self.preview === w || self.active[x.id] === w else{return}
     if self.incoming?.id==x.id {
      baseline=done;self.staged=n<0 ? phase(n):"已接收 "+bytes(done)
      if total>0{self.probed=bytes(total)}
     }else if let j=self.items.firstIndex(where:{$0.id==x.id}),self.active[x.id] === w{
      let elapsed=Date().timeIntervalSince(self.items[j].attempted ?? Date());if elapsed>0.3{self.items[j].speed=Int64(Double(max(0,done-baseline))/elapsed)};self.items[j].done=done;self.items[j].total=total;self.items[j].state=n<0 ? "下载中 · "+phase(n):phase(n)
     }
    }
   }}
   DispatchQueue.main.async{self.previewReady(x,w,result)}
  }
 }
 var ready:URL?
 func previewReady(_ x:Item,_ w:Worker,_ result:Result<URL,Error>){
  guard preview === w || active[x.id] === w else{try? fm.removeItem(at:x.dir);return}
  if incoming?.id==x.id{
   switch result{
   case .success(let url):ready=url;staged="已接收 "+bytes(size(url))+"，等待确认";probed=bytes(size(url))
   case .failure(let e):
    preview=nil;staged=e.localizedDescription;try? fm.removeItem(at:x.dir)
    if e is LoginRequired{dismiss(true)}
   }
   return
  }
  if preview === w{preview=nil}
  guard let j=items.firstIndex(where:{$0.id==x.id}),active[x.id] === w else{return}
  let final=items[j]
  DispatchQueue.global().async{[self] in
   let published=Result{w.staging=false;return try w.finish(final,result.get(),final.dir)}
   DispatchQueue.main.async{self.completed(final,published)}
  }
 }
 var openMain:(()->Void)?
 func showMain(){guard agreed else{return};NSApp.activate(ignoringOtherApps:true);openMain?()}
 func storePrefs(){try? JSONEncoder().encode(prefs).write(to:root.appendingPathComponent("settings.json"),options:.atomic)}
 // 复制了带下载扩展名的链接时直接弹出下载文件信息
 var clipCount=NSPasteboard.general.changeCount
 func watchClipboard(){
  let pb=NSPasteboard.general
  guard pb.changeCount != clipCount else{return}
  clipCount=pb.changeCount
  guard prefs.clip,page.isEmpty,let raw=pb.string(forType:.string)?.trimmingCharacters(in:.whitespacesAndNewlines),raw.utf8.count<20000,case let s=Links.plain(raw),!s.contains("\n"),let u=URL(string:s),["http","https"].contains(u.scheme?.lowercased() ?? ""),u.host != nil,u.user==nil else{return}
  let ext=u.pathExtension.lowercased()
  guard !ext.isEmpty,prefs.extensions.lowercased().split(separator:" ").contains(Substring(ext)),!items.contains(where:{$0.url==u}) else{return}
  clearAuth();editing=nil;media=false;link=raw;info()
  if page=="下载文件信息"{showMain()}
 }
 @Published var rememberDir=false
 @Published var probed=""
 var probeToken=UUID()
 func probeSize(_ u:URL){
  if Gate.shared.shut{return}
  let token=UUID();probeToken=token;probed="正在获取…"
  var r=URLRequest(url:u,timeoutInterval:10);r.httpMethod="HEAD";r.setValue("DownloadManager/"+version,forHTTPHeaderField:"User-Agent")
  let show:(Int64?)->Void={n in DispatchQueue.main.async{if self.probeToken==token{self.probed=n.map(bytes) ?? "未知"}}}
  URLSession.shared.dataTask(with:r){_,response,_ in
   if let h=response as? HTTPURLResponse,(200..<300).contains(h.statusCode),h.expectedContentLength>0{return show(h.expectedContentLength)}
   // 部分服务器不支持 HEAD：改用只取 1 字节的 Range 请求，收到响应头即取消
   var g=URLRequest(url:u,timeoutInterval:10);g.setValue("bytes=0-0",forHTTPHeaderField:"Range");g.setValue("DownloadManager/"+version,forHTTPHeaderField:"User-Agent")
   let probe=SizeProbe(show)
   URLSession(configuration:.ephemeral,delegate:probe,delegateQueue:nil).dataTask(with:g).resume()
  }.resume()
 }
 var sizeText:String{
  if let id=editing,let x=items.first(where:{$0.id==id}){return x.total>0 ? bytes(x.total)+"（\(x.total) 字节）":"未知"}
  if let n=incoming?.expected,n>0{return bytes(n)}
  return probed.isEmpty ? "未知":probed
 }
 // A de⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠cision is separate from the task lifetime. The native host owns cleanup.
 func replyBrowser(_ id:UUID,_ action:String){
  let marker=root.appendingPathComponent("Inbox").appendingPathComponent(id.uuidString+".reply")
  guard fm.fileExists(atPath:marker.deletingPathExtension().appendingPathExtension("watch").path) else{return}
  try? action.write(to:marker,atomically:true,encoding:.utf8)
 }
 func dismiss(_ useBrowser:Bool=false){
  stopScan();clearAuth()
  if let x=incoming{
   discardPreview()
   if ready != nil{try? fm.removeItem(at:x.dir);ready=nil}
   replyBrowser(x.id,useBrowser ? "browser":"cancel");items.removeAll{$0.id==x.id};save();incoming=nil}
  page="";editing=nil
 }
 func showIncoming(){
  guard preview==nil,page.isEmpty,!pending.isEmpty,incoming==nil else{return}
  let x=pending.removeFirst();incoming=x;clearAuth();probeToken=UUID()
  link=x.url.absoluteString;media=x.stream==true;editing=nil
  filename=x.name;kind=group(x.name,x.url);folder=defaultDir(kind);note="";video=freshVideo;arrangeDraft()
  page="下载文件信息";probed="";rememberDir=false
  staged="";ready=nil;newTag="";hushed=false
  if !media,preview==nil,(x.sessionSource==true || (prefs.prefetchBrowser ?? true)),active.count<most,!items.contains(where:{$0.id != x.id && $0.url==x.url}){
   beginPreview(x)
  }else if !media && x.sessionSource != true && (x.expected ?? 0)<=0{probeSize(x.url)}
  showMain()
 }
 @Published var editing:UUID?
 @Published var hushed=false
 var catching:(UUID,Date)?,fresh34=Set<UUID>()
 @Published var filename=""
 @Published var mirrorText=""
 @Published var look:URL?
 var placed:URL?
 @Published var video=VideoOptions()
 var batchFrom:String?, linkFrom:String?
 @Published var newTag=""
 @Published var tagOnly=""
 @Published var setOnly=""
 @Published var refresh=true
 var batchPasswords=[String]()
 @Published var folder=downloads
 @Published var note=""
 @Published var kind="常规"
 @Published var sortColumn = -1
 @Published var ascending=true
 @Published var projectOnly=false
 @Published var queueOnly=false
 @Published var selectedQueue="主下载队列"
 @Published var newQueue=""
 @Published var queueNames=store.stringArray(forKey:"queueNames") ?? ["主下载队列"]
 @Published var stops=(store.dictionary(forKey:"queueStops") as? [String:Date]) ?? [:]
 func chooseQueue(_ name:String){
  selectedQueue=name
  let scheduled=items.first{$0.inQueue && $0.queue==name && $0.scheduled != nil}?.scheduled
  schedule=scheduled != nil;when=scheduled ?? Date().addingTimeInterval(3600)
  endEnabled=stops[name] != nil;endTime=stops[name] ?? Date().addingTimeInterval(7200)
 }
 func createQueue(){
  let name=newQueue.trimmingCharacters(in:.whitespacesAndNewlines)
  guard !name.isEmpty,!queueNames.contains(name) else{return}
  queueNames.append(name);store.set(queueNames,forKey:"queueNames")
  chooseQueue(name);newQueue="";page=""
 }
 func assignQueue(_ list:[Item],_ name:String){
  let ids=Set(list.map(\.id))
  for i in items.indices where ids.contains(items[i].id) && items[i].file==nil{
   items[i].queueName=name;items[i].queued=true;items[i].scheduled=nil
   if active[items[i].id]==nil {items[i].state="已暂停"}
  };save()
 }
 func dropQueue(_ name:String){
  guard name != "主下载队列" else{return}
  for i in items.indices where items[i].queue==name{items[i].queueName=nil;items[i].scheduled=nil}
  queueNames.removeAll{$0==name};stops[name]=nil;category="";doneActions[name]=nil;store.set(doneActions,forKey:"queueDone");Weeks.shared.set(name,nil)
  store.set(queueNames,forKey:"queueNames");store.set(stops,forKey:"queueStops")
  chooseQueue("主下载队列");save()
 }
 // 每 N 小时最多下载 M MB，用完暂停，下个周期自动继续
 // 用掉多少、等到几点都记下来，退出再打开也算数
 var quotaStart=store.object(forKey:"quotaStart") as? Date ?? Date(), quotaUsed=(store.object(forKey:"quotaUsed") as? NSNumber)?.int64Value ?? 0, quotaSaved:Int64=0, quotaPaused=Set<UUID>()
 @Published var quotaUntil=store.object(forKey:"quotaUntil") as? Date
 var quotaWindow:Double{isolated ? ProcessInfo.processInfo.environment["FLUX_TEST_QUOTA"].flatMap(Double.init) ?? Double(max(1,prefs.quotaHours ?? 1))*3600:Double(max(1,prefs.quotaHours ?? 1))*3600}
 func keepQuota(){quotaSaved=quotaUsed;store.set(quotaStart,forKey:"quotaStart");store.set(NSNumber(value:quotaUsed),forKey:"quotaUsed");if let quotaUntil{store.set(quotaUntil,forKey:"quotaUntil")}else{store.removeObject(forKey:"quotaUntil")}}
 var quotaNote:String{
  let f=DateFormatter();f.dateFormat="HH:mm"
  return quotaHead+(quotaUntil.map{f.string(from:$0)} ?? "稍后")+" 自动继续"
 }
 func countQuota(_ delta:Int64){
  guard prefs.quotaOn==true,delta>0 else{return}
  let window=quotaWindow,most=Int64(max(1,prefs.quotaMB ?? 1000))*1048576
  if Date().timeIntervalSince(quotaStart)>=window{quotaStart=Date();quotaUsed=0;keepQuota()}
  quotaUsed+=delta;if quotaUsed-quotaSaved>max(1048576,most/20){keepQuota()}
  if quotaUntil==nil,quotaUsed>=most{
   quotaUntil=quotaStart.addingTimeInterval(window);keepQuota()
   let ids=Array(active.keys);quotaPaused.formUnion(ids)
   for id in ids{active[id]?.stop()}
  }
 }
 func playSound(_ name:String){if let s=NSSound(named:NSSound.Name(name)){s.play()}else{NSSound.beep()}}
 // 完成后运行指定程序，[File] 替换为文件路径；不经过 shell
 func scan(_ id:UUID,_ file:URL){
  guard let path=prefs.scanPath,!path.isEmpty,fm.isExecutableFile(atPath:path) else{return}
  let args=(prefs.scanArgs ?? "[File]").split(separator:" ").map{$0=="[File]" ? file.path:String($0)}
  if let j=items.firstIndex(where:{$0.id==id}){items[j].state="已完成 · 正在检查"}
  DispatchQueue.global().async{
   let p=Process();p.executableURL=URL(fileURLWithPath:path);p.arguments=args
   p.standardOutput=FileHandle.nullDevice;p.standardError=FileHandle.nullDevice
   var code:Int32 = -1
   if (try? p.run()) != nil{p.waitUntilExit();code=p.terminationStatus}
   DispatchQueue.main.async{[self] in
    guard let j=items.firstIndex(where:{$0.id==id}) else{return}
    items[j].state=code==0 ? "已完成":"已完成 · 检查程序报告异常（退出码 \(code)）";save()
   }
  }
 }
 // 读取 m⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠acOS 系统代理（HTTPS 优先，其次 HTTP、SOCKS）
 @Published var proxyNote=""
 func useSystemProxy(){
  guard let d=CFNetworkCopySystemProxySettings()?.takeRetainedValue() as? [String:Any] else{proxyNote="无法读取系统代理设置";return}
  func pick(_ on:CFString,_ host:CFString,_ port:CFString,_ scheme:String)->Bool{
   guard (d[on as String] as? Int)==1,let h=d[host as String] as? String,!h.isEmpty,let p=d[port as String] as? Int else{return false}
   prefs.proxy=scheme+"://"+h+":"+String(p);return true
  }
  if pick(kCFNetworkProxiesHTTPSEnable,kCFNetworkProxiesHTTPSProxy,kCFNetworkProxiesHTTPSPort,"http"){proxyNote="已读取系统 HTTPS 代理"}
  else if pick(kCFNetworkProxiesHTTPEnable,kCFNetworkProxiesHTTPProxy,kCFNetworkProxiesHTTPPort,"http"){proxyNote="已读取系统 HTTP 代理"}
  else if pick(kCFNetworkProxiesSOCKSEnable,kCFNetworkProxiesSOCKSProxy,kCFNetworkProxiesSOCKSPort,"socks5h"){proxyNote="已读取系统 SOCKS 代理"}
  else if (d[kCFNetworkProxiesProxyAutoConfigEnable as String] as? Int)==1,let s=d[kCFNetworkProxiesProxyAutoConfigURLString as String] as? String,Pac.source(s) != nil{prefs.proxy="";prefs.pac=s;proxyNote="已读取系统的自动代理配置"}
  else{prefs.proxy="";proxyNote="系统没有设置代理，已清空"}
 }
 func stopQueue(_ name:String){manualStops.insert(name);pause(items.filter{$0.inQueue && $0.queue==name})}
 // 队列完成后可关机；失败的文件每 30 秒检查一次并移到队尾
 @Published var doneActions=(store.dictionary(forKey:"queueDone") as? [String:String]) ?? [:]
 var busyQueues=Set<String>(), manualStops=Set<String>(), lastRetry=Date()
 let queueRetryLimit=5
 func failed(_ x:Item)->Bool{
  x.file==nil && active[x.id]==nil && !x.waiting && !["等待中",waitNote,"已暂停","等待中 · 确认","连接中"].contains(x.state) && !x.state.hasPrefix("下载中")
 }
 func revivable(_ x:Item)->Bool{failed(x) && (x.queueRetries ?? 0)<queueRetryLimit && !Worker.hopeless.contains(x.state)}
 func pending(_ q:String)->Bool{
  items.contains{x in x.inQueue && x.queue==q && (active[x.id] != nil || x.waiting || revivable(x))}
 }
 func queueTick(){
  if Date().timeIntervalSince(lastRetry)>=30{
   lastRetry=Date()
   var moved=false
   for id in items.filter({$0.inQueue && busyQueues.contains($0.queue) && revivable($0)}).map(\.id){
    guard let i=items.firstIndex(where:{$0.id==id}) else{continue}
    var x=items.remove(at:i);x.queueRetries=(x.queueRetries ?? 0)+1;x.state="等待中";x.scheduled=nil
    items.insert(x,at:0);moved=true
   }
   if moved{save()}
  }
  let now=Set(queueNames.filter{pending($0)})
  let finished=busyQueues.subtracting(now)
  busyQueues=now
  for q in finished{
   if manualStops.remove(q) != nil{continue}
   if let action=doneActions[q],action != "无"{present{self.finishQueue(q,action)}}
  }
  manualStops.formIntersection(now)
 }
 func finishQueue(_ q:String,_ action:String){
  let a=NSAlert();a.messageText=tr("队列“\(q)”已完成");a.informativeText=tr("60 秒后将\(action)。");a.addButton(withTitle:tr("取消"));a.addButton(withTitle:tr("立即执行"))
  let t=Timer(timeInterval:60,repeats:false){_ in NSApp.abortModal()};RunLoop.main.add(t,forMode:.modalPanel)
  NSApp.activate(ignoringOtherApps:true)
  let r=a.runModal();t.invalidate()
  // 默认按钮是取消；倒计时结束（abort）或点立即执行才执行
  guard r == .alertSecondButtonReturn || r == .abort else{return}
  if action=="退出 Download Manager"{NSApp.terminate(nil);return}
  if action=="让 Mac 睡眠"{sleepNow();return}
  if action=="关闭计算机"{
   // 通过系统事件正常关机：其他应用仍可提示保存，不强制结束进程
   let p=Process();p.executableURL=URL(fileURLWithPath:"/usr/bin/osascript");p.arguments=["-e","tell application \"System Events\" to shut down"];try? p.run()
  }
 }
 // 启动顺序⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠：数组下标越大越先开始（pump 倒序遍历）
 func queueOrder(_ q:String)->[Item]{items.filter{$0.inQueue && $0.queue==q}.reversed()}
 func moveInQueue(_ x:Item,_ earlier:Bool){
  let idx=items.indices.filter{items[$0].inQueue && items[$0].queue==x.queue}
  guard let k=idx.firstIndex(where:{items[$0].id==x.id}) else{return}
  let n=earlier ? k+1:k-1
  guard idx.indices.contains(n) else{return}
  items.swapAt(idx[k],idx[n]);save()
 }
 // 限速器：开启时新开始的普通任务按全局限速；切换后让正在下载的普通任务按新设置重新连接
 func applyLimiter(){
  try? JSONEncoder().encode(prefs).write(to:root.appendingPathComponent("settings.json"),options:.atomic)
  restart(items.filter{active[$0.id] != nil && $0.stream != true && $0.sessionSource != true}.map(\.id))
 }
 func restart(_ ids:[UUID]){
  for id in ids{active[id]?.stop()}
  again(ids,8)
 }
 // BT 停止时要先通知追踪服务器，可能要几秒，所以没停好就再等
 private func again(_ ids:[UUID],_ left:Int){
  DispatchQueue.main.asyncAfter(deadline:.now()+1.2){[self] in
   let busy=ids.filter{active[$0] != nil};if !busy.isEmpty,left>0{again(busy,left-1)}
   for id in ids{if active[id]==nil,let x=items.first(where:{$0.id==id}),x.file==nil,x.state=="已暂停"{start(x)}}
  }
 }
 func setLimit(_ id:UUID,_ rate:Int){
  guard let i=items.firstIndex(where:{$0.id==id}) else{return}
  items[i].speedLimit=rate>0 ? rate:nil;save()
  if active[id] != nil && items[i].stream != true && items[i].sessionSource != true{restart([id])}
 }
 func prioritize(_ x:Item){
  guard let i=items.firstIndex(where:{$0.id==x.id}) else{return}
  let item=items.remove(at:i);items.append(item);save()
 }
 @Published var batch=""
 @Published var showTree=true
 var windows=[UUID:NSWindow]()
 var chosen:[Item] {items.filter{selected.contains($0.id)}}
 var current:Item? {chosen.first}
 var matched:[Item]{items.filter{x in
  (setOnly.isEmpty || (setOnly=="\0" ? x.set != nil:x.set==setOnly)) &&
  (tagOnly.isEmpty || (tagOnly=="\0" ? x.tags != nil:x.tags?.contains(tagOnly)==true)) &&
  (!queueOnly || x.inQueue) && (!projectOnly || x.projectName != nil) && (category.isEmpty || category==(queueOnly ? x.queue:(projectOnly ? x.projectName:x.kind))) && (query.isEmpty || x.name.localizedCaseInsensitiveContains(query)) &&
  (filter==0 || (filter==1 && x.file==nil) || (filter==2 && x.file != nil))
 }}
 var visible:[Item]{matched.sorted{a,b in
  let x=ascending ? a:b, y=ascending ? b:a
  let order=[0,7,1,2,6,4,5,8,3,9]
  switch order.indices.contains(sortColumn) ? order[sortColumn] : -1 {
  case 0:return x.name.localizedStandardCompare(y.name) == .orderedAscending
  case 1:return x.total<y.total
  case 2:if x.total>0 && y.total>0{return Double(x.done)/Double(x.total)<Double(y.done)/Double(y.total)};return x.total>y.total
  case 3:return x.eta<y.eta
  case 4:return x.speed<y.speed
  case 5:return (x.attempted ?? x.finished ?? x.added ?? .distantPast)<(y.attempted ?? y.finished ?? y.added ?? .distantPast)
  case 6:return (x.note ?? "")<(y.note ?? "")
  case 8:return (x.added ?? .distantPast)<(y.added ?? .distantPast)
  case 9:return (x.file ?? x.folder ?? downloads).path < (y.file ?? y.folder ?? downloads).path
  case 7:return x.inQueue && !y.inQueue
  default:return false
  }
 }}
 func pump(){
  for name in stops.compactMap({$0.value<=Date() ? $0.key:nil}){
   stopQueue(name);stops[name]=nil;store.set(stops,forKey:"queueStops")
   if selectedQueue==name{endEnabled=false}
  }
  if let stop=queueStop,stop<=Date(){
   stopQueue("主下载队列");queueStop=nil;endEnabled=false;store.removeObject(forKey:"queueStop")
  }
  if let until=quotaUntil{
   if Date()>=until || prefs.quotaOn != true{
    quotaUntil=nil;quotaStart=Date();quotaUsed=0;keepQuota()
    for i in items.indices where items[i].state.hasPrefix(quotaHead) && items[i].file==nil && active[items[i].id]==nil{items[i].state="等待中"}
    quotaPaused=[];save()
   }else{queueTick();return}
  }
  if Gate.shared.reason != nil{queueTick();return}
  for x in items.reversed() where active.count + (incoming != nil && preview != nil ? 1:0)<most && x.state=="等待中" && (x.scheduled ?? .distantPast)<=Date() && room(x){start(x)}
  queueTick()
 }
 func enqueue(_ x:Item){
  var entry=x;if entry.category==nil{entry.category=group(entry.name,entry.url)}
  if entry.browser != true,entry.sessionSource != true,let t=prefs.tempDirectory,!t.isEmpty{entry.tempRoot=t}
if entry.folder==nil{entry.folder=home(entry.kind,entry.url)};entry.added=Date();items.insert(entry,at:0);save();pump()
 }
 func markQueue(_ list:[Item],_ value:Bool){
  let ids=Set(list.map(\.id))
  for i in items.indices where ids.contains(items[i].id) && items[i].file==nil{
   items[i].queued=value
   if !value{items[i].scheduled=nil;if items[i].waiting{items[i].state="已暂停"}}
  }
  save()
 }
 func pauseAll(){
  manualStops.formUnion(busyQueues)
  quotaPaused=[];for w in active.values {w.stop()}
  for i in items.indices where items[i].waiting{items[i].state="已暂停"}
  save()
 }
 func resumeAll(){
  for i in items.indices where items[i].inQueue && items[i].queue==selectedQueue && active[items[i].id]==nil{items[i].queued=true;items[i].state="等待中"}
  save();pump()
 }
 func refresh(_ x:Item){
  guard let url,let i=items.firstIndex(where:{$0.id==x.id}),active[x.id]==nil else{return}
  if items[i].url != url {try? fm.removeItem(at:x.dir)}
  items[i].url=url;items[i].state="等待中";items[i].scheduled=nil;items[i].done=0;link="";save();pump()
 }
 var active=[UUID:Worker]()
 let db=root.appendingPathComponent("items.json")
 init(){
  let defaults=store
  if let a=defaults.array(forKey:"widths") as? [Double],a.count==10{widths=a.map{CGFloat($0)}}
  hiddenColumns=Set(defaults.array(forKey:"hiddenColumns") as? [Int] ?? [])
  hiddenTools=Set(defaults.stringArray(forKey:"hiddenTools") ?? [])
  labels=defaults.object(forKey:"toolLabels") as? Bool ?? true
  custom=store.dictionary(forKey:"customGroups") as? [String:String] ?? [:]
  showTree=store.object(forKey:"showTree") as? Bool ?? true
  askBrowser=store.object(forKey:"askBrowser") as? Bool ?? true
  for (key,kp) in [("rate",\Model.rate),("limit",\Model.limit),("connections",\Model.connections)] {
   if let v=store.object(forKey:key) as? Int {self[keyPath:kp]=v}
  }
  try? fm.createDirectory(at:root,withIntermediateDirectories:true)
  if let list=loadList(){
   items=list.filter{$0.state != "等待中 · 确认"}.map{var x=$0;if retrying(x.state) || Gate.mine(x.state) || x.state.hasPrefix(liveNote) || Holds.mine(x.state) || x.state.hasPrefix(quotaHead) && quotaUntil==nil{x.state="等待中"};if x.file != nil,x.state.hasPrefix("已完成 · 正在"){x.state="已完成"};if x.file==nil && x.state != "等待中" && !(x.state.hasPrefix(quotaHead) && quotaUntil != nil) && !x.state.hasPrefix("登录已失效"){x.state="已暂停"};x.speed=0;return x}
  }
 }
 func receive(){
  let inbox=root.appendingPathComponent("Inbox")
  let messages=(try? fm.contentsOfDirectory(at:inbox,includingPropertiesForKeys:nil)) ?? []
  for f in messages where f.pathExtension=="rejoin"{
   guard let id=UUID(uuidString:f.deletingPathExtension().lastPathComponent),let i=items.firstIndex(where:{$0.id==id}),items[i].file==nil else{continue}
   if active[id] != nil{
    try? Data().write(to:f.deletingPathExtension().appendingPathExtension("need"));try? fm.removeItem(at:f);continue
   }
   items[i].sessionSource=true
   items[i].done=size(items[i].dir.appendingPathComponent("session.part"))
   if items[i].state.hasPrefix("登录已失效") || items[i].state=="会话中断，已保存断点" || items[i].state=="请在原网页重新发起此下载"{items[i].state="等待中"}
   try? fm.removeItem(at:f);save()
  }
  for f in messages where f.pathExtension=="act"{Glance.shared.act(f)}
  for f in messages where f.pathExtension=="json" {
   guard let id=UUID(uuidString:f.deletingPathExtension().lastPathComponent),let data=try? Data(contentsOf:f),let obj=try? JSONSerialization.jsonObject(with:data) as? [String:Any],let str=obj["url"] as? String,let u=URL(string:str),["http","https"].contains(u.scheme),u.host != nil,u.user==nil,u.password==nil,let name=obj["name"] as? String,!name.isEmpty,!name.hasPrefix("."),!name.contains("/"),!name.contains(":") else {try? fm.removeItem(at:f);continue}
   guard (try? fm.removeItem(at:f)) != nil else {continue}
   if items.contains(where:{$0.id==id}) {continue}
   var x=Item(id:id,url:u,name:Torrent.fit(name,230),count:conn(u),speedLimit:rate,sessionSource:obj["session"] as? Bool,browser:true,expected:obj["size"] as? Int64)
   if obj["video"] as? Bool == true && obj["stream"] as? Bool == true{x.stream=true;x.sessionSource=false;if let q=obj["quality"] as? Int,(1...16384).contains(q){x.quality=q}
    // 只接受 https 站点来源，不含路径和参数
    if let r=obj["referer"] as? String,r.range(of:#"^https://[a-z0-9.-]+/$"#,options:.regularExpression) != nil{x.referer=r}
    if u.host=="www.bilibili.com" || u.host?.hasSuffix(".bilibili.com")==true{x.tracks=Tracks(obj["tracks"])}
    if obj["tracks"] != nil,x.tracks==nil{replyBrowser(id,"cancel");continue}
   }
   if obj["pdf"] as? Bool==true,x.sessionSource==true{x.pdf=true}
   if let s=obj["from"] as? String,s.count<=2000,let u=URL(string:s),["http","https"].contains(u.scheme ?? ""),u.host != nil,u.user==nil{x.from=s}
   if caught(id,x){continue}
   if items.contains(where:{$0.url==u && $0.quality==x.quality && $0.state=="等待中 · 确认"}){
    replyBrowser(id,"cancel");continue
   }
   // 一次保存多个标签页时不逐个询问；只对扩展自己存好的网页文件有效
   if obj["quiet"] as? Bool==true,x.sessionSource==true,u.fragment?.hasPrefix("flux-file-")==true{x.set=Model.tabGroup();arrange(&x);enqueue(x);continue}
   if x.sessionSource==true || askBrowser || obj["force"] as? Bool == true || obj["direct"] as? Bool == true || items.contains(where:{$0.url==u}) {
    var draft=x;draft.state="等待中 · 确认"
    items.insert(draft,at:0);pending.append(draft);save()
   }else{arrange(&x);enqueue(x);progress(x.id,auto:true)}
  }
 }
 func save(){try? JSONEncoder().encode(items).write(to:db,options:.atomic)}
 var url:URL? {
  guard let u=URL(string:link.trimmingCharacters(in:.whitespacesAndNewlines)),["http","https","ftp","sftp"].contains(u.scheme?.lowercased()),u.host != nil,u.user==nil || u.scheme?.lowercased()=="sftp",u.password==nil else{return nil};return u
 }
 func add(_ edit:(inout Item)->Void={_ in}){
  let read=Links.read(link);link=read.url
  if let g=Magnet(link){addMagnet(g);link="";return}
  guard let url else{return}
  let s=url.lastPathComponent.replacingOccurrences(of:"/",with:"_").replacingOccurrences(of:":",with:"_")
  let stream=media || ["mpd","m3u8"].contains(url.pathExtension.lowercased()) || FileTools.tube(url)
  var base=s.isEmpty || s.hasPrefix(".") ? "download":String(s.prefix(100))
  // 图片地址⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠常把格式写在参数里
  if url.pathExtension.isEmpty,let f=URLComponents(url:url,resolvingAgainstBaseURL:false)?.queryItems?.first(where:{$0.name=="format"})?.value?.lowercased(),["jpg","jpeg","png","webp","gif"].contains(f){base+="."+f}
  let name=stream ? (base as NSString).deletingPathExtension+".mp4":base
  let item=Item(url:url,name:name.utf8.count>230 ? (stream ? "video.mp4":"download.bin"):name,count:conn(url),speedLimit:rate,scheduled:schedule ? when:nil,stream:stream)
  var entry=item;entry.queued=true;entry.queueName=selectedQueue;entry.referer=read.referer ?? batchFrom;if let n=read.name,!stream{entry.name=n};link="";media=false;edit(&entry);arrange(&entry);enqueue(entry)
 }
 func start(_ item:Item){
  let id=item.id
  guard let i=items.firstIndex(where:{$0.id==id}),active[id]==nil else{return}
  if item.state=="等待中 · 确认"{return}
  if fm.fileExists(atPath:item.dir.appendingPathComponent("session.auth").path){
   items[i].state="登录已失效，请在 Chrome 重新登录后从 Download Manager 扩展继续";save();return
  }
  if let r=Gate.shared.reason{items[i].state=r;items[i].queued=true;save();return}
  if Lives.shared.hold(items[i]){items[i].state=liveNote;items[i].queued=true;save();return}
  if let r=Holds.shared.reason(items[i]){items[i].state=r;items[i].queued=true;save();return}
  if active.count>=most || !room(item) {items[i].state="等待中";items[i].queued=true;save();return}
  items[i].scheduled=nil
  let w=Worker();w.basic=authorization[id]
  // 没有为本任务单独输入授权时，按「站点登录」匹配；HTTP 授权仅用于 HTTPS，FTP 登录经标准输入传给 curl
  if w.basic==nil,item.browser != true,let found=siteLogin(item.url){
   let (l,pw)=found
   let scheme=item.url.scheme?.lowercased()
   if scheme=="https"{w.basic=Data(("Authorization: Basic "+Data((l.user+":"+pw).utf8).base64EncodedString()+"\n").utf8)}
   if scheme=="sftp"{w.sshLogin=(l.user,pw)}
   if scheme=="ftp"{w.ftpLogin=Data(("user = \""+(l.user+":"+pw).replacingOccurrences(of:"\\",with:"\\\\").replacingOccurrences(of:"\"",with:"\\\"")+"\"\n").utf8)}
  }
  active[id]=w;items[i].attempted=Date();items[i].state="连接中";save()
  var last=Date(), previous:Int64 = -1, counted=item.done  // counted：已计入下载限额的字节，从任务已有进度起算
  let limit=cap(item)
  DispatchQueue.global().async{[self] in
   var job=item
   // 进度窗口里单独设置过限速的任务按自己的上限，其余任务跟随限速器
   if item.stream != true{job.speedLimit=limit}
   let result=Result{try w.run(job){done,total,n in
    DispatchQueue.main.async{[self] in
     guard let j=items.firstIndex(where:{$0.id==id}) else{return}
     let dt=Date().timeIntervalSince(last)
     if previous<0 || dt>=0.5 {
      if previous>=0{items[j].speed=max(0,Int64(Double(done-previous)/dt))}
      previous=done;last=Date()
     }
     countQuota(done-counted);counted=max(counted,done)
     items[j].done=done;items[j].total=total;items[j].state=item.torrent==true && total==0 ? "下载中 · 正在获取种子信息":item.stream==true ? (n==0 ? "下载中 · 正在合并":n==2 ? "下载中 · 正在录制直播":"下载中 · 视频") : n<0 ? "下载中 · "+phase(n):phase(n)
    }
   }}
   DispatchQueue.main.async{[self] in
    completed(item,result)
   }
  }
 }
 func completed(_ item:Item,_ result:Result<URL,Error>){
    let id=item.id
    active[id]=nil
    // 下载途中被移出列表的，停下以后把分段也清掉
    guard let j=items.firstIndex(where:{$0.id==id}) else{try? fm.removeItem(at:item.dir);return}
    items[j].speed=0
    switch result{
    case .success(let file):authorization[id]=nil;items[j].file=file;items[j].finished=Date();if item.torrent==true || item.gallery==true || file.hasDirectoryPath{items[j].name=file.lastPathComponent;items[j].done=items[j].total}else{items[j].done=size(file);items[j].total=size(file)};items[j].state=Gallery.partial.remove(id)==nil ? "已完成":"已完成 · 有的图片没有下载成功";items[j].mark=Marks.take(id) ?? items[j].mark;if prefs.sound,!Quiet.shared.on{playSound(prefs.doneSound ?? "Glass")}
     if Quiet.shared.keep(items[j],true) || !prefs.completed{close(id)}else if windows[id]==nil{progress(id)}
     scan(id,file);if item.pdf==true{printed(id)}else{settle(id)};Seeds.shared.start(id);announce(items[j],true);wrapUp(id,file)
    case .failure(let e):
     items[j].state=e is CancellationError ? (quotaPaused.remove(id) != nil ? quotaNote:Holds.shared.note(id) ?? Gate.shared.note(id) ?? "已暂停"):e.localizedDescription
     let held = !(e is CancellationError) && (Holds.shared.failed(&items[j]) || Link.shared.hold(items[j],e.localizedDescription));if held,!Holds.mine(items[j].state){items[j].state=Link.shared.online ? retryHead+items[j].state.trimmingCharacters(in:.whitespacesAndNewlines):waitNote}
     if !(e is CancellationError),!held{announce(items[j],false)}
     if !(e is CancellationError),!held,prefs.sound,!Quiet.shared.on{playSound(prefs.failSound ?? "Basso")}
     if e is CancellationError && item.browser==true{
      let base=root.appendingPathComponent("Inbox/"+id.uuidString)
      if fm.fileExists(atPath:base.appendingPathExtension("need").path){
       items[j].sessionSource=true
       try? Data().write(to:base.appendingPathExtension("hold"))
      }else if item.attempted==nil{replyBrowser(id,"pause")}
     }
    }
    save()
 }
}
let soundNames=["Glass","Hero","Ping","Pop","Purr","Submarine","Tink","Basso","Funk","Sosumi"]
let categories=["压缩文件","文档","音乐","程序","视频","常规"]
let categoryIcons=["archivebox.fill","doc.text.fill","music.note","app.fill","film.fill","folder.fill"]
func classify(_ name:String)->String {
 let ext=(name as NSString).pathExtension.lowercased()
 for (i,list) in ["zip 7z rar gz tgz tar bz2 xz","pdf txt doc docx xls xlsx csv ppt pptx epub md","mp3 aac wav m4a flac ogg","dmg pkg exe msi app iso","mov mp4 mkv m4v webm avi flv m3u8 mpd"].enumerated() where list.split(separator:" ").contains(Substring(ext)){return categories[i]}
 return "常规"
}
func chooseDir(_ current:URL)->URL? {
 let panel=NSOpenPanel();panel.canChooseDirectories=true;panel.canChooseFiles=false
 panel.canCreateDirectories=true;panel.directoryURL=current
 return panel.runModal() == .OK ? panel.url:nil
}
extension Model {
 // auto⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠：开始下载时自动弹出，遵循「下载进度窗口」选项；用户主动打开时总是显示
 func progress(_ id:UUID,auto:Bool=false){
  guard let x=items.first(where:{$0.id==id}) else{return}
  if x.file != nil && !prefs.completed{return}
  if auto && x.file==nil && prefs.progressView=="不显示"{return}
  if let w=windows[id],w.isVisible || w.isMiniaturized {if !auto{w.deminiaturize(nil);w.makeKeyAndOrderFront(nil)};return}
  let w=NSWindow(contentViewController:NSHostingController(rootView:Transfer(m:self,id:id)))
  w.styleMask=[.titled,.closable,.miniaturizable]
  w.isReleasedWhenClosed=false;w.title=x.name
  w.center()
  _ = NotificationCenter.default.addObserver(forName:NSWindow.willCloseNotification,object:w,queue:.main){[weak self,weak w] _ in
   if let w,self?.windows[id] === w{self?.active[id]?.stop();self?.windows[id]=nil}
  }
  windows[id]=w
  if auto && x.file==nil && prefs.progressView=="最小化"{w.orderFront(nil);w.miniaturize(nil)}else{w.makeKeyAndOrderFront(nil)}
 }
 func close(_ id:UUID){windows.removeValue(forKey:id)?.close()}
 func acceptLinks(_ raw:String){
  let one=Links.command(raw) != nil,text=one ? raw:Links.lines(raw).map{Links.command($0)==nil ? Links.plain($0):$0}.joined(separator:"\n")
  if one{guard page.isEmpty else{return};media=false;link=raw;info();return}
  if openTorrent(text){return}
  let links=text.components(separatedBy:.newlines).map{$0.trimmingCharacters(in:.whitespaces)}.filter{if Links.command($0) != nil{return true};if let u=URL(string:$0){return ["http","https"].contains(u.scheme) && u.host != nil};return false}
  guard !links.isEmpty,page.isEmpty else{return}
  if links.count==1{media=false;link=links[0];info()}else{batch=links.joined(separator:"\n");page="批量下载"}
 }
 func newURL(){
  clearAuth();editing=nil;media=false;link=prefs.clip ? (NSPasteboard.general.string(forType:.string) ?? ""):""
  if url==nil,Magnet(link)==nil,Links.read(link).url==link{link=""};page="添加 URL"
 }
 func info(_ item:Item?=nil){
  linkFrom=nil;newTag="";hushed=item?.hush==true;var named:String?
  if item==nil,incoming==nil{let r=Links.read(link);link=r.url;linkFrom=r.referer;named=r.name}
  if item==nil,openTorrent(link) || (incoming==nil && !media && openListing(link)){return}
  video=item.map{$0.options ?? VideoOptions()} ?? freshVideo
  if item==nil,let u=url,FileTools.room(u){video.wait=true}
  if let x=item,x.torrent==true{progress(x.id);return}
  editing=item?.id
  if item != nil{clearAuth()}
  if let x=item {link=x.url.absoluteString;media=x.stream==true}
  guard let u=url else{return}
  if auth{authURL=u}
  media=media || ["m3u8","mpd"].contains(u.pathExtension.lowercased()) || item==nil && incoming==nil && !auth && FileTools.tube(u)
  let raw=u.lastPathComponent.replacingOccurrences(of:"/",with:"_").replacingOccurrences(of:":",with:"_")
  let base=raw.isEmpty || raw.hasPrefix(".") || raw.utf8.count>220 ? "download":raw
  filename=item?.name ?? named.map{media ? ($0 as NSString).deletingPathExtension+".mp4":$0} ?? (media ? (base as NSString).deletingPathExtension+".mp4":base)
  kind=item?.kind ?? group(filename,u);note=item?.note ?? ""
  folder=item?.file?.deletingLastPathComponent() ?? item?.folder ?? home(kind,u)
  page=item==nil ? "下载文件信息":"文件属性"
  mirrorText=(item?.mirrors ?? []).map(\.absoluteString).joined(separator:" ")
  rememberDir=false;probed=""
  if item==nil{arrangeDraft()}
  if item==nil && incoming==nil && !auth && u.scheme?.lowercased() != "sftp"{
   probeSize(u)
   // 是网页的话，多半是想要里面的视频
   if !media{let p=prefs;DispatchQueue.global(qos:.userInitiated).async{if Self.webPage(u,p){DispatchQueue.main.async{if self.page=="下载文件信息",self.editing==nil,self.incoming==nil,self.url==u,!self.auth{self.media=true}}}}}
  }
 }
 func defaultDir(_ kind:String)->URL{
  if prefs.autoClassify,let path=store.string(forKey:"dir-"+kind){return URL(fileURLWithPath:path)}
  return URL(fileURLWithPath:prefs.directory)
 }
 var valid:Bool {(!media || video.valid) && authValid && (!auth || ((authURL==url || editing != nil) && !media)) && url != nil && !filename.isEmpty && !filename.hasPrefix(".") && !filename.contains("/") && !filename.contains(":") && filename.utf8.count<241}
 func submit(_ later:Bool){
  guard valid,let url else{return}
  rememberVideo()
  if rememberDir && editing==nil && folder != placed{store.set(folder.path,forKey:"dir-"+kind)}
  // 重复链接给出选择，不静默新增
  if editing==nil,let old=items.first(where:{$0.url==url && $0.quality==incoming?.quality && $0.id != incoming?.id && $0.state != "等待中 · 确认"}){
   let a=NSAlert();a.messageText=tr("此链接已在下载列表中");a.informativeText="“\(old.name)”    "+tr(old.status)
   a.addButton(withTitle:tr("以编号文件名添加"));a.addButton(withTitle:tr(old.file != nil ? "显示已有文件":"继续已有任务"));a.addButton(withTitle:tr("取消"))
   switch a.runModal(){
   case .alertFirstButtonReturn:break
   case .alertSecondButtonReturn:
    // 用刚点击得到的新地址续传旧任务；不是同一文件就从头下载
    if old.file==nil,active[old.id]==nil,let fresh=incoming?.tracks,let i=items.firstIndex(where:{$0.id==old.id}){
     if items[i].tracks?.names != fresh.names{try? fm.removeItem(at:old.dir);items[i].done=0}
     items[i].tracks=fresh;save()
    }
    if incoming != nil{dismiss()}
    filter=0;category="";query="";selected=[old.id]
    if old.file != nil{info(old)}else{page="";link="";editing=nil;media=false;resume([old])}
    return
   default:return
   }
  }
  if renewOld(url){return}
  if let id=editing,let i=items.firstIndex(where:{$0.id==id}){
   if items[i].file==nil && active[id]==nil {
    let web=["http","https"],plain=items[i].stream != true && !media && items[i].sessionSource != true && web.contains(url.scheme?.lowercased() ?? "") && web.contains(items[i].url.scheme?.lowercased() ?? "")
    if items[i].url != url,items[i].sessionSource==true{items[i].sessionSource=nil;items[i].browser=nil}
    items[i].mirrors=plain ? parseMirrors(mirrorText,url):nil
    if plain{if items[i].url != url{items[i].expected=nil}}
    else if items[i].url != url || (items[i].stream==true) != media {try? fm.removeItem(at:items[i].dir);items[i].done=0;items[i].expected=nil}
    if items[i].url != url{authorization[id]=nil}
    if auth,!login.isEmpty,url.scheme?.lowercased()=="https"{authorization[id]=Data(("Authorization: Basic "+Data((login+":"+password).utf8).base64EncodedString()+"\n").utf8)}
    if items[i].url != url{items[i].quality=nil;items[i].referer=nil;items[i].tracks=nil}
    let fresh=media && !video.empty ? video:nil;if items[i].options != fresh{try? fm.removeItem(at:items[i].dir);items[i].done=0;items[i].options=fresh}
    clearAuth();items[i].url=url;items[i].name=filename;items[i].folder=folder;items[i].stream=media
   }
   items[i].category=kind;items[i].note=note;items[i].hush=hushed ? true:nil;save()
  }else{
   var target=selectedQueue
   if later,prefs.askQueue==true && queueNames.count>1{
    let a=NSAlert();a.messageText=tr("加入哪个下载队列？");a.addButton(withTitle:tr("确定"));a.addButton(withTitle:tr("取消"))
    let pop=NSPopUpButton(frame:NSRect(x:0,y:0,width:240,height:26));pop.addItems(withTitles:queueNames.map(tr));pop.selectItem(at:queueNames.firstIndex(of:selectedQueue) ?? 0);a.accessoryView=pop
    guard a.runModal() == .alertFirstButtonReturn,queueNames.indices.contains(pop.indexOfSelectedItem) else{return}
    target=queueNames[pop.indexOfSelectedItem]
   }
   let deferredBrowser=(later || media) ? incoming?.id:nil
   var x=Item(url:url,name:filename,count:conn(url),speedLimit:rate,scheduled:schedule && later ? when:nil,stream:media)
   if let draft=incoming{
    items.removeAll{$0.id==draft.id};x.id=draft.id;x.browser=true;x.sessionSource=draft.sessionSource;x.expected=draft.expected;x.quality=draft.url==url ? draft.quality:nil;x.referer=draft.url==url ? draft.referer:nil;x.tracks=draft.url==url ? draft.tracks:nil;x.pdf=draft.pdf;x.from=draft.from;incoming=nil
   }
   x.folder=folder;x.note=note;x.category=kind;x.hush=hushed ? true:nil;if !newTag.isEmpty,editing==nil{x.tags=[newTag]};if x.browser != true,x.referer==nil{x.referer=linkFrom}
   if media,x.tracks==nil,!video.empty{x.options=video}
   if x.browser != true,!media,!auth{x.mirrors=parseMirrors(mirrorText,url)}
   if later{
    // 见 README
    x.queueName=target
   };x.queued=later;if later && !schedule{x.state="已暂停"}
   filter=0;category="";projectOnly=false;queueOnly=false;query="";selected=[x.id]
   associate(x.id)
   if later,ready?.lastPathComponent=="session.data"{
    x.sessionSource=true;ready=nil;preview=nil;staged=""
   }
   if let w=preview,x.browser==true,!later,!media{
    x.state="连接中";x.added=Date();x.attempted=Date();active[x.id]=w;preview=nil;items.insert(x,at:0);save()
    if let url=ready{ready=nil;previewReady(x,w,.success(url))}
   }else{
    if preview != nil,x.browser==true{
     let oldDir=x.dir
     discardPreview()
     if ready != nil{try? fm.removeItem(at:oldDir);ready=nil}
     else{x.id=UUID();selected=[x.id]}
    }
    enqueue(x)
   }
   if let id=deferredBrowser,let data=try? Data(contentsOf:db),let saved=try? JSONDecoder().decode([Item].self,from:data),saved.contains(where:{$0.id==x.id && $0.state != "等待中 · 确认"}){replyBrowser(id,"later")}
   if !later {DispatchQueue.main.asyncAfter(deadline:.now()+0.2){self.progress(x.id,auto:true)}}
  }
  page="";link="";editing=nil;media=false
 }
 func resume(_ list:[Item]){
  if let r=Holds.shared.rush,!list.contains(where:{$0.id==r}){Holds.shared.calm()}
  for x in list where x.file==nil && active[x.id]==nil {
   if let i=items.firstIndex(where:{$0.id==x.id}){items[i].queueRetries=nil;items[i].scheduled=nil}
   start(x)
  }
  if list.count==1,let x=list.first{progress(x.id,auto:true)}
 }
 func pause(_ list:[Item]){
  quotaPaused.subtract(list.map(\.id))
  for x in list {
   if let w=active[x.id]{w.stop()}
   else if x.waiting,let i=items.firstIndex(where:{$0.id==x.id}){items[i].state="已暂停"}
  };save()
 }
 func remove(_ list:[Item]){
  let ids=Set(list.filter{active[$0.id]==nil}.map(\.id))
  guard !ids.isEmpty else{return}
  let a=NSAlert();a.messageText=tr("删除 \(ids.count) 条下载记录？");a.informativeText=tr("未完成的分片会一并移除。已保存的文件将保留。")
  a.addButton(withTitle:tr("删除"));a.addButton(withTitle:tr("取消"))
  guard a.runModal() == .alertFirstButtonReturn else{return}
  for x in items where ids.contains(x.id){replyBrowser(x.id,"cancel");authorization[x.id]=nil;close(x.id);try? fm.removeItem(at:x.dir)}
  items.removeAll{ids.contains($0.id)};selected.subtract(ids);save()
 }
}
struct Transfer:View{
 @ObservedObject var m:Model
 let id:UUID
 var body:some View{
  if let x=m.items.first(where:{$0.id==id}){
   VStack(alignment:.leading,spacing:12){
    if let file=x.file{
     Label("下载完成",systemImage:"checkmark.circle.fill").font(.title2).foregroundStyle(.green)
     Text(tr(bytes(x.done)+"（\(x.done) 字节）"))
     Text("来源").bold();Text(x.url.absoluteString).lineLimit(2).textSelection(.enabled)
     Text("保存到").bold();Text(file.path).textSelection(.enabled)
     Divider()
     HStack{Button("打开"){NSWorkspace.shared.open(file);m.close(id)}
      Button("打开方式…"){
       let p=NSOpenPanel();p.directoryURL=URL(fileURLWithPath:"/Applications");p.allowedContentTypes=[.application];p.prompt=tr("打开")
       if p.runModal() == .OK,let app=p.url{NSWorkspace.shared.open([file],withApplicationAt:app,configuration:NSWorkspace.OpenConfiguration());m.close(id)}
      }
      Button("打开文件夹"){NSWorkspace.shared.activateFileViewerSelecting([file]);m.close(id)}
      Spacer();Button("关闭"){m.close(id)}.keyboardShortcut(.defaultAction)}
     Toggle("不再显示此对话框",isOn:Binding(get:{!m.prefs.completed},set:{m.prefs.completed = !$0;m.storePrefs()})).font(.caption)
    }else{
     Text("下载状态").bold()
     Text(x.url.absoluteString).lineLimit(1).truncationMode(.middle).foregroundStyle(.blue).textSelection(.enabled)
     Grid(alignment:.leading,horizontalSpacing:28,verticalSpacing:6){
      GridRow{Text("状态");Text(trBrowser(x.state)).foregroundStyle(.blue).lineLimit(2)}
      GridRow{Text("文件大小");Text(tr(x.sizeText))}
      GridRow{Text("已下载");Text(bytes(x.done)+(x.total>0 ? "    "+tr(x.status):""))}
      GridRow{Text("传输速度");Text(tr(bytes(x.speed)+"/秒"))}
      if x.stream != true{GridRow{Text("断点续传");Text(tr((try? String(contentsOf:x.dir.appendingPathComponent("resume"),encoding:.utf8)) ?? "检测中"))}}
      GridRow{Text("剩余时间");Text(x.remaining.isEmpty ? tr("未知"):x.remaining)}
      GridRow{Text("保存到");Text((x.folder ?? downloads).appendingPathComponent(x.name).path).lineLimit(1).truncationMode(.middle)}
     }
     if let r=x.state.range(of:"正在合并 "),let n=Double(x.state[r.upperBound...].dropLast()){ProgressView(value:min(1,n/100)).accessibilityLabel(x.name)}else if x.total>0 {ProgressView(value:min(1,Double(x.done)/Double(x.total))).accessibilityLabel(x.name)}else{ProgressView().progressViewStyle(.linear)}
     HStack{
      Button(m.detail ? "隐藏详情 ≪":"显示详情 ≫"){m.detail.toggle()}
      Spacer()
      if x.stream != true && x.sessionSource != true{
       Picker("限速",selection:Binding(get:{x.speedLimit ?? 0},set:{m.setLimit(id,$0)})){Text(m.prefs.limiterOn==true ? "跟随限速器（\(m.prefs.limiterRate ?? 2) MiB/s）":"不限速").tag(0);ForEach([1,2,5,10,20,50],id:\.self){Text("\($0) MiB/s").tag($0)}}.frame(width:m.prefs.limiterOn==true ? 230:translated ? 230:150)
      }
      if x.state.contains("正在录制直播"){Button("停止录制并保存"){m.active[id]?.finishRecording()}}
      if Theater.fits(x){Button("边下边看"){Theater.show(x)}}
      if x.done>0,!["已暂停","等待中"].contains(x.state),!x.state.hasPrefix(catchNote),m.pageOf(x) != nil{Button("打开原网页重新获取地址"){m.catchAgain(x)}}
      if m.active[id] != nil {Button("暂停"){m.pause([x])}}else{Button("继续"){m.resume([x])}}
      Button("取消"){m.pause([x]);m.close(id)}
     }
     if m.detail {
      Divider();SpeedCurve(m:m,id:id)
      if x.torrent==true{Text(torrentNote)}else if x.stream==true{Text("分段视频没有固定大小，总大小按已下载的分段估算")}else{
       TimelineView(.periodic(from:.now,by:0.6)){_ in
        if let map=MapState.read(x.dir),x.total>0{
         GeometryReader{g in
          ZStack(alignment:.leading){
           Color.track
           ForEach(map.ranges.indices,id:\.self){j in
            let r=map.ranges[j]
            let scale=g.size.width/Double(max(1,x.total))
            Color.blue.frame(width:Double(r[1]-r[0])*scale).overlay(alignment:.leading){Color.red.frame(width:1)}.offset(x:Double(r[0])*scale)
           }
          }
         }.frame(height:18)
         Text("动态分段    活动连接 \(map.active.count)    已拆分 \(map.splits) 次    重试 \(map.retries ?? 0) 次    平均 \(bytes(map.average ?? 0))/秒").font(.caption)
         ScrollView{VStack{ForEach(map.active.sorted(),id:\.self){i in
          if map.ranges.indices.contains(i){
           HStack{Text("#\(i+1)");Spacer();Text(bytes(map.ranges[i][1]-map.ranges[i][0]));Spacer();Text(tr(bytes(map.speeds[String(i)] ?? 0)+"/秒"))}
          }
         }}}.frame(height:80)
         Origins(list:map.sources ?? [])
        }else{
        let n=max(1,Int((try? String(contentsOf:x.dir.appendingPathComponent("blocks"),encoding:.utf8)) ?? "1") ?? 1)
        let parts=min(512,n)
        HStack(spacing:1){
         ForEach(0..<parts,id:\.self){i in
          let got=size(x.dir.appendingPathComponent("part\(i)"))+size(x.dir.appendingPathComponent("incoming\(i)"))
          let ratio=min(1,Double(got)/Double(max(1,x.total/Int64(parts))))
          GeometryReader{g in Color.track.overlay(alignment:.leading){Color.blue.frame(width:g.size.width*ratio)}}
         }
        }.frame(height:18)
        Text("分段进度    \(parts) 个分片    最多 \(x.count) 个连接").font(.caption)
        }
       }
      }
     }
    }
   }.font(.system(size:13*zoom)).controlSize(zoom>1.2 ? .large:.regular).padding(16).frame(width:(translated ? 690:510)*zoom,alignment:.leading).fixedSize(horizontal:false,vertical:true).background(Color.pane).directed()
  }
 }
}
struct Dialog:View{
 @ObservedObject var m:Model
 var locked:Bool{if let id=m.editing{return m.active[id] != nil || m.items.first(where:{$0.id==id})?.file != nil};return false}
 var body:some View{
  VStack(alignment:.leading,spacing:14){
   Text(tr(m.page)).font(.headline)
   Divider()
   switch m.page {
   case "添加 URL":
    HStack(alignment:.top,spacing:14){
     VStack(alignment:.leading,spacing:8){
      HStack{Text("地址");TextField("https://",text:$m.link).accessibilityLabel(tr("地址"));Menu{ForEach(Array(m.items.prefix(15))){x in Button(x.name){m.link=x.url.absoluteString;m.clearAuth()}}}label:{Image(systemName:"chevron.down").accessibilityLabel(tr("下载列表"))}.menuStyle(.borderlessButton).menuIndicator(.hidden).frame(width:20)}
      Toggle("使用授权",isOn:$m.auth)
      HStack{Text("用户名");TextField("",text:$m.login).accessibilityLabel(tr("用户名"));Text("密码");SecureField("",text:$m.password).accessibilityLabel(tr("密码"))}.disabled(!m.auth)
      if m.auth{Text("仅 HTTPS 普通文件，Basic 授权仅用于此任务，退出后清除。").font(.caption)}
     }
     VStack{Button("确定"){m.info()}.disabled((m.url==nil || !m.authValid) && Magnet(m.link)==nil && Links.read(m.link).url==m.link).keyboardShortcut(.defaultAction);cancel}.frame(width:82)
    }
   case "下载文件信息","文件属性":
    Grid(alignment:.leading,horizontalSpacing:12,verticalSpacing:12){
     GridRow{Text("URL");TextField("地址",text:$m.link).disabled(locked || m.incoming != nil || m.auth)}
     if !m.media,m.incoming==nil,!m.auth,!locked || m.editing.flatMap({id in m.items.first{$0.id==id}})?.mirrors != nil{GridRow{Text("其他地址");TextField("可不填。同一文件的其他下载地址，用空格分隔",text:$m.mirrorText,axis:.vertical).lineLimit(1...3).help("可不填。同一文件的其他下载地址，用空格分隔").disabled(locked)}}
     GridRow{Text("分类");Picker("",selection:$m.kind){ForEach(m.groups,id:\.self){Text(tr($0))}}.labelsHidden().accessibilityLabel(tr("分类")).frame(width:180).onChange(of:m.kind){_,k in if !locked{m.folder=m.home(k,m.url)}}}
     GridRow{Text("另存为");HStack{TextField("文件名",text:$m.filename);Button("浏览…"){if let d=chooseDir(m.folder){m.folder=d}}}.disabled(locked)}
     GridRow{Text("目录");Text(m.folder.path).lineLimit(1).truncationMode(.middle).foregroundStyle(.secondary)}
     GridRow{Text("大小");Text(tr(m.sizeText))}
     if m.page=="文件属性",let id=m.editing,let x=m.items.first(where:{$0.id==id}){
      GridRow{Text("状态");Text(trBrowser(x.status))}
      if x.file==nil && x.browser != true{GridRow{Text("登录");HStack{Toggle("使用授权",isOn:$m.auth);TextField("用户名",text:$m.login).frame(width:120);SecureField("密码",text:$m.password).frame(width:120)}.disabled(m.active[id] != nil)}}
     }
     if m.editing==nil{TagField(m:m)}
     GridRow{Text("描述");TextField("",text:$m.note).accessibilityLabel(tr("描述"))}
    }
    SeenHint(m:m)
    if m.zipLink{Button("只下载其中几个文件…"){m.openZip()}}
    if m.auth{Text("已选择本次授权。如需视频合并，请取消并重新添加无授权链接。").font(.caption)}
    if m.incoming != nil{HStack{if m.incoming?.sessionSource==true{Text("网页文件")}else{Button(trBrowser("改用 Chrome 下载")){m.dismiss(true)}};Text(tr(m.staged)).lineLimit(1).font(.caption).foregroundStyle(.secondary)}}
    Toggle("下载网页里的视频，或 m3u8、mpd 链接",isOn:$m.media).disabled(locked).onChange(of:m.media){_,v in if v && !m.filename.lowercased().hasSuffix(".mp4"){m.filename=(m.filename as NSString).deletingPathExtension+".mp4"}}
    if m.media,!locked,m.incoming?.tracks==nil{VideoFields(m:m)}
    if m.editing==nil || !locked{HushField(m:m)}
    if translated,m.editing==nil{Toggle("记住此分类的保存目录",isOn:$m.rememberDir)}
    HStack{
     if !translated,m.editing==nil{Toggle("记住此分类的保存目录",isOn:$m.rememberDir)}
     if let id=m.editing,let f=m.items.first(where:{$0.id==id})?.file{
      Button("打开"){NSWorkspace.shared.open(f)}
      Button("打开文件夹"){NSWorkspace.shared.activateFileViewerSelecting([f])}
     }
     Spacer()
     if m.editing==nil{Button("稍后下载"){m.submit(true)}.disabled(!m.valid || (m.incoming?.sessionSource==true && m.ready==nil))}
     Button(m.editing==nil ? "开始下载":"确定"){m.submit(false)}.keyboardShortcut(.defaultAction).disabled(!m.valid)
     cancel
    }
   case "添加分类","编辑分类":
    TextField("分类名称",text:$m.newGroup)
    TextField("扩展名，以空格分隔",text:$m.newTypes)
    TextField("只把以下网站的文件放入此分类（空格分隔，留空表示所有网站）",text:$m.newSites)
    HStack{Text(m.newFolder.path).lineLimit(1);Spacer();Button("浏览…"){if let d=chooseDir(m.newFolder){m.newFolder=d}}}
    HStack{
     if !m.oldGroup.isEmpty{Button("移除分类，保留文件"){m.storeGroup(true)}}
     Spacer();Button("确定"){m.storeGroup(false)}.disabled(m.newGroup.trimmingCharacters(in:.whitespaces).isEmpty || (m.newGroup != m.oldGroup && m.groups.contains(m.newGroup)));cancel
    }
   case "选项":Advanced(m:m)
   case "更新":UpdatePage(m:m)
   case "按分类处理":AfterPage(m:m)
   case "批量改名":RenamePage(m:m)
   case "拼接编号分段":CutPage(m:m)
   case "下载图集":AlbumPage(m:m)
   case "下载系统文件":SystemPage(m:m)
   case "在电视和平板上看":ShelfPage(m:m)
   case "不连接的 IP":DenyPage(m:m)
   case "合成有声书":BookPage(m:m)
   case "自动上传":DepotPage(m:m)
   case "快速操作":PalettePage(m:m)
   case "快捷键":HotKeyPage(m:m)
   case "标签":TagPage(m:m)
   case "校验值":SumPage(m:m)
   case "字幕工具":SubtitlePage(m:m)
   case "剪辑":EditPage(m:m)
   case "搜索字幕":TalkPage(m:m)
   case "手机播客":CastPage(m:m)
   case "编辑歌曲信息":SongPage(m:m)
   case "NAS":NasPage(m:m)
   case "检查连接":CheckupPage(m:m)
   case "翻译字幕":TranslatePage(m:m)
   case "制作种子":MakerPage(m:m)
   case "附近的设备":NearbyPage(m:m)
   case "连接浏览器":ConnectChrome(m:m)
   case "站点抓取器":Spider(m:m)
   case "新建队列":
    TextField("队列名称",text:$m.newQueue)
    HStack{Spacer();Button("确定"){m.createQueue()}.keyboardShortcut(.defaultAction).disabled(m.newQueue.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty || m.queueNames.contains(m.newQueue.trimmingCharacters(in:.whitespacesAndNewlines)));cancel}
   case "计划任务":
    Picker("下载队列",selection:Binding(get:{m.selectedQueue},set:{m.chooseQueue($0)})){ForEach(m.queueNames,id:\.self){Text(tr($0))}}
    Stepper("同时下载的文件数    \(m.limit)",value:$m.limit,in:1...8)
    Toggle("在指定时间开始所选队列",isOn:$m.schedule)
    DatePicker("开始时间",selection:$m.when).disabled(!m.schedule)
    Toggle("在指定时间停止队列",isOn:$m.endEnabled)
    DatePicker("停止时间",selection:$m.endTime).disabled(!m.endEnabled)
    WeekOptions(m:m)
    Picker("队列完成后",selection:Binding(get:{m.doneActions[m.selectedQueue] ?? "无"},set:{m.doneActions[m.selectedQueue]=$0;store.set(m.doneActions,forKey:"queueDone")})){ForEach(["无","让 Mac 睡眠","退出 Download Manager","关闭计算机"],id:\.self){Text(tr($0))}}
    Text("下载顺序（上方先开始）").font(.caption)
    List{ForEach(m.queueOrder(m.selectedQueue)){x in HStack{Text(x.name).lineLimit(1);Spacer();Text(tr(x.status)).foregroundStyle(.secondary);Button("↑"){m.moveInQueue(x,true)}.accessibilityLabel(tr("在队列中上移")+", "+x.name);Button("↓"){m.moveInQueue(x,false)}.accessibilityLabel(tr("在队列中下移")+", "+x.name)}}}.frame(height:110)
    Text("应用需保持打开。只安排标为 Q 的任务。失败的文件每 30 秒移到队尾重试，最多 5 次。").foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
    HStack{Spacer();Button("确定"){
     m.stops[m.selectedQueue]=m.endEnabled ? m.endTime:nil
     store.set(m.stops,forKey:"queueStops")
     m.queueStop=nil;store.removeObject(forKey:"queueStop")
     for i in m.items.indices where m.items[i].inQueue && m.items[i].queue==m.selectedQueue && m.active[m.items[i].id]==nil{
      m.items[i].queued=true;m.items[i].scheduled=m.schedule ? m.when:nil
      if m.schedule{m.items[i].state="等待中"}
     };m.save();m.page=""
    }.disabled(m.endEnabled && m.endTime <= (m.schedule ? m.when:Date())).keyboardShortcut(.defaultAction);cancel}
   case "告诉朋友":
    FriendPage(m:m)
   case "批量下载":
    Text("每行一个 HTTP、HTTPS 或 FTP 链接")
    TextEditor(text:$m.batch).frame(height:140).border(.gray)
    Text("有编号的可以写成 [001-100] 或 [a-z]，一次最多 1000 个").font(.caption).foregroundStyle(.secondary)
    SizeList(m:m)
    NamingFields(old:Series.lines(m.batch).map(Model.guess))
    HStack{Text("分组");GroupField()}
    HStack{Spacer();Button("加入队列"){m.addBatch()}.keyboardShortcut(.defaultAction);cancel}
   case "BT 下载":TorrentPage(m:m)
   case "网站规则":RulesPage(m:m)
   case "分时段限速":PlanPage(m:m)
   case "手机和命令行":ControlPage(m:m)
   case "从链接选择文件":ListingPage(m:m)
   case "插件":PluginPage(m:m)
   case "自动命名":NamePage(m:m)
   case "订阅":FeedsPage(m:m)
   case "下载统计":StatsPage(m:m)
   case "重复文件":DoublesPage(m:m)
   case "关于 Download Manager":About();ok
   default:EmptyView()
   }
  }.font(.system(size:13*zoom)).controlSize(zoom>1.2 ? .large:.regular).background(QuitFree()).padding(20).frame(width:(m.page=="选项" || m.page=="站点抓取器" || m.page=="添加 URL" ? (translated ? 760:650):580)*zoom).background(Color.pane).directed()
 }
 var cancel:some View{Button("取消"){m.dismiss()}.keyboardShortcut(.cancelAction)}
 var ok:some View{HStack{Spacer();Button("确定"){m.page=""}.keyboardShortcut(.defaultAction)}}
}
let classicImages:[String:NSImage]={
 var icons=[String:NSImage]()
 for name in ["添加 URL","继续","停止","全部停止","删除","删除已完成","选项","计划任务","开始队列","停止队列","站点抓取","告诉朋友"]{
  icons[name]=NSImage(contentsOf:(Bundle.main.resourceURL ?? Bundle.main.bundleURL).appendingPathComponent(name+".png"))
 }
 return icons
}()
struct Panel:View{
 @ObservedObject var m=model
 @Environment(\.openWindow) var openWindow
 let headings=["文件名","Q","大小","状态","描述","传输速度","最后尝试日期","添加日期","剩余时间","保存到"]
 var columns:[Int]{headings.indices.filter{$0==0 || !m.hiddenColumns.contains($0)}}
 // 开关与每⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠个任务的速度上限
 var limiterMenu:some View{
  Menu("限速器"){
   Toggle("开启限速器",isOn:Binding(get:{m.prefs.limiterOn ?? false},set:{m.prefs.limiterOn=$0;m.applyLimiter()}))
   Picker("每个任务的速度上限",selection:Binding(get:{m.prefs.limiterRate ?? 2},set:{m.prefs.limiterRate=$0;if m.prefs.limiterOn==true{m.applyLimiter()}else{m.storePrefs()}})){ForEach([1,2,5,10,20,50],id:\.self){Text("\($0) MiB/s").tag($0)}}
  }
 }
 var columnMenu:some View{
  Menu("选择列"){
   ForEach(1..<headings.count,id:\.self){i in
    Toggle(tr(headings[i]),isOn:Binding(get:{!m.hiddenColumns.contains(i)},set:{v in if v{m.hiddenColumns.remove(i)}else{m.hiddenColumns.insert(i)};m.storeLayout()}))
   }
  }
 }
 var toolMenu:some View{
  Menu("工具栏"){
   Toggle("显示文字",isOn:Binding(get:{m.labels},set:{m.labels=$0;m.storeLayout()}))
   Divider()
   ForEach(classicImages.keys.sorted(),id:\.self){k in
    Toggle(tr(k),isOn:Binding(get:{!m.hiddenTools.contains(k)},set:{v in if v{m.hiddenTools.remove(k)}else{m.hiddenTools.insert(k)};m.storeLayout()}))
   }
  }
 }
 func grip(_ i:Int)->some View{
  Rectangle().fill(Color.clear).frame(width:8).overlay{Divider()}.contentShape(Rectangle())
   .gesture(DragGesture(minimumDistance:2,coordinateSpace:.global).onChanged{v in
    let base=m.resizeBase ?? m.widths[i];m.resizeBase=base
    m.widths[i]=min(1200,max(i==1 ? 24:55,base+(rightToLeft ? -1:1)*v.translation.width))
   }.onEnded{_ in m.resizeBase=nil;m.storeLayout()})
 }
 var canStart:Bool{m.chosen.contains{$0.file==nil && m.active[$0.id]==nil}}
 var canStop:Bool{m.chosen.contains{$0.waiting || m.active[$0.id] != nil}}
 @ViewBuilder func tool(_ title:String,_ icon:String,_ color:Color,_ enabled:Bool=true,_ action:@escaping()->Void)->some View{
  if !m.hiddenTools.contains(title){Button(action:action){VStack(spacing:4){
   if let img=classicImages[title]{
    Image(nsImage:img).resizable().interpolation(.high).scaledToFit().frame(width:(m.prefs.compact ? 23:37)*zoom,height:(m.prefs.compact ? 23:37)*zoom).saturation(enabled ? 1:0).opacity(enabled ? 1:0.47)
   }else{Image(systemName:icon).foregroundStyle(color)}
   if m.labels{Text(tr(title)).font(.system(size:(translated ? 11:12)*zoom)).lineLimit(1).minimumScaleFactor(0.8)}
  }.padding(.horizontal,7).frame(minWidth:m.labels ? 73:36*zoom).frame(height:(m.prefs.compact ? 46:60)*zoom).contentShape(Rectangle())}.buttonStyle(.plain).disabled(!enabled).help(tr(title)).accessibilityLabel(tr(title))}
 }
 func batch(){m.batchFrom=nil;m.batch=NSPasteboard.general.string(forType:.string) ?? "";m.page="批量下载"}
 func startQueue(){for i in m.items.indices where m.items[i].inQueue && m.items[i].queue==m.selectedQueue{m.items[i].scheduled=nil};m.resumeAll()}
 @ViewBuilder var actions:some View{
  Button("继续下载"){m.resume(m.chosen)}.disabled(!canStart)
  Button("停止下载"){m.pause(m.chosen)}.disabled(!canStop)
  Button("重新下载"){m.refetch(m.chosen)}.disabled(!m.chosen.contains(where:m.again))
  Button("显示下载进度"){if let x=m.current{m.progress(x.id)}}.disabled(m.chosen.count != 1)
  Divider()
  Button("打开"){if let f=m.current?.file{NSWorkspace.shared.open(f)}}.disabled(m.current?.file==nil)
  Button("打开文件夹"){if let f=m.current?.file{NSWorkspace.shared.activateFileViewerSelecting([f])}}.disabled(m.current?.file==nil)
  Button("复制链接"){NSPasteboard.general.clearContents();NSPasteboard.general.setString(m.chosen.map{$0.url.absoluteString}.joined(separator:"\n"),forType:.string)}.disabled(m.chosen.isEmpty)
  Divider()
  Button("删除"){m.remove(m.chosen)}.disabled(m.chosen.isEmpty || canStop)
  Button("属性"){m.info(m.current)}.disabled(m.chosen.count != 1)
 }
 var menubar:some View{
  HStack(spacing:15){
   Menu("任务"){
    Button("添加 URL…"){m.newURL()}.keyboardShortcut("n");Button("批量下载…"){batch()};Button("打开种子文件…"){m.chooseTorrent()}
    Menu("从网站获取"){Button("导入播放列表…"){m.importPlaylist()};Button("下载图集…"){m.addGallery()};Button("从链接选择文件…"){_=m.openListing()};Button("站点抓取器…"){m.openSpider()}}
    Divider()
    Button("订阅…"){m.page="订阅"};Button("预约直播…"){m.bookLive()};Button("下载系统文件…"){m.page="下载系统文件"}
    Divider()
    Button("从文本导入链接…"){m.loadLinks()};Button("导出链接…"){m.exportLinks()}
    Menu("备份与搬家"){Button("备份设置…"){m.saveBackup()};Button("恢复设置…"){m.loadBackup()};Button("恢复下载列表…"){m.restoreList()};Divider();Button("把任务搬到另一台 Mac…"){m.exportTasks()};Button("打开搬来的任务…"){m.importTasks()}}
   }
   Menu("文件"){
    actions
    Divider()
    Menu("工具"){Button("批量改名…"){m.page="批量改名"}.disabled(m.renaming.isEmpty);Button("重复文件…"){m.page="重复文件"};Button("压缩包密码…"){m.editPasswords()};Button("搜索字幕…"){Talk.shared.open(nil)};Divider();Button("拼接编号分段…"){m.page="拼接编号分段"};Button("合成有声书…"){BookDraft.shared.open([])};Button("制作种子…"){MakerDraft.shared.clear();m.page="制作种子"}}
   }
   Menu("下载"){
    Button("全部继续"){m.continueAll()};Button("全部停止"){m.pauseAll()}
    Divider()
    Button("开始队列"){startQueue()};Button("停止队列"){m.stopQueue(m.selectedQueue)};Button("新建队列…"){m.page="新建队列"};Button("计划任务"){m.page="计划任务"}
    Divider()
    limiterMenu;SlowMenu();Button("分时段限速…"){m.page="分时段限速"}
    Divider()
    Menu("自动处理"){Button("网站规则…"){m.page="网站规则"};Button("自动命名…"){m.page="自动命名"};Button("按分类处理…"){m.page="按分类处理"};Button("自动上传…"){m.page="自动上传"};Button("插件…"){m.page="插件"}}
    Menu("手机和其他设备"){Button("手机和命令行…"){m.page="手机和命令行"};Button("手机播客…"){m.page="手机播客"};Button("在电视和平板上看…"){m.page="在电视和平板上看"};Button("和附近的设备互传…"){Nearby.shared.open()};Button("用 NAS 下载…"){m.page="NAS"}}
    Divider()
    Button("连接浏览器…"){m.page="连接浏览器"};Button("选项"){m.page="选项"}.keyboardShortcut(",")
   }
   Menu("查看"){columnMenu;toolMenu;Button("恢复默认布局"){m.resetLayout()};Divider();Toggle("显示分类",isOn:$m.showTree);Toggle("下载小窗口",isOn:Binding(get:{Mini.on},set:{Mini.shared.show($0)}));Toggle("悬浮小窗",isOn:Binding(get:{DropSpot.on},set:{DropSpot.show($0);m.objectWillChange.send()}));Divider();Button("放大文字"){m.enlarge(1)}.keyboardShortcut("+").disabled(zoom>1.3);Button("缩小文字"){m.enlarge(-1)}.keyboardShortcut("-").disabled(zoom==1);Divider();Button("快速操作…"){m.page="快速操作"}.keyboardShortcut("k");Button("快捷键…"){m.page="快捷键"};Button("标签…"){m.page="标签"};Button("下载统计…"){m.page="下载统计"};Button("刷新"){m.pump()};Divider();Button{_=chooseLanguage(first:false)}label:{Text(verbatim:"🌐 "+tr("选择语言")+"…")}}
   Menu("帮助"){Button("使用说明"){NSWorkspace.shared.open(homepage)};Button("无障碍使用说明"){NSWorkspace.shared.open(homepage.appendingPathComponent("blob/main/docs/accessibility"+(language.hasPrefix("zh") ? ".zh-CN":"")+".md"))};Divider();ForEach(["用户协议","隐私政策","第三方许可"],id:\.self){x in Button(x){showDocument(x)}};Divider();Button("更新…"){m.page="更新"};Button("关于 Download Manager"){m.page="关于 Download Manager"}}
  }.menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize(horizontal:true,vertical:false).padding(.horizontal,8).frame(maxWidth:.infinity,alignment:.leading).overlay(alignment:.trailing){HStack(spacing:12){UpdateHint();LanguageButton()}.padding(.trailing,12)}.font(.system(size:12*zoom)).frame(height:23*zoom).background(LinearGradient(colors:[Color.paper,Color.bar],startPoint:.top,endPoint:.bottom))
 }
 var tools:some View{
  HStack(spacing:2){
   tool("添加 URL","link.badge.plus",.blue){m.newURL()}
   tool("继续","play.circle.fill",.green,canStart){m.resume(m.chosen)}
   tool("停止","stop.circle.fill",.red,canStop){m.pause(m.chosen)}
   tool("全部停止","hand.raised.fill",.red,!m.active.isEmpty || m.items.contains{$0.waiting}){m.pauseAll()}
   Divider()
   tool("删除","xmark.circle.fill",.red,!m.chosen.isEmpty && !canStop){m.remove(m.chosen)}
   tool("删除已完成","trash.fill",.orange,m.items.contains{$0.file != nil}){m.remove(m.items.filter{$0.file != nil})}
   Divider()
   tool("选项","gearshape.fill",.gray){m.page="选项"}
   tool("计划任务","clock.fill",.blue){m.page="计划任务"}
   Divider()
   tool("开始队列","play.square.fill",.green){startQueue()}
   if !m.hiddenTools.contains("开始队列"){Menu{ForEach(m.queueNames,id:\.self){q in Button(tr(q)){m.chooseQueue(q);startQueue()}};Button("新建队列…"){m.page="新建队列"};Button("计划任务…"){m.page="计划任务"}}label:{Image(systemName:"chevron.down").font(.system(size:9*zoom,weight:.semibold)).accessibilityLabel(tr("开始队列")+", "+tr("下载队列"))}.menuStyle(.borderlessButton).menuIndicator(.hidden).frame(width:16)}
   tool("停止队列","stop.circle.fill",.red){m.stopQueue(m.selectedQueue)}
   if !m.hiddenTools.contains("停止队列"){Menu{ForEach(m.queueNames,id:\.self){q in Button(tr(q)){m.stopQueue(q)}};Button("全部停止"){m.pauseAll()}}label:{Image(systemName:"chevron.down").font(.system(size:9*zoom,weight:.semibold)).accessibilityLabel(tr("停止队列")+", "+tr("下载队列"))}.menuStyle(.borderlessButton).menuIndicator(.hidden).frame(width:16)}
   tool("站点抓取","network",.blue){m.openSpider()}
   tool("告诉朋友","envelope",.blue){m.page="告诉朋友"}
   Spacer()
  }.frame(height:(m.prefs.compact ? 50:66)*zoom).padding(.horizontal,6).background(Color.paper)
 }
 func select(_ i:Int,_ k:String){
  if i==3 && !k.isEmpty{m.chooseQueue(k)}
  m.filter=i>=3 ? 0:i;m.queueOnly=i==3;m.projectOnly=i==4;m.tagOnly=i==5 ? (k.isEmpty ? "\0":k):"";m.setOnly=i==6 ? (k.isEmpty ? "\0":k):"";m.category=i>=5 ? "":k;m.selected=[]
 }
 func branch(_ i:Int,_ k:String,_ title:String,_ icon:String,_ color:Color)->some View{
  let active=m.filter==(i>=3 ? 0:i) && m.projectOnly==(i==4) && m.queueOnly==(i==3) && (i==5 ? m.tagOnly==(k.isEmpty ? "\0":k):i==6 ? m.setOnly==(k.isEmpty ? "\0":k):m.tagOnly.isEmpty && m.setOnly.isEmpty && m.category==k)
  return HStack(spacing:4){
   if k.isEmpty && title != "主下载队列" {Button{if m.expanded.contains(i){m.expanded.remove(i)}else{m.expanded.insert(i)}}label:{Image(systemName:m.expanded.contains(i) ? "minus.square":"plus.square").font(.system(size:11*zoom))}.buttonStyle(.plain).accessibilityLabel(tr(m.expanded.contains(i) ? "收起":"展开")+", "+tr(title))}
   else{Text("└").foregroundStyle(.gray).padding(.leading,17).accessibilityHidden(true)}
   Button{select(i,k)}label:{HStack(spacing:4){Image(systemName:icon).foregroundStyle(color).frame(width:17);Text(tr(title)).lineLimit(1);Spacer()}.contentShape(Rectangle())}.buttonStyle(.plain).accessibilityLabel(tr(title)).accessibilityAddTraits(active ? .isSelected:[])
  }.frame(height:19*zoom).padding(.horizontal,5).background(active ? Color.picked:Color.paper).contentShape(Rectangle()).onTapGesture{select(i,k)}
 }
 var tree:some View{
  VStack(spacing:0){
   HStack{Text("分类");Spacer();Button{m.editGroup()}label:{Image(systemName:"plus")}.buttonStyle(.plain).help("添加分类").accessibilityLabel(tr("添加分类"));Button{m.showTree=false}label:{Image(systemName:"xmark")}.buttonStyle(.plain).help(tr("隐藏分类")).accessibilityLabel(tr("隐藏分类"))}.padding(.horizontal,6).frame(height:25*zoom)
   ScrollView{VStack(spacing:0){
    ForEach([0,1,2,4,3]+(Tags.shared.list.isEmpty ? []:[5])+(m.sets.isEmpty ? []:[6]),id:\.self){i in
     branch(i,"",["全部下载","未完成","已完成","队列","抓取项目","标签","分组"][i],["folder.fill","arrow.down.circle.fill","checkmark.circle.fill","tray.full.fill","network","tag.fill","square.stack.3d.up.fill"][i],[Color.orange,.blue,.green,.orange,.blue,.purple,.teal][i])
     if m.expanded.contains(i){
      if i==6 {ForEach(m.sets,id:\.self){s in branch(6,s,m.title(s),"square.stack.3d.up",.teal).contextMenu{m.groupMenu(s)}}}
      else if i==5 {ForEach(Tags.shared.list,id:\.name){t in branch(5,t.name,t.name,"tag",Tags.tint(t.name)).contextMenu{Button("标签…"){m.page="标签"}}}}
      else if i==4 {
       ForEach(Array(Set(m.items.compactMap(\.projectName))).sorted(),id:\.self){h in branch(4,h,h,"globe",.blue)}
       Button("新建抓取项目…"){m.openSpider()}.buttonStyle(.plain).foregroundStyle(.blue)
      }else if i==3 {
       ForEach(m.queueNames,id:\.self){q in branch(3,q,q,"list.bullet.rectangle.fill",.blue).contextMenu{
        Button("开始队列"){m.chooseQueue(q);startQueue()}
        Button("停止队列"){m.stopQueue(q)}
        Button("计划任务…"){m.chooseQueue(q);m.page="计划任务"}
        Button("新建队列…"){m.page="新建队列"}
        if q != "主下载队列"{Button("移除队列，任务转入主队列"){m.dropQueue(q)}}
       }}
      }
      else{ForEach(m.groups.filter{$0 != "常规"},id:\.self){k in
       let j=categories.firstIndex(of:k) ?? 5
       branch(i,k,k,categoryIcons[j],[Color.orange,.blue,.purple,.green,.blue,.orange][j]).contextMenu{
        Button("添加分类…"){m.editGroup()}
        if m.custom[k] != nil{Button("编辑分类…"){m.editGroup(k)}}
        Button("打开分类目录"){NSWorkspace.shared.open(m.defaultDir(k))}
       }
      }}
     }
    }
   }}.background(Color.paper)
  }.frame(minWidth:126*zoom,idealWidth:(translated ? 180:144)*zoom,maxWidth:(translated ? 200:154)*zoom)
 }
 func row(_ x:Item)->some View{
  let selected=m.selected.contains(x.id)
  let attempted=(x.attempted ?? x.finished ?? x.added)?.formatted(date:.numeric,time:.shortened) ?? ""
  let added=x.added?.formatted(date:.numeric,time:.shortened) ?? ""
  let dest=(x.file ?? (x.folder ?? downloads).appendingPathComponent(x.name)).path
  let values=[x.name,x.inQueue ? "✓":"",tr(x.sizeText),x.state.contains("Chrome") ? trBrowser(x.status):tr(x.status),x.note ?? "",x.speed>0 ? bytes(x.speed)+"/s":"",attempted,added,x.remaining,dest]
  return HStack(spacing:0){
   ForEach(columns,id:\.self){i in
    HStack(spacing:4){
     if i==0{Image(nsImage:NSWorkspace.shared.icon(for:UTType(filenameExtension:(x.name as NSString).pathExtension) ?? .data)).resizable().frame(width:16,height:16);TagChips(tags:x.tags)}
     Text(values[i]).help(i==1 && x.inQueue ? tr(x.queue):values[i]).lineLimit(1).truncationMode(i==0 ? .middle:.tail)
    }.padding(.leading,5).frame(width:m.widths[i]*zoom,height:19*zoom,alignment:.leading)
   }
  }.foregroundStyle(selected ? Color.white:.primary).background(selected ? Color(red:0.08,green:0.39,blue:0.8):Color.paper).contentShape(Rectangle())
   .onTapGesture(count:2){m.glance(x)}
   .onTapGesture{
    let flags=NSEvent.modifierFlags
    let ids=m.visible.map(\.id)
    if flags.contains(.shift),let a=m.anchor,let i=ids.firstIndex(of:a),let j=ids.firstIndex(of:x.id){m.selected=Set(ids[min(i,j)...max(i,j)])}
    else if flags.contains(.command) || flags.contains(.control){if selected{m.selected.remove(x.id)}else{m.selected.insert(x.id)}}
    else{m.selected=[x.id]};m.anchor=x.id
   }.contextMenu{
    RowMenu(m:m,x:x)
   }.modifier(RowVoice(m:m,x:x,selected:selected,status:values[3])).modifier(DragOut(file:x.file))
 }
 @FocusState private var searching:Bool
 var table:some View{
  ScrollViewReader{pane in ScrollView(.horizontal){
   VStack(spacing:0){
    HStack(spacing:0){ForEach(columns,id:\.self){i in
     Button{if m.sortColumn==i{m.ascending.toggle()}else{m.sortColumn=i;m.ascending=true}}label:{
      Text(tr(headings[i])+(m.sortColumn==i ? (m.ascending ? " ▲":" ▼"):"")).padding(.leading,6).frame(width:m.widths[i]*zoom,height:25*zoom,alignment:.leading).contentShape(Rectangle())
     }.buttonStyle(.plain).accessibilityLabel(tr(headings[i])).accessibilityValue(m.sortColumn==i ? tr(m.ascending ? "升序":"降序"):"").modifier(ColumnKeys(m:m,column:i)).overlay(alignment:.trailing){grip(i).accessibilityHidden(true)}
    }}.background(Color.pane).contextMenu{columnMenu;Button("恢复默认布局"){m.resetLayout()}}
    Divider()
    ScrollView{LazyVStack(spacing:0){ForEach(m.visible){x in row(x)}}}.modifier(ListKeys(m:m,pane:pane))
   }.id("columns")
  }.background(Color.paper)
   // 从右往左时系统不会自动停在文件名一侧，宽度变化后滚回去
   .background(GeometryReader{g in Color.clear.onChange(of:g.size.width,initial:true){if rightToLeft{DispatchQueue.main.async{pane.scrollTo("columns",anchor:.leading)}}}})
  }
 }
 var body:some View{
  VStack(spacing:0){
   menubar;Divider();tools;Divider()
   HSplitView{if m.showTree{tree};table.overlay{EmptyHint(m:m)}}
   Divider()
   HStack{
    Text("共 \(m.matched.count) 个文件");Divider();Text("已选择 \(m.selected.count) 个")
    Spacer();HoldHint();YieldHint();GateHint()
    TextField("搜索文件名",text:$m.query).frame(width:160*zoom).focused($searching).accessibilityLabel(tr("搜索文件名"))
    Divider();Text(tr(bytes(m.items.reduce(0){$0+$1.speed})+"/秒")).frame(minWidth:90)
   }.padding(.horizontal,8).frame(height:28*zoom)
  }.font(.system(size:12*zoom)).frame(minWidth:1020,minHeight:450).background(Color.pane)
  .sheet(isPresented:Binding(get:{!m.page.isEmpty},set:{if !$0{m.dismiss()}})){Dialog(m:m)}
  .quickLookPreview($m.look)
  .onAppear{m.openMain={openWindow(id:"main")}}
  .onDrop(of:[.fileURL,.url,.plainText],isTargeted:nil){_ in DropSpot.accept(NSPasteboard(name:.drag))}
  .onOpenURL{u in
   if agreed,u.isFileURL{m.openTorrentFile(u);m.showMain();return}
   if agreed,u.scheme?.lowercased()=="magnet"{m.openTorrent(u.absoluteString);m.showMain();return}
   guard agreed,u.scheme=="fluxlocal",let args=URLComponents(url:u,resolvingAgainstBaseURL:false)?.queryItems else{return}
   // 扩展的「下载所选链接 / 下载全部链接」：进入批量下载确认
   if u.host=="batch",let list=args.first(where:{$0.name=="urls"})?.value{
    guard m.page.isEmpty else{return};m.batch=list;m.batchFrom=args.first{$0.name=="from"}?.value.flatMap{$0.range(of:#"^https?://[A-Za-z0-9.:-]+/$"#,options:.regularExpression) != nil ? $0:nil};m.page="批量下载";m.showMain();return
   }
   guard let s=args.first(where:{$0.name=="url"})?.value else{return}
   guard m.page.isEmpty else{return};m.link=s;m.media=args.contains{$0.name=="stream" && $0.value=="1"};m.info();NSApp.activate(ignoringOtherApps:true)
  }
  .onChange(of:m.prefs.appearance){_,_ in applyAppearance()}
  .onChange(of:m.query){_,_ in m.selected.formIntersection(m.matched.map(\.id))}
  .onChange(of:m.askBrowser){_,v in store.set(v,forKey:"askBrowser")}
  .onChange(of:m.limit){_,v in store.set(v,forKey:"limit")}
  .onChange(of:m.connections){_,v in store.set(v,forKey:"connections")}
  .onChange(of:m.rate){_,v in store.set(v,forKey:"rate")}
  .background{
   HStack{
    Button(""){m.page="快速操作"}.keyboardShortcut("k")
    Button(""){searching=true}.keyboardShortcut("f")
    Button(""){m.enlarge(1)}.keyboardShortcut("+");Button(""){m.enlarge(1)}.keyboardShortcut("=");Button(""){m.enlarge(-1)}.keyboardShortcut("-")
    Button(""){m.remove(m.chosen)}.keyboardShortcut(.delete,modifiers:[])
    Button(""){m.selected=Set(m.matched.map(\.id))}.keyboardShortcut("a")
   }.frame(width:0,height:0).opacity(0).accessibilityHidden(true)
  }
 }
}
// 关闭主窗口不退出，下载、计划任务和浏览器接管继续在后台运行
final class SizeProbe:NSObject,URLSessionDataDelegate{
 let done:(Int64?)->Void
 var sent=false
 init(_ done:@escaping(Int64?)->Void){self.done=done}
 func finish(_ n:Int64?){if !sent{sent=true;done(n)}}
 func urlSession(_ session:URLSession,dataTask:URLSessionDataTask,didReceive response:URLResponse,completionHandler:@escaping(URLSession.ResponseDisposition)->Void){
  var n:Int64?
  if let h=response as? HTTPURLResponse{
   if h.statusCode==206,let cr=h.value(forHTTPHeaderField:"Content-Range"),let t=cr.split(separator:"/").last{n=Int64(t)}
   else if h.statusCode==200,h.expectedContentLength>0{n=h.expectedContentLength}
  }
  finish(n);completionHandler(.cancel);session.finishTasksAndInvalidate()
 }
 func urlSession(_ session:URLSession,task:URLSessionTask,didCompleteWithError error:Error?){finish(nil);session.finishTasksAndInvalidate()}
}
final class MenuAction:NSObject{
 let run:()->Void
 init(_ run:@escaping()->Void){self.run=run}
 @objc func fire(){run()}
}
final class AppDelegate:NSObject,NSApplicationDelegate{
 var status:NSStatusItem?
 var timer:Timer?
 func application(_ a:NSApplication,continue activity:NSUserActivity,restorationHandler:@escaping([any NSUserActivityRestoring])->Void)->Bool{agreed && Spot.open(activity)}
 func applicationShouldTerminateAfterLastWindowClosed(_ sender:NSApplication)->Bool{false}
 func applicationShouldHandleReopen(_ sender:NSApplication,hasVisibleWindows flag:Bool)->Bool{
  if !flag{model.showMain()}
  return true
 }
 func applicationWillFinishLaunching(_ notification:Notification){dockShown()}
 func applicationDidFinishLaunching(_ notification:Notification){
  if LoginItem.launched,agreed{DispatchQueue.main.async{for w in NSApp.windows where w.identifier?.rawValue.contains("main")==true{w.close()}}}
  applyAppearance();whenAgreed{[self] in begin()}
 }
 func begin(){
  registerBridge();installExtension();model.clearBusy();model.clearLeftovers()
  Seeds.shared.clean();Notices.shared.setup();Control.shared.apply();Link.shared.start();EngineStore.tidy();FileTools.more={Gate.extra};if model.prefs.nearby==true{Nearby.shared.start()};Keys.shared.start();HotKeys.shared.start();Holds.shared.start();Cast.shared.apply();Shelf.shared.apply();FileTools.python=python;FileTools.unlocker=URL(fileURLWithPath:helper("unlock"));if DropSpot.on{DropSpot.show(true)};if Mini.on{Mini.shared.show(true)};dockShown()
  let t=Timer(timeInterval:0.6,repeats:true){_ in model.receive();model.showIncoming();model.dailyTick();Trackers.refresh();offerExtension();model.watchClipboard();Gate.shared.tick();Weeks.shared.tick();Lives.shared.tick();Spot.shared.tick();Nas.shared.tick();Holds.shared.tick();Yield.shared.tick();Quiet.shared.tick();Lost.shared.tick();Fresh.shared.tick();Sender.shared.tick();model.tick34();Speeds.shared.tick();Upgrade.shared.tick();model.pump();let part=DockProgress.fraction(model.items.filter{model.active[$0.id] != nil});DockProgress.shared.update(part);Bar.shared.update(part)}
  RunLoop.main.add(t,forMode:.common);timer=t
  let s=NSStatusBar.system.statusItem(withLength:NSStatusItem.squareLength)
  s.button?.identifier=NSUserInterfaceItemIdentifier(revision)
  s.button?.image=NSImage(systemSymbolName:"arrow.down.circle",accessibilityDescription:"Download Manager")
  Bar.shared.attach(s);status=s;resumeAfterRestart()
 }
 func applicationWillTerminate(_ notification:Notification){
  if model.incoming != nil{model.dismiss(true)}
  Mini.shared.quitting=true;Sender.shared.stop();Seeds.shared.stopAll();Awake.shared.update(false)
  model.stopScan();for w in model.active.values{w.stop()};model.save()
 }
}
struct Flux:App {
 @NSApplicationDelegateAdaptor(AppDelegate.self) var delegate
 var body:some Scene {Window("Download Manager",id:"main"){Panel().directed().background{Curtain()}}.defaultSize(width:1300,height:620).commands{
  CommandGroup(replacing:.appInfo){Button(tr("关于 Download Manager")){front("关于 Download Manager")};Button(tr("更新…")){front("更新")}}
  CommandGroup(replacing:.appSettings){Button(tr("选项")+"…"){front("选项")}.keyboardShortcut(",")}
  CommandGroup(replacing:.newItem){Button(tr("添加 URL…")){if front(){model.newURL()}}.keyboardShortcut("n")}
  CommandGroup(replacing:.sidebar){}
  CommandGroup(replacing:.help){Button(tr("使用说明")){NSWorkspace.shared.open(homepage)}}
 }}
 // 屏幕最上⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠方的菜单：先把主窗口带到前面。还没同意协议，或已经开着别的页面时不打断
 @discardableResult private func front(_ p:String?=nil)->Bool{guard agreed else{return false};model.showMain();guard model.page.isEmpty else{return false};if let p{model.page=p};return true}
}
if CommandLine.arguments.count==3,CommandLine.arguments[1]=="--resolve"{runPlugin(CommandLine.arguments[2])}
let model=Model()
Flux.main()
