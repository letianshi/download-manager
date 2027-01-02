// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit
import Network

// 手机播客⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠：把用户选中的音频和视频做成一个订阅地址，在同一 Wi-Fi 里收听。默认关闭。
// 地址里带⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠一串随机密钥，没有它什么都看不到；只能读取选中的文件，不能列出别的文件，也不能修改
final class Cast:ObservableObject{
 static let shared=Cast()
 static let port:UInt16=47822
 private let file=root.appendingPathComponent("cast.json"),queue=DispatchQueue(label:"flux.cast")
 private var listener:NWListener?,open=0
 private(set) var key=""
 @Published var problem=false
 private init(){key=((try? JSONDecoder().decode([String:String].self,from:Data(contentsOf:file)))?["key"]) ?? "";if key.count<20{renew()}}
 func renew(){
  key=Signing.random();guard let d=try? JSONEncoder().encode(["key":key]) else{return}
  let tmp=file.appendingPathExtension("new");try? fm.removeItem(at:tmp);if fm.createFile(atPath:tmp.path,contents:d,attributes:[.posixPermissions:0o600]){_=rename(tmp.path,file.path)};objectWillChange.send()
 }
 func apply(){
  guard model.prefs.cast==true else{listener?.cancel();listener=nil;return};guard listener==nil else{return}
  let o=NWParameters.tcp;o.allowLocalEndpointReuse=true;o.prohibitedInterfaceTypes=[.cellular]
  guard let l=try? NWListener(using:o,on:NWEndpoint.Port(rawValue:Self.port)!) else{problem=true;return}
  listener=l;l.stateUpdateHandler={s in DispatchQueue.main.async{if case .failed=s{self.listener?.cancel();self.listener=nil;self.problem=true}else if case .ready=s{self.problem=false}}}
  l.newConnectionHandler={self.serve($0)};l.start(queue:queue)
 }
 var link:String?{Control.address.map{"http://\($0):\(Self.port)/\(key)/"}}
 static func fits(_ x:Item)->Bool{x.file.map{["视频","音乐"].contains(classify($0.lastPathComponent))}==true}
 static var list:[Item]{model.items.filter{$0.cast==true && fits($0)}.sorted{($0.finished ?? .distantPast)>($1.finished ?? .distantPast)}}
 static func type(_ e:String)->String{["mp3":"audio/mpeg","m4a":"audio/x-m4a","m4b":"audio/x-m4a","aac":"audio/aac","wav":"audio/wav","flac":"audio/flac","ogg":"audio/ogg","opus":"audio/ogg","mp4":"video/mp4","m4v":"video/x-m4v","mov":"video/quicktime","mkv":"video/x-matroska","webm":"video/webm"][e.lowercased()] ?? "application/octet-stream"}
 static func safe(_ s:String)->String{String(String.UnicodeScalarView(s.unicodeScalars.filter{$0.value>=32})).replacingOccurrences(of:"&",with:"&amp;").replacingOccurrences(of:"<",with:"&lt;").replacingOccurrences(of:">",with:"&gt;").replacingOccurrences(of:"\"",with:"&quot;")}
 // nil ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠表示这个范围不能满足
 static func range(_ h:String?,_ n:Int64)->(Int64,Int64)?{
  guard let h,h.hasPrefix("bytes="),!h.contains(",") else{return (0,n)};let p=h.dropFirst(6).split(separator:"-",omittingEmptySubsequences:false).map(String.init);guard p.count==2 else{return (0,n)}
  if p[0].isEmpty{guard let k=Int64(p[1]),k>0,n>0 else{return nil};return (max(0,n-k),n)}
  guard let a=Int64(p[0]),a>=0,a<n else{return nil};if p[1].isEmpty{return (a,n)};guard let b=Int64(p[1]),b>=a else{return nil};return (a,b>=n ? n:b+1)
 }
 private func serve(_ c:NWConnection){
  guard open<24 else{c.cancel();return};open+=1;var over=false
  c.stateUpdateHandler={s in switch s{case .cancelled,.failed:if !over{over=true;self.open-=1};c.cancel();default:break}}
  var got=false;c.start(queue:queue);queue.asyncAfter(deadline:.now()+10){if !got{c.cancel()}}
  func read(_ old:Data){c.receive(minimumIncompleteLength:1,maximumLength:16384){d,_,end,e in
   let all=old+(d ?? Data());guard let r=all.range(of:Data("\r\n\r\n".utf8)) else{if all.count>16384 || end || e != nil{c.cancel()}else{read(all)};return}
   got=true;let l=String(decoding:all[all.startIndex..<r.lowerBound],as:UTF8.self).components(separatedBy:"\r\n"),first=l[0].split(separator:" ").map(String.init)
   var h=[String:String]();for x in l.dropFirst(){let p=x.split(separator:":",maxSplits:1);if p.count==2{h[p[0].lowercased()]=p[1].trimmingCharacters(in:.whitespaces)}}
   guard first.count==3,["GET","HEAD"].contains(first[0]) else{return self.say(c,"400 Bad Request",Data(),"text/plain",false)}
   self.route(c,first[1].components(separatedBy:"?")[0],h,first[0]=="HEAD")
  }}
  read(Data())
 }
 private func head(_ s:String,_ type:String,_ n:Int64,_ more:String="")->Data{Data("HTTP/1.1 \(s)\r\nContent-Type: \(type)\r\nContent-Length: \(n)\r\n\(more)Cache-Control: no-store\r\nX-Content-Type-Options: nosniff\r\nReferrer-Policy: no-referrer\r\nContent-Security-Policy: default-src 'none'; media-src 'self'; style-src 'unsafe-inline'\r\nConnection: close\r\n\r\n".utf8)}
 private func say(_ c:NWConnection,_ s:String,_ b:Data,_ type:String,_ bare:Bool){c.send(content:head(s,type,Int64(b.count))+(bare ? Data():b),completion:.contentProcessed{_ in c.cancel()})}
 private func route(_ c:NWConnection,_ path:String,_ h:[String:String],_ bare:Bool){
  let p=path.split(separator:"/").map(String.init),mine=Array(key.utf8),theirs=Array((p.first ?? "").utf8)
  guard mine.count==theirs.count,zip(mine,theirs).reduce(UInt8(0),{$0|($1.0^$1.1)})==0,!mine.isEmpty else{return say(c,"404 Not Found",Data(),"text/plain",bare)}
  let host=h["host"].flatMap{$0.range(of:#"^[A-Za-z0-9.\-]+(:[0-9]+)?$"#,options:.regularExpression) != nil ? $0:nil} ?? "localhost:\(Self.port)"
  DispatchQueue.main.async{
   let l=Self.list;var out:Data?,type="text/html; charset=utf-8",file:URL?
   if p.count==1{out=Self.page(l)}else if p.count==2,p[1]=="feed.xml"{out=Self.feed(l,"http://\(host)/\(self.key)/");type="application/rss+xml; charset=utf-8"}
   else if p.count==3,p[1]=="f"{file=l.first{$0.id.uuidString==(p[2] as NSString).deletingPathExtension.uppercased()}?.file}
   self.queue.async{if let out{self.say(c,"200 OK",out,type,bare)}else if let file{self.send(c,file,h["range"],bare)}else{self.say(c,"404 Not Found",Data(),"text/plain",bare)}}
  }
 }
 private func send(_ c:NWConnection,_ f:URL,_ range:String?,_ bare:Bool){
  guard let i=try? FileHandle(forReadingFrom:f),let end=try? i.seekToEnd() else{return say(c,"404 Not Found",Data(),"text/plain",bare)}
  let n=Int64(end);guard let (a,b)=Self.range(range,n) else{c.send(content:head("416 Range Not Satisfiable","text/plain",0,"Content-Range: bytes */\(n)\r\n"),completion:.contentProcessed{_ in c.cancel()});return}
  let part=range != nil && !(a==0 && b==n && range?.contains(",")==true);var left=b-a;try? i.seek(toOffset:UInt64(a))
  func next(){
   guard left>0,let d=try? i.read(upToCount:Int(min(left,1<<18))),!d.isEmpty else{try? i.close();c.send(content:nil,contentContext:.finalMessage,isComplete:true,completion:.contentProcessed{_ in c.cancel()});return}
   left-=Int64(d.count);c.send(content:d,completion:.contentProcessed{e in if e != nil{try? i.close();c.cancel()}else{next()}})
  }
  c.send(content:head(part ? "206 Partial Content":"200 OK",Self.type(f.pathExtension),b-a,"Accept-Ranges: bytes\r\n"+(part ? "Content-Range: bytes \(a)-\(b-1)/\(n)\r\n":"")),completion:.contentProcessed{e in if bare || e != nil{try? i.close();c.cancel()}else{next()}})
 }
 private static func path(_ x:Item)->String{"f/\(x.id.uuidString).\((x.file?.pathExtension ?? "").filter{$0.isLetter || $0.isNumber})"}
 static func feed(_ l:[Item],_ base:String)->Data{
  let f=DateFormatter();f.locale=Locale(identifier:"en_US_POSIX");f.timeZone=TimeZone(identifier:"GMT");f.dateFormat="EEE, dd MMM yyyy HH:mm:ss 'GMT'"
  return Data(("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<rss version=\"2.0\" xmlns:itunes=\"http://www.itunes.com/dtds/podcast-1.0.dtd\"><channel><title>Download Manager</title><link>\(safe(base))</link><description>Download Manager</description><itunes:block>Yes</itunes:block>\n"
   + l.map{x in "<item><title>\(safe((x.name as NSString).deletingPathExtension))</title><guid isPermaLink=\"false\">\(x.id.uuidString)</guid><pubDate>\(f.string(from:x.finished ?? x.added ?? Date()))</pubDate><enclosure url=\"\(safe(base+path(x)))\" length=\"\(size(x.file!))\" type=\"\(type(x.file!.pathExtension))\"/></item>\n"}.joined()+"</channel></rss>\n").utf8)
 }
 static func page(_ l:[Item])->Data{
  Data(("<!doctype html><html lang=\"\(language)\" dir=\"\(rightToLeft ? "rtl":"ltr")\"><meta charset=utf-8><meta name=viewport content=\"width=device-width,initial-scale=1\"><title>Download Manager</title><style>:root{color-scheme:light dark}body{font:16px system-ui;margin:0 auto;max-width:640px;padding:20px}h1{font-size:20px}section{padding:14px 0;border-top:1px solid #8884}p{margin:0 0 8px;overflow-wrap:anywhere}audio,video{width:100%}</style><h1>Download Manager</h1><p><a href=\"feed.xml\">\(safe(tr("播客订阅地址")))</a></p>"
   + (l.isEmpty ? "<p>\(safe(tr("还没有放进来的文件")))</p>":l.map{x in let v=classify(x.file!.lastPathComponent)=="视频" ? "video":"audio";return "<section><p>\(safe((x.name as NSString).deletingPathExtension))</p><\(v) controls preload=none src=\"\(path(x))\"></\(v)></section>"}.joined())).utf8)
 }
}
extension Model{
 func setCast(_ l:[Item],_ on:Bool){for x in l where Cast.fits(x){if let i=items.firstIndex(where:{$0.id==x.id}){items[i].cast=on ? true:nil}};save()}
 @ViewBuilder func castMenu(_ x:Item)->some View{if Cast.fits(x){Toggle("放进手机播客",isOn:Binding(get:{x.cast==true},set:{self.setCast(self.selected.contains(x.id) ? self.chosen:[x],$0);if $0,self.prefs.cast != true{self.page="手机播客"}}))}}
}
struct CastPage:View{
 @ObservedObject var m:Model
 @ObservedObject var c=Cast.shared
 private func copy(_ s:String)->some View{HStack{Text(verbatim:s).font(.system(size:11,design:.monospaced)).lineLimit(1).truncationMode(.middle).textSelection(.enabled);Spacer();Button("复制"){NSPasteboard.general.clearContents();NSPasteboard.general.setString(s,forType:.string)}}.padding(6).background(Color.paper).environment(\.layoutDirection,.leftToRight)}
 var body:some View{
  VStack(alignment:.leading,spacing:10){
   Toggle("让手机收听选中的音频和视频",isOn:Binding(get:{m.prefs.cast==true},set:{m.prefs.cast=$0;m.storePrefs();c.apply()}))
   Text("手机和 Mac 连同一个 Wi-Fi，扫码就能播放，也可以把订阅地址加进播客应用。内容没有加密传送，请只在信任的网络使用。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   if m.prefs.cast==true{
    if c.problem{Text("连接失败，请稍后再试").foregroundStyle(.red)}
    else if let u=c.link{HStack(alignment:.top,spacing:14){
     if let i=Control.code(u){Image(nsImage:i).interpolation(.none).resizable().frame(width:130,height:130).padding(8).background(.white).accessibilityLabel(tr("用手机相机扫描二维码"))}
     VStack(alignment:.leading,spacing:8){Text("播客订阅地址");copy(u+"feed.xml");Text("要用在手机上直接读取地址的播客应用。靠自家服务器读取的应用连不到你的 Mac。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true);Button("取消所有手机的权限"){c.renew()}}
    }}else{Text("请先连接 Wi-Fi")}
   }
   Toggle("订阅里下载好的自动放进来",isOn:Binding(get:{m.prefs.castFeeds==true},set:{m.prefs.castFeeds=$0;m.storePrefs()}))
   ScrollView{LazyVStack(alignment:.leading,spacing:5){ForEach(Cast.list){x in HStack{Text(verbatim:x.name).lineLimit(1).truncationMode(.middle);Spacer();Button("移除"){m.setCast([x],false)}}}}.padding(8).frame(maxWidth:.infinity,alignment:.leading)}.frame(height:120).background(Color.paper).border(Color.track)
   Text("在下载列表里右键点音频或视频，选“放进手机播客”。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   HStack{Spacer();Button("关闭"){m.page=""}.keyboardShortcut(.cancelAction)}
  }
 }
}
// 订阅只保⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠留最近几期，旧的移到废纸篓
extension Model{
 static func trash(_ l:[URL],_ done:@escaping()->Void){
  // 测试实例⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠不碰用户的废纸篓
  if isolated{let t=root.appendingPathComponent("Trash");try? fm.createDirectory(at:t,withIntermediateDirectories:true);for f in l{try? fm.moveItem(at:f,to:FileTools.free(t.appendingPathComponent(f.lastPathComponent)))};done();return}
  NSWorkspace.shared.recycle(l){_,_ in DispatchQueue.main.async(execute:done)}
 }
 func pruneFeed(_ id:UUID?){
  guard let id,let n=Feeds.shared.list.first(where:{$0.id==id})?.keep,n>0 else{return}
  let old=items.filter{$0.feed==id && $0.file != nil && !Seeds.shared.active($0.id)}.sorted{($0.added ?? .distantPast)>($1.added ?? .distantPast)}.dropFirst(n);guard !old.isEmpty else{return}
  let used=Set(items.compactMap{$0.file?.path});var l=[URL]()
  for f in old.compactMap(\.file) where fm.fileExists(atPath:f.path){
   l.append(f);let stem=f.deletingPathExtension().lastPathComponent,near=(try? fm.contentsOfDirectory(at:f.deletingLastPathComponent(),includingPropertiesForKeys:nil)) ?? []
   // 一起保存⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的字幕、歌词和说明也带走
   l+=near.filter{($0.lastPathComponent.hasPrefix(stem+".") || $0.lastPathComponent==stem+"-poster.jpg") && ["srt","vtt","ass","lrc","nfo","txt","jpg"].contains($0.pathExtension.lowercased()) && !used.contains($0.path)}
  }
  let ids=Set(old.map(\.id));Self.trash(l){self.items.removeAll{x in ids.contains(x.id) && !(x.file.map{fm.fileExists(atPath:$0.path)} ?? false)};self.selected.subtract(ids);self.save()}
 }
}
