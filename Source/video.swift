// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit

let ffmpegTool=Bundle.main.executableURL!.deletingLastPathComponent().appendingPathComponent("ffmpeg")
extension Model{
 func askRange(_ title:String,_ detail:String)->(Double,Double?)?{
  let a=NSAlert(),box=NSStackView(),from=NSTextField(),to=NSTextField()
  a.messageText=tr(title);a.informativeText=tr(detail)
  for (f,t) in [(from,"开始时间"),(to,"停止时间")]{f.placeholderString=tr(t);f.widthAnchor.constraint(equalToConstant:150).isActive=true;box.addArrangedSubview(f)}
  box.frame=NSRect(x:0,y:0,width:310,height:24);a.accessoryView=box;a.addButton(withTitle:tr("确定"));a.addButton(withTitle:tr("取消"));a.window.initialFirstResponder=from
  guard a.runModal() == .alertFirstButtonReturn else{return nil}
  guard let r=VideoOptions.range(from.stringValue,to.stringValue) else{tell("无法截取，请检查时间");return nil}
  return r
 }
 // 不能边下⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠边看的格式：把已下载的部分克隆一份再打开，不影响正在进行的下载
 func partial(_ x:Item)->URL?{
  let playable={(n:String) in ["视频","音乐"].contains(classify(n))}
  if x.torrent==true{
   let bt=x.dir.appendingPathComponent("bt")
   let all=(fm.enumerator(at:bt,includingPropertiesForKeys:nil)?.compactMap{$0 as? URL} ?? []).filter{playable($0.lastPathComponent)}
   return all.max{size($0)<size($1)}
  }
  let f=x.dir.appendingPathComponent("payload");return playable(x.name) && size(f)>0 ? f:nil
 }
 func peek(_ x:Item){
  guard let f=partial(x) else{return}
  let ext=(x.torrent==true ? f.lastPathComponent:x.name) as NSString,to=x.dir.appendingPathComponent("preview."+ext.pathExtension)
  try? fm.removeItem(at:to)
  if (try? fm.copyItem(at:f,to:to)) != nil{NSWorkspace.shared.open(to)}
 }
}
struct VideoFields:View{
 @ObservedObject var m:Model
 var body:some View{
  VStack(alignment:.leading,spacing:8){
   HabitBar(m:m)
   HStack{
    if m.incoming?.quality==nil{Picker("清晰度",selection:$m.video.cap){Text("最高").tag(Int?.none);ForEach([2160,1440,1080,720,480],id:\.self){Text(verbatim:"≤ \($0)p").tag(Int?.some($0))}}.fixedSize().disabled(m.video.sound != nil)}
    Picker("保存为",selection:$m.video.sound){Text(verbatim:"MP4").tag(String?.none);Text("只要声音（M4A）").tag(String?.some("m4a"));Text("只要声音（MP3）").tag(String?.some("mp3"));Text("只要声音（FLAC）").tag(String?.some("flac"));Text("只要声音（Opus）").tag(String?.some("opus"))}.fixedSize()
   }
   Picker("视频编码",selection:$m.video.codec){Text("自动").tag(String?.none);Text("H.264（兼容性最好）").tag(String?.some("h264"));Text("HEVC（H.265）").tag(String?.some("hevc"));Text("AV1（文件最小）").tag(String?.some("av1"))}.fixedSize().disabled(m.video.sound != nil).help("没有这种编码时，会选用网站提供的其他编码")
   HStack{Text("只下载片段");TextField("开始时间",text:$m.video.from).frame(width:90);Text(verbatim:"–");TextField("停止时间",text:$m.video.to).frame(width:90);Spacer()}
   HStack{Text("音轨语言");TextField("en, zh",text:$m.video.lang).frame(width:90).accessibilityLabel(tr("音轨语言"));Text("字幕语言");TextField("en, zh",text:Binding(get:{m.video.subs ?? ""},set:{m.video.subs=$0.isEmpty ? nil:$0})).frame(width:90).accessibilityLabel(tr("字幕语言")).disabled(m.video.sound != nil);Spacer()}
   Text("可以填几种语言，用逗号隔开，会都放进同一个视频；填 all 表示全部。留空时只要原来的声音，不要字幕。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   Toggle("写入封面和章节",isOn:$m.video.cover)
   if m.incoming==nil{Toggle("没开播就等着，开播后自动录制",isOn:Binding(get:{m.video.wait==true},set:{m.video.wait=$0 ? true:nil}))}
   LiveFields(m:m)
  }
 }
}
final class LiveHead:NSObject,URLSessionDataDelegate{
 private(set) var on=false;private var end:(()->Void)?
 init(_ f:@escaping()->Void){end=f}
 func urlSession(_ s:URLSession,dataTask:URLSessionDataTask,didReceive r:URLResponse,completionHandler:@escaping(URLSession.ResponseDisposition)->Void){
  on=(r as? HTTPURLResponse)?.statusCode==200 && r.expectedContentLength<0;completionHandler(.cancel)
 }
 func urlSession(_ s:URLSession,task:URLSessionTask,didCompleteWithError e:Error?){end?();end=nil}
}
// 直播：录⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠成 TS，停止后转成 MP4。暂停后继续会接着录，中间没录到的部分不会补
extension Worker{
 // 应用意外⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠退出时，让还在录制或下载的进程也跟着结束，否则会一直写下去
 static func leash(_ p:Process){
  let w=Process();w.executableURL=URL(fileURLWithPath:"/bin/sh");w.arguments=["-c","while kill -0 \"$0\" 2>/dev/null;do kill -0 \"$1\" 2>/dev/null||exit 0;sleep 3;done;kill -INT \"$1\"",String(getpid()),String(p.processIdentifier)]
  w.standardInput=FileHandle.nullDevice;w.standardOutput=FileHandle.nullDevice;w.standardError=FileHandle.nullDevice;try? w.run()
 }
 // 从引擎的⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠出错信息里看出真正的原因。看不出来返回 nil
 static func why(_ log:String)->String?{
  let lines=log.split(whereSeparator:\.isNewline).filter{$0.contains("ERROR")}.joined(separator:"\n")
  func has(_ p:String)->Bool{lines.range(of:p,options:[.regularExpression,.caseInsensitive]) != nil}
  if has("not currently (live|streaming)|(channel|video|stream|room) is (offline|not live)"){return offAir}
  if log.contains("FLUXPREVIEW"){return partial}
  if has("DRM"){return locked}
  if has("geo.?restrict|(not|n.t) available (in|from) your"){return abroad}
  if has("not a bot|cookies|log(ged)? ?in|sign in|registered users|authentication|members only|impersonat|TLS fingerprint|IP address is blocked|challenge"){return asks}
  if has("video (is )?(private|unavailable)|private video|(been|was) (removed|deleted)|no longer available"){return gone}
  if has("find any video"){return nothing}
  if has("requested format is not available"){return dropped}
  if has("timed out|connection (reset|refused|aborted)|Errno 8|temporary failure|EOF occurred|remote end closed|unreachable|CERTIFICATE_VERIFY"){return "网络错误"}
  return nil
 }
 static let offAir="主播还没开播。可以用“预约直播…”，开播后自动录制",locked="这个视频有版权加密，不能下载",abroad="这个视频在你所在的地区看不了",asks="网站要求登录或验证。请在浏览器里播放，再用扩展下载",gone="这个视频已删除或不公开",nothing="没有在这个网页里找到视频",dropped="网站不再提供这个画质，请重新选择",partial="网站只给了试听片段，完整的要在网站上付费"
 // 再试也没⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠有用的，不用反复重试
 static let hopeless:Set<String>=[offAir,locked,abroad,asks,gone,nothing,dropped,partial,"图集功能不支持这个网站","这个图集要登录才能看，所以不能下载","文件不存在"]
 // 直接给了⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠播放地址的直播，不用再去问网站
 static func direct(_ u:URL)->Bool{["m3u8","mpd","flv","xs"].contains(u.pathExtension.lowercased())}
 // FLV ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠没有清单：有回应而且不说总长度的就是直播
 private static func airing(_ u:URL,_ referer:String?)->Bool{
  let done=DispatchSemaphore(value:0);var q=URLRequest(url:u,timeoutInterval:10);if let referer{q.setValue(referer,forHTTPHeaderField:"Referer")}
  let p=LiveHead{done.signal()},s=URLSession(configuration:.ephemeral,delegate:p,delegateQueue:nil);s.dataTask(with:q).resume();done.wait();s.invalidateAndCancel();return p.on
 }
 static func live(_ url:URL,_ referer:String?,_ quality:Int?)->URL?{
  if ["flv","xs"].contains(url.pathExtension.lowercased()){return airing(url,referer) ? url:nil}
  if url.pathExtension.lowercased()=="mpd",let p=StreamSize.fetch(url,referer),p.text.range(of:"<MPD[^>]+type=[\"']dynamic",options:.regularExpression) != nil,!p.text.contains("ContentProtection"){return url}
  guard url.pathExtension.lowercased()=="m3u8",var page=StreamSize.fetch(url,referer),page.text.hasPrefix("#EXTM3U") else{return nil}
  var record=url
  if page.text.contains("#EXT-X-STREAM-INF"){
   let lines=page.text.split(whereSeparator:\.isNewline).map(String.init)
   let all=lines.indices.filter{lines[$0].hasPrefix("#EXT-X-STREAM-INF")}.compactMap{i in lines[(i+1)...].first{!$0.hasPrefix("#")}.flatMap{URL(string:$0,relativeTo:page.url)?.absoluteURL}.map{(lines[i],$0)}}
   // 指定的画⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠质自带声音时只录这一档，否则由 FFmpeg 选最高的一档
   let match=all.first{l,_ in quality != nil && StreamSize.attribute(l,"RESOLUTION")?.hasSuffix("x\(quality!)")==true && StreamSize.attribute(l,"AUDIO")==nil}
   if let match{record=match.1}
   guard let u=(match ?? all.first)?.1,let next=StreamSize.fetch(u,referer) else{return nil}
   page=next
  }
  return page.text.contains("#EXTINF") && !page.text.contains("#EXT-X-ENDLIST") && !page.text.contains("#EXT-X-PLAYLIST-TYPE:VOD") && !page.text.contains("SAMPLE-AES") && !page.text.contains("KEYFORMAT=\"com.") ? record:nil
 }
 static let lull=isolated ? ProcessInfo.processInfo.environment["FLUX_TEST_LULL"].flatMap(Double.init) ?? 300:300
 // 直播地址⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠已经打不开，而手里有录好的部分：等一会儿再确认，然后保存
 func rescue(_ item:Item,_ report:@escaping(Int64,Int64,Int)->Void)throws->URL?{
  guard item.tracks==nil,let last=recorded(item.dir).last,["flv","xs"].contains(item.url.pathExtension.lowercased()) || StreamSize.fetch(item.url,item.referer)==nil else{return nil}
  let at=(try? fm.attributesOfItem(atPath:last.path)[.modificationDate] as? Date) ?? .distantPast
  guard Date().timeIntervalSince(at)>Self.lull else{throw Failure("传输中断，已保留分段，请重试")}
  return try record(item,nil,report)
 }
 func finishRecording(){
  lock.lock();wrapping=true;let p=processes.last;lock.unlock()
  if let p,p.isRunning{p.interrupt()}
 }
 func recorded(_ d:URL)->[URL]{((try? fm.contentsOfDirectory(at:d,includingPropertiesForKeys:nil)) ?? []).filter{$0.lastPathComponent.hasPrefix("live-") && size($0)>0}.sorted{Self.number($0)<Self.number($1)}}
 // 录得很久⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠时段号会超过四位，所以按数字排，不能按文字排
 private static func number(_ f:URL)->Int{Int(f.deletingPathExtension().lastPathComponent.dropFirst(5)) ?? -1}
 // 有录好的⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠部分，而且已经有一阵没再录到东西
 static func settled(_ d:URL)->Bool{
  let l=((try? fm.contentsOfDirectory(at:d,includingPropertiesForKeys:[.contentModificationDateKey])) ?? []).filter{$0.lastPathComponent.hasPrefix("live-") && size($0)>0}
  guard let at=l.compactMap({try? $0.resourceValues(forKeys:[.contentModificationDateKey]).contentModificationDate}).max() else{return false}
  return Date().timeIntervalSince(at)>lull
 }
 // shor⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠t：连着几次很快就断。网站一直说在播却没有新内容时，不再接着录
 func record(_ item:Item,_ from:URL?,_ report:@escaping(Int64,Int64,Int)->Void,short:Int=0)throws->URL{
  let since=Date()
  let d=item.dir
  func parts()->[URL]{recorded(d)}
  guard let url=from else{return try assemble(item,parts()[0].pathExtension != "ts",report)}
  let old=parts(),dash=url.pathExtension.lowercased()=="mpd",feed=Pipe(),plan=item.options
  let next=(old.last.map(Self.number) ?? -1)+1,out=d.appendingPathComponent(String(format:"live-%04d.ts",next)),base=old.map(size).reduce(0,+)
  // 录够时间⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠就停：以前录到的也算在内
  let left=plan?.stop.map{Double($0)-old.reduce(0){$0+(FileTools.length($1,ffmpegTool) ?? 0)}};if let left,left<1{return try assemble(item,old[0].pathExtension != "ts",report)}
  // 只留最近⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠一段：切成小段录，旧的边录边删
  let roll=dash ? nil:plan?.last,slice=roll.map{max(2,min(60,$0/5))}
  var args=["-nostdin","-v","error","-y","-protocol_whitelist","http,https,tls,tcp,crypto","-rw_timeout","30000000"]
  if let r=item.referer{args+=["-referer",r]}
  // 从头录：⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠从播放列表里最早的一段开始。接着录时不能再从头来
  if plan?.start==true,!dash,old.isEmpty{args+=["-live_start_index","0"]}
  args+=["-i",url.absoluteString]
  if let left{args+=["-t",String(left)]}
  let p=Process();p.executableURL=ffmpegTool;p.arguments=args+["-c","copy"]+(slice.map{["-f","segment","-segment_time",String($0),"-segment_format","mpegts","-segment_start_number",String(next),d.appendingPathComponent("live-%04d.ts").path]} ?? ["-f","mpegts",out.path]);p.currentDirectoryURL=d
  if dash{p.executableURL=python;p.arguments=["-I","-B",helper("dashlive")];p.environment=Gate.env}
  p.standardInput=dash ? feed:FileHandle.nullDevice;p.standardOutput=FileHandle.nullDevice;p.standardError=FileHandle.nullDevice
  lock.lock()
  if stopped{lock.unlock();throw CancellationError()}
  do{try p.run()}catch{lock.unlock();throw error}
  processes.append(p);lock.unlock();Self.leash(p)
  if dash{
   var job:[String:Any]=["url":url.absoluteString,"dir":d.path,"ffmpeg":ffmpegTool.path];job["referer"]=item.referer;job["height"]=item.quality ?? item.options?.cap;if plan?.start==true,old.isEmpty{job["start"]=true}
   try? feed.fileHandleForWriting.write(contentsOf:JSONSerialization.data(withJSONObject:job)+Data("\n".utf8));try? feed.fileHandleForWriting.close()
  }
  // 断流：文⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠件几分钟都不再变大，就把已经录到的保存下来
  var seen:Int64 = -1,still=Date(),quiet=false,begun:Date?,enough=false
  while p.isRunning{
   let n=dash ? (parts()+["rec.video","rec.audio"].map(d.appendingPathComponent)).map(size).reduce(0,+):slice != nil ? parts().map(size).reduce(0,+):base+size(out);report(n,0,2)
   if let roll,let slice{for f in parts().dropLast(roll/slice+2){try? fm.removeItem(at:f)}}
   // DASH⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ 没有时长参数，从录到内容时算起
   if begun==nil,n>base{begun=Date()};if let left,let b=begun,!enough,Date().timeIntervalSince(b)>left+(dash ? 0:90){enough=true;p.interrupt()}
   if n != seen{seen=n;still=Date()}else if !quiet,Date().timeIntervalSince(still)>Self.lull{quiet=true;p.interrupt()}
   Thread.sleep(forTimeInterval:0.4)
  }
  try check()
  // 录够了，⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠不是断线：直接收尾，不用再去问网站
  if let left,!dash,p.terminationStatus==0,(roll==nil ? FileTools.length(out,ffmpegTool) ?? 0:parts().reduce(0){$0+(FileTools.length($1,ffmpegTool) ?? 0)})>left-1.5{enough=true}
  lock.lock();let ended=wrapping || quiet || enough || p.terminationStatus==0;lock.unlock()
  guard ended,!quiet || !recorded(d).isEmpty else{throw Failure("传输中断，已保留分段，请重试")}
  // 自己断开⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠而主播还在播：换新地址接着录，最后合成一个文件
  lock.lock();let mine=wrapping || enough;lock.unlock()
  let got=dash ? parts().count>old.count:size(out)>0 || roll != nil
  if !mine,got,short<5,!Self.direct(item.url){
   Thread.sleep(forTimeInterval:isolated ? 0.3:3);try check()
   if FileTools.liveState(item.url,item.referer,engineTools) == .on{
    try check();lock.lock();let done=wrapping;lock.unlock()
    if !done,let u=FileTools.liveSource(item.url,item.options?.cap,engineTools,{(try? self.check()) != nil}){return try record(item,u,report,short:Date().timeIntervalSince(since)<20 ? short+1:0)}
   }
   try check()
  }
  return try assemble(item,dash,report)
 }
 private func assemble(_ item:Item,_ dash:Bool,_ report:@escaping(Int64,Int64,Int)->Void)throws->URL{
  let d=item.dir,takes=recorded(d);guard !takes.isEmpty else{throw Failure("视频合并失败，请检查链接、访问权限或媒体格式")}
  let list=d.appendingPathComponent("live.txt"),made=d.appendingPathComponent("media.mp4")
  try takes.map{"file '"+$0.lastPathComponent+"'\n"}.joined().write(to:list,atomically:true,encoding:.utf8)
  report(takes.map(size).reduce(0,+),0,0)
  let r=FileTools.run(ffmpegTool,["-nostdin","-v","error","-y","-fflags","+genpts","-f","concat","-safe","0","-i",list.path,"-map","0","-c","copy"]+(dash ? []:["-bsf:a","aac_adtstoasc"])+["-movflags","+faststart",made.path])
  guard r.code==0,size(made)>0 else{throw Failure("视频合并失败，请检查链接、访问权限或媒体格式")}
  if let n=item.options?.last{_=FileTools.tail(made,n,ffmpegTool)}
  let all=size(made);report(all,all,1)
  // 分成几个⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠文件时放进一个文件夹
  let name=(item.name as NSString).deletingPathExtension
  if let n=item.options?.split,let dir=FileTools.shelves(made,name,n,ffmpegTool){
   FileTools.mark(dir,Array(("0083;"+String(Int(Date().timeIntervalSince1970),radix:16)+";Download Manager;").utf8));var y=item;y.name=name
   return URL(fileURLWithPath:try finish(y,dir,d).path,isDirectory:true)
  }
  return try finish(item,made,d)
 }
}
