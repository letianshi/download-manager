// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit

// 视频引擎⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ yt-dlp 可以单独更新：从 PyPI 取官方的安装包，核对 SHA-256，试运行成功才启用。
// 新版放在⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠自己的数据目录，不改动应用本身；应用自带的更新时，多余的旧版会删掉
enum EngineStore{
 static let folder=root.appendingPathComponent("Engine"),mark=folder.appendingPathComponent("current")
 static let bundled=(Bundle.main.resourceURL ?? Bundle.main.bundleURL).appendingPathComponent("modules")
 // 2026⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠.07.04 与 2026.7.4 是同一版
 static func same(_ a:String,_ b:String)->Bool{!Release.newer(a,than:b) && !Release.newer(b,than:a)}
 static func good(_ v:String)->Bool{v.range(of:#"^20\d\d\.\d{1,2}\.\d{1,2}(\.\d{1,6})?$"#,options:.regularExpression) != nil}
 static let own:String={((try? fm.contentsOfDirectory(atPath:bundled.path)) ?? []).first{$0.hasPrefix("yt_dlp-") && $0.hasSuffix(".dist-info")}.map{String($0.dropFirst(7).dropLast(10))} ?? "0"}()
 private static var extra:String?{
  guard let v=try? String(contentsOf:mark,encoding:.utf8),good(v),Release.newer(v,than:own),fm.fileExists(atPath:folder.appendingPathComponent(v+"/yt_dlp").path) else{return nil};return v
 }
 static var version:String{extra ?? own}
 static var modules:URL{extra.map{folder.appendingPathComponent($0)} ?? bundled}
 static func tidy(){
  let keep=extra;guard keep != nil else{try? fm.removeItem(at:folder);return}
  for n in (try? fm.contentsOfDirectory(atPath:folder.path)) ?? [] where n != keep && n != "current"{try? fm.removeItem(at:folder.appendingPathComponent(n))}
 }
 // 解开安装⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠包并试运行，任何一步不对都不启用
 static func install(_ wheel:URL,_ v:String)throws{
  let bad=FileTools.Problem("更新没有完成，现在的版本没有改动"),to=folder.appendingPathComponent(v);guard good(v) else{throw bad}
  let tmp=folder.appendingPathComponent("new-"+UUID().uuidString);defer{try? fm.removeItem(at:tmp)}
  try fm.createDirectory(at:tmp,withIntermediateDirectories:true)
  let code="import sys,zipfile,compileall\nz=zipfile.ZipFile(sys.argv[1])\nfor n in z.namelist():\n if not n.startswith(('yt_dlp/','yt_dlp-')) or '..' in n.split('/'):sys.exit(3)\nif sum(i.file_size for i in z.infolist())>100<<20:sys.exit(4)\nz.extractall(sys.argv[2])\ncompileall.compile_dir(sys.argv[2],quiet=2,workers=2,invalidation_mode=compileall.py_compile.PycInvalidationMode.UNCHECKED_HASH)"
  guard FileTools.run(python,["-I","-B","-c",code,wheel.path,tmp.path],limit:300).code==0 else{throw bad}
  let e=FileTools.Engine(python:python,script:engineTools.script,modules:tmp),r=FileTools.engine(e,["--version"],tmp)
  guard r.code==0,same(String(decoding:r.out,as:UTF8.self).trimmingCharacters(in:.whitespacesAndNewlines),v) else{throw bad}
  try? fm.removeItem(at:to);try fm.moveItem(at:tmp,to:to);try v.write(to:mark,atomically:true,encoding:.utf8)
 }
}
// 下载时报⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠告进度，只接受 https
final class Fetch:NSObject,URLSessionDownloadDelegate{
 private let step:(Double)->Void,done=DispatchSemaphore(value:0);private var file:URL?,ok=false
 private init(_ s:@escaping(Double)->Void){step=s}
 func urlSession(_ s:URLSession,downloadTask t:URLSessionDownloadTask,didWriteData:Int64,totalBytesWritten n:Int64,totalBytesExpectedToWrite all:Int64){if all>0{step(Double(n)/Double(all))}}
 func urlSession(_ s:URLSession,downloadTask t:URLSessionDownloadTask,didFinishDownloadingTo at:URL){
  guard (t.response as? HTTPURLResponse)?.statusCode==200 else{return}
  let keep=fm.temporaryDirectory.appendingPathComponent(UUID().uuidString);if (try? fm.moveItem(at:at,to:keep)) != nil{file=keep}
 }
 func urlSession(_ s:URLSession,task:URLSessionTask,didCompleteWithError e:Error?){ok=e==nil;done.signal()}
 func urlSession(_ s:URLSession,task:URLSessionTask,willPerformHTTPRedirection r:HTTPURLResponse,newRequest q:URLRequest,completionHandler:@escaping(URLRequest?)->Void){completionHandler(Upgrade.safe(q.url) ? q:nil)}
 static func file(_ u:URL,_ step:@escaping(Double)->Void={_ in})throws->URL{
  guard Upgrade.safe(u) else{throw FileTools.Problem("连接失败，请稍后再试")}
  for n in 1...3{if let f=once(u,step){return f};if n<3{Thread.sleep(forTimeInterval:Double(n)*2)}}
  throw FileTools.Problem("连接失败，请稍后再试")
 }
 private static func once(_ u:URL,_ step:@escaping(Double)->Void)->URL?{
  let d=Fetch(step),c=URLSessionConfiguration.ephemeral;c.timeoutIntervalForRequest=30
  let s=URLSession(configuration:c,delegate:d,delegateQueue:nil);s.downloadTask(with:u).resume();d.done.wait();s.finishTasksAndInvalidate()
  if !d.ok,let f=d.file{try? fm.removeItem(at:f);return nil};return d.file
 }
 static func json(_ u:URL)throws->[String:Any]{
  let f=try file(u);defer{try? fm.removeItem(at:f)}
  guard size(f)<30<<20,let o=(try? JSONSerialization.jsonObject(with:Data(contentsOf:f))) as? [String:Any] else{throw FileTools.Problem("连接失败，请稍后再试")};return o
 }
}
final class Upgrade:ObservableObject{
 static let shared=Upgrade()
 // 测试实例⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠可以换成本机的地址
 private static let test=isolated ? ProcessInfo.processInfo.environment["FLUX_TEST_UPDATES"].flatMap(URL.init(string:)):nil
 static func safe(_ u:URL?)->Bool{guard let u,u.user==nil else{return false};return u.scheme=="https" || (test != nil && u.host==test?.host && u.port==test?.port)}
 static var suffix:String{
  #if arch(x86_64)
  return "-Intel.dmg"
  #else
  return ".dmg"
  #endif
 }
 @Published var busy=false
 @Published var part:Double?
 @Published var appNote=""
 @Published var engineNote=""
 private var next=Date.distantPast
 private func show(_ v:Double){DispatchQueue.main.async{if self.busy{self.part=v}}}
 private func work(_ note:ReferenceWritableKeyPath<Upgrade,String>,_ f:@escaping()throws->String){
  guard !busy else{return};busy=true;part=nil;self[keyPath:note]="正在处理…"
  DispatchQueue.global().async{let r=Result{try f()};DispatchQueue.main.async{self.busy=false;self.part=nil;switch r{case .success(let s):self[keyPath:note]=s;case .failure(let e):self[keyPath:note]=e.localizedDescription;if note==\.engineNote{self.next=Date().addingTimeInterval(3600)}}}}
 }
 func engine(){
  let had=EngineStore.version
  work(\.engineNote){
   let o=try Fetch.json(Self.test?.appendingPathComponent("engine.json") ?? URL(string:"https://pypi.org/pypi/yt-dlp/json")!)
   guard let v=(o["info"] as? [String:Any])?["version"] as? String,EngineStore.good(v) else{throw FileTools.Problem("连接失败，请稍后再试")}
   guard Release.newer(v,than:had) else{return "已是最新版本"}
   guard let w=(o["urls"] as? [[String:Any]])?.first(where:{($0["filename"] as? String)?.hasSuffix("-py3-none-any.whl")==true}),let s=w["url"] as? String,let u=URL(string:s),Self.test != nil || u.host=="files.pythonhosted.org",let sum=(w["digests"] as? [String:Any])?["sha256"] as? String,sum.count==64 else{throw FileTools.Problem("连接失败，请稍后再试")}
   let f=try Fetch.file(u,self.show);defer{try? fm.removeItem(at:f)}
   guard try FileTools.digest(f,64)==sum.lowercased() else{throw FileTools.Problem("文件与校验值不一致，请重新下载")}
   try EngineStore.install(f,v);return "已更新到新版本"
  }
 }
 // 每天一次⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠；有视频在下载时先等等
 private var tried=false
 func tick(){
  // 测试实例⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠没有人点按钮
  if !tried,Self.test != nil,ProcessInfo.processInfo.environment["FLUX_TEST_UPGRADE"] != nil{tried=true;app()}
  guard model.prefs.engineAuto==true,Date()>=next,Link.shared.online,!busy,Gate.shared.reason==nil,!model.items.contains(where:{$0.stream==true && model.active[$0.id] != nil}) else{return}
  next=Date().addingTimeInterval(86400);engine()
 }
 // 应用：下⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠载安装包，核对校验值、签名和版本，放好以后再重新打开
 func app(){
  let here=Bundle.main.bundleURL,dir=here.deletingLastPathComponent()
  guard fm.isWritableFile(atPath:dir.path),!here.path.contains("/AppTranslocation/"),!here.path.hasPrefix("/Volumes/") else{NSWorkspace.shared.open(homepage.appendingPathComponent("releases"));return}
  if !model.active.isEmpty{
   let a=NSAlert();a.messageText=tr("更新并重新打开");a.informativeText=tr("正在进行的下载会在重新打开后继续。");a.addButton(withTitle:tr("确定"));a.addButton(withTitle:tr("取消"))
   guard a.runModal() == .alertFirstButtonReturn else{return}
  }
  work(\.appNote){
   let o=try Fetch.json(Self.test?.appendingPathComponent("app.json") ?? Updates.address)
   guard let tag=o["tag_name"] as? String,Release.newer(tag,than:version) else{return "已是最新版本"}
   let v=tag.hasPrefix("v") ? String(tag.dropFirst()):tag,name="DownloadManager-"+v+Self.suffix
   let list=(o["assets"] as? [[String:Any]] ?? []).reduce(into:[String:URL]()){if let n=$1["name"] as? String,let s=$1["browser_download_url"] as? String{$0[n]=URL(string:s)}}
   guard v.range(of:#"^[0-9]+(\.[0-9]+){1,3}$"#,options:.regularExpression) != nil,let dmg=list[name],let sums=list["SHA256SUMS.txt"] else{throw FileTools.Problem("新版本没有适合这台 Mac 的安装包")}
   let s=try Fetch.file(sums);defer{try? fm.removeItem(at:s)}
   guard let want=SiteSums.find((try? String(contentsOf:s,encoding:.utf8)) ?? "",name,alone:false) else{throw FileTools.Problem("连接失败，请稍后再试")}
   let f=try Fetch.file(dmg,self.show);defer{try? fm.removeItem(at:f)}
   guard try FileTools.digest(f,64)==want else{throw FileTools.Problem("文件与校验值不一致，请重新下载")}
   try Self.replace(here,f,v)
   DispatchQueue.main.async{restart()};return "已更新到新版本"
  }
 }
 private static func sh(_ tool:String,_ a:[String])->Bool{FileTools.run(URL(fileURLWithPath:tool),a,["PATH":"/usr/bin:/bin:/usr/sbin:/sbin"],limit:300).code==0}
 private static func replace(_ here:URL,_ dmg:URL,_ v:String)throws{
  let bad=FileTools.Problem("更新没有完成，现在的版本没有改动"),at=fm.temporaryDirectory.appendingPathComponent(UUID().uuidString),dir=here.deletingLastPathComponent()
  try fm.createDirectory(at:at,withIntermediateDirectories:true);defer{try? fm.removeItem(at:at)}
  guard sh("/usr/bin/hdiutil",["attach","-readonly","-nobrowse","-noautoopen","-mountpoint",at.path,dmg.path]) else{throw bad}
  defer{if !sh("/usr/bin/hdiutil",["detach",at.path]){_=sh("/usr/bin/hdiutil",["detach","-force",at.path])}}
  let new=dir.appendingPathComponent(".dm.new.\(getpid())"),old=dir.appendingPathComponent(".dm.old.\(getpid())")
  try? fm.removeItem(at:new);try? fm.removeItem(at:old);defer{try? fm.removeItem(at:new)}
  guard let from=((try? fm.contentsOfDirectory(at:at,includingPropertiesForKeys:nil)) ?? []).first(where:{$0.pathExtension=="app"}),sh("/usr/bin/ditto",[from.path,new.path]),sh("/usr/bin/codesign",["--verify","--deep","--strict",new.path]),
   let i=NSDictionary(contentsOf:new.appendingPathComponent("Contents/Info.plist")),i["CFBundleIdentifier"] as? String=="local.flux.macdownload",i["CFBundleShortVersionString"] as? String==v else{throw bad}
  do{try fm.moveItem(at:here,to:old)}catch{throw bad}
  do{try fm.moveItem(at:new,to:here)}catch{try? fm.moveItem(at:old,to:here);throw bad}
  try? fm.removeItem(at:old)
 }
}
struct UpdatePage:View{
 @ObservedObject var m:Model
 @ObservedObject var u=Upgrade.shared
 @ObservedObject var a=Updates.shared
 var body:some View{
  VStack(alignment:.leading,spacing:12){
   HStack{Text(verbatim:"Download Manager "+version).bold();if let v=a.latest{Text(verbatim:"→ "+v).foregroundStyle(.secondary)};Spacer();Button("更新并重新打开"){u.app()}.disabled(u.busy)}
   if !u.appNote.isEmpty{Text(tr(u.appNote)).foregroundStyle(.secondary)}
   Toggle("每天检查一次新版本",isOn:Binding(get:{m.prefs.updates==true},set:{m.prefs.updates=$0;m.storePrefs()}))
   Divider()
   HStack{Text(verbatim:"yt-dlp "+EngineStore.version).bold();Spacer();Button("更新视频引擎"){u.engine()}.disabled(u.busy)}
   if !u.engineNote.isEmpty{Text(tr(u.engineNote)).foregroundStyle(.secondary)}
   Text("网站改版后视频下不了时，先更新它。新版从 PyPI 下载，核对并试运行后才启用。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   Toggle("每天自动更新视频引擎",isOn:Binding(get:{m.prefs.engineAuto==true},set:{m.prefs.engineAuto=$0;m.storePrefs()}))
   if let p=u.part{ProgressView(value:min(1,p))}else if u.busy{ProgressView().progressViewStyle(.linear)}
   HStack{Spacer();Button("关闭"){m.page=""}.keyboardShortcut(.cancelAction)}
  }
 }
}
