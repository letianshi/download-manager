// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit
import AVKit
import UniformTypeIdentifiers

// 边下边看⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠：播放器要哪里，就把已经下到的交给它；还没下到的，请传输引擎先下那里
final class Theater:NSObject,ObservableObject,AVAssetResourceLoaderDelegate,NSWindowDelegate{
 static var open=[UUID:Theater]()
 static let kinds=["mp4","m4v","mov","mp3","m4a","m4b","aac","wav","aiff","flac"]
 static func fits(_ x:Item)->Bool{
  x.file==nil && x.total>0 && x.stream != true && x.torrent != true && x.gallery != true && x.zip==nil && x.parts==nil && kinds.contains((x.name as NSString).pathExtension.lowercased())
   && (size(x.dir.appendingPathComponent("payload"))>0 || size(x.dir.appendingPathComponent("session.part"))>0)
 }
 static func show(_ x:Item){
  if let t=open[x.id]{t.window?.deminiaturize(nil);t.window?.makeKeyAndOrderFront(nil);return}
  guard fits(x) else{return};let t=Theater(x);open[x.id]=t;t.begin(x)
  if model.active[x.id]==nil{model.resume([x])}
 }
 let id:UUID,player=AVPlayer(),q=DispatchQueue(label:"flux.watch")
 private let dir:URL,total:Int64,type:String
 private var window:NSWindow?,beat:Timer?
 @Published var note=""
 // 下面这些⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠只在 q 上使用
 private var file:Int32 = -1,waiting=[AVAssetResourceLoadingRequest](),clock:DispatchSourceTimer?,got=Got(ranges:[]),whole=false,wish:Int64 = -1
 private init(_ x:Item){id=x.id;dir=x.dir;total=x.total;type=UTType(filenameExtension:(x.name as NSString).pathExtension)?.identifier ?? UTType.mpeg4Movie.identifier;super.init()}
 private func begin(_ x:Item){
  let ext=(x.name as NSString).pathExtension.lowercased(),asset=AVURLAsset(url:URL(string:"flux-part://\(id.uuidString)/media.\(ext)")!)
  asset.resourceLoader.setDelegate(self,queue:q);player.replaceCurrentItem(with:AVPlayerItem(asset:asset))
  let t=DispatchSource.makeTimerSource(queue:q);t.schedule(deadline:.now(),repeating:0.2);t.setEventHandler{[weak self] in self?.serve()};t.resume();clock=t
  let w=NSWindow(contentViewController:NSHostingController(rootView:TheaterView(m:model,t:self)));w.styleMask=[.titled,.closable,.miniaturizable,.resizable];w.isReleasedWhenClosed=false;w.title=x.name;w.delegate=self
  w.setContentSize(NSSize(width:760,height:classify(x.name)=="音乐" ? 180:470));w.center();window=w;w.makeKeyAndOrderFront(nil);player.play()
  beat=Timer.scheduledTimer(withTimeInterval:0.5,repeats:true){[weak self] _ in self?.look()}
 }
 private func look(){
  guard let x=model.items.first(where:{$0.id==id}) else{window?.close();return}
  if x.file != nil{q.async{self.whole=true}}
  let bad=player.currentItem?.status == .failed ? "这个文件不能边下边看，请等下载完成后打开":"";if bad != note{note=bad}
 }
 func windowWillClose(_ n:Notification){
  beat?.invalidate();player.pause();player.replaceCurrentItem(with:nil);Self.open[id]=nil
  q.async{self.clock?.cancel();self.clock=nil;for r in self.waiting where !r.isFinished{r.finishLoading(with:URLError(.cancelled))};self.waiting=[];if self.file>=0{Darwin.close(self.file);self.file = -1};try? fm.removeItem(at:self.dir.appendingPathComponent("want"))}
  window=nil
 }
 func resourceLoader(_ l:AVAssetResourceLoader,shouldWaitForLoadingOfRequestedResource r:AVAssetResourceLoadingRequest)->Bool{waiting.append(r);serve();return true}
 func resourceLoader(_ l:AVAssetResourceLoader,didCancel r:AVAssetResourceLoadingRequest){waiting.removeAll{$0===r}}
 private func serve(){
  if file<0{for n in ["payload","session.part"]{file=Darwin.open(dir.appendingPathComponent(n).path,O_RDONLY|O_CLOEXEC);if file>=0{break}}}
  // 下完后文⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠件会移走，打开着的这一份仍然能读
  if whole{got.ranges=[[0,total,total]]}else if let s=MapState.read(dir){got.ranges=s.ranges}else if case let n=size(dir.appendingPathComponent("session.part")),n>0{got.ranges=[[0,min(n,total),total]]}
  waiting.removeAll{feed($0)}
  // 播放器最⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠新要的位置排在最前面下载
  guard !whole,let d=waiting.last?.dataRequest else{return};let at=max(d.currentOffset,d.requestedOffset),stuck=got.ready(at)<=0
  if at<total,at != wish,stuck || abs(at-wish)>1<<20{wish=at;try? String(at).write(to:dir.appendingPathComponent("want"),atomically:true,encoding:.utf8)}
 }
 private func feed(_ r:AVAssetResourceLoadingRequest)->Bool{
  if r.isCancelled || r.isFinished{return true}
  if let i=r.contentInformationRequest{i.contentType=type;i.contentLength=total;i.isByteRangeAccessSupported=true}
  guard let d=r.dataRequest else{r.finishLoading();return true}
  let end=d.requestsAllDataToEndOfResource ? total:min(total,d.requestedOffset+Int64(d.requestedLength));var at=max(d.currentOffset,d.requestedOffset),room=4
  while at<end,room>0,file>=0{
   let n=Int(min(1<<20,end-at,got.ready(at)));guard n>0 else{break};var b=Data(count:n)
   let k=b.withUnsafeMutableBytes{pread(file,$0.baseAddress,n,off_t(at))};guard k>0 else{break};d.respond(with:b.prefix(k));at+=Int64(k);room-=1
  }
  if at>=end{r.finishLoading();return true};return false
 }
}
struct TheaterView:View{
 @ObservedObject var m:Model
 @ObservedObject var t:Theater
 var body:some View{
  VStack(spacing:0){
   Screen(player:t.player).frame(minWidth:420,maxWidth:.infinity,minHeight:90,maxHeight:.infinity)
   HStack(spacing:10){if let x=m.items.first(where:{$0.id==t.id}){
    if !t.note.isEmpty{Text(tr(t.note)).foregroundStyle(.red)}
    else if x.file != nil{Text("下载完成")}
    else{ProgressView(value:min(1,Double(x.done)/Double(max(1,x.total)))).frame(width:140).accessibilityLabel(x.name);Text(tr(x.status)).lineLimit(1);if x.speed>0{Text(verbatim:bytes(x.speed)+"/s").foregroundStyle(.secondary)}}
    Spacer()
    if let f=x.file{Button("打开"){NSWorkspace.shared.open(f)}}else if m.active[x.id]==nil{Button("继续"){m.resume([x])}}
   }}.padding(.horizontal,12).padding(.vertical,8)
  }.font(.system(size:13*zoom)).background(Color.pane).directed()
 }
}
// 浏览器扩⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠展里的进度。扩展的小窗口开着时才写，合上几秒后删掉
final class Glance{
 static let shared=Glance()
 private let look=root.appendingPathComponent("look"),now=root.appendingPathComponent("now.json");private var on=true
 func tick(){
  let at=(try? fm.attributesOfItem(atPath:look.path)[.modificationDate] as? Date) ?? .distantPast
  guard abs(Date().timeIntervalSince(at))<4 else{if on{on=false;try? fm.removeItem(at:now);try? fm.removeItem(at:look)};return}
  on=true;let all=model.items.filter{$0.file==nil && $0.state != "等待中 · 确认"},l=(all.filter{model.active[$0.id] != nil}+all.filter{model.active[$0.id]==nil}).prefix(30)
  let rows=l.map{x in ["id":x.id.uuidString,"name":x.name,"done":x.done,"total":x.total,"speed":x.speed,"state":x.state.contains("Chrome") ? trBrowser(x.status):tr(x.status),"busy":model.active[x.id] != nil] as [String:Any]}
  guard let d=try? JSONSerialization.data(withJSONObject:["tasks":rows,"more":all.count-l.count]) else{return}
  let tmp=root.appendingPathComponent("now.new");try? fm.removeItem(at:tmp);if fm.createFile(atPath:tmp.path,contents:d,attributes:[.posixPermissions:0o600]){_=rename(tmp.path,now.path)}
 }
 // 扩展里点⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠了暂停或继续
 func act(_ f:URL){
  let what=try? String(contentsOf:f,encoding:.utf8);try? fm.removeItem(at:f)
  guard let id=UUID(uuidString:f.deletingPathExtension().lastPathComponent),let x=model.items.first(where:{$0.id==id}),x.file==nil,x.state != "等待中 · 确认" else{return}
  if what=="pause"{model.pause([x])}else if what=="resume"{model.resume([x])}
 }
}
extension Model{
 // 链接过期⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠：打开原来的网页，用户在那里重新点一次下载，就接到这个任务上
 func pageOf(_ x:Item)->URL?{
  guard x.file==nil,active[x.id]==nil,x.stream != true,x.torrent != true,x.gallery != true,x.zip==nil,x.sessionSource != true,x.state != "等待中 · 确认" else{return nil}
  return [x.from,x.referer].compactMap{$0}.compactMap(URL.init(string:)).first{["http","https"].contains($0.scheme ?? "") && $0.host != nil}
 }
 func catchAgain(_ x:Item){guard let u=pageOf(x),let i=items.firstIndex(where:{$0.id==x.id}) else{return};catching=(x.id,Date().addingTimeInterval(900));items[i].state=catchNote;save();if !isolated{NSWorkspace.shared.open(u)}}
 // 浏览器新⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠接过来的下载是不是同一个文件
 func caught(_ id:UUID,_ x:Item)->Bool{
  guard let (old,until)=catching else{return false};if Date()>until{catching=nil;return false}
  guard x.sessionSource != true,x.stream != true,let y=items.first(where:{$0.id==old}),y.file==nil,active[old]==nil else{return false}
  let n=x.expected ?? 0,known=n>0 && y.total>0;func bare(_ s:String)->String{s.replacingOccurrences(of:"\\s?\\([0-9]+\\)(?=\\.[^.]+$|$)",with:"",options:.regularExpression).lowercased()}
  guard known ? n==y.total:bare(x.name)==bare(y.name) else{return false}
  catching=nil;replyBrowser(id,"cancel");if let f=x.from,let i=items.firstIndex(where:{$0.id==old}){items[i].from=f};renew(old,x.url);return true
 }
 // 不留记录⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的下载：完成并处理好以后从列表里拿掉。文件留着
 func sweep(){
  let gone=items.filter{x in x.hush==true && x.file != nil && active[x.id]==nil && windows[x.id]==nil && Theater.open[x.id]==nil && !busy.contains(x.id) && !x.state.contains("正在") && !Seeds.shared.active(x.id) && x.sent != false && Date().timeIntervalSince(x.finished ?? .distantPast)>3}
  guard !gone.isEmpty else{return};let ids=Set(gone.map(\.id));for x in gone{authorization[x.id]=nil;try? fm.removeItem(at:x.dir)}
  items.removeAll{ids.contains($0.id)};selected.subtract(ids);save()
 }
 // 其他下载⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠器导出的 .ef2 列表：放进批量下载里，来源页一起带上
 func loadOld(_ l:[OldList.One]){
  func safe(_ s:String)->String{"'"+s.replacingOccurrences(of:"'",with:"%27")+"'"}
  guard !l.isEmpty else{tell("没有找到可下载的内容");return}
  batchFrom=nil;batch=l.map{x in x.referer==nil && x.name==nil ? x.url:"aria2c"+(x.referer.map{" --referer="+safe($0)} ?? "")+(x.name.map{" --out="+safe($0)} ?? "")+" "+safe(x.url)}.joined(separator:"\n");page="批量下载"
 }
 func tick34(){
  Glance.shared.tick();sweep()
  for id in fresh34 where active[id]==nil{fresh34.remove(id);if let x=items.first(where:{$0.id==id}){resume([x])}}
 }
 func editWords(_ x:Feed){if let s=ask("修改筛选词…","标题要包含的词，用空格分隔；前面加 - 表示不要",x.words){Feeds.shared.change(x.id){$0.words=s.trimmingCharacters(in:.whitespacesAndNewlines)}}}
 // BT：手⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠动添加连接对象。正在下载的会停一下再接着下
 func addPeers(_ x:Item){
  guard let s=ask("手动添加连接对象…","写成 地址:端口，用空格分隔，例如 203.0.113.5:6881",(x.peers ?? []).map{let p=$0.split(separator:" ");return p[0].contains(":") ? "[\(p[0])]:\(p[1])":"\(p[0]):\(p[1])"}.joined(separator:" ")) else{return}
  let l=Peers.hosts(s);if l.isEmpty,!s.trimmingCharacters(in:.whitespaces).isEmpty{tell("没有看懂这些地址，请写成 地址:端口");return}
  guard let i=items.firstIndex(where:{$0.id==x.id}) else{return};items[i].peers=l.isEmpty ? nil:l;save();if let w=active[x.id]{fresh34.insert(x.id);w.stop()}
 }
 // 读成音频⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠，结果也放进列表，这样就能加进手机播客
 func speak(_ x:Item){
  process(x){f in
   var from=f,made:URL?;if ["html","htm"].contains(f.pathExtension.lowercased()){from=try FileTools.plainPage(f);made=from};defer{if let made{try? fm.removeItem(at:made)}}
   let to=try FileTools.speak(from,ffmpegTool)
   present{var y=Item(url:f,name:to.lastPathComponent,count:1);y.file=to;y.folder=to.deletingLastPathComponent();y.done=size(to);y.total=y.done;y.state="已完成";y.added=Date();y.finished=Date();y.category="音乐";y.hush=x.hush;self.items.insert(y,at:0);self.selected=[y.id];self.save()}
   return []
  }
 }
 static let readable=["html","htm","md","markdown","txt"]
}
let catchNote="请在打开的网页里重新点一次下载"
struct HushField:View{@ObservedObject var m:Model;var body:some View{Toggle("下完后不留下记录",isOn:$m.hushed).help("下完后从列表里移除，也不计入统计。文件会留着。")}}
// 批量下载⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠：添加前看看每个多大、哪些打不开
final class Sizes:ObservableObject{
 static let shared=Sizes()
 struct Row:Identifiable{var id:Int,line:String,name:String,seen:Glimpse?,on=true}
 @Published var rows=[Row]()
 @Published var text=""
 private var turn=0
 func clear(){turn+=1;rows=[];text=""}
 func look(_ s:String){
  let p=model.prefs;turn+=1;let mine=turn;text=s
  rows=Series.lines(s).prefix(300).enumerated().map{Row(id:$0.offset,line:$0.element,name:Model.guess($0.element),seen:nil)};let l=rows
  DispatchQueue.global(qos:.userInitiated).async{
   let gate=DispatchSemaphore(value:8)
   for r in l{gate.wait();if self.turn != mine{gate.signal();break};DispatchQueue.global(qos:.userInitiated).async{let s=Self.probe(r.line,p);gate.signal();DispatchQueue.main.async{guard self.turn==mine,self.rows.indices.contains(r.id) else{return};self.rows[r.id].seen=s;if case .bad=s{self.rows[r.id].on=false}}}}
  }
 }
 private static func probe(_ line:String,_ p:Preferences)->Glimpse{
  let r=Links.read(line);guard let u=URL(string:r.url),["http","https"].contains(u.scheme?.lowercased() ?? ""),u.host != nil,u.user==nil else{return .unknown}
  if ["m3u8","mpd"].contains(u.pathExtension.lowercased()){return .unknown}
  let route=p.route(u),head=FileTools.run(URL(fileURLWithPath:"/usr/bin/curl"),["-q","-sSL","--proto","=https,http","--max-redirs","8","--connect-timeout",String(min(20,p.timeout)),"-m","25","-r","0-0","--max-filesize","1","-D","-","-o","/dev/null"]+Gate.curl(route)+(route.isEmpty ? []:["--proxy",route])+((p.userAgent ?? "").isEmpty ? []:["-A",p.userAgent!])+(r.referer.map{["-e",$0]} ?? [])+["--",u.absoluteString],["PATH":"/usr/bin:/bin"],limit:40)
  return Glimpse.read(String(decoding:head.out,as:UTF8.self),u.lastPathComponent)
 }
 // 加入队列⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠时去掉没勾的
 func kept(_ l:[String],_ s:String)->[String]{guard s==text,!rows.isEmpty else{return l};let off=Set(rows.filter{!$0.on}.map(\.id));return l.enumerated().filter{!off.contains($0.offset)}.map(\.element)}
 var pages:Set<String>{Set(rows.filter{$0.seen == .page}.map(\.line))}
 var total:Int64{rows.reduce(0){if $1.on,case .size(let n)?=$1.seen{return $0+n};return $0}}
}
struct SizeList:View{
 @ObservedObject var m:Model
 @ObservedObject var s=Sizes.shared
 private func text(_ g:Glimpse?)->(String,Bool){switch g{case nil:return ("…",false);case .size(let n)?:return (bytes(n),false);case .unknown?:return (tr("未知"),false);case .page?:return (tr("网页，会找里面的视频"),false);case .bad(let e)?:return (tr(e),true)}}
 var body:some View{
  let fresh=s.text==m.batch && !s.rows.isEmpty
  VStack(alignment:.leading,spacing:6){
   HStack{Button("查看大小"){s.look(m.batch)}.disabled(m.batch.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty);if fresh{if s.rows.contains(where:{$0.seen==nil}){ProgressView().controlSize(.small)};Spacer();Text(verbatim:"\(s.rows.filter(\.on).count)/\(s.rows.count)    "+bytes(s.total)).foregroundStyle(.secondary)}}
   if fresh{ScrollView{LazyVStack(alignment:.leading,spacing:4){ForEach(s.rows){r in let t=text(r.seen)
    HStack{Toggle(isOn:Binding(get:{s.rows.indices.contains(r.id) && s.rows[r.id].on},set:{if s.rows.indices.contains(r.id){s.rows[r.id].on=$0}})){Text(verbatim:r.name).lineLimit(1).truncationMode(.middle)}.help(r.line);Spacer();Text(verbatim:t.0).foregroundStyle(t.1 ? Color.red:.secondary)}
   }}.padding(8)}.frame(height:150).background(Color.paper).border(Color.track)}
  }.onDisappear{s.clear()}
 }
}
// 不连接的 IP
final class DenyDraft:ObservableObject{static let shared=DenyDraft();@Published var text="";@Published var note=""}
struct DenyPage:View{
 @ObservedObject var m:Model
 @ObservedObject var d=DenyDraft.shared
 var body:some View{
  VStack(alignment:.leading,spacing:10){
   Text("BT 下载不和这些地址连接。每行一个，可以写成 1.2.3.4、1.2.3.0/24 或 1.2.3.4-1.2.3.9，也可以读取常见的屏蔽名单文件。").foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   if d.text.utf8.count<200_000{TextEditor(text:$d.text).font(.system(size:12,design:.monospaced)).frame(height:180).border(Color.track).environment(\.layoutDirection,.leftToRight)}else{Text("名单很长，这里不显示内容。").frame(height:60)}
   HStack{Button("从文件读取…"){let p=NSOpenPanel();if p.runModal() == .OK,let f=p.url{if size(f)<60_000_000,let raw=try? Data(contentsOf:f),let s=OldList.text(raw),!Peers.read(s).list.isEmpty{d.text=s;d.note=""}else{d.note="没有找到可用的地址"}}};if !d.text.isEmpty{Button("清空"){d.text="";d.note=""}};Text(tr(d.note)).foregroundStyle(.red);Spacer();Text(verbatim:tr("\(Peers.read(d.text).list.count) 段地址")).foregroundStyle(.secondary)}
   Text("改动从下一次开始的 BT 下载生效。").font(.caption).foregroundStyle(.secondary)
   HStack{Spacer();Button("取消"){m.page=""}.keyboardShortcut(.cancelAction);Button("确定"){let r=Peers.read(d.text);if r.bad>0{d.note="有 \(r.bad) 行没有看懂，请检查"}else{Deny.save(d.text,r.list);m.page=""}}.keyboardShortcut(.defaultAction)}
  }.onAppear{d.text=(try? String(contentsOf:Deny.raw,encoding:.utf8)) ?? "";d.note=""}
 }
}
enum Deny{
 static let raw=root.appendingPathComponent("btdeny.txt"),packed=root.appendingPathComponent("btdeny.ranges")
 static func save(_ s:String,_ l:[(UInt32,UInt32)]){if l.isEmpty{for f in [raw,packed]{try? fm.removeItem(at:f)};return};try? s.write(to:raw,atomically:true,encoding:.utf8);try? Peers.pack(l).write(to:packed,atomically:true,encoding:.utf8)}
 static func env(_ peers:[String]?=nil)->[String:String]{(size(packed)>0 ? ["FLUX_DENY":packed.path]:[:]).merging((peers ?? []).isEmpty ? [:]:["FLUX_PEERS":peers!.joined(separator:" ")]){a,_ in a}}
}
extension FileTools{
 // 一看就是⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠视频网页的地址：直接按视频下载，不用用户自己去勾
 static func tube(_ u:URL)->Bool{
  if youtube(u) != nil || room(u){return true};guard var h=u.host?.lowercased() else{return false};for p in ["www.","m."] where h.hasPrefix(p){h.removeFirst(p.count)};let p=u.path
  switch h{
  case "b23.tv","fb.watch","vm.tiktok.com","vt.tiktok.com","v.douyin.com","dai.ly","streamable.com","clips.twitch.tv":return p.count>1
  case "bilibili.com":return p.hasPrefix("/video/") || p.hasPrefix("/bangumi/play/")
  case "tiktok.com","douyin.com":return p.contains("/video/")
  case "vimeo.com":return p.range(of:"^/([a-z]+/)*[0-9]+",options:.regularExpression) != nil
  case "x.com","twitter.com","mobile.twitter.com":return p.contains("/status/")
  case "twitch.tv":return p.hasPrefix("/videos/") || p.contains("/clip/")
  case "dailymotion.com":return p.hasPrefix("/video/")
  case "instagram.com":return p.contains("/reel/") || p.contains("/tv/")
  case "facebook.com":return p.hasPrefix("/watch") || p.contains("/reel/") || p.contains("/videos/")
  default:return false}
 }
 // 手动粘贴⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的视频网页没有名字，只能先用网址的最后一段（例如 watch）。引擎读到标题后换成标题；用户自己改过的不动
 static func stub(_ u:URL)->String{
  let raw=u.lastPathComponent.replacingOccurrences(of:"/",with:"_").replacingOccurrences(of:":",with:"_");return raw.isEmpty || raw.hasPrefix(".") || raw.utf8.count>200 ? "download":(String(raw.prefix(100)) as NSString).deletingPathExtension
 }
 static func titled(_ name:String,_ u:URL,_ d:URL,_ rule:Bool)->String{
  guard !["m3u8","mpd","mp4","m4v","mov","webm","mkv","ts","flv"].contains(u.pathExtension.lowercased()),let raw=try? String(contentsOf:d.appendingPathComponent("title.txt"),encoding:.utf8),let line=raw.split(separator:"\n").last else{return name}
  var title=Torrent.fileName(String(line)).trimmingCharacters(in:.whitespaces);guard !title.isEmpty,title != "NA",title.range(of:"^\\S+ video #",options:.regularExpression)==nil else{return name}
  title=title.replacingOccurrences(of:" \\(1\\)$",with:"",options:.regularExpression);while title.utf8.count>190{title.removeLast()}
  let ext=(name as NSString).pathExtension,base=(name as NSString).deletingPathExtension,s=stub(u);let to=base==s || base=="download" || base=="video" ? title:rule && s.count>2 ? base.replacingOccurrences(of:s,with:title):base
  return to==base || to.utf8.count>220 ? name:ext.isEmpty ? to:to+"."+ext
 }
 // 去掉标题⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠党：网友投票选出的标题。用户自己起过名字的不换；查不到就用原来的
 static func honest(_ name:String,_ u:URL,_ route:(URL)->String)->String{
  guard let id=youtube(u) else{return name};let env=isolated ? ProcessInfo.processInfo.environment:[:]
  func get(_ s:String)->Data?{
   guard let u=URL(string:s) else{return nil};let w=route(u),r=run(URL(fileURLWithPath:"/usr/bin/curl"),["-q","-fsSL","--proto","=https,http","--connect-timeout","8","-m","15","--max-filesize","4194304","-A","DownloadManager/"+version]+Gate.curl(w)+(w.isEmpty ? []:["--proxy",w])+["--",s],["PATH":"/usr/bin:/bin"],limit:20);return r.code==0 ? r.out:nil
  }
  guard let d=get((env["FLUX_TEST_DEARROW"] ?? "https://sponsor.ajay.app")+"/api/branding/"+Honest.key(id)),let better=Honest.pick(d,id),
   let o=get((env["FLUX_TEST_OEMBED"] ?? "https://www.youtube.com")+"/oembed?format=json&url=https%3A%2F%2Fwww.youtube.com%2Fwatch%3Fv%3D"+id).flatMap({try? JSONSerialization.jsonObject(with:$0) as? [String:Any]}),let title=o["title"] as? String,!Honest.mine(name,title) else{return name}
  let ext=(name as NSString).pathExtension;var stem=Torrent.fileName(better);while stem.utf8.count>200{stem.removeLast()};return ext.isEmpty ? stem:stem+"."+ext
 }
}
