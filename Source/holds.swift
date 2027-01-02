// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit

// 暂时不能⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠下的原因：空间不够、硬盘不在、给急用的让路。条件恢复后自动继续
let diskNote="磁盘空间不够，还差 ",driveNote="没有找到硬盘“",rushNote="先让急着用的文件下载"
final class Holds:ObservableObject{
 static let shared=Holds()
 @Published private(set) var rush:UUID?
 @Published private(set) var slowUntil=store.object(forKey:"slowUntil") as? Date
 static var slow=false
 private var why=[UUID:String](),look=Date.distantPast,leaving=[String:Date](),yielded=Set<UUID>()
 static func mine(_ s:String)->Bool{s.hasPrefix(diskNote) || s.hasPrefix(driveNote) || s==rushNote}
 static func lost(_ x:Item)->String?{([x.folder ?? downloads]+(x.tempRoot.map{[URL(fileURLWithPath:$0)]} ?? [])).lazy.compactMap(Disk.missing).first}
 // 停下的任⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠务该显示什么
 func note(_ id:UUID)->String?{why.removeValue(forKey:id)}
 private func stop(_ id:UUID,_ s:String){guard let w=model.active[id] else{return};why[id]=s;w.stop()}
 func start(){
  Self.slow=slowUntil.map{$0>Date()} ?? false
  let c=NSWorkspace.shared.notificationCenter
  c.addObserver(forName:NSWorkspace.willUnmountNotification,object:nil,queue:.main){n in
   guard let p=(n.userInfo?[NSWorkspace.volumeURLUserInfoKey] as? URL)?.standardizedFileURL.path,p.hasPrefix("/Volumes/") else{return}
   // 先停下写⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠入，硬盘才能推出
   self.leaving[p]=Date().addingTimeInterval(20);for x in model.items where model.active[x.id] != nil && self.on(x,p){self.stop(x.id,driveNote+(p as NSString).lastPathComponent+"”，插上后自动继续")}
  }
  c.addObserver(forName:NSWorkspace.didMountNotification,object:nil,queue:.main){n in if let p=(n.userInfo?[NSWorkspace.volumeURLUserInfoKey] as? URL)?.standardizedFileURL.path{self.leaving[p]=nil};self.look = .distantPast}
 }
 private func on(_ x:Item,_ p:String)->Bool{([x.folder ?? downloads]+(x.tempRoot.map{[URL(fileURLWithPath:$0)]} ?? [])).contains{$0.path==p || $0.path.hasPrefix(p+"/")}}
 private func drive(_ x:Item)->String?{
  if let n=Self.lost(x){return driveNote+n+"”，插上后自动继续"}
  leaving=leaving.filter{$0.value>Date()};return leaving.keys.first{on(x,$0)}.map{driveNote+($0 as NSString).lastPathComponent+"”，插上后自动继续"}
 }
 // 还要写多⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠少：临时文件夹和保存位置不在同一个硬盘上时，两边都要算
 private func wants(_ x:Item,_ exact:Bool)->[String:Int64]{
  let total=x.total>0 ? x.total:x.expected ?? 0;guard total>0,let a=Disk.volume(x.dir),let b=Disk.volume(x.folder ?? downloads) else{return[:]}
  var out=[a:max(0,total-max(x.done,exact ? Disk.used(x.dir):0))]
  // 视频还要⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠合并一次，要多一份的空间
  if x.stream==true{out[a]!+=total};if a != b{out[b,default:0]+=total};return out
 }
 private func short(_ list:[Item])->Int64{
  func sum(_ exact:Bool)->Int64{Disk.short(list.reduce(into:[:]){r,x in for (k,v) in wants(x,exact){r[k,default:0]+=v}},Disk.free)}
  return sum(false)>0 ? sum(true):0
 }
 private var running:[Item]{model.items.filter{model.active[$0.id] != nil}}
 func reason(_ x:Item)->String?{
  if let d=drive(x){return d}
  let n=short(running.filter{$0.id != x.id}+[x]);if n>0{return diskNote+bytes(n)}
  if let r=rush,r != x.id,x.options?.wait != true{return rushNote};return nil
 }
 // 因为硬盘⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠不在了才失败的，等它回来
 func failed(_ x:inout Item)->Bool{guard let d=drive(x) else{return false};x.state=d;x.queued=true;return true}
 func urgent(_ x:Item){
  guard x.file==nil else{return}
  rush=x.id
  // 录到一半⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的直播和浏览器给的一次性文件不能停
  for y in running where y.id != x.id && y.sessionSource != true && !y.state.contains("正在录制直播"){stop(y.id,rushNote)}
  // 刚按了停⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠止、还没停好的，停好后接着下
  if let w=model.active[x.id]{if w.stopped{why[x.id]="等待中"}}else{model.resume([x])}
 }
 func calm(){rush=nil;look = .distantPast}
 func setSlow(_ minutes:Int?){
  slowUntil=minutes.map{$0>0 ? Date().addingTimeInterval(Double($0)*60):.distantFuture};if let s=slowUntil{store.set(s,forKey:"slowUntil")}else{store.removeObject(forKey:"slowUntil")}
  Self.slow=slowUntil != nil;let l=running.filter{!$0.state.contains("正在录制直播") && $0.sessionSource != true}.sorted{($0.attempted ?? .distantPast)<($1.attempted ?? .distantPast)}
  // 只留最早⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠开始的一个，其余排队
  if Self.slow{for x in l.dropFirst(){stop(x.id,"等待中")}}
  model.restart(Array(l.prefix(Self.slow ? 1:l.count).map(\.id)))
 }
 private var saved=Date.distantPast,again=Date()
 func tick(){
  if Date().timeIntervalSince(saved)>300{saved=Date();let hidden=Set(model.items.filter{$0.hush==true}.map{$0.id.uuidString});DispatchQueue.global(qos:.utility).async{ListStore.keep(model.db,drop:hidden)}}
  if let s=slowUntil,s<=Date(){setSlow(nil)}
  if let r=rush,model.active[r]==nil,!model.items.contains(where:{$0.id==r && $0.file==nil && ($0.waiting || $0.state=="连接中")}){calm()}
  guard Date().timeIntervalSince(look)>=(isolated ? 1:3) else{return};look=Date()
  // 打开时端⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠口正被占用的，过一会儿再试，不用手动关掉再打开
  if Date().timeIntervalSince(again)>=(isolated ? 2:15){again=Date();let c=Control.shared;if c.problem || c.ariaProblem || c.catchProblem{c.apply()};if Cast.shared.problem{Cast.shared.apply()};if Shelf.shared.problem{Shelf.shared.apply()}}
  for x in running{if let d=drive(x){stop(x.id,d)}}
  // 几个一起⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠下会写满时，先停后开始的
  var l=running.filter{why[$0.id]==nil && $0.sessionSource != true && !$0.state.contains("正在录制直播")}.sorted{($0.attempted ?? .distantPast)<($1.attempted ?? .distantPast)};var n=short(l)
  while n>0,let x=l.popLast(){stop(x.id,diskNote+bytes(n));n=short(l)}
  var changed=false
  for i in model.items.indices where model.items[i].file==nil && model.active[model.items[i].id]==nil && Self.mine(model.items[i].state){
   let s=reason(model.items[i]) ?? "等待中";if s != model.items[i].state{model.items[i].state=s;changed=true}
  }
  if changed{model.save()}
 }
}
extension Model{
 // 慢速模式⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠一次只下一个
 var most:Int{Holds.slow ? 1:limit}
 func loadList()->[Item]?{
  let r=ListStore.load(db,Item.self)
  switch r.from{
  case .none:return nil
  case .normal:ListStore.sound=true;return r.list
  case .partial(let n):present{self.tell("有 \(n) 条下载记录损坏，其余已保留")}
  case .backup(let d):present{self.tell("下载列表损坏或丢失，已用 \(Moment.text(d)) 的备份恢复")}
  case .lost:present{self.tell("下载列表损坏，没有可用的备份。原文件已另存。")}
  }
  return r.list
 }
 // 下载已经⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠不在列表里，三天没动过的任务文件夹和浏览器留下的标记就是残留，启动时清掉。列表是从备份恢复的或有损坏时不动，里面可能还有用
 func clearLeftovers(){
  guard ListStore.sound else{return};let ids=Set(items.map(\.id)),base=root,old=Date().addingTimeInterval(-3*86400)
  DispatchQueue.global(qos:.utility).async{
   for d in [base,base.appendingPathComponent("Inbox")]{
    for f in (try? fm.contentsOfDirectory(at:d,includingPropertiesForKeys:[.contentModificationDateKey])) ?? []{
     guard let id=UUID(uuidString:f.deletingPathExtension().lastPathComponent),!ids.contains(id),(d==base)==f.pathExtension.isEmpty else{continue}
     // 文件夹里⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠只要有新近改过的文件就留着
     let all=[f]+((try? fm.contentsOfDirectory(at:f,includingPropertiesForKeys:[.contentModificationDateKey])) ?? [])
     if all.allSatisfy({((try? $0.resourceValues(forKeys:[.contentModificationDateKey]))?.contentModificationDate ?? .distantFuture)<old}){try? fm.removeItem(at:f)}
    }
   }
  }
 }
 // 只补回现⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠在没有的记录，不动已有的
 func restoreList(){
  let all=ListStore.all(db);guard !all.isEmpty else{tell("还没有备份");return}
  let a=NSAlert(),pop=NSPopUpButton(frame:NSRect(x:0,y:0,width:300,height:26));pop.addItems(withTitles:all.map{b in Moment.text(b.date)+"    "+String((try? Data(contentsOf:b.file)).flatMap{ListStore.read($0,Item.self)?.list.count} ?? 0)})
  a.messageText=tr("恢复下载列表…");a.informativeText=tr("补回备份里有、现在没有的记录。现有的记录不变。");a.accessoryView=pop
  a.addButton(withTitle:tr("恢复"));a.addButton(withTitle:tr("取消"));a.addButton(withTitle:tr("删除全部备份"))
  switch a.runModal(){
  case .alertFirstButtonReturn:
   guard all.indices.contains(pop.indexOfSelectedItem),let l=(try? Data(contentsOf:all[pop.indexOfSelectedItem].file)).flatMap({ListStore.read($0,Item.self)?.list}) else{return}
   let have=Set(items.map(\.id));items+=l.filter{!have.contains($0.id) && $0.state != "等待中 · 确认"}.map{var x=$0;x.speed=0;x.scheduled=nil;if x.file==nil{x.state="已暂停"};return x};save()
  case .alertThirdButtonReturn:ListStore.clear(db)
  default:break
  }
 }
 // 单个下载定时
 func book(_ list:[Item]){
  let l=list.filter{$0.file==nil && active[$0.id]==nil};guard !l.isEmpty else{return}
  let a=NSAlert(),p=NSDatePicker(frame:NSRect(x:0,y:0,width:240,height:26));p.datePickerStyle = .textFieldAndStepper;p.datePickerElements=[.yearMonthDay,.hourMinute];p.minDate=Date();p.dateValue=l[0].scheduled.map{max($0,Date())} ?? Date().addingTimeInterval(3600);p.locale=Locale(identifier:language)
  a.messageText=tr("定时下载…");a.informativeText=tr("到时间自动开始。应用需保持打开，Mac 不能睡眠。");a.accessoryView=p;a.addButton(withTitle:tr("确定"));a.addButton(withTitle:tr("取消"))
  guard a.runModal() == .alertFirstButtonReturn else{return};book(l,p.dateValue)
 }
 func book(_ l:[Item],_ at:Date){
  for x in l{if let i=items.firstIndex(where:{$0.id==x.id}){items[i].scheduled=at;items[i].queued=true;items[i].queueRetries=nil;items[i].state="等待中"}};save()
 }
}
struct SlowMenu:View{
 @ObservedObject var h=Holds.shared
 var body:some View{
  Menu("慢速模式"){
   if h.slowUntil != nil{Button("恢复全速"){h.setSlow(nil)}}
   Button("30 分钟"){h.setSlow(30)};Button("1 小时"){h.setSlow(60)};Button("直到手动恢复"){h.setSlow(0)}
  }
 }
}
struct HoldHint:View{
 @ObservedObject var h=Holds.shared
 var body:some View{
  if h.slowUntil != nil{HStack(spacing:6){Image(systemName:"tortoise").accessibilityHidden(true);Text("慢速模式").lineLimit(1);Button("恢复全速"){h.setSlow(nil)}.buttonStyle(.link)}.foregroundStyle(.orange)}
  if h.rush != nil{HStack(spacing:6){Text(tr(rushNote)).lineLimit(1);Button("取消"){h.calm()}.buttonStyle(.link)}.foregroundStyle(.orange)}
 }
}
