// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit
import UniformTypeIdentifiers

// 视频转换⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠：都生成新文件，原文件保留
extension FileTools{
 private static func make(_ f:URL,_ ext:String,_ work:(URL)->Bool,_ why:@autoclosure()->String)throws->URL{
  let to=free(f.deletingPathExtension().appendingPathExtension(ext)),tmp=to.deletingLastPathComponent().appendingPathComponent("."+UUID().uuidString+"."+ext);defer{try? FileManager.default.removeItem(at:tmp)}
  guard work(tmp),length(tmp)>100 else{throw Problem(why())}
  try FileManager.default.moveItem(at:tmp,to:to);return to
 }
 private static func length(_ f:URL)->Int64{((try? FileManager.default.attributesOfItem(atPath:f.path))?[.size] as? NSNumber)?.int64Value ?? 0}
 // 用芯片里⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的编码器压成 HEVC。没有变小就不留
 static func shrink(_ f:URL,_ height:Int?,_ ffmpeg:URL)throws->URL{
  var small=true
  return try make(f,"mp4",{tmp in
   let size=height.map{["-vf","scale=-2:'min(\($0),ih)'"]} ?? []
   let r=run(ffmpeg,["-nostdin","-v","error","-y","-i",f.path,"-map","0:v:0","-map","0:a?","-map_metadata","0"]+size+["-c:v","hevc_videotoolbox","-q:v","50","-tag:v","hvc1","-c:a","aac","-b:a","160k","-movflags","+faststart",tmp.path],limit:12*3600)
   small=length(tmp)<length(f);return r.code==0 && small
  },small ? "转换失败，原文件已保留":"压缩后没有变小，原文件已保留")
 }
 // 只换容器⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠，画面原样保留。声音放不进 MP4 时才转成 AAC；画面不是 MP4 常用的编码就不做，避免得到打不开的文件
 static func mp4(_ f:URL,_ ffmpeg:URL)throws->URL{
  let head=String(decoding:run(URL(fileURLWithPath:"/bin/sh"),["-c","exec \"$0\" -nostdin -hide_banner -i \"$1\" 2>&1",ffmpeg.path,f.path]).out,as:UTF8.self)
  let v=head.components(separatedBy:"\n").first{$0.contains(": Video: ") && !$0.contains("attached pic")} ?? "",hevc=v.contains("Video: hevc")
  guard hevc || v.contains("Video: h264") || v.contains("Video: av1") else{throw Problem("这种画面编码不能直接放进 MP4，请用“压缩视频”")}
  let sound=head.components(separatedBy:"\n").filter{$0.contains(": Audio: ")},fits=sound.allSatisfy{l in ["aac","mp3","ac3","eac3","alac"].contains{l.contains("Audio: "+$0)}}
  return try make(f,"mp4",{tmp in run(ffmpeg,["-nostdin","-v","error","-y","-i",f.path,"-map","0:V:0","-map","0:a?","-map_metadata","0","-c:v","copy"]+(hevc ? ["-tag:v","hvc1"]:[])+(fits ? ["-c:a","copy"]:["-c:a","aac","-b:a","192k"])+["-movflags","+faststart",tmp.path]).code==0},"转换失败，原文件已保留")
 }
 static func gif(_ f:URL,_ from:Double,_ to:Double?,_ ffmpeg:URL)throws->URL{
  let long=min(30,max(0.2,(to ?? from+10)-from))
  return try make(f,"gif",{tmp in run(ffmpeg,["-nostdin","-v","error","-y","-ss",String(from),"-t",String(long),"-i",f.path,"-an","-filter_complex","[0:v:0]fps=12,scale='min(480,iw)':-2:flags=lanczos,split[a][b];[a]palettegen=stats_mode=diff[p];[b][p]paletteuse=dither=bayer:bayer_scale=4",tmp.path]).code==0},"转换失败，原文件已保留")
 }
 // 同名的 ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠SRT、VTT 放进视频，播放时可以开关
 static func embed(_ f:URL,_ ffmpeg:URL)throws->URL{
  let ext=f.pathExtension.lowercased(),dir=f.deletingLastPathComponent(),stem=f.deletingPathExtension().lastPathComponent+"."
  guard ["mp4","m4v","mov","mkv"].contains(ext) else{throw Problem("只支持 MP4、MOV 和 MKV 视频")}
  let subs=((try? FileManager.default.contentsOfDirectory(atPath:dir.path)) ?? []).filter{$0.hasPrefix(stem) && ["srt","vtt"].contains(($0 as NSString).pathExtension.lowercased())}.sorted().prefix(20)
  if subs.isEmpty{throw Problem("没有找到字幕")}
  let work=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString);try FileManager.default.createDirectory(at:work,withIntermediateDirectories:true);defer{try? FileManager.default.removeItem(at:work)}
  var inputs=[String](),maps=["-map","0:v","-map","0:a?"],tags=[String]()
  for (i,n) in subs.enumerated(){
   let d=try Data(contentsOf:dir.appendingPathComponent(n));guard d.count<20<<20 else{throw Problem("转换失败，原文件已保留")}
   // 旧字幕常⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠用 GBK、Big5 等编码，先统一成 UTF-8
   var s=String(data:d,encoding:.utf8);if s==nil{var o:NSString?;if NSString.stringEncoding(for:d,encodingOptions:nil,convertedString:&o,usedLossyConversion:nil) != 0{s=o as String?}}
   guard let s else{throw Problem("转换失败，原文件已保留")}
   let t=work.appendingPathComponent("\(i)."+(n as NSString).pathExtension.lowercased());try s.write(to:t,atomically:true,encoding:.utf8)
   inputs+=["-i",t.path];maps+=["-map","\(i+1):0"]
   let code=((n as NSString).deletingPathExtension as NSString).pathExtension
   if n.count>stem.count+4,let l=Locale.Language(identifier:code).languageCode?.identifier(.alpha3){tags+=["-metadata:s:s:\(i)","language="+l]}
  }
  return try make(f,ext,{tmp in run(ffmpeg,["-nostdin","-v","error","-y","-i",f.path]+inputs+maps+["-map_metadata","0","-c","copy","-c:s",ext=="mkv" ? "srt":"mov_text"]+tags+[tmp.path]).code==0},"转换失败，原文件已保留")
 }
}
extension Model{
 @ViewBuilder func convertMenu(_ x:Item)->some View{
  Menu("转换"){
   if !["mp4","m4v","mov"].contains(x.file?.pathExtension.lowercased() ?? ""){Button("转成 MP4（不重新编码）"){self.process(x){[try FileTools.mp4($0,ffmpegTool)]}}}
   Button("压缩视频（HEVC）"){self.process(x){[try FileTools.shrink($0,nil,ffmpegTool)]}}
   Button("压缩为 720p（HEVC）"){self.process(x){[try FileTools.shrink($0,720,ffmpegTool)]}}
   Menu("压到指定大小"){ForEach([8,10,25,50,100],id:\.self){n in Button{self.fit(x,Double(n))}label:{Text(verbatim:"\(n) MB")}};Button("其他…"){self.fitAsk(x)}}
   Button("做成 GIF…"){self.gif(x)}
   Button("把字幕放进视频"){self.process(x){[try FileTools.embed($0,ffmpegTool)]}}
  }
 }
 func gif(_ x:Item){if let r=askRange("做成 GIF…","时间写成 1:30 这样。留空表示从头开始，长 10 秒。最长 30 秒，原视频会保留。"){process(x){[try FileTools.gif($0,r.0,r.1,ffmpegTool)]}}}
 func addMetalink(_ f:URL){
  let list=(try? Data(contentsOf:f)).map(Metalink.parse) ?? [];if list.isEmpty{tell("没有找到可下载的内容");return}
  for e in list.reversed() where !items.contains(where:{$0.url==e.urls[0]}){
   var x=Item(url:e.urls[0],name:Torrent.fileName(e.name.isEmpty ? e.urls[0].lastPathComponent:e.name),count:conn(e.urls[0]),speedLimit:rate)
   x.sum=e.sum;if e.urls.count>1{x.mirrors=Array(e.urls.dropFirst())};x.queued=true;x.queueName=selectedQueue;arrange(&x);enqueue(x)
  }
 }
}
// 备份和恢⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠复设置。不含密码、站点登录、下载记录
struct Backup:Codable{
 var app="Download Manager",format=1
 // 也接受改⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠名前（0.25.4 及以前）的备份
 var ours:Bool{["Download Manager","Mac Download Manager"].contains(app)}
 var prefs:Preferences
 var feeds:[Feed]
 var groups:[String:String]
 var sites:[String:String]
 var limit:Int
 var connections:Int
 var rate:Int
 static func clean(_ p:Preferences)->Preferences{
  var p=p;p.siteLogins=nil;p.tempDirectory=nil
  // 能运行程⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠序或让别人控制 Download Manager 的选项只能在这台 Mac 上亲手打开
  p.scanPath=nil;p.scanArgs=nil;p.shortcut=nil;p.watch=nil;p.cli=nil;p.phone=nil;p.aria=nil;p.hook=nil;p.depot=nil;return p
 }
}
extension Model{
 var backup:Backup{Backup(prefs:Backup.clean(prefs),feeds:Feeds.shared.list,groups:custom,sites:customSites,limit:limit,connections:connections,rate:rate)}
 func restore(_ b:Backup)->Bool{
  guard b.ours,b.format==1,b.prefs.proxyOK,(b.prefs.rules ?? []).allSatisfy({Route.ok($0.proxy ?? "")}) else{return false}
  var p=Backup.clean(b.prefs),dir:ObjCBool=false;let old=prefs
  p.siteLogins=old.siteLogins;p.tempDirectory=old.tempDirectory;p.scanPath=old.scanPath;p.scanArgs=old.scanArgs;p.shortcut=old.shortcut;p.watch=old.watch;p.cli=old.cli;p.phone=old.phone;p.aria=old.aria;p.hook=old.hook;p.depot=old.depot
  if !fm.fileExists(atPath:p.directory,isDirectory:&dir) || !dir.boolValue{p.directory=old.directory}
  p.retries=min(20,max(0,p.retries));p.timeout=min(300,max(5,p.timeout));p.fragments=min(16,max(1,p.fragments))
  prefs=p;storePrefs();limit=min(8,max(1,b.limit));connections=min(32,max(1,b.connections));rate=max(0,b.rate)
  for (k,v) in b.groups where !k.isEmpty && k.utf8.count<100 && !k.contains("/") && !k.hasPrefix(".") && (custom[k] != nil || !groups.contains(k)){custom[k]=v;customSites[k]=b.sites[k]}
  store.set(custom,forKey:"customGroups");store.set(customSites,forKey:"customGroupSites")
  Feeds.shared.merge(b.feeds);Control.shared.apply();return true
 }
 func saveBackup(){
  let p=NSSavePanel();p.allowedContentTypes=[.json];p.nameFieldStringValue="Download Manager.json"
  if p.runModal() == .OK,let f=p.url{do{let e=JSONEncoder();e.outputFormatting=[.prettyPrinted,.sortedKeys];try e.encode(backup).write(to:f,options:.atomic)}catch{NSApp.presentError(error)}}
 }
 func loadBackup(){
  let p=NSOpenPanel();p.allowedContentTypes=[.json];guard p.runModal() == .OK,let f=p.url else{return}
  guard let d=try? Data(contentsOf:f),d.count<20<<20,let b=try? JSONDecoder().decode(Backup.self,from:d),b.ours else{tell("这不是 Download Manager 的设置备份");return}
  let a=NSAlert();a.messageText=tr("恢复设置…");a.informativeText=tr("现有设置会被替换，下载任务和密码不变。");a.addButton(withTitle:tr("确定"));a.addButton(withTitle:tr("取消"))
  if a.runModal() == .alertFirstButtonReturn{tell(restore(b) ? "设置已恢复":"这不是 Download Manager 的设置备份")}
 }
}
extension Feeds{
 func merge(_ l:[Feed]){
  var all=list;for var f in l where ["http","https"].contains(f.url.scheme?.lowercased() ?? "") && f.url.host != nil && !all.contains(where:{$0.url==f.url}){f.id=UUID();all.append(f)};replace(all)
 }
}
// 下载完成⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠后把文件交给用户选的快捷指令
final class Shortcuts:ObservableObject{
 static let shared=Shortcuts()
 static var tool=URL(fileURLWithPath:"/usr/bin/shortcuts")
 @Published var names=[String]()
 private let queue=DispatchQueue(label:"flux.shortcuts")
 func load(){queue.async{let l=String(decoding:FileTools.run(Self.tool,["list"],limit:20).out,as:UTF8.self).split(separator:"\n").map(String.init).sorted();DispatchQueue.main.async{self.names=l}}}
 func run(_ f:URL,_ name:String?=nil){guard let n=name ?? model.prefs.shortcut,!n.isEmpty else{return};queue.async{_=FileTools.run(Self.tool,["run",n,"--input-path",f.path],limit:600)}}
}
// 每天问一⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠次 GitHub 有没有新版本。默认关闭，只提示，不自动下载
final class Updates:ObservableObject{
 static let shared=Updates()
 static var address=URL(string:"https://api.github.com/repos"+homepage.path+"/releases/latest")!
 @Published var latest:String?
 private var next=Date.distantPast
 func tick(){
  guard model.prefs.updates==true else{if latest != nil{latest=nil};next = .distantPast;return}
  guard Date()>=next,Link.shared.online else{return};next=Date().addingTimeInterval(86400)
  let s=URLSession(configuration:.ephemeral)
  s.dataTask(with:URLRequest(url:Self.address,timeoutInterval:20)){d,r,_ in
   s.finishTasksAndInvalidate()
   let tag=(r as? HTTPURLResponse)?.statusCode==200 ? d.flatMap{(try? JSONSerialization.jsonObject(with:$0)) as? [String:Any]}?["tag_name"] as? String:nil
   DispatchQueue.main.async{if let tag{self.latest=Release.newer(tag,than:version) ? tag:nil}else{self.next=Date().addingTimeInterval(3600)}}
  }.resume()
 }
}
struct UpdateHint:View{
 @ObservedObject var u=Updates.shared
 var body:some View{if let v=u.latest{Button{if model.page.isEmpty{model.page="更新"}}label:{Text(verbatim:tr("有新版本")+" "+v)}.buttonStyle(.link)}}
}
struct FinishOptions:View{
 @ObservedObject var m:Model
 @ObservedObject var s=Shortcuts.shared
 var body:some View{
  Toggle("每天检查一次新版本",isOn:Binding(get:{m.prefs.updates==true},set:{m.prefs.updates=$0}))
  Picker("下载完成后运行快捷指令",selection:Binding(get:{m.prefs.shortcut ?? ""},set:{m.prefs.shortcut=$0.isEmpty ? nil:$0})){
   Text("无").tag("");ForEach(Array(Set(s.names+[m.prefs.shortcut ?? ""])).filter{!$0.isEmpty}.sorted(),id:\.self){Text(verbatim:$0).tag($0)}
  }.fixedSize().onAppear{s.load()}
  Button("按分类处理…"){m.page="按分类处理"}
 }
}
