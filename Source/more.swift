// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit
import WebKit
import UniformTypeIdentifiers

// 常用设置⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠：给一套视频选项起个名字，下次一点就用
struct Habit:Codable,Hashable{var name:String,options:VideoOptions}
extension Model{
 func apply(_ h:Habit){var v=h.options;v.from=video.from;v.to=video.to;v.wait=video.wait;if incoming?.quality != nil{v.cap=nil};video=v}
 func keepHabit(_ name:String){
  let n=String(name.trimmingCharacters(in:.whitespacesAndNewlines).prefix(40));guard !n.isEmpty,video.valid else{return}
  prefs.habits=((prefs.habits ?? []).filter{$0.name != n}+[Habit(name:n,options:video.habit)]).suffix(30).map{$0};storePrefs()
 }
}
struct HabitBar:View{
 @ObservedObject var m:Model
 private var now:String?{let v=m.video.habit;return m.prefs.habits?.first{$0.options==v}?.name}
 var body:some View{
  let l=m.prefs.habits ?? []
  HStack{
   Text("常用设置")
   Menu{
    ForEach(l,id:\.name){h in Button{m.apply(h)}label:{if h.name==now{Label(h.name,systemImage:"checkmark")}else{Text(verbatim:h.name)}}}
    if !l.isEmpty{Divider()}
    Button("把现在的选项存成常用设置…"){if let s=m.ask("把现在的选项存成常用设置…","起个名字。清晰度、格式、音轨和字幕都会记住，时间段不记。",now ?? ""){m.keepHabit(s)}}.disabled(m.video.habit.empty || !m.video.valid)
    if !l.isEmpty{Menu("删除"){ForEach(l,id:\.name){h in Button{m.prefs.habits?.removeAll{$0.name==h.name};m.storePrefs()}label:{Text(verbatim:h.name)}}}}
   }label:{Text(verbatim:now ?? tr("选择…"))}.fixedSize().accessibilityLabel(tr("常用设置"))
  }
 }
}
// 可以展开⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的一段，记得自己开没开
final class Fold:ObservableObject{@Published var on:Bool;init(_ on:Bool){self.on=on}}
struct FoldGroup<C:View>:View{
 let title:String,content:C
 @StateObject private var s:Fold
 init(_ title:String,open:Bool,@ViewBuilder _ content:()->C){self.title=title;self.content=content();_s=StateObject(wrappedValue:Fold(open))}
 var body:some View{DisclosureGroup(isExpanded:$s.on){content}label:{Text(verbatim:tr(title))}}
}
// 直播录制⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的三个限制，只对直播起作用
struct LiveFields:View{
 @ObservedObject var m:Model
 var open:Bool?
 private func pick(_ k:WritableKeyPath<VideoOptions,Int?>)->Binding<Int>{Binding(get:{m.video[keyPath:k] ?? 0},set:{m.video[keyPath:k]=$0>0 ? $0:nil})}
 private func long(_ s:Int)->String{s%3600==0 ? tr("\(s/3600) 小时"):tr("\(s/60) 分钟")}
 var body:some View{
  // 设过限制⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的打开着，免得忘了
  FoldGroup("直播录制",open:open ?? !(m.video.stop==nil && m.video.last==nil && m.video.split==nil)){
   VStack(alignment:.leading,spacing:8){
    Picker("录够就停",selection:pick(\.stop)){Text("不限").tag(0);ForEach([1800,3600,7200,10800,21600,43200],id:\.self){Text(verbatim:long($0)).tag($0)}}.fixedSize()
    Picker("只留最近",selection:pick(\.last)){Text("全部").tag(0);ForEach([600,1800,3600,7200],id:\.self){Text(verbatim:long($0)).tag($0)}}.fixedSize()
    Picker("分成几个文件，每个",selection:pick(\.split)){Text("不分").tag(0);ForEach([900,1800,3600,7200],id:\.self){Text(verbatim:long($0)).tag($0)}}.fixedSize()
    Text("只对正在直播的内容有用。分文件在录完以后进行，会放进一个文件夹。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   }.padding(.top,6).frame(maxWidth:.infinity,alignment:.leading)
  }
 }
}
// 只留在菜单栏
func dockShown(){
 let to:NSApplication.ActivationPolicy=model.prefs.menuOnly==true && agreed ? .accessory:.regular
 guard NSApp.activationPolicy() != to else{return}
 let front=NSApp.isActive,w=NSApp.keyWindow;NSApp.setActivationPolicy(to)
 // 换的时候⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠系统会把窗口退到后面
 if front{DispatchQueue.main.async{NSApp.activate(ignoringOtherApps:true);w?.makeKeyAndOrderFront(nil)}}
}
// 小窗口：⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠总在最前，只显示正在下载的
final class Mini:NSObject,NSWindowDelegate,ObservableObject{
 static let shared=Mini()
 private(set) var window:NSPanel?
 // 在小窗口⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠里停下的还留着，好让用户接着下
 @Published var held=[UUID]()
 static var on:Bool{store.object(forKey:"mini") as? Bool ?? false}
 func show(_ on:Bool){
  store.set(on,forKey:"mini");model.objectWillChange.send()
  guard on else{held=[];window?.close();return}
  if let w=window{w.orderFrontRegardless();return}
  let h=NSHostingController(rootView:MiniView(m:model).directed());h.sizingOptions=[.preferredContentSize]
  let w=NSPanel(contentViewController:h);w.styleMask=[.titled,.closable,.utilityWindow,.nonactivatingPanel];w.title=tr("下载小窗口")
  w.level = .floating;w.hidesOnDeactivate=false;w.isReleasedWhenClosed=false;w.collectionBehavior=[.canJoinAllSpaces,.fullScreenAuxiliary];w.delegate=self
  let f=NSScreen.main?.visibleFrame ?? .zero,at=store.string(forKey:"miniAt").map(NSPointFromString) ?? NSPoint(x:f.maxX-340,y:f.maxY-20)
  w.setFrameTopLeftPoint(NSScreen.screens.contains{$0.frame.insetBy(dx:-20,dy:-20).contains(NSPoint(x:at.x+20,y:at.y-20))} ? at:NSPoint(x:f.maxX-340,y:f.maxY-20))
  window=w;w.orderFrontRegardless()
 }
 func windowDidMove(_ n:Notification){if let w=window{store.set(NSStringFromPoint(NSPoint(x:w.frame.minX,y:w.frame.maxY)),forKey:"miniAt")}}
 // 高度跟着⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠内容变时，上边不动
 func windowWillClose(_ n:Notification){window=nil;if !quitting{store.set(false,forKey:"mini");model.objectWillChange.send()}}
 var quitting=false
 func pause(_ x:Item){if !held.contains(x.id){held.append(x.id)};model.pause([x])}
 func go(_ x:Item){held.removeAll{$0==x.id};model.wake([x])}
 func drop(_ x:Item){
  held.removeAll{$0==x.id};model.pause([x])
  // 等下载进⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠程停稳再删，删除前仍会确认
  func later(_ n:Int){DispatchQueue.main.asyncAfter(deadline:.now()+0.2){if model.active[x.id] == nil{model.remove(model.items.filter{$0.id==x.id && $0.file==nil})}else if n>0{later(n-1)}}}
  later(40)
 }
}
struct MiniView:View{
 @ObservedObject var m:Model
 @ObservedObject var s=Mini.shared
 private func part(_ x:Item)->Double?{x.total>0 ? min(1,Double(x.done)/Double(x.total)):nil}
 private func button(_ icon:String,_ title:String,_ x:Item,_ go:@escaping()->Void)->some View{
  Button(action:go){Image(systemName:icon).frame(width:16,height:16)}.buttonStyle(.borderless).help(tr(title)).accessibilityLabel(tr(title)+", "+x.name)
 }
 var body:some View{
  let l=m.items.filter{m.active[$0.id] != nil || s.held.contains($0.id) && $0.file==nil}
  VStack(alignment:.leading,spacing:10){
   if l.isEmpty{Text("没有正在下载的任务").foregroundStyle(.secondary).frame(maxWidth:.infinity,minHeight:36)}
   ForEach(l.prefix(6)){x in let run=m.active[x.id] != nil
    VStack(alignment:.leading,spacing:3){
     HStack(spacing:6){
      Text(verbatim:x.name).lineLimit(1).truncationMode(.middle).font(.system(size:12*zoom));Spacer(minLength:4)
      if run{button("pause.fill","停止下载",x){s.pause(x)}}else{button("play.fill","继续下载",x){s.go(x)}}
      button("xmark","删除",x){s.drop(x)}
     }
     if let p=part(x){ProgressView(value:p)}else if run{ProgressView().progressViewStyle(.linear)}else{ProgressView(value:0)}
     HStack{Text(verbatim:part(x).map{"\(Int($0*100))%"} ?? tr(bytes(x.done)));Spacer();Text(verbatim:run ? tr(bytes(x.speed)+"/秒")+(x.remaining.isEmpty ? "":"   "+x.remaining):tr("已暂停"))}.font(.system(size:10*zoom).monospacedDigit()).foregroundStyle(.secondary)
    }.accessibilityElement(children:.contain)
   }
   if l.count>6{Text(tr("还有 \(l.count-6) 个")).font(.caption).foregroundStyle(.secondary)}
  }.padding(12).frame(width:320*zoom)
 }
}
// 播放列表⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠：下载完一个就更新一次列表文件
struct Row:Codable,Hashable{var id:UUID,title:String,at:Int}
extension Model{
 func listFile(_ id:UUID){
  let l=items.filter{$0.row?.id==id && $0.file != nil && !Lost.gone.contains($0.id)}.sorted{$0.row!.at<$1.row!.at};guard let f=l.first,let dir=f.file?.deletingLastPathComponent() else{return}
  _=try? Tunes.save(f.row!.title,id.uuidString,l.map{(($0.file!.lastPathComponent as NSString).deletingPathExtension,$0.file!)},dir)
 }
 private func media(_ x:Item)->[Item]{(selected.contains(x.id) ? visible.filter{selected.contains($0.id)}:[x]).filter{$0.file.map{!$0.hasDirectoryPath && ["视频","音乐"].contains(classify($0.lastPathComponent))}==true}}
 @ViewBuilder func moreMenu(_ x:Item)->some View{
  if let f=x.file{
   let folder=f.hasDirectoryPath || x.gallery==true,l=(selected.contains(x.id) ? chosen:[x]).filter{$0.file.map(Pictures.fits)==true}
   if Pictures.fits(f) && !folder || x.gallery==true{Menu("转换图片"){ForEach(["jpg","png","heic"],id:\.self){k in Button{for y in l.isEmpty ? [x]:l{self.process(y){[try Pictures.convert($0,k)]}}}label:{Text(verbatim:k=="jpg" ? "JPEG":k.uppercased())}}}}
   if x.gallery==true{Button("打包成漫画（CBZ）"){self.process(x){[try Pictures.pack($0,"cbz")]}};Button("合成一个 PDF"){self.process(x){[try Pictures.pack($0,"pdf")]}}}
   else if l.count>1{Button("打包成漫画（CBZ）"){self.bind(l,"cbz")};Button("合成一个 PDF"){self.bind(l,"pdf")}}
   let songs=media(x)
   if songs.count>1{Button("做成播放列表文件…"){self.makeList(songs)}}
   if songs.contains(where:{classify($0.file!.lastPathComponent)=="音乐"}){Button("合成有声书…"){BookDraft.shared.open(songs.compactMap(\.file))}}
   if prefs.depot?.place != nil{Button("上传到自己的服务器"){for y in self.selected.contains(x.id) ? self.chosen:[x] where y.file != nil{self.send(y)}}}
  }else if active[x.id]==nil,x.stream != true,x.torrent != true,x.sessionSource != true,!x.waiting,Relic.fits(x.url){Button("去互联网档案馆找旧副本…"){self.relic(x)}}
 }
 // 按列表里看到的顺序
 private func bind(_ l:[Item],_ kind:String){
  let ids=Set(l.map(\.id)),all=visible.filter{ids.contains($0.id)}.compactMap(\.file);guard let one=l.first,let first=all.first,let s=ask(kind=="pdf" ? "合成一个 PDF":"打包成漫画（CBZ）","文件名",first.deletingPathExtension().lastPathComponent) else{return}
  let to=first.deletingLastPathComponent().appendingPathComponent(Torrent.fileName(s.isEmpty ? "images":s)+"."+kind);process(one){_ in [kind=="pdf" ? try Pictures.pdf(all,to):try Pictures.cbz(all,to)]}
 }
 private func makeList(_ l:[Item]){
  let all=l.compactMap(\.file);guard let f=all.first,let s=ask("做成播放列表文件…","文件名",f.deletingLastPathComponent().lastPathComponent) else{return}
  do{let u=try Tunes.save(Torrent.fileName(s.isEmpty ? "playlist":s),UUID().uuidString,all.map{($0.deletingPathExtension().lastPathComponent,$0)},f.deletingLastPathComponent());NSWorkspace.shared.activateFileViewerSelecting([u])}catch{NSApp.presentError(error)}
 }
}
// 有声书
final class BookDraft:ObservableObject{
 static let shared=BookDraft()
 struct Part:Identifiable{let id=UUID();var name:String,file:URL}
 @Published var list=[Part]()
 @Published var book=Book()
 @Published var done:Double?
 @Published var note=""
 func open(_ l:[URL]){
  guard model.page.isEmpty,done==nil else{return}
  list=[];book=Book();note="";add(l);book.title=l.first?.deletingLastPathComponent().lastPathComponent ?? "";model.page="合成有声书"
 }
 func add(_ l:[URL]){list+=l.filter{classify($0.lastPathComponent)=="音乐" || $0.pathExtension.lowercased()=="m4b"}.map{Part(name:$0.deletingPathExtension().lastPathComponent,file:$0)}}
 func choose(){let p=NSOpenPanel();p.allowedContentTypes=[.audio];p.allowsMultipleSelection=true;if p.runModal() == .OK{add(p.urls.sorted{$0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending})}}
 func cover(){let p=NSOpenPanel();p.allowedContentTypes=[.image];if p.runModal() == .OK{book.image=p.url}}
 func move(_ i:Int,_ by:Int){guard list.indices.contains(i),list.indices.contains(i+by) else{return};list.swapAt(i,i+by)}
 func make(){
  guard let f=list.first?.file else{return}
  let b=book,l=list.map{($0.name,$0.file)},to=f.deletingLastPathComponent().appendingPathComponent(Torrent.fileName(b.title.isEmpty ? "audiobook":b.title)+".m4b");done=0;note=""
  DispatchQueue.global().async{
   let r=Result{try b.make(l,to,ffmpegTool){v in DispatchQueue.main.async{self.done=min(0.99,v)}}}
   DispatchQueue.main.async{self.done=nil;switch r{case .success(let u):self.note="";if model.page=="合成有声书"{model.page=""};NSWorkspace.shared.activateFileViewerSelecting([u]);case .failure(let e):self.note=e.localizedDescription}}
  }
 }
}
struct BookPage:View{
 @ObservedObject var m:Model
 @ObservedObject var d=BookDraft.shared
 var body:some View{
  VStack(alignment:.leading,spacing:10){
   Text("把几个音频合成一个有声书（M4B），每个文件是一章。原文件会保留。").foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   ScrollView{VStack(spacing:4){ForEach(Array(d.list.enumerated()),id:\.element.id){i,x in HStack{
    Text(verbatim:"\(i+1)").monospacedDigit().foregroundStyle(.secondary).frame(width:28,alignment:.trailing)
    TextField("",text:Binding(get:{x.name},set:{v in if let k=d.list.firstIndex(where:{$0.id==x.id}){d.list[k].name=v}})).accessibilityLabel(tr("章节名")+" \(i+1)")
    Button("↑"){d.move(i,-1)}.disabled(i==0).accessibilityLabel(tr("上移")+", "+x.name);Button("↓"){d.move(i,1)}.disabled(i==d.list.count-1).accessibilityLabel(tr("下移")+", "+x.name)
    Button{d.list.removeAll{$0.id==x.id}}label:{Image(systemName:"minus.circle")}.accessibilityLabel(tr("删除")+", "+x.name)
   }}}.padding(8)}.frame(height:190).background(Color.paper).border(Color.track)
   HStack{Button("添加文件…"){d.choose()};Spacer()}
   Grid(alignment:.leading,verticalSpacing:8){
    GridRow{Text("书名");TextField("",text:$d.book.title).accessibilityLabel(tr("书名"))}
    GridRow{Text("作者");TextField("",text:$d.book.author).accessibilityLabel(tr("作者"))}
    GridRow{Text("封面");HStack{Text(verbatim:d.book.image?.lastPathComponent ?? tr("可以不填")).lineLimit(1).truncationMode(.middle).foregroundStyle(.secondary);Spacer();Button("浏览…"){d.cover()}}}
   }
   if let p=d.done{ProgressView(value:p)};if !d.note.isEmpty{Text(tr(d.note)).foregroundStyle(.red).fixedSize(horizontal:false,vertical:true)}
   HStack{Spacer();Button("关闭"){m.page=""}.keyboardShortcut(.cancelAction);Button("合成"){d.make()}.keyboardShortcut(.defaultAction).disabled(d.list.isEmpty || d.done != nil)}
  }.disabled(false)
 }
}
// 下完自动⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠上传到自己的服务器。一次传一个，没传完的下次打开后接着传
final class Sender:ObservableObject{
 static let shared=Sender()
 static let going="正在上传",doneNote="已上传"
 private var job:Process?,now:UUID?,tries=[UUID:Int](),next=[UUID:Date]()
 private static let why=["login":"上传失败，用户名或密码不对","denied":"上传失败，没有写入权限","missing":"上传失败，服务器上没有这个文件夹","dav":"上传失败，这个地址不支持 WebDAV","full":"上传失败，服务器空间不足","tls":"上传失败，服务器的证书不受信任","changed":"服务器的身份与上次不同，已停止连接","gone":"上传失败，找不到文件","https":"授权下载需要 HTTPS"]
 static func ask(_ d:Depot,_ f:URL)->Data?{
  guard let u=d.place else{return nil}
  return (try? JSONSerialization.data(withJSONObject:["send":true,"url":u.absoluteString,"user":d.user,"password":Keychain.get(d.account) ?? "","file":f.path,"root":root.path])).map{$0+Data("\n".utf8)}
 }
 private func note(_ id:UUID,_ s:String){if let i=model.items.firstIndex(where:{$0.id==id}),!model.items[i].state.contains("正在处理"){model.items[i].state="已完成"+(s.isEmpty ? "":" · "+s)}}
 func tick(){
  guard job==nil,let d=model.prefs.depot,d.place != nil,Link.shared.online,Gate.shared.reason==nil else{return}
  guard let x=model.items.first(where:{$0.sent==false && $0.file != nil && !$0.state.contains("正在处理") && (next[$0.id] ?? .distantPast)<=Date()}),let f=x.file,let body=Self.ask(d,f) else{return}
  let p=Process(),input=Pipe(),out=Pipe(),id=x.id;p.executableURL=python;p.arguments=["-I","-B",helper("listing")];p.environment=Gate.env;p.standardInput=input;p.standardOutput=out;p.standardError=FileHandle.nullDevice
  guard (try? p.run()) != nil else{return}
  job=p;now=id;note(id,Self.going);var rest=Data(),last=[String:Any]()
  try? input.fileHandleForWriting.write(contentsOf:body);try? input.fileHandleForWriting.close()
  DispatchQueue.global(qos:.utility).async{
   while true{
    let b=out.fileHandleForReading.availableData;if b.isEmpty{break};rest.append(b)
    while let k=rest.firstIndex(of:10){
     if let o=try? JSONSerialization.jsonObject(with:rest[rest.startIndex..<k]) as? [String:Any]{last=o;if let n=o["sent"] as? Double,let all=o["size"] as? Double,all>0,n>0{DispatchQueue.main.async{if self.now==id{self.note(id,Self.going+" \(Int(100*min(1,n/all)))%")}}}}
     rest.removeSubrange(rest.startIndex...k)
    }
   }
   p.waitUntilExit();let end=last;DispatchQueue.main.async{self.finish(id,end)}
  }
 }
 private func finish(_ id:UUID,_ r:[String:Any]){
  job=nil;now=nil;guard let i=model.items.firstIndex(where:{$0.id==id}) else{return}
  if r["done"] != nil{model.items[i].sent=true;note(id,Self.doneNote);tries[id]=nil}
  else{
   let e=r["error"] as? String ?? "network",n=(tries[id] ?? 0)+1;tries[id]=n
   // 连不上时⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠过一会儿再试，别的问题要用户处理
   if e=="network",n<6{next[id]=Date().addingTimeInterval(isolated ? 1:Double(n)*60);note(id,"连不上服务器，稍后再传")}
   else{model.items[i].sent=nil;tries[id]=nil;note(id,Self.why[e] ?? "上传失败，连不上服务器");if !Quiet.shared.on{Notices.shared.post(model.items[i],tr(Self.why[e] ?? "上传失败，连不上服务器"))}}
  }
  model.save()
 }
 func stop(){job?.terminate()}
 // 试一下：⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠传一个很小的文件，再看结果
 func trial(_ d:Depot,_ done:@escaping(String)->Void){
  let f=fm.temporaryDirectory.appendingPathComponent("Download Manager test.txt");try? "Download Manager\n".write(to:f,atomically:true,encoding:.utf8)
  guard let body=Self.ask(d,f) else{done("请检查地址");return}
  DispatchQueue.global().async{
   let out=Picking.run(python,["-I","-B",helper("listing")],body),o=out.split(separator:10).last.flatMap{try? JSONSerialization.jsonObject(with:Data($0)) as? [String:Any]} ?? [:];try? fm.removeItem(at:f)
   DispatchQueue.main.async{done(o["done"] != nil ? "可以上传。服务器上多了一个测试文件，可以删掉。":Self.why[o["error"] as? String ?? ""] ?? "上传失败，连不上服务器")}
  }
 }
}
extension Model{
 func send(_ x:Item){if let i=items.firstIndex(where:{$0.id==x.id}),items[i].file != nil{items[i].sent=false;save()}}
}
struct DepotPage:View{
 @ObservedObject var m:Model
 @ObservedObject private var s=State.shared
 private final class State:ObservableObject{static let shared=State();@Published var password="";@Published var note="";@Published var busy=false}
 private var d:Depot{m.prefs.depot ?? Depot()}
 private func edit(_ f:(inout Depot)->Void){var x=d;f(&x);m.prefs.depot=x.url.isEmpty && x.user.isEmpty ? nil:x;s.note=""}
 private func keep(){m.storePrefs();if !s.password.isEmpty,d.place != nil,Keychain.set(d.account,s.password){s.password=""}}
 var body:some View{
  let ok=d.place != nil,safe=d.place?.scheme != "http"
  VStack(alignment:.leading,spacing:12){
   Text("把下载好的文件传到自己的 NAS 或服务器，支持 WebDAV 和 SFTP。本机的文件会保留，服务器上的同名文件不会被覆盖。").foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   Grid(alignment:.leading,verticalSpacing:8){
    GridRow{Text("地址");TextField("https://nas.local:5006/downloads",text:Binding(get:{d.url},set:{v in edit{$0.url=v}})).accessibilityLabel(tr("地址"))}
    GridRow{Text("用户名");TextField("",text:Binding(get:{d.user},set:{v in edit{$0.user=v}})).accessibilityLabel(tr("用户名"))}
    GridRow{Text("密码");SecureField(ok && s.password.isEmpty && Keychain.get(d.account) != nil ? tr("已保存在钥匙串"):"",text:$s.password).accessibilityLabel(tr("密码"))}
   }
   Text("SFTP 写成 sftp://主机/文件夹。没填密码时用这台 Mac 上的 SSH 密钥。密码存在 macOS 钥匙串。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   if ok && !safe{Text("http 不加密，只能用在自己家里的网络。").font(.caption).foregroundStyle(.orange).fixedSize(horizontal:false,vertical:true)}
   if !ok && !d.url.isEmpty{Text("请检查地址").font(.caption).foregroundStyle(.red)}
   Toggle("下载完成后自动上传",isOn:Binding(get:{d.on},set:{v in edit{$0.on=v}})).disabled(!ok)
   if !s.note.isEmpty{Text(tr(s.note)).fixedSize(horizontal:false,vertical:true)}
   HStack{Button("试一下"){keep();s.busy=true;s.note="";Sender.shared.trial(d){s.note=$0;s.busy=false}}.disabled(!ok || s.busy);if s.busy{ProgressView().controlSize(.small)};Spacer();Button("确定"){keep();s.password="";s.note="";m.page=""}.keyboardShortcut(.defaultAction)}
  }
 }
}
// 互联网档⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠案馆：每次都由用户点，先说清楚会发送什么
extension Model{
 static let library=isolated ? ProcessInfo.processInfo.environment["FLUX_TEST_ARCHIVE"] ?? "https://web.archive.org":"https://web.archive.org"
 // 互联网档⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠案馆不接受没写明程序名的请求（一律 429），所以如实写上
 static func archive(_ u:URL)->Bool{guard let h=u.host?.lowercased() else{return false};return h=="archive.org" || h.hasSuffix(".archive.org") || h==URL(string:library)?.host}
 func findRelic(_ u:URL,_ done:@escaping(Relic?,Bool)->Void){
  guard !Gate.shared.shut,let q=Relic.ask(u,Self.library) else{done(nil,false);return}
  let route=prefs.route(q),wait=String(max(20,prefs.timeout))
  DispatchQueue.global().async{
   let r=FileTools.run(URL(fileURLWithPath:"/usr/bin/curl"),["-q","-fsSL","--proto","=https,http","--connect-timeout",wait,"-m","60","--retry","2","-A","DownloadManager/"+version,"--max-filesize","1048576"]+Gate.curl(route)+(route.isEmpty ? []:["--proxy",route])+["--",q.absoluteString],["PATH":"/usr/bin:/bin"],limit:200)
   let x=Relic.read(r.out,u,Self.library);DispatchQueue.main.async{done(x,r.code==0)}
  }
 }
 func relic(_ x:Item){
  let a=NSAlert();a.messageText=tr("去互联网档案馆找旧副本");a.informativeText=tr("会把这个网址发给 web.archive.org，只问这一次：")+"\n"+x.url.absoluteString;a.addButton(withTitle:tr("确定"));a.addButton(withTitle:tr("取消"))
  guard a.runModal() == .alertFirstButtonReturn,let i=items.firstIndex(where:{$0.id==x.id}) else{return}
  let was=items[i].state;items[i].state="正在查找旧副本…"
  findRelic(x.url){[self] r,ok in
   if let i=items.firstIndex(where:{$0.id==x.id}),items[i].state=="正在查找旧副本…"{items[i].state=was}
   present{[self] in
    guard let r else{tell(ok ? "互联网档案馆里没有这个文件":"互联网档案馆现在连不上，请稍后再试");return}
    let b=NSAlert();b.messageText=tr("找到了 \(r.date) 的副本");b.informativeText=tr("内容可能和后来的不一样。");b.addButton(withTitle:tr("下载这个副本"));b.addButton(withTitle:tr("取消"));if b.runModal() == .alertFirstButtonReturn{useRelic(x.id,r)}
   }
  }
 }
 func useRelic(_ id:UUID,_ r:Relic){
  guard let i=items.firstIndex(where:{$0.id==id}),active[id]==nil,items[i].file==nil else{return}
  try? fm.removeItem(at:items[i].dir);items[i].url=r.url;items[i].mirrors=nil;items[i].referer=nil;items[i].browser=nil;items[i].expected=nil;items[i].done=0;items[i].total=0;items[i].mark=nil
  items[i].note=[items[i].note ?? "",tr("来自互联网档案馆")+" "+r.date].filter{!$0.isEmpty}.joined(separator:"\n");items[i].state="等待中";save();wake([items[i]])
 }
}
// 网页存成⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠文字：和扩展用同一段脚本，在应用里打开已保存的网页来取。不联网，也不运行网页自己的脚本
final class Reading:NSObject,WKNavigationDelegate{
 private static var live=Set<Reading>()
 private var web:WKWebView!,done:(String?)->Void={_ in}
 static let script=(try? String(contentsOf:(Bundle.main.resourceURL ?? Bundle.main.bundleURL).appendingPathComponent("Extension/readable.js"),encoding:.utf8)) ?? ""
 static func make(_ f:URL)->String?{
  let s=DispatchSemaphore(value:0);var out:String?
  DispatchQueue.main.async{
   let p=Reading(),c=WKWebViewConfiguration();c.defaultWebpagePreferences.allowsContentJavaScript=false;c.websiteDataStore = .nonPersistent()
   live.insert(p);p.done={t in guard live.remove(p) != nil else{return};out=t;s.signal()}
   DispatchQueue.main.asyncAfter(deadline:.now()+60){p.done(nil)}
   WKContentRuleListStore.default().compileContentRuleList(forIdentifier:"offline",encodedContentRuleList:#"[{"trigger":{"url-filter":"^[a-z]+://","url-filter-is-case-sensitive":false},"action":{"type":"block"}},{"trigger":{"url-filter":"^file:"},"action":{"type":"ignore-previous-rules"}}]"#){r,_ in
    guard let r else{p.done(nil);return};c.userContentController.add(r)
    p.web=WKWebView(frame:NSRect(x:0,y:0,width:1100,height:1400),configuration:c);p.web.navigationDelegate=p;p.web.loadFileURL(f,allowingReadAccessTo:f)
   }
  }
  s.wait();return out
 }
 func webView(_ w:WKWebView,didFail n:WKNavigation!,withError e:Error){done(nil)}
 func webView(_ w:WKWebView,didFailProvisionalNavigation n:WKNavigation!,withError e:Error){done(nil)}
 func webViewWebContentProcessDidTerminate(_ w:WKWebView){done(nil)}
 func webView(_ w:WKWebView,decidePolicyFor a:WKNavigationAction,decisionHandler:@escaping(WKNavigationActionPolicy)->Void){decisionHandler(a.request.url?.isFileURL==true && a.targetFrame?.isMainFrame==true ? .allow:.cancel)}
 func webView(_ w:WKWebView,didFinish n:WKNavigation!){w.evaluateJavaScript(Self.script+"\n;pageText(document,'')"){v,_ in self.done(v as? String)}}
}
extension FileTools{
 static func plainPage(_ f:URL)throws->URL{
  guard let s=Reading.make(f),s.count>20 else{throw Problem("这个网页里没有找到正文")}
  let to=free(f.deletingPathExtension().appendingPathExtension("md"));try s.write(to:to,atomically:true,encoding:.utf8);return to
 }
}
extension Model{
 // 一次保存⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的多个标签页放进同一个分组
 static func tabGroup()->String{let f=DateFormatter();f.locale=Locale(identifier:"en_US_POSIX");f.dateFormat="yyyy-MM-dd";return tr("标签页")+" "+f.string(from:Date())}
 func after33(_ id:UUID){
  guard let x=items.first(where:{$0.id==id}) else{return}
  if let r=x.row{listFile(r.id)};if prefs.depot?.on==true,prefs.depot?.place != nil{send(x)}
 }
}
