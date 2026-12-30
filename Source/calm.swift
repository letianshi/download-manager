// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit

// 别的应用⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠在用网时自动放慢，空下来再恢复。正在进行的下载不用断开：
// 多连接下⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠载和视频引擎读任务目录里的 pace 文件；BT 和 curl 没有这个办法，改为间歇暂停
final class Yield:ObservableObject{
 static let shared=Yield()
 @Published private(set) var on=false
 private var sense=Sharing(),at=Date.distantPast,net=[String:UInt32](),kept=[UUID:Int64](),busy=0.0,timer:DispatchSourceTimer?
 private static let fake=isolated ? ProcessInfo.processInfo.environment["FLUX_TEST_OTHERS"]:nil
 private func stop(){
  on=false;sense.reset();timer?.cancel();timer=nil
  for (id,w) in model.active{w.nap(false);if let x=model.items.first(where:{$0.id==id}){try? fm.removeItem(at:x.dir.appendingPathComponent("pace"))}}
 }
 func tick(){
  guard model.prefs.yield==true,!model.active.isEmpty else{if on{stop()};net=[:];kept=[:];sense.reset();busy=0;return}
  let gap=Date().timeIntervalSince(at),step=Self.fake==nil ? 2.0:0.5;guard gap>=step else{return};at=Date()
  let now=Sharing.received(),grown=Sharing.grown(net,now),first=net.isEmpty;net=now
  let run=model.items.filter{model.active[$0.id] != nil},ids=Set(run.map(\.id))
  let own=run.reduce(0.0){$0+Double(max(0,$1.done-(kept[$1.id] ?? $1.done)))},same=ids==Set(kept.keys)
  kept=Dictionary(uniqueKeysWithValues:run.map{($0.id,$0.done)})
  let mine=own/gap,others=Self.fake.map{Double((try? String(contentsOfFile:$0,encoding:.utf8))?.trimmingCharacters(in:.whitespacesAndNewlines) ?? "") ?? 0}
  // 刚开始、⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠刚结束或刚醒来时算不准，等下一次
  if first || !same || gap>10{sense.skip();if on{share(run)};return}
  if !on{busy=busy==0 ? mine:busy*0.6+mine*0.4}
  let want=sense.step(total:others.map{$0+mine} ?? grown/gap,own:mine)
  if want{if !on{on=true;nap()};share(run)}else if on{stop();busy=0}
 }
 private func share(_ run:[Item]){
  let each=max(64<<10,Sharing.pace(busy)/max(1,run.count))
  for x in run where x.sessionSource != true && !x.state.contains("正在录制直播"){try? String(each).write(to:x.dir.appendingPathComponent("pace"),atomically:true,encoding:.utf8)}
 }
 private func nap(){
  let t=DispatchSource.makeTimerSource(queue:.main);var n=0
  t.schedule(deadline:.now(),repeating:0.3)
  t.setEventHandler{n+=1;for (id,w) in model.active where model.items.contains(where:{$0.id==id && !$0.state.contains("正在录制直播")}){w.nap(n%7 != 0)}}
  t.resume();timer=t
 }
}
extension Worker{
 // 停一会儿⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠再放开。已经要求结束的不再碰，否则收不到结束的信号
 func nap(_ on:Bool){
  lock.lock();defer{lock.unlock()};if stopped && on{return}
  for p in processes where p.isRunning && ["curl","aria2c"].contains(p.executableURL?.lastPathComponent ?? ""){kill(p.processIdentifier,on ? SIGSTOP:SIGCONT)}
 }
}
struct YieldHint:View{
 @ObservedObject var y=Yield.shared
 var body:some View{if y.on{HStack(spacing:6){Image(systemName:"arrow.triangle.branch").accessibilityHidden(true);Text("其他应用正在用网，已放慢下载").lineLimit(1)}.foregroundStyle(.orange)}}
}
// 全屏看视⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠频、玩游戏或演示时，不弹完成窗口、不响提示音、不发通知，退出全屏后再说
final class Quiet{
 static let shared=Quiet()
 private(set) var on=false
 private var done=[UUID](),failed=0
 private static let fake=isolated ? ProcessInfo.processInfo.environment["FLUX_TEST_FULLSCREEN"]:nil
 private static var full:Bool{
  if let f=fake{return fm.fileExists(atPath:f)}
  // Download Manager 自己全屏时照常提示
  guard !NSApp.isActive else{return false};let o=NSApp.currentSystemPresentationOptions;return o.contains(.fullScreen) || o.contains(.hideMenuBar)
 }
 // 返回 t⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠rue 表示先记着
 func keep(_ x:Item,_ ok:Bool)->Bool{guard on else{return false};if ok{done.append(x.id)}else{failed+=1};return true}
 func tick(){
  let now=model.prefs.quiet != false && Self.full;guard now != on else{return};on=now
  guard !on,done.count+failed>0 else{return}
  let l=done,n=done.count+failed;done=[];failed=0
  if n==1,let id=l.first,let x=model.items.first(where:{$0.id==id}){if model.prefs.completed,model.windows[id]==nil{model.progress(id)};Notices.shared.post(x,tr("下载完成"))}
  else{Notices.shared.say(tr("全屏期间有 \(n) 个下载结束"))}
 }
}
// 下载好的⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠文件被移走或删除时标出来。没插的硬盘、没有权限查看的不算
final class Lost{
 static let shared=Lost()
 static let note="文件已不在原来的位置"
 private(set) static var gone=Set<UUID>()
 private var at=Date.distantPast,busy=false
 static func away(_ f:URL)->Bool{
  var s=stat();if lstat(f.path,&s)==0{return false}
  return (errno==ENOENT || errno==ENOTDIR) && Disk.missing(f)==nil
 }
 func look(){at = .distantPast;tick()}
 func tick(){
  guard !busy,Date().timeIntervalSince(at)>=(isolated ? 1:15) else{return};at=Date();busy=true
  let l=model.items.compactMap{x in x.file.map{(x.id,$0)}}
  DispatchQueue.global(qos:.utility).async{
   let now=Set(l.filter{Self.away($0.1)}.map(\.0))
   DispatchQueue.main.async{self.busy=false;if now != Self.gone{Self.gone=now;model.objectWillChange.send()}}
  }
 }
}
extension Model{
 // 能不能从⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠原来的网址再下一次
 func again(_ x:Item)->Bool{
  x.file != nil && x.sessionSource != true && x.tracks==nil && x.note != tr("离线网站") && x.url.fragment?.hasPrefix("flux-") != true && ["http","https","ftp","sftp","magnet"].contains(x.url.scheme?.lowercased() ?? "")
 }
 // 重新下载⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠一份。原来的文件还在时两份都留着
 func refetch(_ l:[Item]){
  var made=[UUID]()
  for x in l where again(x){
   var y=x;y.id=UUID();y.file=nil;y.done=0;y.total=0;y.speed=0;y.state="等待中";y.queued=true;y.browser=nil
   y.finished=nil;y.attempted=nil;y.scheduled=nil;y.queueRetries=nil;y.expected=nil;y.mark=nil;y.sum=nil;y.cast=nil;y.tempRoot=nil
   if x.options?.sound != nil{y.name=(x.name as NSString).deletingPathExtension+".mp4"}
   if Lost.gone.contains(x.id){items.removeAll{$0.id==x.id}}else if let i=items.firstIndex(where:{$0.id==x.id}){items[i].watch=nil;if items[i].state=="已完成 · "+Fresh.note{items[i].state="已完成"}}
   made.append(y.id);enqueue(y)
  }
  if !made.isEmpty{selected=Set(made)}
 }
 func relocate(_ x:Item){
  let p=NSOpenPanel();p.canChooseDirectories=x.file?.hasDirectoryPath==true;p.canChooseFiles=true;p.directoryURL=x.file?.deletingLastPathComponent()
  guard p.runModal() == .OK,let f=p.url,let i=items.firstIndex(where:{$0.id==x.id}) else{return}
  items[i].file=f;items[i].folder=f.deletingLastPathComponent();items[i].name=f.lastPathComponent;save();Lost.shared.look()
 }
 @ViewBuilder func lostMenu(_ x:Item)->some View{
  if x.file != nil{
   if Lost.gone.contains(x.id){Button("文件移到了别处…"){self.relocate(x)}}
   if again(x){Button("重新下载"){self.refetch(self.selected.contains(x.id) ? self.chosen:[x])}}
  }
 }
}
// 分组：把⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠一批下载放在一起，整组停止或继续。没有任务的分组自然消失
extension Model{
 var sets:[String]{Array(Set(items.compactMap(\.set))).sorted{$0.localizedStandardCompare($1) == .orderedAscending}}
 func title(_ s:String)->String{let l=items.filter{$0.set==s};return s+" (\(l.filter{$0.file != nil}.count)/\(l.count))"}
 func setGroup(_ l:[Item],_ s:String?){let ids=Set(l.map(\.id));for i in items.indices where ids.contains(items[i].id){items[i].set=s};save();if !setOnly.isEmpty,setOnly != "\0",!sets.contains(setOnly){setOnly="\0"}}
 @ViewBuilder func setMenu(_ x:Item)->some View{
  let l=selected.contains(x.id) ? chosen:[x]
  Menu("分组"){
   ForEach(sets,id:\.self){s in Toggle(isOn:Binding(get:{l.allSatisfy{$0.set==s}},set:{self.setGroup(l,$0 ? s:nil)})){Text(verbatim:s)}}
   Button("新建分组…"){if let s=self.ask("新建分组…",""),!Tags.clean(s).isEmpty{self.setGroup(l,Tags.clean(s))}}
   if l.contains(where:{$0.set != nil}){Button("移出分组"){self.setGroup(l,nil)}}
  }
 }
 @ViewBuilder func groupMenu(_ s:String)->some View{
  let l=items.filter{$0.set==s}
  Button("全部继续"){self.wake(l.filter{$0.state != "等待中 · 确认"})}
  Button("全部停止"){self.pause(l)}
  Button("重命名…"){if let n=self.ask("重命名…","",s),!Tags.clean(n).isEmpty{let on=self.setOnly==s;self.setGroup(self.items.filter{$0.set==s},Tags.clean(n));if on{self.setOnly=Tags.clean(n)}}}
  Button("移出分组"){self.setGroup(l,nil)}
 }
}
