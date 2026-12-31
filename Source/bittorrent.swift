// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit

let ariaTool=Bundle.main.executableURL!.deletingLastPathComponent().appendingPathComponent("aria2c")
let dhtFile=root.appendingPathComponent("dht.dat")
extension Item{
 var btHash:String?{torrent==true ? Magnet(url.absoluteString)?.hash:nil}
}
extension Worker{
 private func aria(_ args:[String],_ dir:URL,_ peers:[String]?=nil,_ report:@escaping(Int64,Int64,Int)->Void)throws->Int32{
  // aria⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠2 写到管道时会攒着输出，接到伪终端才会实时报告进度
  var master:Int32 = -1,slave:Int32 = -1,wide=winsize(ws_row:24,ws_col:240,ws_xpixel:0,ws_ypixel:0)
  guard openpty(&master,&slave,nil,nil,&wide)==0 else{throw Failure("BT 下载失败，请稍后再试")}
  _=fcntl(master,F_SETFD,FD_CLOEXEC)
  let end=FileHandle(fileDescriptor:slave,closeOnDealloc:true);defer{Darwin.close(master)}
  let p=Process();p.executableURL=ariaTool;p.arguments=Gate.aria+args;p.currentDirectoryURL=dir
  p.environment=["HOME":dir.path,"PATH":"/usr/bin:/bin","LC_ALL":"en_US.UTF-8"].merging(Aria.block(prefs.btBlock)){a,_ in a}.merging(Deny.env(peers)){a,_ in a}
  p.standardInput=FileHandle.nullDevice;p.standardOutput=end;p.standardError=FileHandle.nullDevice
  lock.lock()
  if stopped{lock.unlock();throw CancellationError()}
  do{try p.run()}catch{lock.unlock();throw error}
  processes.append(p);lock.unlock();try? end.close()
  var rest=Data(),buffer=[UInt8](repeating:0,count:16384)
  while true{
   let n=read(master,&buffer,buffer.count);if n<0,errno==EINTR{continue};if n<=0{break}
   rest.append(contentsOf:buffer[0..<n])
   while let i=rest.firstIndex(where:{$0==10 || $0==13}){
    if let x=Aria.progress(String(decoding:rest[rest.startIndex..<i],as:UTF8.self)){report(x.done,x.total,x.peers)}
    rest=Data(rest[rest.index(after:i)...])
   }
   if rest.count>65536{rest=Data()}
  }
  p.waitUntilExit();try check();return p.terminationStatus
 }
 private func explain(_ code:Int32)->Error{
  switch code{
  case 7,2,5:return Failure("暂时没有人提供此文件，已保留进度，请稍后再试")
  case 9:return Failure("磁盘空间不足，请清理后继续，已保留分段")
  case 25,26,27:return Failure("无法读取种子文件")
  default:return Failure("BT 下载失败，请稍后再试")
  }
 }
 // 先取得种⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠子内容再下载。种子保存在任务目录，续传时不用重新获取
 func metadata(_ m:Magnet,_ dir:URL)throws->Data{
  let box=dir.appendingPathComponent("magnet");try? fm.removeItem(at:box);try fm.createDirectory(at:box,withIntermediateDirectories:true)
  defer{try? fm.removeItem(at:box)}
  let code=try aria(Aria.options(box,dhtFile,upload:20)+Aria.extra(Trackers.list)+Aria.metadata(m),box){_,_,_ in}
  let f=box.appendingPathComponent(m.hash+".torrent")
  guard size(f)>0 else{throw explain(code==0 ? 7:code)}
  let d=try Data(contentsOf:f)
  guard let t=Torrent(d),t.hash==m.hash else{throw Failure("无法读取种子文件")}
  return d
 }
 func torrent(_ item:Item,_ report:@escaping(Int64,Int64,Int)->Void)throws->URL{
  let d=item.dir,meta=d.appendingPathComponent("meta.torrent"),out=d.appendingPathComponent("bt")
  try fm.createDirectory(at:out,withIntermediateDirectories:true)
  if !fm.fileExists(atPath:meta.path){
   guard let m=Magnet(item.url.absoluteString) else{throw Failure("无法读取种子文件")}
   report(0,0,0);try metadata(m,d).write(to:meta,options:.atomic)
  }
  guard let t=(try? Data(contentsOf:meta)).flatMap(Torrent.init) else{throw Failure("无法读取种子文件")}
  let chosen=item.select ?? t.files.filter{!$0.pad}.map(\.id),total=t.size(Set(chosen))
  try "是".write(to:d.appendingPathComponent("resume"),atomically:true,encoding:.utf8)
  report(item.done,total,1)
  let code=try aria(Aria.options(out,t.secret ? nil:dhtFile,upload:prefs.btUpload ?? 100,download:item.speedLimit ?? 0)+(t.secret ? []:Aria.extra(Trackers.list))+(item.head==true ? Aria.ends:[])+Aria.files(meta,chosen.count==t.files.count ? nil:chosen),out,item.peers){done,n,peers in report(done,n,max(1,peers))}
  guard code==0 else{throw explain(code)}
  for n in try fm.contentsOfDirectory(atPath:out.path) where n.hasSuffix(".aria2"){try fm.removeItem(at:out.appendingPathComponent(n))}
  let made=try fm.contentsOfDirectory(at:out,includingPropertiesForKeys:nil)
  guard made.count==1,let one=made.first else{throw Failure("BT 下载失败，请稍后再试")}
  Seeds.shared.prepare(item.id,meta,one,t.secret,item.select,prefs)
  FileTools.mark(one,Array(("0083;"+String(Int(Date().timeIntervalSince1970),radix:16)+";Download Manager;").utf8))
  var x=item;x.name=Torrent.fileName(one.lastPathComponent)
  return try finish(x,one,d)
 }
}
// 额外的追⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠踪服务器：每行一个，可自动取得公共列表。私有种子不使用
enum Trackers{
 static let source=URL(string:"https://raw.githubusercontent.com/ngosang/trackerslist/master/trackers_best.txt")!
 static let file=root.appendingPathComponent("trackers.txt")
 static func parse(_ s:String)->[String]{Array(Torrent.usable(s.split(whereSeparator:{$0.isWhitespace || $0==","}).map(String.init)).prefix(60))}
 static var list:[String]{Preferences.current.btTrackers==true ? parse((try? String(contentsOf:file,encoding:.utf8)) ?? ""):[]}
 private static var asked=Date.distantPast
 // 每天最多更新一次
 static func refresh(){
  guard model.prefs.btTrackers==true,Gate.shared.reason==nil,Date().timeIntervalSince(asked)>3600 else{return}
  let made=(try? fm.attributesOfItem(atPath:file.path)[.modificationDate] as? Date) ?? .distantPast
  guard Date().timeIntervalSince(made)>86400 else{return}
  asked=Date()
  URLSession(configuration:.ephemeral).dataTask(with:URLRequest(url:source,timeoutInterval:20)){d,r,_ in
   guard (r as? HTTPURLResponse)?.statusCode==200,let d,d.count<200_000,!parse(String(decoding:d,as:UTF8.self)).isEmpty else{return}
   try? d.write(to:file,options:.atomic)
  }.resume()
 }
}
// 下载完成⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠后继续做种。用克隆的副本，不会改动用户的文件；退出 Download Manager 即停止
final class Seeds:ObservableObject{
 static let shared=Seeds()
 private let base=root.appendingPathComponent("Seeds"),lock=NSLock()
 private var ready=[UUID:[String]](),running=[UUID:Process]()
 func clean(){try? fm.removeItem(at:base)}
 func prepare(_ id:UUID,_ meta:URL,_ content:URL,_ secret:Bool,_ select:[Int]?,_ prefs:Preferences){
  guard let ratio=prefs.btSeed,ratio>0 else{return}
  let d=base.appendingPathComponent(id.uuidString),m=d.appendingPathComponent("meta.torrent"),out=d.appendingPathComponent("bt")
  do{
   try fm.createDirectory(at:out,withIntermediateDirectories:true)
   try fm.copyItem(at:meta,to:m);try fm.copyItem(at:content,to:out.appendingPathComponent(content.lastPathComponent))
  }catch{try? fm.removeItem(at:d);return}
  let args=Aria.options(out,secret ? nil:dhtFile,upload:prefs.btUpload ?? 100)+Aria.seed(ratio)+(secret ? []:Aria.extra(Trackers.list))+Aria.files(m,select)
  lock.lock();ready[id]=args;lock.unlock()
 }
 func start(_ id:UUID){
  lock.lock();let args=ready.removeValue(forKey:id);lock.unlock()
  guard let args else{return}
  let d=base.appendingPathComponent(id.uuidString),p=Process();p.executableURL=ariaTool;p.arguments=Gate.aria+args;p.currentDirectoryURL=d
  p.environment=["HOME":d.path,"PATH":"/usr/bin:/bin","LC_ALL":"en_US.UTF-8"].merging(Aria.block(Preferences.current.btBlock)){a,_ in a}.merging(Deny.env()){a,_ in a}
  p.standardInput=FileHandle.nullDevice;p.standardOutput=FileHandle.nullDevice;p.standardError=FileHandle.nullDevice
  p.terminationHandler={_ in DispatchQueue.main.async{
   self.running[id]=nil;try? fm.removeItem(at:d)
   if let j=model.items.firstIndex(where:{$0.id==id}),model.items[j].state=="已完成 · 正在做种"{model.items[j].state="已完成";model.save()}
  }}
  guard (try? p.run()) != nil else{try? fm.removeItem(at:d);return}
  running[id]=p
  if let j=model.items.firstIndex(where:{$0.id==id}){model.items[j].state="已完成 · 正在做种";model.save()}
 }
 func active(_ id:UUID)->Bool{running[id] != nil}
 func stop(_ id:UUID){running[id]?.interrupt()}
 func stopAll(){for p in running.values{p.terminate()}}
}
// 添加前的⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠选择：文件列表、保存位置
final class TorrentDraft:ObservableObject{
 @Published var meta:Torrent?
 @Published var chosen=Set<Int>()
 @Published var problem:String?
 @Published var folder=downloads
 @Published var head=false
 var data:Data?,magnet:Magnet?,worker:Worker?
 var name:String{meta?.name ?? magnet?.name ?? magnet?.hash ?? ""}
 func clear(){worker?.stop();worker=nil;meta=nil;data=nil;magnet=nil;problem=nil;chosen=[];head=false}
 func use(_ d:Data)->Bool{
  guard let t=Torrent(d) else{return false}
  data=d;meta=t;chosen=Set(t.files.filter{!$0.pad}.map(\.id));return true
 }
 func fetch(_ m:Magnet){
  magnet=m;let w=Worker();worker=w
  DispatchQueue.global().async{
   let dir=root.appendingPathComponent("Magnet-"+UUID().uuidString)
   defer{try? fm.removeItem(at:dir)}
   let r=Result{try w.metadata(m,dir)}
   DispatchQueue.main.async{[self] in
    guard worker===w else{return};worker=nil
    switch r{case .success(let d):_=use(d);case .failure(let e):if !(e is CancellationError){problem=e.localizedDescription}}
   }
  }
 }
}
let draft=TorrentDraft()
extension Model{
 @discardableResult func openTorrent(_ s:String)->Bool{
  guard let m=Magnet(s) else{return false}
  guard page.isEmpty || page=="添加 URL" else{return true}
  draft.clear();draft.folder=defaultDir("常规");draft.fetch(m);link="";page="BT 下载";return true
 }
 func openTorrentFile(_ f:URL){
  guard page.isEmpty else{return}
  draft.clear();draft.folder=defaultDir("常规")
  guard size(f)<=32<<20,let d=try? Data(contentsOf:f),draft.use(d) else{tell("无法读取种子文件");return}
  page="BT 下载"
 }
 func chooseTorrent(){
  let p=NSOpenPanel();p.allowedContentTypes=[.init(filenameExtension:"torrent") ?? .data]
  if p.runModal() == .OK,let f=p.url{openTorrentFile(f)}
 }
 // 批量添加⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠时不逐个询问，下载全部文件
 func addMagnet(_ g:Magnet){
  guard !items.contains(where:{$0.file==nil && $0.btHash==g.hash}) else{return}
  var x=Item(url:g.url,name:g.name ?? g.hash,count:1,speedLimit:rate);x.torrent=true;x.queueName=selectedQueue;x.queued=true;enqueue(x)
 }
 func addTorrent(_ later:Bool){
  guard let link=draft.meta?.link ?? draft.magnet?.url,let hash=draft.meta?.hash ?? draft.magnet?.hash else{return}
  if let old=items.first(where:{$0.file==nil && $0.btHash==hash}){page="";selected=[old.id];tell("此链接已在下载列表中");return}
  var x=Item(url:link,name:draft.name,count:1,speedLimit:rate);x.torrent=true;x.head=draft.head ? true:nil;x.folder=draft.folder;x.category=group(x.name);x.queueName=selectedQueue;x.queued=later
  if later{x.state="已暂停"}
  if let t=draft.meta,let d=draft.data{
   let all=t.files.filter{!$0.pad}.map(\.id);x.total=t.size(draft.chosen)
   if draft.chosen.count<t.files.count{x.select=all.filter(draft.chosen.contains)}
   if let dir=prefs.tempDirectory,!dir.isEmpty{x.tempRoot=dir}
   do{try fm.createDirectory(at:x.dir,withIntermediateDirectories:true);try d.write(to:x.dir.appendingPathComponent("meta.torrent"))}catch{tell(error.localizedDescription);return}
  }
  let id=x.id;page="";filter=0;category="";query="";selected=[id];enqueue(x)
  if !later{DispatchQueue.main.asyncAfter(deadline:.now()+0.2){self.progress(id,auto:true)}}
 }
}
let torrentNote:LocalizedStringKey="下载时会向其他用户上传已下载的部分，对方能看到你的 IP 地址。BT 不使用代理。"
struct TorrentPage:View{
 @ObservedObject var m:Model
 @ObservedObject var d=draft
 var body:some View{
  VStack(alignment:.leading,spacing:10){
   Text(verbatim:d.name).bold().lineLimit(2).textSelection(.enabled)
   if let t=d.meta{
    let shown=t.files.filter{!$0.pad}
    HStack{
     Toggle("全选",isOn:Binding(get:{d.chosen.count==shown.count},set:{d.chosen=$0 ? Set(shown.map(\.id)):[]}))
     Spacer();Text(verbatim:"\(d.chosen.count)/\(shown.count)    "+bytes(t.size(d.chosen))).foregroundStyle(.secondary)
    }
    ScrollView{LazyVStack(alignment:.leading,spacing:4){ForEach(shown){f in
     HStack{
      Toggle(isOn:Binding(get:{d.chosen.contains(f.id)},set:{if $0{d.chosen.insert(f.id)}else{d.chosen.remove(f.id)}})){Text(verbatim:f.path).lineLimit(1).truncationMode(.middle).help(f.path)}
      Spacer();Text(verbatim:bytes(f.size)).foregroundStyle(.secondary)
     }
    }}.padding(8)}.frame(height:200).background(Color.paper).border(Color.track)
   }else if let p=d.problem{Text(tr(p)).foregroundStyle(.red)}
   else{HStack{ProgressView().controlSize(.small);Text("正在获取种子信息")}}
   HStack{Text("保存到");Text(verbatim:d.folder.path).lineLimit(1).truncationMode(.middle);Spacer();Button("浏览…"){if let f=chooseDir(d.folder){d.folder=f}}}
   Toggle("先下载开头和结尾，方便预览",isOn:$d.head)
   Text(torrentNote).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   HStack{Spacer()
    Button("开始下载"){m.addTorrent(false)}.keyboardShortcut(.defaultAction).disabled(d.meta != nil && d.chosen.isEmpty)
    Button("稍后下载"){m.addTorrent(true)}.disabled(d.meta != nil && d.chosen.isEmpty)
    Button("取消"){m.dismiss()}.keyboardShortcut(.cancelAction)
   }
  }.onDisappear{draft.clear()}
 }
}
struct UploadLimit:View{
 @ObservedObject var m:Model
 var body:some View{
  VStack(alignment:.leading,spacing:4){
   Picker("BT 上传上限",selection:Binding(get:{m.prefs.btUpload ?? 100},set:{m.prefs.btUpload=$0})){ForEach([20,50,100,500,1000],id:\.self){Text(verbatim:"\($0) KB/s").tag($0)};Text("不限速").tag(0)}
   Picker("BT 下载完成后做种",selection:Binding(get:{m.prefs.btSeed ?? 0},set:{m.prefs.btSeed=$0>0 ? $0:nil})){Text("不做种").tag(0.0);ForEach([0.5,1,2],id:\.self){Text("到分享率 \(String(format:"%.1f",$0))").tag($0)}}
   Toggle("不和迅雷等只下载不上传的客户端连接",isOn:Binding(get:{m.prefs.btBlock ?? false},set:{m.prefs.btBlock=$0}))
   Button("不连接的 IP…"){m.visit("不连接的 IP")}
   Toggle("每天更新公共 Tracker 列表",isOn:Binding(get:{m.prefs.btTrackers ?? false},set:{m.prefs.btTrackers=$0}))
   Text(torrentNote).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
  }
 }
}
