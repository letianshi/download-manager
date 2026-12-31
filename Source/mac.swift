// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit

// 菜单栏图⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠标：下载时显示进度，菜单里能看到每个任务
final class Bar:NSObject,NSMenuDelegate{
 static let shared=Bar()
 private weak var button:NSStatusBarButton?
 private var actions=[MenuAction](),rows=[UUID:NSMenuItem](),speed:NSMenuItem?,shown=""
 func attach(_ s:NSStatusItem){
  // 原来是固⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠定的方形，放不下百分比，会折成两行
  s.length=NSStatusItem.variableLength
  button=s.button;button?.imagePosition = .imageLeading;button?.cell?.wraps=false;button?.cell?.lineBreakMode = .byClipping;button?.font=NSFont.monospacedDigitSystemFont(ofSize:NSFont.systemFontSize(for:.small),weight:.regular)
  let m=NSMenu();m.delegate=self;if rightToLeft{m.userInterfaceLayoutDirection = .rightToLeft};s.menu=m
 }
 static func title(_ v:Double?)->String{v.map{" \(Int(($0*100).rounded(.down)))%"} ?? ""}
 static func line(_ x:Item)->String{
  let n=x.name.count>42 ? String(x.name.prefix(24))+"…"+x.name.suffix(15):x.name
  return n+"    "+(x.total>0 ? "\(Int(100*Double(min(x.done,x.total))/Double(x.total)))%":bytes(x.done))
 }
 private var running:[Item]{model.items.filter{model.active[$0.id] != nil}}
 private var total:String{tr(bytes(running.reduce(0){$0+$1.speed})+"/秒")}
 func update(_ v:Double?){
  let t=model.prefs.menuProgress==false ? "":Self.title(v)
  if t != shown{shown=t;button?.title=t}
  // 菜单开着时也跟着走
  if !rows.isEmpty{speed?.title=total;for x in running{rows[x.id]?.title=Self.line(x)}}
 }
 private func item(_ m:NSMenu,_ title:String,_ f:@escaping()->Void)->NSMenuItem{
  let a=MenuAction(f);actions.append(a);let i=NSMenuItem(title:title,action:#selector(MenuAction.fire),keyEquivalent:"");i.target=a;m.addItem(i);return i
 }
 private func head(_ m:NSMenu,_ title:String)->NSMenuItem{let i=NSMenuItem(title:title,action:nil,keyEquivalent:"");i.isEnabled=false;m.addItem(i);return i}
 func menuDidClose(_ menu:NSMenu){rows=[:];speed=nil}
 func menuNeedsUpdate(_ m:NSMenu){
  m.removeAllItems();actions=[];rows=[:];speed=nil
  let now=running
  if !now.isEmpty{
   speed=head(m,total)
   for x in now.prefix(8){
    let id=x.id,sub=NSMenu();let i=NSMenuItem(title:Self.line(x),action:nil,keyEquivalent:"");m.addItem(i);i.submenu=sub;rows[id]=i
    _=item(sub,tr("显示下载进度")){model.progress(id)}
    _=item(sub,tr("停止下载")){model.pause(model.items.filter{$0.id==id})}
   }
   m.addItem(.separator())
  }
  let done=model.items.filter{x in x.file.map{fm.fileExists(atPath:$0.path)} ?? false}.sorted{($0.finished ?? .distantPast)>($1.finished ?? .distantPast)}.prefix(3)
  if !done.isEmpty{
   _=head(m,tr("最近完成"))
   for x in done{if let f=x.file{_=item(m,f.lastPathComponent.count>50 ? String(f.lastPathComponent.prefix(48))+"…":f.lastPathComponent){NSWorkspace.shared.activateFileViewerSelecting([f])}}}
   m.addItem(.separator())
  }
  _=item(m,tr("粘贴链接下载")){if !DropSpot.accept(.general){model.showMain();model.newURL()}}
  _=item(m,tr("添加 URL…")){model.showMain();model.newURL()}
  if model.items.contains(where:model.idle){_=item(m,tr("全部继续")){model.continueAll()}}
  _=item(m,tr("全部停止")){model.pauseAll()}
  _=item(m,tr(Holds.slow ? "恢复全速":"慢速模式")){Holds.shared.setSlow(Holds.slow ? nil:0)}
  m.addItem(.separator())
  _=item(m,tr("下载小窗口")){Mini.shared.show(!Mini.on)}
  _=item(m,tr("打开 Download Manager")){model.showMain()}
  _=item(m,tr("退出 Download Manager")){NSApp.terminate(nil)}
 }
}
// 已完成的⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠文件可以直接拖到访达或别的应用
struct DragOut:ViewModifier{
 let file:URL?
 func body(content:Content)->some View{
  if let f=file{content.onDrag{NSItemProvider(contentsOf:f) ?? NSItemProvider()}}else{content}
 }
}
private var watchAt=Date.distantPast
private var sizes=[String:Int64]()
extension Model{
 func idle(_ x:Item)->Bool{x.file==nil && active[x.id]==nil && x.state=="已暂停"}
 func continueAll(){for i in items.indices where idle(items[i]){items[i].state="等待中";items[i].scheduled=nil};save();pump()}
 func sleepNow(){let p=Process();p.executableURL=URL(fileURLWithPath:"/usr/bin/pmset");p.arguments=["sleepnow"];try? p.run()}
 // 粘贴或拖⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠进来的文件：种子、Metalink 和写着链接的文本
 func openFile(_ f:URL)->Bool{
  guard page.isEmpty,!items.contains(where:{$0.file?.standardizedFileURL==f.standardizedFileURL}) else{return false}
  switch f.pathExtension.lowercased(){
  case "torrent":showMain();openTorrentFile(f)
  case "meta4","metalink":showMain();addMetalink(f)
  case "txt":
   guard size(f)<=4<<20,let d=try? Data(contentsOf:f),let s=String(data:d,encoding:.utf8) else{return false}
   showMain();acceptLinks(s)
  default:return false
  }
  return true
 }
 func finderInfo(_ x:Item,_ f:URL){
  if prefs.whereFrom==true{FinderInfo.from(f,[FinderInfo.plain(x.url),FinderInfo.plain(x.referer.flatMap{URL(string:$0)})].compactMap{$0})}
  if prefs.finderTags==true{FinderInfo.tag(f,tr(x.kind))}
 }
 func published(_ x:Item){
  let route=prefs.route(x.url)
  process(x){f in
   guard let want=SiteSums.fetch(x.url,route) else{throw FileTools.Problem("网站没有公布校验值")}
   let same=try FileTools.digest(f,want.count)==want
   present{self.tell(same ? "文件与网站公布的校验值一致":"文件与校验值不一致，请重新下载")}
   if !same{throw FileTools.Problem("文件与校验值不一致，请重新下载")}
   return[]
  }
 }
 func signature(_ x:Item){
  process(x){f in
   let r=Signature.look(f),s:String
   switch r.mark{case .checked:s="签名有效，已经过苹果检查";case .signed:s="签名有效，但没有经过苹果检查";case .none:s="没有开发者签名";case .broken:s="签名已失效，文件可能被改动过";case .unknown:s="无法检查这个文件"}
   present{let a=NSAlert();a.messageText=tr(s);a.informativeText=[f.lastPathComponent,r.who].compactMap{$0}.joined(separator:"\n");a.runModal()}
   return[]
  }
 }
 // 移动和改⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠名后列表里的记录跟着变
 private func relocate(_ x:Item,_ work:@escaping(URL)throws->URL){
  process(x){f in
   let to=try work(f)
   DispatchQueue.main.async{if let i=self.items.firstIndex(where:{$0.id==x.id}){self.items[i].file=to;self.items[i].folder=to.deletingLastPathComponent();self.items[i].name=to.lastPathComponent;self.save()}}
   return[]
  }
 }
 func moveFiles(_ list:[Item]){
  let l=list.filter{$0.file != nil && !Seeds.shared.active($0.id)}
  guard let f=l.first?.file,let d=chooseDir(f.deletingLastPathComponent()) else{return}
  for x in l{relocate(x){try FileTools.move($0,d)}}
 }
 func renameFile(_ x:Item){
  guard let f=x.file,let s=ask("重命名…","",f.lastPathComponent) else{return}
  relocate(x){try FileTools.rename($0,s)}
 }
 @ViewBuilder func macMenu(_ x:Item)->some View{
  if let f=x.file{
   if !f.hasDirectoryPath,x.torrent != true,x.stream != true,!SiteSums.places(x.url).isEmpty{Button("核对网站公布的校验值"){self.published(x)}}
   if Signature.kinds.contains(f.pathExtension.lowercased()){Button("检查开发者签名"){self.signature(x)}}
   Button("发送到附近的设备…"){Nearby.shared.open((self.selected.contains(x.id) ? self.chosen:[x]).compactMap(\.file))}
   Button("移动到文件夹…"){self.moveFiles(self.selected.contains(x.id) ? self.chosen:[x])}
   Button("重命名…"){self.renameFile(x)}.disabled(Seeds.shared.active(x.id))
  }
 }
 // 监视的文⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠件夹里新出现的种子和 Metalink。选定时已有的不处理，写完（大小不再变化）才读取
 private func stamp(_ f:URL)->(key:String,size:Int64)?{
  guard let a=try? fm.attributesOfItem(atPath:f.path),a[.type] as? FileAttributeType == .typeRegular else{return nil}
  let n=(a[.size] as? NSNumber)?.int64Value ?? 0
  return(f.path+"|\(Int((a[.modificationDate] as? Date)?.timeIntervalSince1970 ?? 0))|\(n)",n)
 }
 private func inbox(_ dir:String)->[URL]{((try? fm.contentsOfDirectory(at:URL(fileURLWithPath:dir),includingPropertiesForKeys:nil)) ?? []).filter{["torrent","meta4","metalink"].contains($0.pathExtension.lowercased()) && !$0.lastPathComponent.hasPrefix(".")}}
 func watch(_ dir:URL?){
  prefs.watch=dir?.path;storePrefs();sizes=[:]
  store.set(dir.map{inbox($0.path).compactMap{stamp($0)?.key}} ?? [],forKey:"watchSeen")
 }
 func watchTick(){
  guard let dir=prefs.watch,Date()>=watchAt else{return};watchAt=Date().addingTimeInterval(3)
  let here=inbox(dir).compactMap{f in stamp(f).map{(f,$0.key,$0.size)}};var seen=store.stringArray(forKey:"watchSeen") ?? [];let old=seen
  // 文件夹暂⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠时打不开时不清掉记录，免得回来后重复添加
  if fm.fileExists(atPath:dir){let now=Set(here.map(\.1));seen.removeAll{!now.contains($0)}}
  for (f,key,n) in here where !seen.contains(key){
   guard n>0,sizes[key]==n else{sizes[key]=n;continue}
   sizes[key]=nil;seen.append(key)
   if f.pathExtension.lowercased()=="torrent"{if n<=32<<20,let d=try? Data(contentsOf:f){addQuietly(d)}}
   else if !((try? Data(contentsOf:f)).map(Metalink.parse) ?? []).isEmpty{addMetalink(f)}
  }
  if seen != old{store.set(seen,forKey:"watchSeen")}
 }
 func addQuietly(_ d:Data){
  guard let t=Torrent(d),!items.contains(where:{$0.file==nil && $0.btHash==t.hash}) else{return}
  var x=Item(url:t.link,name:t.name,count:1,speedLimit:rate);x.torrent=true;x.queued=true;x.queueName=selectedQueue;x.category=group(x.name);x.folder=home(x.kind,nil)
  x.total=t.size(Set(t.files.filter{!$0.pad}.map(\.id)))
  if let dir=prefs.tempDirectory,!dir.isEmpty{x.tempRoot=dir}
  guard (try? fm.createDirectory(at:x.dir,withIntermediateDirectories:true)) != nil,(try? d.write(to:x.dir.appendingPathComponent("meta.torrent"))) != nil else{return}
  enqueue(x)
 }
}
struct FolderOptions:View{
 @ObservedObject var m:Model
 var body:some View{
  Toggle("在文件简介里记下下载网址",isOn:Binding(get:{m.prefs.whereFrom==true},set:{m.prefs.whereFrom=$0}))
  Toggle("按分类加访达标签",isOn:Binding(get:{m.prefs.finderTags==true},set:{m.prefs.finderTags=$0}))
  HStack{
   Text("监视文件夹");Text(verbatim:m.prefs.watch ?? tr("无")).lineLimit(1).truncationMode(.middle).foregroundStyle(.secondary);Spacer()
   Button("浏览…"){if let d=chooseDir(m.prefs.watch.map{URL(fileURLWithPath:$0)} ?? downloads){m.watch(d)}}
   if m.prefs.watch != nil{Button("恢复默认"){m.watch(nil)}}
  }
  Text("新放进来的种子和 Metalink 文件会自动加入队列，原文件保留。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
 }
}
