// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import AppKit
import SwiftUI

// 预约直播⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠：没开播时隔一会儿看一次，开播后自动录制。等待期间不占同时下载的名额
let liveNote="等待开播"
enum LiveState:Equatable{
 case on,off,over,shut,lost,none,later(Date)
 // 引擎打印⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的一行：状态和开播时间
 init?(_ s:String){
  let p=s.split(separator:" ").map(String.init);guard let k=p.first else{return nil}
  switch k{
  // 说在播却⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠没有画面，例如 B 站主播不在时的轮播，继续等
  case "is_live":self=p.count>2 && p[2]=="NA" ? .off:.on
  case "is_upcoming":self=p.count>1 ? Double(p[1]).map{.later(Date(timeIntervalSince1970:$0))} ?? .off:.off
  case "was_live","post_live","not_live":self = .over
  // 网站没说⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠是不是直播，却有可下载的视频：按普通视频处理
  case "NA" where p.count>2 && p[2] != "NA":self = .over
  default:return nil
  }
 }
 // 引擎的全⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠部输出。出错不等于没开播：只有网站明说没开播才算，其余记成没查到，过几秒再看
 static func read(_ t:String)->LiveState{
  for l in t.split(separator:"\n").reversed(){if let s=LiveState(String(l)){return s}}
  func has(_ p:String)->Bool{t.range(of:p,options:[.regularExpression,.caseInsensitive]) != nil}
  if has("not (currently |yet )?(live|streaming|broadcasting|started|on air)|off ?line|will begin|n.t (yet )?started|no longer live|has ended"){return .off}
  if has("not a bot|cookies|log ?in|sign in"){return .shut}
  if has("unsupported url"){return .none}
  return t.contains("ERROR") || t.isEmpty ? .lost:.off
 }
}
extension FileTools{
 static func room(_ u:URL)->Bool{u.host?.lowercased()=="live.bilibili.com" && u.path.range(of:"^/(blanc/)?[0-9]+/?$",options:.regularExpression) != nil}
 private static func manifest(_ u:URL)->Bool{Worker.direct(u)}
 static func liveState(_ u:URL,_ referer:String?,_ e:Engine)->LiveState{
  if manifest(u){
   if Worker.live(u,referer,nil) != nil{return .on}
   if !["m3u8","mpd"].contains(u.pathExtension.lowercased()){return .off}
   return StreamSize.fetch(u,referer).map{$0.text.contains("#EXT-X-ENDLIST") || $0.text.contains("type=\"static\"")}==true ? .over:.off
  }
  let t=String(decoding:engine(e,["--no-playlist","--skip-download","--ignore-no-formats-error","--print","%(live_status)s %(release_timestamp)s %(formats.0.format_id)s","--",u.absoluteString],fm.temporaryDirectory,all:true).out,as:UTF8.self)
  return .read(t)
 }
 // 正在播出⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠时可以直接录的地址
 // B 站默⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠认给的是省流版，选同一清晰度里码率高的普通版。偶尔取不到就再试两次
 // note⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠s：顺便把直播标题写进这个目录
 static func liveSource(_ u:URL,_ height:Int?,_ e:Engine,_ go:()->Bool={true},notes:URL?=nil)->URL?{
  let h=height.map{"[height<=\($0)]"} ?? "",plain=u.host?.lowercased()=="live.bilibili.com" ? "b[protocol^=m3u8][vcodec^=avc]/":""
  for k in 0..<3{
   if k>0{Thread.sleep(forTimeInterval:isolated ? 0.5:2)};guard go() else{return nil}
   let r=engine(e,["--no-playlist","--skip-download","-f","\(plain)b\(h)[protocol^=m3u8]/b[protocol^=m3u8]/b\(h)/b","--print","%(live_status)s %(url)s"]+(notes.map{["--print-to-file","%(title)s",$0.appendingPathComponent("title.txt").path]} ?? [])+["--",u.absoluteString],fm.temporaryDirectory)
   guard let l=String(decoding:r.out,as:UTF8.self).split(separator:"\n").last else{continue}
   guard l.hasPrefix("is_live ") else{return nil}
   return URL(string:String(l.dropFirst(8))).flatMap{["http","https"].contains($0.scheme ?? "") ? $0:nil}
  }
  return nil
 }

}
final class Lives{
 static let shared=Lives()
 private var next=[UUID:Date](),misses=[UUID:Int](),looking=Set<UUID>(),ready=Set<UUID>(),look=Date.distantPast
 // 同时看几⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠个：一个网站慢，不耽误别的
 private let queue={let q=OperationQueue();q.maxConcurrentOperationCount=4;return q}()
 // 能不能现⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠在就开始；不能就记成等待开播
 func hold(_ x:Item)->Bool{
  // 直播间网⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠址不用用户勾选，也按直播来录
  var wait=x.options?.wait
  if wait==nil,x.stream==true,FileTools.room(x.url),let i=model.items.firstIndex(where:{$0.id==x.id}){var o=x.options ?? VideoOptions();o.wait=true;model.items[i].options=o;wait=true}
  // 看过一次⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠只管这一次开始，以后再开始要重新看
  guard wait==true,x.stream==true,ready.remove(x.id)==nil else{return false}
  next[x.id] = .distantPast;misses[x.id]=nil;return true
 }
 func tick(){
  let now=Date();guard now.timeIntervalSince(look)>=2 else{return};look=now
  guard Link.shared.online,Gate.shared.reason==nil else{return}
  for x in model.items where x.file==nil && x.state.hasPrefix(liveNote) && !looking.contains(x.id) && (next[x.id] ?? .distantPast)<=now{
   let id=x.id;looking.insert(id)
   queue.addOperation{
    let s=FileTools.liveState(x.url,x.referer,engineTools)
    DispatchQueue.main.async{self.looking.remove(id);self.seen(id,s)}
   }
  }
 }
 private func seen(_ id:UUID,_ s:LiveState){
  guard let i=model.items.firstIndex(where:{$0.id==id}),model.items[i].state.hasPrefix(liveNote) else{return}
  let old=model.items[i].state;if s != .lost{misses[id]=nil}
  // 录过一部⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠分后主播下播了：过一会儿还没回来，就把录好的存下来
  var s=s;if s == .off,Worker.settled(model.items[i].dir){s = .over}
  switch s{
  // 已经播完⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的，按普通视频下载回放
  case .on,.over:ready.insert(id);model.items[i].state="等待中";model.items[i].queued=true;model.save();model.pump();return
  case .shut:model.items[i].state=liveNote+" · "+"网站要求登录或验证，暂时看不到";next[id]=Date().addingTimeInterval(600)
  case .lost:
   let n=misses[id] ?? 0;misses[id]=n+1;model.items[i].state=liveNote+" · "+"没查到直播状态，正在重试";next[id]=Date().addingTimeInterval(isolated ? 1:[5,10,20,40][min(n,3)])
  case .none:model.items[i].state=liveNote+" · "+"没有在这个网页里找到视频";next[id]=Date().addingTimeInterval(300)
  case .off:model.items[i].state=liveNote;next[id]=Date().addingTimeInterval(isolated ? 1:60)
  case .later(let d):
   let f=DateFormatter();f.locale=Locale(identifier:"en_US_POSIX");f.dateFormat="yyyy-MM-dd HH:mm";model.items[i].state=liveNote+" · "+f.string(from:d)
   // 离开播还⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠早就少看几次
   next[id]=Date().addingTimeInterval(min(1800,max(45,d.timeIntervalSinceNow-30)))
  }
  if model.items[i].state != old{model.save()}
 }
}
extension Model{
 func bookLive(){
  let c=NSPasteboard.general.string(forType:.string) ?? ""
  guard let s=ask("预约直播…","粘贴直播间或直播预告的网址。还没开播就一直等着，开播后自动录制。Mac 要保持唤醒，也不要退出 Download Manager。",c.hasPrefix("http") && c.count<2000 && !c.contains("\n") ? c:""),let u=URL(string:s.trimmingCharacters(in:.whitespacesAndNewlines)),["http","https"].contains(u.scheme),u.host != nil,u.user==nil else{return}
  clearAuth();editing=nil;media=true;link=u.absoluteString;info();if page=="下载文件信息"{video.wait=true;filename=tr("直播")+" "+NameRule.site(u)+".mp4"}
 }
 // 一行一段⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠，选中时合成一个文件
 func cut(_ x:Item){
  let a=NSAlert(),t=NSTextView(frame:NSRect(x:0,y:0,width:300,height:90)),s=NSScrollView(frame:NSRect(x:0,y:28,width:300,height:92)),join=NSButton(checkboxWithTitle:tr("合成一个文件"),target:nil,action:nil)
  let box=NSView(frame:NSRect(x:0,y:0,width:300,height:120));s.borderType = .bezelBorder;s.hasVerticalScroller=true;s.documentView=t;t.font = .monospacedDigitSystemFont(ofSize:13,weight:.regular);t.isRichText=false;t.setAccessibilityLabel(tr("截取片段…"))
  join.frame=NSRect(x:0,y:0,width:300,height:20);join.state = .on;box.addSubview(s);box.addSubview(join)
  a.messageText=tr("截取片段…");a.informativeText=tr("一行一段，例如 1:30-2:45。左边留空表示从头，右边留空表示到尾。原视频会保留，起点会对齐到前面最近的关键画面。")
  a.accessoryView=box;a.addButton(withTitle:tr("确定"));a.addButton(withTitle:tr("取消"));a.window.initialFirstResponder=t
  guard a.runModal() == .alertFirstButtonReturn else{return}
  guard let list=Pieces.read(t.string) else{tell("无法截取，请检查时间");return}
  let one=join.state == .on;process(x){try FileTools.pieces($0,list,one,ffmpegTool)}
 }
 func fit(_ x:Item,_ mb:Double){process(x){[try FileTools.fit($0,mb,ffmpegTool)]}}
 func fitAsk(_ x:Item){
  guard let s=ask("压到指定大小","填最大多少 MB。画质会随大小降低，原视频会保留。","25") else{return}
  guard let n=Double(s.trimmingCharacters(in:.whitespaces).replacingOccurrences(of:",",with:".")),n>=1,n<=100_000 else{tell("请填 1 以上的数字");return}
  fit(x,n)
 }
 static func bilibili(_ u:URL)->Bool{let h=u.host?.lowercased() ?? "";return h=="b23.tv" || h=="bilibili.com" || h.hasSuffix(".bilibili.com")}
}
