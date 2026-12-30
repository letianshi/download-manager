// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit
import CryptoKit

// 只取 Z⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠IP 里的几个文件：先读末尾的目录，再按位置取各自那一段，解开后核对
extension Model{
 func openZip(){let s=link;dismissInfo();picking.clear();picking.link=s;picking.folder=defaultDir("常规");picking.load();page="从链接选择文件"}
 private func dismissInfo(){if incoming != nil{dismiss()};link="";editing=nil}
 var zipLink:Bool{guard page=="下载文件信息",editing==nil,!media,!auth,let u=url else{return false};return u.pathExtension.lowercased()=="zip" && ["http","https"].contains(u.scheme?.lowercased() ?? "")}
}
extension Worker{
 func zipped(_ item:Item,_ report:@escaping(Int64,Int64,Int)->Void)throws->URL{
  let d=item.dir,part=d.appendingPathComponent("payload"),raw=d.appendingPathComponent("payload.z");try fm.createDirectory(at:d,withIntermediateDirectories:true)
  let p=Process(),input=Pipe(),out=Pipe();p.executableURL=python;p.arguments=["-I","-B",helper("listing")];p.currentDirectoryURL=d
  var env=Gate.env;let route=prefs.route(item.url)
  if route.hasPrefix("http"){for k in ["http_proxy","https_proxy"]{env[k]=route}}else if !route.isEmpty{throw Failure("选取 ZIP 里的文件不支持 SOCKS 代理")}
  p.environment=env;p.standardInput=input;p.standardOutput=out;p.standardError=FileHandle.nullDevice
  let job:[String:Any]=["url":item.url.absoluteString,"part":part.path,"zip":item.zip ?? [],"rate":item.speedLimit ?? 0]
  let body=try JSONSerialization.data(withJSONObject:job)+Data("\n".utf8)
  lock.lock()
  if stopped{lock.unlock();throw CancellationError()}
  do{try p.run()}catch{lock.unlock();throw error}
  processes.append(p);lock.unlock()
  try? input.fileHandleForWriting.write(contentsOf:body);try? input.fileHandleForWriting.close()
  try "是".write(to:d.appendingPathComponent("resume"),atomically:true,encoding:.utf8)
  let total=item.zip?[1] ?? 0
  while p.isRunning{report(size(raw),total,1);Thread.sleep(forTimeInterval:0.3)}
  let said=(try? JSONSerialization.jsonObject(with:out.fileHandleForReading.readDataToEndOfFile())) as? [String:Any]
  try check()
  guard p.terminationStatus==0,fm.fileExists(atPath:part.path) else{
   let e=said?["error"] as? String ?? "";throw Failure(e=="other" ? "网站上的 ZIP 已经换了，请重新选择文件":Listed.reasons[e] ?? "连接失败，请稍后再试")
  }
  return try finish(item,part,d)
 }
 // 图集：由⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ gallery-dl 单独运行，不带登录信息，也不读取浏览器的 Cookie
 func gallery(_ item:Item,_ report:@escaping(Int64,Int64,Int)->Void)throws->URL{
  let d=item.dir,out=d.appendingPathComponent("gallery");try fm.createDirectory(at:out,withIntermediateDirectories:true)
  let p=Process();p.executableURL=python;p.currentDirectoryURL=d
  p.arguments=["-P","-m","gallery_dl","--config-ignore","--no-input","--no-colors","-q","--no-mtime","-R",String(max(1,prefs.retries)),"--http-timeout",String(prefs.timeout),"--range","1-3000","-D",out.path]
  let route=prefs.route(item.url);if !route.isEmpty{p.arguments! += ["--proxy",route]}
  if let r=item.speedLimit,r>0{p.arguments! += ["-r","\(r)M"]}
  if let a=Gate.address{p.arguments! += ["--source-address",a]}
  p.arguments! += ["--",item.url.absoluteString]
  p.environment=["PYTHONPATH":Gallery.modules.path,"PYTHONDONTWRITEBYTECODE":"1","PATH":"/usr/bin:/bin","HOME":d.path,"PYTHONNOUSERSITE":"1"]
  p.standardInput=FileHandle.nullDevice;p.standardOutput=FileHandle.nullDevice;p.standardError=FileHandle.nullDevice
  lock.lock()
  if stopped{lock.unlock();throw CancellationError()}
  do{try p.run()}catch{lock.unlock();throw error}
  processes.append(p);lock.unlock()
  try "是".write(to:d.appendingPathComponent("resume"),atomically:true,encoding:.utf8)
  func made()->[URL]{((try? fm.contentsOfDirectory(at:out,includingPropertiesForKeys:nil)) ?? []).filter{$0.pathExtension != "part"}}
  while p.isRunning{let l=(try? fm.contentsOfDirectory(at:out,includingPropertiesForKeys:nil)) ?? [];report(l.map(size).reduce(0,+),0,max(1,l.count));Thread.sleep(forTimeInterval:0.6)}
  try check()
  let code=p.terminationStatus,files=made(),all=files.map(size).reduce(0,+)
  if files.isEmpty || code & 128 != 0{throw Failure(code & 64 != 0 ? "图集功能不支持这个网站":code & 16 != 0 ? "这个图集要登录才能看，所以不能下载":code==0 || code & 8 != 0 ? "这个网址里没有找到图片":code & 128 != 0 ? "无法写入文件，请检查磁盘空间":"连接失败，请稍后再试")}
  for f in (try? fm.contentsOfDirectory(at:out,includingPropertiesForKeys:nil)) ?? [] where f.pathExtension=="part"{try? fm.removeItem(at:f)}
  FileTools.mark(out,Array(("0083;"+String(Int(Date().timeIntervalSince1970),radix:16)+";Download Manager;").utf8))
  report(all,all,1);let done=try finish(item,out,d)
  if code != 0{DispatchQueue.main.async{Gallery.partial.insert(item.id)}}
  return done
 }
}
enum Gallery{
 static let modules=(Bundle.main.resourceURL ?? Bundle.main.bundleURL).appendingPathComponent("gallery")
 static var partial=Set<UUID>()
}
extension Model{
 func addGallery(){
  let c=NSPasteboard.general.string(forType:.string) ?? ""
  guard let s=ask("下载图集…","粘贴图集、相册或作者页面的网址。只能下载不用登录就能看到的图片。",c.hasPrefix("http") && c.count<2000 && !c.contains("\n") ? c:""),
   let u=URL(string:s.trimmingCharacters(in:.whitespacesAndNewlines)),["http","https"].contains(u.scheme?.lowercased() ?? ""),let h=u.host,u.user==nil else{return}
  let last=FileTools.plain(u.pathComponents.last{$0 != "/"} ?? "")
  var x=Item(url:u,name:Torrent.fileName(h.replacingOccurrences(of:"www.",with:"")+(last.isEmpty ? "":" "+last)),count:1,speedLimit:rate);x.gallery=true;x.queueName=selectedQueue;x.queued=true
  filter=0;category="";query="";selected=[x.id];enqueue(x)
 }
}
final class MakerDraft:ObservableObject{
 static let shared=MakerDraft()
 @Published var from:URL?
 @Published var trackers=""
 @Published var secret=false
 @Published var seed=true
 @Published var part:Double?
 @Published var note=""
 @Published var link:URL?
 private var turn=0
 func clear(){turn+=1;from=nil;part=nil;note="";link=nil}
 func choose(){let p=NSOpenPanel();p.canChooseDirectories=true;p.canChooseFiles=true;if p.runModal() == .OK{from=p.url;note="";link=nil}}
 func make(){
  guard let from else{return}
  let p=NSSavePanel();p.nameFieldStringValue=from.lastPathComponent+".torrent";p.directoryURL=from.deletingLastPathComponent()
  guard p.runModal() == .OK,let to=p.url else{return}
  turn+=1;let mine=turn,list=Trackers.parse(trackers),secret=secret,seed=seed;part=0;note="";link=nil;var shown=Date.distantPast
  DispatchQueue.global().async{
   let r=Result{()->Torrent in
    let d=try Maker.make(from,list,secret){v in
     if Date().timeIntervalSince(shown)>0.2{shown=Date();DispatchQueue.main.async{if self.turn==mine{self.part=v}}}
     return self.turn==mine
    }
    guard let t=Torrent(d) else{throw FileTools.Problem("无法读取这个文件")}
    try d.write(to:to,options:.atomic);return t
   }
   DispatchQueue.main.async{[self] in
    guard turn==mine else{return};part=nil
    switch r{
    case .success(let t):note="种子已保存";link=t.link;if seed{model.seedMade(t,to,from,secret)}
    case .failure(let e):note=e.localizedDescription
    }
   }
  }
 }
}
extension Model{
 func seedMade(_ t:Torrent,_ meta:URL,_ content:URL,_ secret:Bool){
  if Gate.shared.shut{tell(tunnelNote);return}
  var x=Item(url:t.link,name:content.lastPathComponent,count:1);x.torrent=true;x.file=content;x.folder=content.deletingLastPathComponent();x.total=t.size(Set(t.files.map(\.id)));x.done=x.total;x.state="已完成";x.added=Date();x.finished=Date();x.category=group(x.name)
  items.insert(x,at:0);save();var p=prefs;p.btSeed=max(p.btSeed ?? 0,100);let id=x.id
  DispatchQueue.global().async{Seeds.shared.prepare(id,meta,content,secret,nil,p);DispatchQueue.main.async{Seeds.shared.start(id)}}
 }
}
struct MakerPage:View{
 @ObservedObject var m:Model
 @ObservedObject var d=MakerDraft.shared
 var body:some View{
  VStack(alignment:.leading,spacing:12){
   HStack{Button("选择文件或文件夹…"){d.choose()};Text(verbatim:d.from?.path ?? "").lineLimit(1).truncationMode(.middle).foregroundStyle(.secondary)}
   Text("追踪服务器（每行一个，可不填）")
   TextEditor(text:$d.trackers).font(.system(size:12,design:.monospaced)).frame(height:70).border(Color.track).accessibilityLabel(tr("追踪服务器（每行一个，可不填）"))
   Toggle("私有种子，只通过上面的追踪服务器找人",isOn:$d.secret)
   Toggle("做好后马上做种，直到退出 Download Manager 或满 24 小时",isOn:$d.seed)
   Text("只分享你有权分享的内容。做种时，其他人能看到你的 IP 地址。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   if let p=d.part{ProgressView(value:min(1,p))}
   if !d.note.isEmpty{HStack{Text(tr(d.note));if let l=d.link{Button("拷贝磁力链接"){NSPasteboard.general.clearContents();NSPasteboard.general.setString(l.absoluteString,forType:.string)}}}}
   HStack{Spacer();Button("制作种子"){d.make()}.disabled(d.from==nil || d.part != nil || (d.secret && Trackers.parse(d.trackers).isEmpty)).keyboardShortcut(.defaultAction);Button("关闭"){d.clear();m.page=""}.keyboardShortcut(.cancelAction)}
  }.disabled(false)
 }
}
// 把没下完⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的任务连同已下载的部分存成一个文件，拿到另一台 Mac 上接着下
enum Moving{
 // 只带续传⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠需要的文件。登录信息、浏览器会话和服务器返回的头信息都不带
 static func good(_ n:String)->Bool{n.range(of:"^(payload|payload\\.z|payload\\.z\\.tag|ranges\\.json|stamp|part[0-9]{1,3}|ftp\\.part|resume|meta\\.torrent)$",options:.regularExpression) != nil}
 static func movable(_ x:Item)->Bool{x.file==nil && x.sessionSource != true && x.browser != true && x.tracks==nil}
 static func tar(_ a:[String])->Bool{FileTools.run(URL(fileURLWithPath:"/usr/bin/tar"),a,["PATH":"/usr/bin:/bin","LC_ALL":"en_US.UTF-8","COPYFILE_DISABLE":"1"]).code==0}
 static func pack(_ list:[Item],_ to:URL)throws{
  let stage=root.appendingPathComponent("Move-"+UUID().uuidString);defer{try? fm.removeItem(at:stage)}
  try fm.createDirectory(at:stage,withIntermediateDirectories:true)
  var out=[Item]()
  for var x in list{
   let from=x.dir,d=stage.appendingPathComponent(x.id.uuidString);try fm.createDirectory(at:d,withIntermediateDirectories:true)
   for n in (try? fm.contentsOfDirectory(atPath:from.path)) ?? [] where good(n) || (x.torrent==true && n=="bt") || (x.gallery==true && n=="gallery"){try fm.copyItem(at:from.appendingPathComponent(n),to:d.appendingPathComponent(n))}
   x.tempRoot=nil;x.scheduled=nil;x.speed=0;x.projectName=nil;x.state="已暂停";out.append(x)
  }
  try JSONEncoder().encode(out).write(to:stage.appendingPathComponent("tasks.json"))
  let tmp=to.deletingLastPathComponent().appendingPathComponent("."+UUID().uuidString);defer{try? fm.removeItem(at:tmp)}
  guard tar(["-cf",tmp.path,"-C",stage.path,"."]) else{throw FileTools.Problem("无法写入文件，请检查磁盘空间")}
  try? fm.removeItem(at:to);try fm.moveItem(at:tmp,to:to)
 }
 // 文件可能⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠来自别人，所以逐项核对，只取认得的内容
 static func open(_ f:URL,_ known:Set<UUID>)throws->[(Item,URL)]{
  let bad=FileTools.Problem("这不是 Download Manager 的任务文件，或者文件不完整"),stage=root.appendingPathComponent("Move-"+UUID().uuidString)
  try fm.createDirectory(at:stage,withIntermediateDirectories:true);var ok=false;defer{if !ok{try? fm.removeItem(at:stage)}}
  guard tar(["-xf",f.path,"-C",stage.path,"--no-same-owner","--no-same-permissions"]) else{throw bad}
  guard let all=fm.enumerator(at:stage,includingPropertiesForKeys:[.isRegularFileKey,.isDirectoryKey,.isSymbolicLinkKey]) else{throw bad}
  for case let u as URL in all{let v=try u.resourceValues(forKeys:[.isRegularFileKey,.isDirectoryKey,.isSymbolicLinkKey]);if v.isSymbolicLink==true || !(v.isRegularFile==true || v.isDirectory==true){throw bad}}
  let index=stage.appendingPathComponent("tasks.json");guard size(index)<20<<20,let list=try? JSONDecoder().decode([Item].self,from:Data(contentsOf:index)),!list.isEmpty,list.count<=5000 else{throw bad}
  var out=[(Item,URL)]()
  for x in list{
   guard movable(x),let s=x.url.scheme?.lowercased(),(x.torrent==true ? ["magnet"]:["http","https","ftp","sftp"]).contains(s),s=="magnet" || x.url.host != nil,x.url.password==nil,
    !x.name.isEmpty,!x.name.hasPrefix("."),!x.name.contains("/"),!x.name.contains(":"),x.name.utf8.count<241,x.name.rangeOfCharacter(from:.controlCharacters)==nil,x.options?.valid != false,x.zip.map({$0.count==5 && $0.allSatisfy{$0>=0}}) != false else{continue}
   let d=stage.appendingPathComponent(x.id.uuidString)
   for n in (try? fm.contentsOfDirectory(atPath:d.path)) ?? [] where !(good(n) || (x.torrent==true && n=="bt") || (x.gallery==true && n=="gallery")){try? fm.removeItem(at:d.appendingPathComponent(n))}
   var y=Item(url:x.url,name:x.name,count:min(32,max(1,x.count)),stream:x.stream)
   y.id=known.contains(x.id) ? UUID():x.id;y.total=max(0,x.total);y.done=max(0,min(x.done,y.total==0 ? x.done:y.total));y.torrent=x.torrent;y.head=x.head;y.select=x.select;y.gallery=x.gallery;y.zip=x.zip;y.options=x.options;y.quality=x.quality;y.note=x.note;y.speedLimit=x.speedLimit.flatMap{(1...1000).contains($0) ? $0:nil}
   y.mirrors=x.mirrors?.filter{["http","https"].contains($0.scheme?.lowercased() ?? "") && $0.host != nil && $0.user==nil};y.sum=x.sum.flatMap(FileTools.checksum);y.expected=x.expected
   y.referer=x.referer.flatMap{$0.range(of:"^https?://[!-~]{1,2000}$",options:.regularExpression) != nil ? $0:nil};y.queued=true;y.state="已暂停"
   out.append((y,d))
  }
  guard !out.isEmpty else{throw bad};ok=true;return out
 }
}
extension Model{
 func exportTasks(){
  let marked=chosen.filter(Moving.movable),all=marked.isEmpty ? items.filter(Moving.movable):marked,list=all.filter{active[$0.id]==nil}
  guard !list.isEmpty else{tell(all.isEmpty ? "没有可以搬走的任务。从浏览器接过来的下载不能搬。":"请先暂停要搬走的任务");return}
  let a=NSAlert();a.messageText=tr("把任务搬到另一台 Mac…");a.informativeText=tr("会把没下完的任务和已下载的部分存成一个文件。文件里有下载网址，请只交给你信任的人。")+"\n\n"+list.prefix(8).map(\.name).joined(separator:"\n")+(list.count>8 ? "\n… \(list.count)":"")
  a.addButton(withTitle:tr("确定"));a.addButton(withTitle:tr("取消"));guard a.runModal() == .alertFirstButtonReturn else{return}
  let p=NSSavePanel();p.nameFieldStringValue="Downloads.dmtasks";guard p.runModal() == .OK,let to=p.url else{return}
  DispatchQueue.global().async{let r=Result{try Moving.pack(list,to)};present{switch r{case .success:NSWorkspace.shared.activateFileViewerSelecting([to]);case .failure(let e):self.tell(e.localizedDescription)}}}
 }
 func importTasks(){
  let p=NSOpenPanel();p.allowedContentTypes=[.init(filenameExtension:"dmtasks") ?? .data];guard p.runModal() == .OK,let f=p.url else{return}
  let known=Set(items.map(\.id))
  DispatchQueue.global().async{let r=Result{try Moving.open(f,known)};present{[self] in
   switch r{
   case .failure(let e):tell(e.localizedDescription)
   case .success(let l):
    let stage=l[0].1.deletingLastPathComponent();defer{try? fm.removeItem(at:stage)}
    for (x,d) in l.reversed(){
     var y=x;y.category=group(y.name,y.url);y.folder=home(y.kind,y.url);y.added=Date()
     guard !fm.fileExists(atPath:y.dir.path) else{continue}
     do{try fm.createDirectory(at:y.dir.deletingLastPathComponent(),withIntermediateDirectories:true);if fm.fileExists(atPath:d.path){try fm.moveItem(at:d,to:y.dir)};items.insert(y,at:0)}catch{tell(error.localizedDescription);break}
    }
    save();filter=0;category="";query="";selected=Set(l.map(\.0.id))
   }
  }}
 }
}
