// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit
import Carbon.HIToolbox
import UserNotifications

// 全局快捷⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠键：在任何应用里复制链接后按一下就下载。用系统的热键接口，不监听键盘，也不需要辅助功能权限
struct HotKey:Codable,Hashable{var code:UInt32,mods:UInt32,label:String}
final class HotKeys:ObservableObject{
 static let shared=HotKeys()
 static let names=[("link","下载复制的链接"),("sound","复制的链接只存声音"),("open","打开快速操作")]
 @Published private(set) var keys=(store.object(forKey:"hotKeys") as? Data).flatMap{try? JSONDecoder().decode([String:HotKey].self,from:$0)} ?? [:]
 @Published var recording:String?
 @Published var bad=""
 private var refs=[String:EventHotKeyRef](),ready=false,monitor:Any?
 static func mods(_ f:NSEvent.ModifierFlags)->UInt32{UInt32((f.contains(.command) ? cmdKey:0)|(f.contains(.option) ? optionKey:0)|(f.contains(.control) ? controlKey:0)|(f.contains(.shift) ? shiftKey:0))}
 static func label(_ f:NSEvent.ModifierFlags,_ key:String)->String{(f.contains(.control) ? "⌃":"")+(f.contains(.option) ? "⌥":"")+(f.contains(.shift) ? "⇧":"")+(f.contains(.command) ? "⌘":"")+key.uppercased()}
 func start(){
  if !ready{
   ready=true;var spec=EventTypeSpec(eventClass:OSType(kEventClassKeyboard),eventKind:UInt32(kEventHotKeyPressed))
   InstallEventHandler(GetApplicationEventTarget(),{_,e,_ in
    var id=EventHotKeyID();GetEventParameter(e,EventParamName(kEventParamDirectObject),EventParamType(typeEventHotKeyID),nil,MemoryLayout<EventHotKeyID>.size,nil,&id)
    let n=Int(id.id);DispatchQueue.main.async{if HotKeys.names.indices.contains(n){HotKeys.shared.fire(HotKeys.names[n].0)}};return noErr
   },1,&spec,nil,nil)
  }
  for r in refs.values{UnregisterEventHotKey(r)};refs=[:];bad=""
  for (i,n) in Self.names.enumerated(){
   guard let k=keys[n.0] else{continue};var r:EventHotKeyRef?
   if RegisterEventHotKey(k.code,k.mods,EventHotKeyID(signature:0x444D_4B59,id:UInt32(i)),GetApplicationEventTarget(),0,&r)==noErr,let r{refs[n.0]=r}else{bad=n.0}
  }
 }
 func set(_ n:String,_ k:HotKey?){
  if let k{for (o,v) in keys where o != n && v.code==k.code && v.mods==k.mods{keys[o]=nil}};keys[n]=k
  if let d=try? JSONEncoder().encode(keys){store.set(d,forKey:"hotKeys")};start()
 }
 func record(_ n:String){
  cancel();recording=n;for r in refs.values{UnregisterEventHotKey(r)};refs=[:]
  monitor=NSEvent.addLocalMonitorForEvents(matching:.keyDown){e in
   let f=e.modifierFlags.intersection([.command,.option,.control,.shift]);if e.keyCode==53,f.isEmpty{self.cancel();self.start();return nil}
   // 至少带一⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠个 ⌘⌥⌃，免得占用普通按键
   guard !f.intersection([.command,.option,.control]).isEmpty,let c=e.charactersIgnoringModifiers,c.count==1,c.unicodeScalars.first!.value>32,c.unicodeScalars.first!.value<0xF700 else{NSSound.beep();return nil}
   self.cancel();self.set(n,HotKey(code:UInt32(e.keyCode),mods:Self.mods(f),label:Self.label(f,c)));return nil
  }
 }
 func cancel(){if let m=monitor{NSEvent.removeMonitor(m)};monitor=nil;recording=nil}
 private func fire(_ n:String){
  guard agreed else{return}
  if n=="open"{model.showMain();NSApp.activate(ignoringOtherApps:true);if model.page.isEmpty{model.page="快速操作"};return}
  model.grab(NSPasteboard.general.string(forType:.string) ?? "",n=="sound")
 }
}
extension Model{
 // 不弹窗口⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠，直接下载。没有扩展名的网页地址先看一下是网页还是文件
 func grab(_ raw:String,_ sound:Bool){
  let one=Links.command(raw) != nil,l=one ? [raw]:Array(Links.lines(raw).map{Links.command($0)==nil ? Links.plain($0):$0}.filter{Magnet($0) != nil || Links.command($0) != nil || (URL(string:$0).map{["http","https","ftp"].contains($0.scheme?.lowercased() ?? "") && $0.host != nil} ?? false)}.prefix(100))
  guard !l.isEmpty else{Notices.shared.say(tr("剪贴板里没有链接"));return}
  let q=DispatchQueue(label:"flux.grab"),route=prefs
  q.async{
   for s in l{
    let u=URL(string:Links.read(s).url),web=Magnet(s)==nil && u.map{Self.webPage($0,route)}==true
    DispatchQueue.main.async{
     guard let id=self.addRemote(s,web || sound,sound:sound ? self.prefs.saveAs ?? "m4a":nil),let i=self.items.firstIndex(where:{$0.id.uuidString==id}) else{return}
     Notices.shared.say(tr("已添加")+": "+self.items[i].name)
    }
   }
  }
 }
 static func webPage(_ u:URL,_ p:Preferences)->Bool{
  let e=u.pathExtension.lowercased();if FileTools.youtube(u) != nil{return true}
  if !e.isEmpty,!["html","htm","php","asp","aspx","jsp"].contains(e),e.count<6{return false}
  if u.scheme?.lowercased()=="ftp" || Gate.shared.shut{return false}
  var q=URLRequest(url:u,timeoutInterval:8);q.httpMethod="HEAD";let done=DispatchSemaphore(value:0);var web=false
  let s=URLSession(configuration:.ephemeral);s.dataTask(with:q){_,r,_ in web=(r as? HTTPURLResponse)?.mimeType?.contains("html")==true;done.signal()}.resume();done.wait();s.finishTasksAndInvalidate();return web
 }
}
struct HotKeyPage:View{
 @ObservedObject var m:Model
 @ObservedObject var h=HotKeys.shared
 var body:some View{
  VStack(alignment:.leading,spacing:12){
   Text("在任何应用里都能用。先复制链接，再按快捷键。").foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   Grid(alignment:.leading,horizontalSpacing:14,verticalSpacing:10){ForEach(HotKeys.names,id:\.0){n in GridRow{
    Text(tr(n.1))
    Button{h.recording==n.0 ? {h.cancel();h.start()}():h.record(n.0)}label:{Text(verbatim:h.recording==n.0 ? tr("请按快捷键…"):h.keys[n.0]?.label ?? tr("点这里设置")).frame(minWidth:130).fixedSize()}
    Button("清除"){h.set(n.0,nil)}.disabled(h.keys[n.0]==nil)
    if h.bad==n.0{Text("已被别的应用占用").foregroundStyle(.red).font(.caption)}
   }}}
   HStack{Spacer();Button("关闭"){h.cancel();h.start();m.page=""}.keyboardShortcut(.cancelAction)}
  }.onDisappear{if h.recording != nil{h.cancel();h.start()}}
 }
}
extension Notices{
 func say(_ s:String){
  announce(s);guard !isolated,!NSApp.isActive else{return}
  let c=UNMutableNotificationContent();c.title="Download Manager";c.body=s;let center=UNUserNotificationCenter.current()
  center.requestAuthorization(options:[.alert]){ok,_ in if ok{center.add(UNNotificationRequest(identifier:UUID().uuidString,content:c,trigger:nil))}}
 }
}
// ⌘K：输⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠入几个字找到任务或功能
struct Command:Identifiable{var id:String{title};var title:String,run:()->Void}
extension Model{
 var commands:[Command]{
  let l=chosen
  var out=[Command(title:"添加 URL…"){self.newURL()},Command(title:"批量下载…"){self.batchFrom=nil;self.batch="";self.page="批量下载"},Command(title:"导入播放列表…"){self.importPlaylist()},Command(title:"预约直播…"){self.bookLive()},Command(title:"从链接选择文件…"){_=self.openListing()},Command(title:"下载图集…"){self.addGallery()},Command(title:"下载系统文件…"){self.page="下载系统文件"},Command(title:"打开种子文件…"){self.chooseTorrent()},Command(title:"制作种子…"){MakerDraft.shared.clear();self.page="制作种子"},Command(title:"站点抓取器…"){self.openSpider()},Command(title:"拼接编号分段…"){self.page="拼接编号分段"},Command(title:"批量改名…"){self.page="批量改名"},Command(title:"合成有声书…"){BookDraft.shared.open([])},Command(title:"下载小窗口"){Mini.shared.show(!Mini.on)}]
  out+=[Command(title:"全部继续"){self.continueAll()},Command(title:"全部停止"){self.pauseAll()},Command(title:Holds.slow ? "恢复全速":"慢速模式"){Holds.shared.setSlow(Holds.slow ? nil:0)}]
  if l.contains(where:{$0.file==nil}){out+=[Command(title:"继续下载"){self.resume(l)},Command(title:"停止下载"){self.pause(l)},Command(title:"定时下载…"){self.book(l)}]}
  let pages=[("选项","选项"),("快捷键…","快捷键"),("标签…","标签"),("订阅…","订阅"),("计划任务","计划任务"),("网站规则…","网站规则"),("分时段限速…","分时段限速"),("自动命名…","自动命名"),("手机和命令行…","手机和命令行"),("手机播客…","手机播客"),("在电视和平板上看…","在电视和平板上看"),("不连接的 IP…","不连接的 IP"),("用 NAS 下载…","NAS"),("下载统计…","下载统计"),("重复文件…","重复文件"),("连接浏览器…","连接浏览器"),("更新…","更新"),("按分类处理…","按分类处理"),("自动上传…","自动上传"),("插件…","插件"),("新建队列…","新建队列")]
  for (t,p) in pages{out.append(Command(title:t){self.page=p})}
  out+=[Command(title:"搜索字幕…"){Talk.shared.open(nil)},Command(title:"压缩包密码…"){self.editPasswords()},Command(title:"把任务搬到另一台 Mac…"){self.exportTasks()},Command(title:"打开搬来的任务…"){self.importTasks()},Command(title:"从文本导入链接…"){self.loadLinks()},Command(title:"导出链接…"){self.exportLinks()},Command(title:"备份设置…"){self.saveBackup()},Command(title:"恢复设置…"){self.loadBackup()},Command(title:"恢复下载列表…"){self.restoreList()},Command(title:"和附近的设备互传…"){Nearby.shared.open()},Command(title:"选择语言"){_=chooseLanguage(first:false)},Command(title:"使用说明"){NSWorkspace.shared.open(homepage)}]
  return out
 }
}
enum Match{
 // 每个词都⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠要出现；开头就对上的排前面
 static func rank(_ q:String,_ texts:[String])->Int?{
  let w=q.folding(options:[.caseInsensitive,.diacriticInsensitive,.widthInsensitive],locale:nil).split(whereSeparator:\.isWhitespace).map(String.init),t=texts.map{$0.folding(options:[.caseInsensitive,.diacriticInsensitive,.widthInsensitive],locale:nil)}
  guard w.allSatisfy({x in t.contains{$0.contains(x)}}) else{return nil}
  guard let f=w.first else{return 0};return t.contains{$0.hasPrefix(f)} ? 0:t.contains{$0.contains(" "+f)} ? 1:2
 }
}
final class PaletteState:ObservableObject{static let shared=PaletteState();@Published var text="";@Published var at=0}
struct PalettePage:View{
 @ObservedObject var m:Model
 @ObservedObject var s=PaletteState.shared
 @FocusState private var focus:Bool
 private struct Hit:Identifiable{var id:String,title:String,note:String,icon:String,run:()->Void}
 private var hits:[Hit]{
  let c=m.commands.compactMap{c in Match.rank(s.text,[tr(c.title),c.title]).map{($0,Hit(id:"c"+c.title,title:tr(c.title),note:"",icon:"command",run:c.run))}}
  let f=s.text.trimmingCharacters(in:.whitespaces).isEmpty ? []:m.items.prefix(3000).compactMap{x in Match.rank(s.text,[x.name,NameRule.site(x.url)]+(x.tags ?? [])).map{($0+1,Hit(id:x.id.uuidString,title:x.name,note:tr(x.status),icon:x.file==nil ? "arrow.down.circle":"doc",run:{m.filter=0;m.category="";m.query="";m.queueOnly=false;m.projectOnly=false;m.tagOnly="";m.selected=[x.id];if x.file != nil{NSWorkspace.shared.activateFileViewerSelecting([x.file!])}else{m.progress(x.id)}}))}}
  return Array((c+f).enumerated().sorted{($0.element.0,$0.offset)<($1.element.0,$1.offset)}.map(\.element.1).prefix(40))
 }
 private func go(_ h:Hit){s.text="";s.at=0;m.page="";present{h.run()}}
 var body:some View{
  let l=hits,at=min(s.at,max(0,l.count-1))
  VStack(alignment:.leading,spacing:8){
   TextField("输入任务名或功能名",text:$s.text).textFieldStyle(.roundedBorder).focused($focus).onSubmit{if l.indices.contains(at){go(l[at])}}
    .onKeyPress(.downArrow){s.at=min(l.count-1,at+1);return .handled}.onKeyPress(.upArrow){s.at=max(0,at-1);return .handled}.onChange(of:s.text){_,_ in s.at=0}
   ScrollViewReader{pane in ScrollView{LazyVStack(spacing:0){ForEach(Array(l.enumerated()),id:\.element.id){i,h in
    Button{go(h)}label:{HStack{Image(systemName:h.icon).frame(width:18).foregroundStyle(i==at ? Color.white:.secondary);Text(verbatim:h.title).lineLimit(1).truncationMode(.middle);Spacer();Text(verbatim:h.note).lineLimit(1).font(.caption).foregroundStyle(i==at ? Color.white:.secondary)}.padding(.horizontal,8).frame(height:26*zoom).background(i==at ? Color.accentColor:Color.clear).foregroundStyle(i==at ? Color.white:.primary).contentShape(Rectangle())}.buttonStyle(.plain).id(i).accessibilityAddTraits(i==at ? .isSelected:[])
   }}}.frame(height:300).background(Color.paper).border(Color.track).onChange(of:s.at){_,v in pane.scrollTo(v)}}
   HStack{Text("↑↓ 选择，回车执行").font(.caption).foregroundStyle(.secondary);Spacer();Button("关闭"){m.page=""}.keyboardShortcut(.cancelAction)}
  }.onAppear{s.text="";s.at=0;focus=true}
 }
}
// 标签：自⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠己起名，可以带一个保存位置
struct Tag:Codable,Hashable{var name:String,folder:String?}
final class Tags:ObservableObject{
 static let shared=Tags()
 @Published private(set) var list=(store.object(forKey:"tags") as? Data).flatMap{try? JSONDecoder().decode([Tag].self,from:$0)} ?? []
 @Published var name=""
 @Published var folder:URL?
 static let tints:[Color]=[.blue,.green,.orange,.pink,.purple,.teal,.red,.indigo,.brown]
 // 同名的颜⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠色每次都一样
 static func tint(_ s:String)->Color{tints[Int(s.unicodeScalars.reduce(UInt32(7)){$0 &* 31 &+ $1.value} % UInt32(tints.count))]}
 private func save(){if let d=try? JSONEncoder().encode(list){store.set(d,forKey:"tags")};model.objectWillChange.send()}
 static func clean(_ s:String)->String{String(s.components(separatedBy:.controlCharacters).joined().trimmingCharacters(in:.whitespaces).prefix(40))}
 func add(_ n:String,_ f:URL?){let n=Self.clean(n);guard !n.isEmpty else{return};list=(list.filter{$0.name != n}+[Tag(name:n,folder:f?.path)]).sorted{$0.name.localizedStandardCompare($1.name) == .orderedAscending};save()}
 func remove(_ n:String){list.removeAll{$0.name==n};save();for i in model.items.indices where model.items[i].tags?.contains(n)==true{model.items[i].tags!.removeAll{$0==n};if model.items[i].tags!.isEmpty{model.items[i].tags=nil}};model.save();if model.tagOnly==n{model.tagOnly=""}}
 func folder(_ n:String)->URL?{list.first{$0.name==n}?.folder.map{URL(fileURLWithPath:$0,isDirectory:true)}}
}
extension Model{
 func setTag(_ l:[Item],_ n:String,_ on:Bool){
  for x in l{if let i=items.firstIndex(where:{$0.id==x.id}){
   var t=(items[i].tags ?? []).filter{$0 != n};if on{t.append(n)};items[i].tags=t.isEmpty ? nil:t
   // 还没开始⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠写到保存位置的，改存到标签的文件夹
   if on,items[i].file==nil,active[x.id]==nil,let f=Tags.shared.folder(n){items[i].folder=f}
  }}
  save()
 }
 @ViewBuilder func tagMenu(_ x:Item)->some View{
  let l=selected.contains(x.id) ? chosen:[x]
  Menu("标签"){
   ForEach(Tags.shared.list,id:\.name){t in Toggle(isOn:Binding(get:{l.allSatisfy{$0.tags?.contains(t.name)==true}},set:{self.setTag(l,t.name,$0)})){Text(verbatim:t.name)}}
   Button("新建标签…"){guard let s=self.ask("新建标签…",""),!Tags.clean(s).isEmpty else{return};let n=Tags.clean(s);if !Tags.shared.list.contains(where:{$0.name==n}){Tags.shared.add(n,nil)};self.setTag(l,n,true)}
   Button("标签…"){self.page="标签"}
  }
 }
}
struct TagChips:View{
 let tags:[String]?
 var body:some View{if let t=tags{ForEach(t.prefix(3),id:\.self){n in Text(verbatim:n).font(.system(size:10*zoom)).lineLimit(1).padding(.horizontal,5).background(Capsule().fill(Tags.tint(n))).foregroundStyle(.white).fixedSize()}}}
}
struct TagField:View{
 @ObservedObject var m:Model
 @ObservedObject var t=Tags.shared
 var body:some View{
  if !t.list.isEmpty{GridRow{Text("标签");Picker("",selection:Binding(get:{m.newTag},set:{n in m.newTag=n;m.folder=t.folder(n) ?? m.home(m.kind,m.url)})){Text(verbatim:"—").tag("");ForEach(t.list,id:\.name){Text(verbatim:$0.name).tag($0.name)}}.labelsHidden().accessibilityLabel(tr("标签")).fixedSize()}}
 }
}
struct TagPage:View{
 @ObservedObject var m:Model
 @ObservedObject var t=Tags.shared
 var body:some View{
  VStack(alignment:.leading,spacing:10){
   Text("给下载加上自己的标签。标签可以有自己的保存位置，加上后未开始的任务会存到那里。").foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   ScrollView{VStack(alignment:.leading,spacing:6){ForEach(t.list,id:\.name){x in
    HStack{TagChips(tags:[x.name]);Text(verbatim:x.folder ?? "").lineLimit(1).truncationMode(.middle).foregroundStyle(.secondary);Spacer()
     Button("浏览…"){if let d=chooseDir(x.folder.map{URL(fileURLWithPath:$0)} ?? downloads){t.add(x.name,d)}};Button("删除"){t.remove(x.name)}}
   }}.padding(8).frame(maxWidth:.infinity,alignment:.leading)}.frame(height:170).background(Color.paper).border(Color.track)
   HStack{TextField("标签名称",text:$t.name);Text(verbatim:t.folder?.lastPathComponent ?? tr("默认")).foregroundStyle(.secondary).lineLimit(1);Button("浏览…"){t.folder=chooseDir(t.folder ?? downloads) ?? t.folder};Button("添加"){t.add(t.name,t.folder);t.name="";t.folder=nil}.disabled(Tags.clean(t.name).isEmpty)}
   HStack{Spacer();Button("关闭"){m.page=""}.keyboardShortcut(.cancelAction)}
  }
 }
}
// 算出文件的校验值
final class Sums:ObservableObject{
 static let shared=Sums()
 @Published var name=""
 @Published var rows=[(String,String)]()
 private var turn=0
 func open(_ x:Item){
  guard let f=x.file else{return};turn+=1;let mine=turn;name=f.lastPathComponent;rows=[];model.page="校验值"
  DispatchQueue.global(qos:.userInitiated).async{for (n,c) in [("SHA-256",64),("SHA-1",40),("MD5",32),("SHA-512",128)]{let s=(try? FileTools.digest(f,c)) ?? "";DispatchQueue.main.async{if mine==self.turn{self.rows.append((n,s))}};if mine != self.turn{return}}}
 }
 func close(){turn+=1;model.page=""}
}
struct SumPage:View{
 @ObservedObject var m:Model
 @ObservedObject var s=Sums.shared
 var body:some View{
  VStack(alignment:.leading,spacing:10){
   Text(verbatim:s.name).lineLimit(1).truncationMode(.middle).foregroundStyle(.secondary)
   Grid(alignment:.leading,verticalSpacing:8){ForEach(s.rows,id:\.0){r in GridRow{Text(verbatim:r.0);Text(verbatim:r.1.isEmpty ? tr("无法读取这个文件"):r.1).font(.system(size:11,design:.monospaced)).lineLimit(1).truncationMode(.middle).textSelection(.enabled).frame(maxWidth:.infinity,alignment:.leading);Button("复制"){NSPasteboard.general.clearContents();NSPasteboard.general.setString(r.1,forType:.string)}.disabled(r.1.isEmpty)}}}.environment(\.layoutDirection,.leftToRight)
   HStack{if s.rows.count<4{ProgressView().controlSize(.small)};Spacer();Button("关闭"){s.close()}.keyboardShortcut(.cancelAction)}
  }
 }
}
