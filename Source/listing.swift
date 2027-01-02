// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit
import JavaScriptCore

// 从一个链⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠接列出多个文件再选择下载：GitHub、Hugging Face、WebDAV、SFTP、网盘公开链接，以及用户自己装的插件
struct Listed:Decodable{
 struct File:Decodable,Identifiable{var path:String,url:String,size:Int64?,sum:String?,zip:[Int64]?;var id:String{path}}
 var title:String?,files:[File]?,more:Bool?,error:String?
 static let reasons=["login":"无权访问，请检查登录状态","missing":"没有找到文件，请检查链接","big":"没有找到文件，请检查链接","busy":"服务器繁忙，请稍后继续","range":"这个网站不支持只取一部分，只能下载整个 ZIP","https":"授权下载需要 HTTPS","changed":"服务器的身份与上次不同，已停止连接","plugin":"没有找到文件，请检查链接"]
 var reason:String{Self.reasons[error ?? ""] ?? "连接失败，请稍后再试"}
}
// 插件是一⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠个 .js 文件，开头的注释写明名称、适用网站和允许访问的网站：
//   //⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ @name 名称    // @match example.org    // @host cdn.example.org
// 其中的 ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠resolve(url) 返回 {title,files:[{path,url,size,sum}]}。插件在单独的进程里运行，不能读写文件，
// 只能用 ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠dm.get(url) 以 https 读取自己声明的网站，最长 40 秒
struct Plugin:Identifiable{
 var file:URL,name:String,match:[String],hosts:[String];var id:String{file.lastPathComponent}
 static let folder=root.appendingPathComponent("Plugins")
 init?(_ f:URL){
  guard f.pathExtension=="js",size(f)<1<<20,let s=try? String(contentsOf:f,encoding:.utf8) else{return nil}
  func all(_ k:String)->[String]{s.split(whereSeparator:\.isNewline).prefix(40).filter{$0.hasPrefix("// @\(k) ")}.map{String($0.dropFirst(k.count+5)).trimmingCharacters(in:.whitespaces)}}
  let m=all("match").flatMap{$0.split(separator:" ")}.compactMap{SiteRule.clean(String($0))}
  guard let n=all("name").first,!n.isEmpty,!m.isEmpty,m.allSatisfy({$0.contains(".") || $0=="localhost"}) else{return nil}
  file=f;name=String(n.prefix(60));match=m;hosts=m+all("host").flatMap{$0.split(separator:" ")}.compactMap{SiteRule.clean(String($0))}.filter{$0.contains(".")}
 }
 static var all:[Plugin]{((try? fm.contentsOfDirectory(at:folder,includingPropertiesForKeys:nil)) ?? []).sorted{$0.path<$1.path}.compactMap(Plugin.init)}
 static func covers(_ list:[String],_ host:String?)->Bool{guard let h=host?.lowercased() else{return false};return list.contains{h==$0 || h.hasSuffix("."+$0)}}
 static func find(_ u:URL)->Plugin?{all.first{covers($0.match,u.host)}}
}
private final class PluginNet:NSObject,URLSessionTaskDelegate{
 let hosts:[String];var count=0
 init(_ h:[String]){hosts=h}
 func ok(_ u:URL?)->Bool{guard let u,u.user==nil else{return false};return u.scheme=="https" && Plugin.covers(hosts,u.host)}
 func urlSession(_ s:URLSession,task:URLSessionTask,willPerformHTTPRedirection r:HTTPURLResponse,newRequest q:URLRequest,completionHandler:@escaping(URLRequest?)->Void){completionHandler(ok(q.url) ? q:nil)}
 func get(_ s:String)->String?{
  count+=1;guard count<=40,let u=URL(string:s),ok(u) else{return nil}
  let c=URLSessionConfiguration.ephemeral;c.httpShouldSetCookies=false;c.timeoutIntervalForRequest=20
  let done=DispatchSemaphore(value:0);var out:String?
  let session=URLSession(configuration:c,delegate:self,delegateQueue:nil)
  session.dataTask(with:u){d,r,_ in if let r=r as? HTTPURLResponse,r.statusCode==200,let d,d.count<=8<<20{out=String(decoding:d,as:UTF8.self)};done.signal()}.resume()
  done.wait();session.invalidateAndCancel();return out
 }
}
// Download Manager --resolve 插件文件，网址从标准输入读取
func runPlugin(_ path:String)->Never{
 alarm(40)
 func end(_ s:String)->Never{print(s);exit(s.contains("\"error\"") ? 3:0)}
 let bad="{\"error\":\"plugin\"}"
 guard let p=Plugin(URL(fileURLWithPath:path)),let code=try? String(contentsOf:p.file,encoding:.utf8),let link=readLine(),let js=JSContext() else{end(bad)}
 let net=PluginNet(p.hosts),get:@convention(block)(String)->String?={net.get($0)}
 let api=JSValue(newObjectIn:js);api?.setObject(get,forKeyedSubscript:"get" as NSString);for n in ["dm","mdm"]{js.setObject(api,forKeyedSubscript:n as NSString)} // mdm 是改名前的叫法，旧插件还在用
 js.evaluateScript(code)
 guard js.exception==nil,let v=js.objectForKeyedSubscript("resolve")?.call(withArguments:[link]),js.exception==nil,let o=v.toObject() as? [String:Any],JSONSerialization.isValidJSONObject(o),let d=try? JSONSerialization.data(withJSONObject:o) else{end(bad)}
 end(String(decoding:d,as:UTF8.self))
}
final class Picking:ObservableObject{
 @Published var link=""
 @Published var user=""
 @Published var password=""
 @Published var busy=false
 @Published var note=""
 @Published var title=""
 @Published var more=false
 @Published var files=[Listed.File]()
 @Published var chosen=Set<String>()
 @Published var folder=downloads
 private var turn=0
 func clear(){turn+=1;link="";user="";password="";busy=false;note="";title="";more=false;files=[];chosen=[]}
 var url:URL?{
  guard let u=URL(string:link.trimmingCharacters(in:.whitespacesAndNewlines)),["http","https","sftp","ftp"].contains(u.scheme?.lowercased() ?? ""),u.host != nil,u.password==nil,u.scheme?.lowercased()=="sftp" || u.user==nil else{return nil};return u
 }
 // 相对路径⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠只留正常的文件夹名
 static func safe(_ s:String)->[String]{s.split(separator:"/").map{String($0).replacingOccurrences(of:":",with:"_").trimmingCharacters(in:.controlCharacters)}.filter{!$0.isEmpty && $0 != "." && $0 != ".."}.map{Torrent.fit($0,220)}}
 func load(){
  guard let u=url else{return}
  if Gate.shared.shut{note=tunnelNote;return}
  turn+=1;let mine=turn;busy=true;note="";files=[];chosen=[]
  var user=user,pw=password
  if pw.isEmpty,let (l,p)=model.siteLogin(u){user=l.user;pw=p}
  let job:[String:Any]=["url":u.absoluteString,"user":user,"password":pw,"root":root.path],plugin=Plugin.find(u)
  DispatchQueue.global().async{
   let input=plugin==nil ? (try? JSONSerialization.data(withJSONObject:job)) ?? Data():Data(u.absoluteString.utf8)
   let r=plugin.map{Self.run(Bundle.main.executableURL!,["--resolve",$0.file.path],input)} ?? Self.run(python,["-I","-B",helper("listing")],input)
   let o=try? JSONDecoder().decode(Listed.self,from:r)
   DispatchQueue.main.async{[self] in
    guard turn==mine else{return};busy=false
    let list=(o?.files ?? []).filter{f in !Self.safe(f.path).isEmpty && ["http","https","sftp","ftp"].contains(URL(string:f.url)?.scheme?.lowercased() ?? "") && (plugin==nil || f.url.lowercased().hasPrefix("http"))}
    var seen=Set<String>();files=list.filter{seen.insert($0.path).inserted};more=o?.more==true
    title=Self.safe(o?.title ?? "").joined(separator:"_");chosen=Set(files.map(\.path))
    if files.isEmpty{note=o?.error==nil && o != nil ? Listed.reasons["missing"]!:o?.reason ?? (plugin==nil ? "连接失败，请稍后再试":Listed.reasons["plugin"]!)}
   }
  }
 }
 static func run(_ exe:URL,_ args:[String],_ input:Data)->Data{
  let p=Process(),i=Pipe(),o=Pipe();p.executableURL=exe;p.arguments=args;p.standardInput=i;p.standardOutput=o;p.standardError=FileHandle.nullDevice;p.environment=Gate.env
  guard (try? p.run()) != nil else{return Data()}
  try? i.fileHandleForWriting.write(contentsOf:input+Data("\n".utf8));try? i.fileHandleForWriting.close()
  let d=o.fileHandleForReading.readDataToEndOfFile();p.waitUntilExit();return d
 }
}
let picking=Picking()
extension Model{
 static func listable(_ u:URL)->Bool{
  if Plugin.find(u) != nil{return true}
  let h=(u.host ?? "").lowercased().replacingOccurrences(of:"www.",with:""),p=u.path.split(separator:"/").map(String.init)
  if ["sftp","ftp"].contains(u.scheme?.lowercased() ?? ""){return u.path.isEmpty || u.path.hasSuffix("/")}
  switch h{
  case "github.com":return p.count==2 || (p.count>2 && (p[2]=="tree" || (p[2]=="releases" && !p.contains("download"))))
  case "huggingface.co":let n=["datasets","spaces"].contains(p.first ?? "") ? Array(p.dropFirst()):p;return n.count==2 || (n.count>3 && n[2]=="tree")
  case "archive.org":return p.first=="details" && p.count==2
  case "dropbox.com":return ["s","scl","sh"].contains(p.first ?? "")
  case "drive.google.com":return p.starts(with:["file","d"]) || p.first=="open"
  case "pixeldrain.com":return p.count==2 && ["u","l"].contains(p[0])
  default:return false
  }
 }
 func openListing(_ s:String="")->Bool{
  picking.clear();picking.link=s.trimmingCharacters(in:.whitespacesAndNewlines);picking.folder=defaultDir("常规")
  if !s.isEmpty{guard let u=picking.url,Self.listable(u) else{return false};picking.load()}
  link="";page="从链接选择文件";return true
 }
 func addListed(){
  let d=picking;guard let from=d.url else{return}
  // 需要登录⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的文件夹：账号存进站点登录，密码存进钥匙串
  if !d.user.isEmpty,!d.password.isEmpty,let h=from.host{
   let port=from.port.map{":\($0)"} ?? ""
   newLoginSite=(["sftp","ftp"].contains(from.scheme?.lowercased() ?? "") ? from.scheme!.lowercased()+"://":"")+h+port;newLoginUser=d.user;newLoginPassword=d.password;addSiteLogin()
  }
  let list=d.files.filter{d.chosen.contains($0.path)},base=list.count>1 && !d.title.isEmpty ? d.folder.appendingPathComponent(d.title):d.folder
  for f in list.reversed(){
   guard let u=URL(string:f.url),let name=Picking.safe(f.path).last,!items.contains(where:{$0.url==u && $0.zip==f.zip && $0.file==nil}) else{continue}
   var x=Item(url:u,name:name,count:conn(u),speedLimit:rate);x.sum=f.sum;x.zip=f.zip;if let z=f.zip,z.count==5{x.total=z[1];x.count=1};x.queued=true;x.queueName=selectedQueue
   x.folder=list.count>1 ? Picking.safe(f.path).dropLast().reduce(base){$0.appendingPathComponent($1)}:base
   x.category=group(name,u);items.insert(x,at:0);items[0].added=Date()
  }
  save();pump();page="";picking.clear();filter=0;category="";query=""
 }
 func addPlugin(){
  let p=NSOpenPanel();p.allowedContentTypes=[.init(filenameExtension:"js") ?? .data]
  guard p.runModal() == .OK,let f=p.url else{return}
  guard let g=Plugin(f) else{tell("这不是有效的 Download Manager 插件");return}
  let a=NSAlert();a.messageText=tr("要添加插件“\(g.name)”吗？");a.informativeText=tr("只添加你信任的插件。它可以访问以下网站：")+"\n"+Array(Set(g.hosts)).sorted().joined(separator:"\n")
  a.addButton(withTitle:tr("添加"));a.addButton(withTitle:tr("取消"));guard a.runModal() == .alertFirstButtonReturn else{return}
  try? fm.createDirectory(at:Plugin.folder,withIntermediateDirectories:true)
  let to=Plugin.folder.appendingPathComponent(f.lastPathComponent);try? fm.removeItem(at:to)
  do{try fm.copyItem(at:f,to:to)}catch{NSApp.presentError(error)}
  objectWillChange.send()
 }
}
struct ListingPage:View{
 @ObservedObject var m:Model
 @ObservedObject var d=picking
 var body:some View{
  VStack(alignment:.leading,spacing:10){
   HStack{TextField("地址",text:$d.link).onSubmit{d.load()};Button("显示文件"){d.load()}.disabled(d.url==nil || d.busy)}
   Text("支持 GitHub、Hugging Face、Internet Archive、Dropbox、Google Drive 和 pixeldrain 的公开链接，以及 WebDAV、SFTP、FTP 文件夹，网页形式的文件目录（Index of）和网上的 ZIP 文件。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   HStack{TextField("用户名",text:$d.user);SecureField("密码",text:$d.password)}
   if d.files.isEmpty{
    HStack{if d.busy{ProgressView().controlSize(.small)}else{Text(tr(d.note)).foregroundStyle(.red)}}.frame(minHeight:20)
   }else{
    HStack{
     Toggle("全选",isOn:Binding(get:{d.chosen.count==d.files.count},set:{d.chosen=$0 ? Set(d.files.map(\.path)):[]}))
     Spacer();Text(verbatim:"\(d.chosen.count)/\(d.files.count)\(d.more ? "+":"")    "+bytes(d.files.reduce(0){$0+(d.chosen.contains($1.path) ? $1.size ?? 0:0)})).foregroundStyle(.secondary)
    }
    ScrollView{LazyVStack(alignment:.leading,spacing:4){ForEach(d.files){f in
     HStack{
      Toggle(isOn:Binding(get:{d.chosen.contains(f.path)},set:{if $0{d.chosen.insert(f.path)}else{d.chosen.remove(f.path)}})){Text(verbatim:f.path).lineLimit(1).truncationMode(.middle).help(f.path)}
      Spacer();Text(verbatim:(f.size ?? 0)>0 ? bytes(f.size!):"").foregroundStyle(.secondary)
     }
    }}.padding(8)}.frame(height:220).background(Color.paper).border(Color.track)
   }
   HStack{Text("保存到");Text(verbatim:d.folder.path).lineLimit(1).truncationMode(.middle);Spacer();Button("浏览…"){if let f=chooseDir(d.folder){d.folder=f}}}
   HStack{Spacer();Button("加入队列"){m.addListed()}.disabled(d.chosen.isEmpty);Button("取消"){picking.clear();m.dismiss()}.keyboardShortcut(.cancelAction)}
  }
 }
}
struct PluginPage:View{
 @ObservedObject var m:Model
 var body:some View{
  let all=Plugin.all
  VStack(alignment:.leading,spacing:10){
   Text("插件让 Download Manager 支持更多网站。它们不能读写你的文件，只能访问自己声明的网站。").foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   ScrollView{VStack(alignment:.leading,spacing:6){ForEach(all){p in
    HStack{Text(verbatim:p.name).lineLimit(1);Text(verbatim:p.match.joined(separator:" ")).lineLimit(1).foregroundStyle(.secondary);Spacer();Button("删除"){try? fm.removeItem(at:p.file);m.objectWillChange.send()}}
   }}.frame(maxWidth:.infinity,alignment:.leading).padding(8)}.frame(height:140).background(Color.paper).border(Color.track)
   HStack{Button("添加插件…"){m.addPlugin()};Button("使用说明"){NSWorkspace.shared.open(homepage.appendingPathComponent("blob/main/docs/plugins.md"))};Spacer();Button("关闭"){m.page=""}.keyboardShortcut(.cancelAction)}
  }
 }
}
extension Worker{
 func sftp(_ item:Item,_ report:@escaping(Int64,Int64,Int)->Void)throws->URL{
  let d=item.dir,part=d.appendingPathComponent("payload");try fm.createDirectory(at:d,withIntermediateDirectories:true)
  let p=Process(),input=Pipe(),out=Pipe();p.executableURL=python;p.arguments=["-I","-B",helper("listing")];p.currentDirectoryURL=d;p.environment=Gate.env
  p.standardInput=input;p.standardOutput=out;p.standardError=FileHandle.nullDevice
  let job:[String:Any]=["url":item.url.absoluteString,"user":sshLogin?.0 ?? "","password":sshLogin?.1 ?? "","root":root.path,"part":part.path,"rate":item.speedLimit ?? 0]
  let body=try JSONSerialization.data(withJSONObject:job)+Data("\n".utf8)
  lock.lock()
  if stopped{lock.unlock();throw CancellationError()}
  do{try p.run()}catch{lock.unlock();throw error}
  processes.append(p);lock.unlock()
  try input.fileHandleForWriting.write(contentsOf:body);try input.fileHandleForWriting.close()
  var total=item.total;let hold=NSLock();var said=Data()
  out.fileHandleForReading.readabilityHandler={h in let b=h.availableData;if b.isEmpty{h.readabilityHandler=nil;return};hold.lock();said.append(b);hold.unlock()}
  func lines()->[[String:Any]]{hold.lock();defer{hold.unlock()};return said.split(separator:10).compactMap{try? JSONSerialization.jsonObject(with:Data($0)) as? [String:Any]}}
  while p.isRunning{
   if let n=lines().first?["size"] as? NSNumber{total=n.int64Value;try? "是".write(to:d.appendingPathComponent("resume"),atomically:true,encoding:.utf8);report(size(part),total,1)}
   Thread.sleep(forTimeInterval:0.3)
  }
  try check();Thread.sleep(forTimeInterval:0.05)
  guard p.terminationStatus==0,size(part)==total else{throw Failure(Listed.reasons[lines().last?["error"] as? String ?? ""] ?? "连接失败，请稍后再试")}
  report(total,total,1);return try finish(item,part,d)
 }
}
