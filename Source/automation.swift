// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit
import Network
import CryptoKit

let waitNote="网络中断，恢复后自动继续",quotaHead="已达到下载限额，",retryHead="等待重试 · "
// 断网，或⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠者网站暂时出错：都由这里过一会儿再试，显示的原因要和实际一致
func retrying(_ s:String)->Bool{s==waitNote || s.hasPrefix(retryHead)}
extension Item{var waiting:Bool{state=="等待中" || retrying(state) || Gate.mine(state) || state.hasPrefix(quotaHead) || state.hasPrefix(liveNote) || Holds.mine(state)}}
// 网络断开⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠、换 Wi-Fi 或睡眠后，把因此中断的任务接着下
final class Link{
 static let shared=Link()
 private(set) var online=true
 private let monitor=NWPathMonitor()
 private var plans=[UUID:Retry]()
 func start(){
  monitor.pathUpdateHandler={p in Gate.shared.seen(p);DispatchQueue.main.async{let on=p.status == .satisfied;if on,!self.online{self.back(2)};self.online=on}}
  monitor.start(queue:DispatchQueue(label:"flux.link"))
  NSWorkspace.shared.notificationCenter.addObserver(forName:NSWorkspace.didWakeNotification,object:nil,queue:.main){_ in self.back(4)}
 }
 private func back(_ delay:TimeInterval){for k in Array(plans.keys){plans[k]!.tries=0;plans[k]!.at=Date().addingTimeInterval(delay)}}
 func forget(_ id:UUID){plans[id]=nil}
 // 返回 t⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠rue 表示由这里负责重试
 func hold(_ x:Item,_ why:String)->Bool{
  guard model.prefs.autoResume != false,x.sessionSource != true,Retry.worth(why,online:online) else{plans[x.id]=nil;return false}
  var p=plans[x.id] ?? Retry(done:x.done);let ok=p.next(Date(),x.done,online:online);plans[x.id]=ok ? p:nil;return ok
 }
 func tick(){
  let now=Date();var changed=false
  for i in model.items.indices where retrying(model.items[i].state) && (plans[model.items[i].id]?.at ?? .distantPast)<=now{model.items[i].state="等待中";model.items[i].scheduled=nil;changed=true}
  if changed{model.save()}
 }
}
// 自动命名和归类
extension Model{
 private func kindOf(_ x:Item)->String{x.category ?? group(x.name,x.url)}
 func arrange(_ x:inout Item){
  guard let r=prefs.naming,r.on,x.torrent != true else{return}
  let kind=kindOf(x),site=NameRule.site(x.referer.flatMap{URL(string:$0)} ?? x.url),old=x.name
  x.category=kind;x.folder=r.folder(x.folder ?? home(kind,x.url),name:old,site:site,type:tr(kind));x.name=r.name(old,site:site,type:tr(kind))
 }
 // 下载文件⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠信息窗口里先填好，用户还可以改
 func arrangeDraft(){
  guard prefs.naming?.on==true,let u=url else{return}
  var x=Item(url:u,name:filename,count:1);x.referer=incoming?.referer;x.category=kind;x.folder=folder;arrange(&x)
  if let f=x.folder{folder=f};filename=x.name;placed=folder
 }
 var freshVideo:VideoOptions{var v=VideoOptions();if incoming==nil{v.cap=prefs.cap;v.sound=prefs.saveAs};return v}
 func rememberVideo(){
  guard media,incoming==nil,editing==nil,prefs.cap != video.cap || prefs.saveAs != video.sound else{return}
  prefs.cap=video.cap;prefs.saveAs=video.sound;storePrefs()
 }
}
struct NamePage:View{
 @ObservedObject var m:Model
 private var rule:NameRule{m.prefs.naming ?? NameRule()}
 private func edit(_ f:(inout NameRule)->Void){var r=rule;f(&r);m.prefs.naming=r}
 var body:some View{
  VStack(alignment:.leading,spacing:12){
   Toggle("自动给新下载命名和归类",isOn:Binding(get:{rule.on},set:{v in edit{$0.on=v}}))
   Grid(alignment:.leading,verticalSpacing:8){
    GridRow{Text("文件名");TextField("",text:Binding(get:{rule.file},set:{v in edit{$0.file=v}})).accessibilityLabel(tr("文件名"))}
    GridRow{Text("子文件夹");TextField("",text:Binding(get:{rule.sub},set:{v in edit{$0.sub=v}})).accessibilityLabel(tr("子文件夹"))}
   }.disabled(!rule.on)
   HStack{ForEach(NameRule.words,id:\.self){w in Button{edit{$0.sub+=($0.sub.isEmpty ? "":"/")+"{\(w)}"}}label:{Text(verbatim:"{\(w)}")}}}.disabled(!rule.on)
   Text("name 是原文件名，site 是网站，type 是分类。子文件夹用 / 分层，留空表示不分。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   Text(verbatim:sample).font(.system(size:11,design:.monospaced)).lineLimit(2).truncationMode(.middle).padding(6).frame(maxWidth:.infinity,alignment:.leading).background(Color.paper).environment(\.layoutDirection,.leftToRight)
   HStack{Spacer();Button("确定"){m.storePrefs();m.page=""}.keyboardShortcut(.defaultAction)}
  }
 }
 private var sample:String{
  let r=rule,n="video.mp4",f=r.folder(URL(fileURLWithPath:"/"),name:n,site:"example.org",type:tr("视频"))
  return String(f.appendingPathComponent(r.name(n,site:"example.org",type:tr("视频"))).path.dropFirst())
 }
}
// 订阅
final class Feeds:ObservableObject{
 static let shared=Feeds()
 private let file=root.appendingPathComponent("feeds.json"),queue=DispatchQueue(label:"flux.feeds")
 @Published var list=[Feed]()
 @Published var busy=Set<UUID>()
 @Published var note=""
 private init(){list=(try? JSONDecoder().decode([Feed].self,from:Data(contentsOf:file))) ?? []}
 private func save(){try? JSONEncoder().encode(list).write(to:file,options:.atomic)}
 private struct Reply:Decodable{var title:String?,entries:[Feed.Entry]?,page:Bool?,error:String?}
 private static func read(_ u:URL)->(title:String,list:[Feed.Entry],problem:String?){
  let d=Picking.run(python,["-I","-B",helper("feeds")],Data(u.absoluteString.utf8))
  guard let r=try? JSONDecoder().decode(Reply.self,from:d) else{return("",[],"连接失败，请稍后再试")}
  if let e=r.error{return("",[],Listed.reasons[e] ?? "连接失败，请稍后再试")}
  if r.page != true{return(r.title ?? "",r.entries ?? [],(r.entries ?? []).isEmpty ? "没有找到可下载的内容":nil)}
  let l=FileTools.playlist(u,engineTools,30).map{Feed.Entry(id:$0.url.absoluteString,url:$0.url.absoluteString,title:$0.title,video:true,length:$0.length)}
  return("",l,l.isEmpty ? "没有找到可下载的内容":nil)
 }
 // 订阅里没⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠写时长的，逐个去网站问。查不到的留着
 private static func timed(_ l:[Feed.Entry],_ f:Feed)->[Feed.Entry]{
  guard f.timed else{return l}
  return l.filter{e in
   guard e.length==nil,e.video,let u=URL(string:e.url) else{return true};var e=e;e.length=FileTools.duration(u,engineTools);return f.fits(e)
  }
 }
 func add(_ u:URL,_ words:String,_ first:Int,_ keep:Int=0,_ least:Int=0,_ most:Int=0,_ noShorts:Bool=false){
  guard !list.contains(where:{$0.url==u}) else{note="此链接已在下载列表中";return}
  note="正在处理…";let f=Feed(url:u,title:u.host ?? "",words:words,keep:keep>0 ? keep:nil,least:least>0 ? least:nil,most:most>0 ? most:nil,noShorts:noShorts ? true:nil)
  queue.async{let r=Self.read(u);DispatchQueue.main.async{
   if let p=r.problem{self.note=p;return}
   self.note="";var f=f;if !r.title.isEmpty{f.title=r.title};f.checked=Date();let new=f.take(r.list,first:first);self.list.append(f);self.save();self.send(new,f)
  }}
 }
 func check(_ f:Feed){
  guard busy.insert(f.id).inserted else{return}
  queue.async{let r=Self.read(f.url);DispatchQueue.main.async{
   self.busy.remove(f.id);guard let i=self.list.firstIndex(where:{$0.id==f.id}) else{return}
   self.list[i].checked=Date();self.list[i].problem=r.problem
   let new=r.problem==nil ? self.list[i].take(r.list,first:nil):[];self.save();self.send(new,self.list[i])
  }}
 }
 func tick(){guard Link.shared.online,Gate.shared.reason==nil else{return};for f in list where f.on && Date().timeIntervalSince(f.checked ?? .distantPast)>(f.problem=="连接失败，请稍后再试" ? 600:3600){check(f)}}
 func change(_ id:UUID,_ f:(inout Feed)->Void){if let i=list.firstIndex(where:{$0.id==id}){f(&list[i]);save()}}
 func replace(_ l:[Feed]){list=l;save()}
 func remove(_ id:UUID){list.removeAll{$0.id==id};save()}
 private func send(_ l:[Feed.Entry],_ f:Feed){
  guard f.timed,l.contains(where:{$0.length==nil && $0.video}) else{for e in l.reversed(){model.addEntry(e,f.id)};return}
  busy.insert(f.id);queue.async{let ok=Self.timed(l,f);DispatchQueue.main.async{self.busy.remove(f.id);for e in ok.reversed(){model.addEntry(e,f.id)}}}
 }
}
extension Model{
 func addEntry(_ e:Feed.Entry,_ feed:UUID){
  if let g=Magnet(e.url){addMagnet(g);return}
  guard let u=URL(string:e.url),["http","https"].contains(u.scheme?.lowercased() ?? ""),u.host != nil,u.user==nil,!items.contains(where:{$0.url==u}) else{return}
  let ext=e.video ? "mp4":u.pathExtension,title=Torrent.fileName(e.title),stem=e.title.isEmpty || title.utf8.count>200 ? (u.lastPathComponent as NSString).deletingPathExtension:title
  var x=Item(url:u,name:Torrent.fileName(ext.isEmpty ? stem:stem+"."+ext),count:conn(u),speedLimit:rate,stream:e.video)
  if e.video,prefs.cap != nil || prefs.saveAs != nil{var v=VideoOptions();v.cap=prefs.cap;v.sound=prefs.saveAs;x.options=v}
  x.feed=feed;x.queued=true;x.queueName=selectedQueue;arrange(&x);enqueue(x)
 }
}
final class FeedDraft:ObservableObject{
 @Published var url=""
 @Published var words=""
 @Published var first=0
 @Published var keep=0
 @Published var least=0
 @Published var most=0
 @Published var noShorts=false
 func clear(){url="";words="";first=0;keep=0;least=0;most=0;noShorts=false}
}
// 时长：分钟换成秒
private struct LengthPicks:View{
 @Binding var least:Int
 @Binding var most:Int
 var body:some View{
  Picker("最短",selection:$least){Text("不限").tag(0);ForEach([1,2,3,5,10,20,30],id:\.self){Text(tr("\($0) 分钟")).tag($0*60)}}
  Picker("最长",selection:$most){Text("不限").tag(0);ForEach([5,10,20,30,60,120,180],id:\.self){Text(tr("\($0) 分钟")).tag($0*60)}}
 }
}
extension Feed{
 // 列表里的一句话说明
 var rules:String{([words]+[noShorts==true ? tr("不要 Shorts"):"",least.map{"≥ "+tr("\($0/60) 分钟")} ?? "",most.map{"≤ "+tr("\($0/60) 分钟")} ?? ""]).filter{!$0.isEmpty}.joined(separator:" · ")}
}
private let feedDraft=FeedDraft()
struct FeedsPage:View{
 @ObservedObject var m:Model
 @ObservedObject var f=Feeds.shared
 @ObservedObject var d=feedDraft
 private var url:URL?{
  guard let u=URL(string:d.url.trimmingCharacters(in:.whitespacesAndNewlines)),["http","https"].contains(u.scheme?.lowercased() ?? ""),u.host != nil,u.user==nil else{return nil};return u
 }
 var body:some View{
  VStack(alignment:.leading,spacing:10){
   Text("播客、RSS、视频频道或播放列表有新内容时，自动加入当前队列。每小时检查一次，Download Manager 需要开着。").foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   ScrollView{VStack(alignment:.leading,spacing:6){ForEach(f.list){x in
    HStack{
     Toggle(isOn:Binding(get:{x.on},set:{v in f.change(x.id){$0.on=v}})){Text(verbatim:x.title).lineLimit(1)}.help(x.url.absoluteString)
     if let p=x.problem{Text(tr(p)).font(.caption).foregroundStyle(.red).lineLimit(1)}else if !x.rules.isEmpty{Text(verbatim:x.rules).font(.caption).foregroundStyle(.secondary).lineLimit(1)}
     Spacer();Picker("只保留最近",selection:Binding(get:{x.keep ?? 0},set:{v in f.change(x.id){$0.keep=v>0 ? v:nil};m.pruneFeed(x.id)})){Text("全部").tag(0);ForEach([1,3,5,10,20,50],id:\.self){Text(verbatim:"\($0)").tag($0)}}.labelsHidden().fixedSize().help("只保留最近")
     Menu{
      Button("修改筛选词…"){m.editWords(x)}
      Toggle("不要 Shorts",isOn:Binding(get:{x.noShorts==true},set:{v in f.change(x.id){$0.noShorts=v ? true:nil}}))
      LengthPicks(least:Binding(get:{x.least ?? 0},set:{v in f.change(x.id){$0.least=v>0 ? v:nil}}),most:Binding(get:{x.most ?? 0},set:{v in f.change(x.id){$0.most=v>0 ? v:nil}}))
     }label:{Image(systemName:"line.3.horizontal.decrease.circle").accessibilityLabel(tr("筛选"))}.menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize().help("筛选")
     if f.busy.contains(x.id){ProgressView().controlSize(.small)}else{Button("刷新"){f.check(x)}}
     Button("删除"){f.remove(x.id)}
    }
   }}.padding(8).frame(maxWidth:.infinity,alignment:.leading)}.frame(height:150).background(Color.paper).border(Color.track)
   TextField("地址",text:$d.url)
   TextField("标题要包含的词，用空格分隔；前面加 - 表示不要",text:$d.words)
   HStack{LengthPicks(least:$d.least,most:$d.most).fixedSize();Toggle("不要 Shorts",isOn:$d.noShorts)}
   Picker("先下载已有的",selection:$d.first){Text("不下载").tag(0);ForEach([1,3,5,10],id:\.self){Text(verbatim:"\($0)").tag($0)}}.fixedSize()
   Picker("只保留最近",selection:$d.keep){Text("全部").tag(0);ForEach([1,3,5,10,20,50],id:\.self){Text(verbatim:"\($0)").tag($0)}}.fixedSize()
   Text("超出的已下载内容会移到废纸篓。").font(.caption).foregroundStyle(.secondary)
   HStack{Text(tr(f.note)).foregroundStyle(.secondary);Spacer()
    Button("添加"){if let u=url{f.add(u,d.words,d.first,d.keep,d.least,d.most,d.noShorts);d.clear()}}.disabled(url==nil)
    Button("关闭"){m.page=""}.keyboardShortcut(.cancelAction)
   }
  }
 }
}
// 统计
final class Tally:ObservableObject{
 static let shared=Tally()
 private let file=root.appendingPathComponent("stats.json")
 @Published var data=Totals()
 private init(){data=(try? JSONDecoder().decode(Totals.self,from:Data(contentsOf:file))) ?? Totals()}
 private func save(){try? JSONEncoder().encode(data).write(to:file,options:.atomic)}
 func add(_ x:Item){data.add(x.torrent==true ? "BitTorrent":NameRule.site(x.url),x.total);save()}
 func clear(){data=Totals();save()}
}
struct StatsPage:View{
 @ObservedObject var m:Model
 @ObservedObject var t=Tally.shared
 var body:some View{
  let days=t.data.recent(30),top=max(1,days.map(\.bytes).max() ?? 1),sites=t.data.sites
  return VStack(alignment:.leading,spacing:12){
   HStack(spacing:28){
    ForEach([("今天",days.last?.bytes ?? 0),("最近 30 天",days.reduce(0){$0+$1.bytes}),("总计",sites.reduce(0){$0+$1.bytes})],id:\.0){k,v in
     VStack(alignment:.leading,spacing:2){Text(tr(k)).font(.caption).foregroundStyle(.secondary);Text(verbatim:bytes(v)).font(.title3)}
    }
   }
   HStack(alignment:.bottom,spacing:3){ForEach(days,id:\.day){d in
    RoundedRectangle(cornerRadius:2).fill(d.bytes>0 ? Color.blue:Color.track).frame(height:d.bytes>0 ? max(3,110*Double(d.bytes)/Double(top)):2).frame(maxWidth:.infinity).help(d.day+"  "+bytes(d.bytes))
   }}.frame(height:112,alignment:.bottom).padding(8).background(Color.paper).environment(\.layoutDirection,.leftToRight)
   ScrollView{Grid(alignment:.leading,horizontalSpacing:16,verticalSpacing:5){ForEach(sites.prefix(50),id:\.site){s in
    GridRow{Text(verbatim:s.site).lineLimit(1);Text(verbatim:"× \(s.count)").foregroundStyle(.secondary);Text(verbatim:bytes(s.bytes)).gridColumnAlignment(.trailing)}
   }}.padding(8).frame(maxWidth:.infinity,alignment:.leading)}.frame(height:130).background(Color.paper)
   Text("只统计下载完成的文件，数据只存在这台 Mac 上。").font(.caption).foregroundStyle(.secondary)
   HStack{Button("清空"){t.clear()}.disabled(sites.isEmpty);Spacer();Button("关闭"){m.page=""}.keyboardShortcut(.cancelAction)}
  }
 }
}
// 重复文件⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠：先比大小，再比开头，最后比全部内容
final class Doubles:ObservableObject{
 static let shared=Doubles()
 @Published var groups=[[URL]]()
 @Published var chosen=Set<URL>()
 @Published var busy=false
 private var turn=0
 static func same(_ files:[URL],stop:()->Bool={false})->[[URL]]{
  func split(_ g:[[URL]],_ key:(URL)->AnyHashable?)->[[URL]]{g.flatMap{l in Dictionary(grouping:l.compactMap{u in stop() ? nil:key(u).map{($0,u)}},by:\.0).values.map{$0.map(\.1)}.filter{$0.count>1}}}
  var seen=Set<String>()
  let real=files.filter{u in
   var s=stat();guard lstat(u.path,&s)==0,s.st_mode & S_IFMT==S_IFREG,s.st_size>0,s.st_flags & 0x40000000==0 else{return false}  // 跳过只在 iCloud 里的文件
   return seen.insert("\(s.st_dev):\(s.st_ino)").inserted
  }
  func head(_ u:URL)->AnyHashable?{guard let h=try? FileHandle(forReadingFrom:u) else{return nil};defer{try? h.close()};return (try? h.read(upToCount:1<<16)).map{SHA256.hash(data:$0)}}
  let made={(u:URL) in (try? fm.attributesOfItem(atPath:u.path)[.creationDate] as? Date) ?? .distantFuture}
  return split(split(split([real]){size($0)},head)){try? FileTools.digest($0,64)}.map{$0.sorted{(made($0),$0.path)<(made($1),$1.path)}}.sorted{size($0[0])*Int64($0.count-1)>size($1[0])*Int64($1.count-1)}
 }
 func look(){
  turn+=1;let mine=turn;busy=true;groups=[];chosen=[]
  let dirs=Set(model.items.compactMap{$0.file?.deletingLastPathComponent().standardizedFileURL}+[URL(fileURLWithPath:model.prefs.directory).standardizedFileURL]+model.groups.map{model.defaultDir($0).standardizedFileURL})
  DispatchQueue.global(qos:.utility).async{
   let files=dirs.flatMap{((try? fm.contentsOfDirectory(at:$0,includingPropertiesForKeys:nil,options:.skipsHiddenFiles)) ?? [])}
   let g=Self.same(Array(files.prefix(20000))){mine != self.turn}
   DispatchQueue.main.async{guard mine==self.turn else{return};self.busy=false;self.groups=g;self.chosen=Set(g.flatMap{$0.dropFirst()})}
  }
 }
 func cancel(){turn+=1;busy=false}
 func trash(){
  // 每组至少留一个
  let l=groups.flatMap{g in g.allSatisfy(chosen.contains) ? Array(g.dropFirst()):g.filter(chosen.contains)}
  NSWorkspace.shared.recycle(l){_,_ in DispatchQueue.main.async{self.look()}}
 }
}
struct DoublesPage:View{
 @ObservedObject var m:Model
 @ObservedObject var d=Doubles.shared
 var body:some View{
  VStack(alignment:.leading,spacing:10){
   Text("在下载过文件的文件夹里查找内容完全相同的文件，不含子文件夹。勾选的会移到废纸篓。").foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   ScrollView{LazyVStack(alignment:.leading,spacing:10){
    if d.busy{ProgressView().controlSize(.small)}else if d.groups.isEmpty{Text("没有重复的文件")}
    ForEach(d.groups,id:\.[0]){g in VStack(alignment:.leading,spacing:3){
     Text(verbatim:bytes(size(g[0]))).font(.caption).foregroundStyle(.secondary)
     ForEach(g,id:\.self){u in HStack{
      Toggle(isOn:Binding(get:{d.chosen.contains(u)},set:{if $0{d.chosen.insert(u)}else{d.chosen.remove(u)}})){Text(verbatim:u.lastPathComponent).lineLimit(1).truncationMode(.middle)}.help(u.path).disabled(!d.chosen.contains(u) && g.filter{!d.chosen.contains($0)}.count<2)
      Spacer();Button("打开文件夹"){NSWorkspace.shared.activateFileViewerSelecting([u])}
     }}
    }}
   }.padding(8).frame(maxWidth:.infinity,alignment:.leading)}.frame(height:260).background(Color.paper).border(Color.track)
   HStack{Button("移到废纸篓"){d.trash()}.disabled(d.chosen.isEmpty || d.busy);Spacer();Button("关闭"){d.cancel();m.page=""}.keyboardShortcut(.cancelAction)}
  }.onAppear{d.look()}
 }
}
// 下载完成后的收尾
extension Model{
 func wrapUp(_ id:UUID,_ f:URL){
  Link.shared.forget(id);defer{after33(id)}
  guard let i=items.firstIndex(where:{$0.id==id}) else{return}
  if items[i].options?.sound != nil || items[i].stream==true && items[i].tracks==nil && f.isFileURL && !f.hasDirectoryPath{items[i].name=f.lastPathComponent}
  if items[i].hush != true{Tally.shared.add(items[i]);finderInfo(items[i],f)};Shortcuts.shared.run(f);Hook.report(items[i],true,tr("下载完成"));if items[i].feed != nil,prefs.castFeeds==true,Cast.fits(items[i]){items[i].cast=true};pruneFeed(items[i].feed);gather(items[i])
  let n=items[i].total,others=items.filter{$0.id != id && $0.total==n}.compactMap(\.file)
  guard n>0,n<8<<30,!others.isEmpty else{return}
  DispatchQueue.global(qos:.utility).async{
   guard !Doubles.same([f]+others.prefix(5)).filter({$0.contains(f)}).isEmpty else{return}
   DispatchQueue.main.async{if let i=self.items.firstIndex(where:{$0.id==id}),self.items[i].state=="已完成"{self.items[i].state="已完成 · 内容与已有文件相同";self.save()}}
  }
 }
}
// 压缩包密⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠码只存在本机仅本人可读的文件里
enum Passwords{
 static let file=root.appendingPathComponent("archive.json")
 static var list:[String]{(try? JSONDecoder().decode([String].self,from:Data(contentsOf:file))) ?? []}
 static func save(_ l:[String]){
  guard let d=try? JSONEncoder().encode(Array(l.prefix(200))) else{return}
  let tmp=file.appendingPathExtension("new");try? fm.removeItem(at:tmp)
  if fm.createFile(atPath:tmp.path,contents:d,attributes:[.posixPermissions:0o600]){_=rename(tmp.path,file.path)}
 }
 static func use(_ s:String){save([s]+list.filter{$0 != s})}
}
extension Model{
 func editPasswords(){
  let a=NSAlert(),t=NSTextView(frame:NSRect(x:0,y:0,width:340,height:120)),s=NSScrollView(frame:t.frame)
  a.messageText=tr("压缩包密码…");a.informativeText=tr("每行一个，解压时依次尝试。只支持带密码的 ZIP。");t.string=Passwords.list.joined(separator:"\n");t.isRichText=false
  s.documentView=t;s.hasVerticalScroller=true;a.accessoryView=s;a.addButton(withTitle:tr("确定"));a.addButton(withTitle:tr("取消"));a.window.initialFirstResponder=t
  if a.runModal() == .alertFirstButtonReturn{Passwords.save(t.string.components(separatedBy:.newlines).filter{!$0.isEmpty})}
 }
 // 存过的密⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠码都不对时询问，直到用户取消
 func unpack(_ x:Item){
  process(x){f in
   do{return [try FileTools.unpack(f,Passwords.list)]}
   catch let e as FileTools.Problem where e.localizedDescription==FileTools.needsPassword{DispatchQueue.main.async{self.askPassword(x)};throw e}
  }
 }
 private func askPassword(_ x:Item){
  let a=NSAlert(),field=NSSecureTextField(frame:NSRect(x:0,y:0,width:280,height:24));a.messageText=tr("解压需要密码");a.informativeText=x.name;a.accessoryView=field
  a.addButton(withTitle:tr("确定"));a.addButton(withTitle:tr("取消"));a.window.initialFirstResponder=field
  if a.runModal() == .alertFirstButtonReturn,!field.stringValue.isEmpty{Passwords.use(field.stringValue);unpack(x)}
 }
}
// 空格预览、服务菜单
final class Keys:NSObject{
 static let shared=Keys()
 private var monitor:Any?
 func start(){
  NSRegisterServicesProvider(self,"Download Manager")
  monitor=NSEvent.addLocalMonitorForEvents(matching:.keyDown){e in
   // 在列表里⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠按 ⌘V：直接添加剪贴板里的链接或文件
   if e.charactersIgnoringModifiers=="v",e.modifierFlags.intersection([.command,.option,.control,.shift])==[.command],let w=e.window,w.identifier?.rawValue.contains("main")==true,w.attachedSheet==nil,!(w.firstResponder is NSText),DropSpot.accept(.general){return nil}
   guard e.keyCode==49,e.modifierFlags.intersection([.command,.option,.control,.shift]).isEmpty,let w=e.window,w.identifier?.rawValue.contains("main")==true,w.attachedSheet==nil,!(w.firstResponder is NSText),let f=model.current?.file,fm.fileExists(atPath:f.path) else{return e}
   model.look=model.look==nil ? f:nil;return nil
  }
 }
 // 其他应用⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠里选中文字或链接，右键 → 服务
 @objc func downloadWithFlux(_ pb:NSPasteboard,userData:String?,error:AutoreleasingUnsafeMutablePointer<NSString>){
  let s=([pb.string(forType:.URL)]+[pb.string(forType:.string)]).compactMap{$0}.first ?? ""
  let found=(try? NSDataDetector(types:NSTextCheckingResult.CheckingType.link.rawValue))?.matches(in:s,range:NSRange(s.startIndex...,in:s)).compactMap{$0.url?.absoluteString}.filter{$0.hasPrefix("http")} ?? []
  let text=Magnet(s) != nil ? s:found.joined(separator:"\n");guard !text.isEmpty else{return}
  whenAgreed{model.showMain();model.acceptLinks(text)}
 }
}
