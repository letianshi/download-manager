// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit

// 下载完成⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠后：检查压缩包、解压，再按分类做事
extension FileTools{
 // 用系统自⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠带的 tar 从头读到尾，内容不写到磁盘
 static func broken(_ f:URL)->Bool{
  let r=run(URL(fileURLWithPath:"/bin/sh"),["-c","exec /usr/bin/tar -xOf \"$0\" 2>&1 >/dev/null </dev/null",f.path],["PATH":"/usr/bin:/bin","LC_ALL":"en_US.UTF-8"])
  let h=try? FileHandle(forReadingFrom:f);defer{try? h?.close()}
  return Broken.look(r.code,String(decoding:r.out.prefix(1<<20),as:UTF8.self),(try? h?.read(upToCount:16)) ?? Data())
 }
 static let tunes=["mp3","m4a","aac","wav","aif","aiff","alac","mp4","m4b"]
 // “音乐”⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠应用自己的“自动添加”文件夹，放进去就会加入资料库
 static func shelf(_ home:URL)->URL?{
  let base=home.appendingPathComponent("Music")
  for d in ["Music/Media.localized","Music/Media","iTunes/iTunes Media"]{for n in ["Automatically Add to Music.localized","Automatically Add to Music","Automatically Add to iTunes.localized"]{
   let u=base.appendingPathComponent(d+"/"+n);var on=ObjCBool(false);if FileManager.default.fileExists(atPath:u.path,isDirectory:&on),on.boolValue{return u}
  }}
  return nil
 }
 static func shelve(_ f:URL,_ home:URL,_ ffmpeg:URL)throws{
  guard let to=shelf(home) else{throw Problem("请先打开一次“音乐”应用，再试")}
  let fm=FileManager.default,box=fm.temporaryDirectory.appendingPathComponent(UUID().uuidString);try fm.createDirectory(at:box,withIntermediateDirectories:true);defer{try? fm.removeItem(at:box)}
  var one=box.appendingPathComponent(f.lastPathComponent);try fm.copyItem(at:f,to:one)
  // “音乐”⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠不认识 FLAC、Opus 等格式，转成 M4A 再放
  if !tunes.contains(f.pathExtension.lowercased()){one=try sound("m4a",one,ffmpeg)}
  try fm.moveItem(at:one,to:free(to.appendingPathComponent(one.lastPathComponent)))
 }
}
let brokenNote="压缩包已损坏，请重新下载"
extension Model{
 func settle(_ id:UUID){
  guard let x=items.first(where:{$0.id==id}),let f=x.file else{return}
  guard prefs.testZip != false,FileTools.archive(f) != nil,size(f)<=8<<30 else{carry(id);return}
  DispatchQueue.global(qos:.utility).async{
   let bad=FileTools.broken(f)
   present{[self] in
    guard bad else{carry(id);return}
    if let i=items.firstIndex(where:{$0.id==id}){items[i].state="已完成 · "+brokenNote;save();if !Quiet.shared.on{Notices.shared.post(items[i],tr(brokenNote))}}
   }
  }
 }
 private func carry(_ id:UUID){
  guard let x=items.first(where:{$0.id==id}),let f=x.file else{return}
  if let k=x.pack{process(x){[try Pictures.pack($0,k)]}}
  let act=prefs.after?[x.kind] ?? ""
  if FileTools.archive(f) != nil,prefs.unpack==true || act=="unpack"{process(x){_=try FileTools.unpack($0,Passwords.list);return[]}}
  switch act{
  case "music":if classify(f.lastPathComponent)=="音乐"{toMusic(x)}
  case "jpg","png":if Pictures.fits(f){process(x){f in do{_=try Pictures.convert(f,act)}catch let e as FileTools.Problem where e.errorDescription=="已经是这种格式了"{};return[]}}
  case "open":NSWorkspace.shared.open(f)
  case "reveal":NSWorkspace.shared.activateFileViewerSelecting([f])
  case let s where s.hasPrefix("run:"):Shortcuts.shared.run(f,String(s.dropFirst(4)))
  default:break
  }
 }
 func toMusic(_ x:Item){process(x){try FileTools.shelve($0,fm.homeDirectoryForCurrentUser,ffmpegTool);return[]}}
}
struct AfterPage:View{
 @ObservedObject var m:Model
 @ObservedObject var s=Shortcuts.shared
 private func choices(_ k:String)->[(String,String)]{
  (k=="压缩文件" ? [("unpack","解压")]:[])+(k=="音乐" ? [("music","加入“音乐”应用")]:[])+(["压缩文件","音乐","程序","视频"].contains(k) ? []:[("jpg","把图片转成 JPEG"),("png","把图片转成 PNG")])+[("open","打开"),("reveal","打开文件夹")]
 }
 var body:some View{
  VStack(alignment:.leading,spacing:10){
   Text("每个分类下载完后，自动做一件事。").foregroundStyle(.secondary)
   ScrollView{Grid(alignment:.leading,horizontalSpacing:14,verticalSpacing:8){ForEach(m.groups,id:\.self){k in
    let now=m.prefs.after?[k] ?? "",runs=Array(Set(s.names.map{"run:"+$0}+(now.hasPrefix("run:") ? [now]:[]))).sorted()
    GridRow{Text(tr(k)).accessibilityHidden(true);Picker(tr(k),selection:Binding(get:{now},set:{v in var a=m.prefs.after ?? [:];a[k]=v.isEmpty ? nil:v;m.prefs.after=a.isEmpty ? nil:a;m.storePrefs()})){
     Text("无").tag("");ForEach(choices(k),id:\.0){Text(tr($0.1)).tag($0.0)};if !runs.isEmpty{Divider()};ForEach(runs,id:\.self){Text(verbatim:String($0.dropFirst(4))).tag($0)}
    }.labelsHidden().frame(maxWidth:320,alignment:.leading)}
   }}.padding(8).frame(maxWidth:.infinity,alignment:.leading)}.frame(height:220).background(Color.paper).border(Color.track)
   HStack{Spacer();Button("关闭"){m.page=""}.keyboardShortcut(.cancelAction)}
  }.onAppear{s.load()}
 }
}
// 批量改名⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠：添加一批链接时批量改名，或者给选中的任务改名。先看结果再确定
final class Naming:ObservableObject{
 static let shared=Naming()
 @Published var rule=""
 @Published var from=1
 @Published var group=""
 func clear(){rule="";from=1;group=""}
}
struct NamingFields:View{
 @ObservedObject var n=Naming.shared
 let old:[String]
 var body:some View{
  VStack(alignment:.leading,spacing:6){
   HStack{Text("批量改名");TextField("{name} - {n}",text:$n.rule).accessibilityLabel(tr("批量改名"));Stepper(value:$n.from,in:0...99999){Text(verbatim:tr("从几开始")+"  \(n.from)")}.fixedSize()}
   if !n.rule.trimmingCharacters(in:.whitespaces).isEmpty{
    let l=old.prefix(3).enumerated().map{Batch.name(n.rule,$0.element,$0.offset,old.count,from:n.from)}
    Text(verbatim:l.joined(separator:"\n")+(old.count>3 ? "\n… "+Batch.name(n.rule,old.last!,old.count-1,old.count,from:n.from):"")).font(.caption).lineLimit(4).truncationMode(.middle).foregroundStyle(.secondary)
   }else{Text("{n} 是编号，{name} 是原来的名字。留空就不改名。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)}
  }
 }
}
extension Model{
 // 链接里的⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠文件名，只用来预览
 static func guess(_ s:String)->String{let u=URL(string:Links.read(s).url),n=u?.lastPathComponent ?? "";return n.isEmpty || n=="/" ? "download":n}
 func addBatch(){
  let n=Naming.shared,l=Series.lines(batch),set=Tags.clean(n.group);media=false
  for (i,u) in l.enumerated(){link=u;add{x in x.name=Batch.name(n.rule,x.name,i,l.count,from:n.from);if !set.isEmpty{x.set=set}}}
  if batchPasswords.count>0{for p in batchPasswords.reversed(){Passwords.use(p)};batchPasswords=[]}
  link="";batchFrom=nil;page="";n.clear()
 }
 // 按列表里⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠看到的顺序编号
 var renaming:[Item]{visible.filter{selected.contains($0.id) && active[$0.id]==nil && !Seeds.shared.active($0.id)}}
 func renameBatch(){
  let n=Naming.shared,l=renaming;page=""
  for (i,x) in l.enumerated(){
   let to=Batch.name(n.rule,x.file?.lastPathComponent ?? x.name,i,l.count,from:n.from);guard let k=items.firstIndex(where:{$0.id==x.id}) else{continue}
   if let f=x.file{if let g=try? FileTools.rename(f,to){items[k].file=g;items[k].name=g.lastPathComponent}}else{items[k].name=to}
  }
  n.clear();save();Lost.shared.look()
 }
}
struct RenamePage:View{
 @ObservedObject var m:Model
 @ObservedObject var n=Naming.shared
 var body:some View{
  VStack(alignment:.leading,spacing:12){
   NamingFields(old:m.renaming.map{$0.file?.lastPathComponent ?? $0.name})
   HStack{Spacer();Button("取消"){n.clear();m.page=""}.keyboardShortcut(.cancelAction);Button("确定"){m.renameBatch()}.keyboardShortcut(.defaultAction).disabled(n.rule.trimmingCharacters(in:.whitespaces).isEmpty)}
  }
 }
}
// 网站上的⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠文件换了新版时提醒。只看用户点过“提醒我”的，一天问一次，只读响应头
enum Marks{
 private static let lock=NSLock();private static var list=[UUID:Mark]()
 static func put(_ id:UUID,_ h:[String:String]){if let m=Mark(h){lock.lock();list[id]=m;lock.unlock()}}
 static func take(_ id:UUID)->Mark?{lock.lock();defer{lock.unlock()};return list.removeValue(forKey:id)}
}
final class Fresh{
 static let shared=Fresh()
 static let note="网站上有新版本"
 private var busy=false,at=Date.distantPast
 private static func ask(_ x:Item,_ p:Preferences)->Mark?{
  let route=p.route(x.url),r=FileTools.run(URL(fileURLWithPath:"/usr/bin/curl"),["-q","-sSL","--proto","=https,http","--connect-timeout",String(p.timeout),"-m","40","-r","0-0","--max-filesize","1","-D","-","-o","/dev/null"]+Gate.curl(route)+(route.isEmpty ? []:["--proxy",route])+(x.referer.map{["-e",$0]} ?? [])+["--",x.url.absoluteString],["PATH":"/usr/bin:/bin"],limit:60)
  return Mark.read(String(decoding:r.out,as:UTF8.self))
 }
 static func fits(_ x:Item)->Bool{x.file != nil && x.stream != true && x.torrent != true && x.gallery != true && x.zip==nil && x.parts==nil && model.again(x) && ["http","https"].contains(x.url.scheme?.lowercased() ?? "")}
 func tick(){
  guard !busy,Date().timeIntervalSince(at)>(isolated ? 1:60),Link.shared.online,Gate.shared.reason==nil else{return};at=Date()
  let every:TimeInterval=isolated ? 2:86400
  guard let x=model.items.first(where:{$0.watch==true && Self.fits($0) && $0.state=="已完成" && Date().timeIntervalSince($0.looked ?? .distantPast)>every}) else{return}
  busy=true;let p=model.prefs
  DispatchQueue.global(qos:.utility).async{
   let now=Self.ask(x,p)
   DispatchQueue.main.async{
    self.busy=false;guard let i=model.items.firstIndex(where:{$0.id==x.id}) else{return}
    model.items[i].looked=Date()
    // 以前下载⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的没有记下版本，第一次先和文件大小比
    if let now{let old=model.items[i].mark ?? Mark(size:x.total);if now.newer(than:old){model.items[i].state="已完成 · "+Self.note;Notices.shared.post(model.items[i],tr(Self.note))}else if model.items[i].mark==nil{model.items[i].mark=now}}
    model.save()
   }
  }
 }
}
extension Mark{init(size:Int64){self.size=size>0 ? size:nil}}
extension Model{
 @ViewBuilder func freshMenu(_ x:Item)->some View{
  if Fresh.fits(x){Toggle("有新版本时提醒我",isOn:Binding(get:{x.watch==true},set:{v in for y in self.selected.contains(x.id) ? self.chosen:[x] where Fresh.fits(y){if let i=self.items.firstIndex(where:{$0.id==y.id}){self.items[i].watch=v ? true:nil;self.items[i].looked=nil}};self.save()}))}
  if let f=x.file,!f.hasDirectoryPath,["html","htm"].contains(f.pathExtension.lowercased()),x.note != tr("离线网站"){Button("存成 PDF"){self.process(x){[try FileTools.paper($0)]}};Button("存成文字"){self.process(x){[try FileTools.plainPage($0)]}}}
  if x.file.map({classify($0.lastPathComponent)=="音乐"})==true{Button("加入“音乐”应用"){for y in self.selected.contains(x.id) ? self.chosen:[x] where y.file.map({classify($0.lastPathComponent)=="音乐"})==true{self.toMusic(y)}}}
 }
}
struct GroupField:View{@ObservedObject var n=Naming.shared;var body:some View{TextField(tr("可以不填"),text:$n.group).accessibilityLabel(tr("分组"))}}
// 站点抓取⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠器：上次保存的同一个网站
extension Model{
 var earlier:URL?{
  guard let s=URL(string:project.start) else{return nil}
  return items.first{x in x.note==tr("离线网站") && x.url==s && x.file.map{fm.fileExists(atPath:$0.path) && fm.fileExists(atPath:$0.deletingLastPathComponent().appendingPathComponent(".site/index.json").path)}==true}?.file?.deletingLastPathComponent()
 }
}
