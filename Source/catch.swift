// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit
import Network
import WebKit
import PDFKit

// 接收网页⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠上 Click'n'Load 按钮发来的一批链接。默认关闭，只监听 127.0.0.1:9666
// 任何网页⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠都能往这里发，所以只打开批量下载页面让用户确认，不会自己开始下载
final class Catcher{
 static let shared=Catcher()
 static let port:UInt16=9666
 private var listener:NWListener?;private let queue=DispatchQueue(label:"flux.catch")
 var failed:(Bool)->Void={_ in}
 func apply(_ on:Bool){
  guard on else{listener?.cancel();listener=nil;return}
  guard listener==nil else{return}
  let o=NWParameters.tcp;o.allowLocalEndpointReuse=true;o.requiredLocalEndpoint = .hostPort(host:.ipv4(.loopback),port:NWEndpoint.Port(rawValue:Self.port)!)
  guard let l=try? NWListener(using:o) else{failed(true);return}
  listener=l
  l.stateUpdateHandler={s in DispatchQueue.main.async{if case .failed=s{self.listener?.cancel();self.listener=nil;self.failed(true)}else if case .ready=s{self.failed(false)}}}
  l.newConnectionHandler={c in Web.serve(c,self.queue,most:2<<20){r in self.answer(c,r)}}
  l.start(queue:queue)
 }
 private func answer(_ c:NWConnection,_ r:Web.Request){
  let path=r.path.split(separator:"?").first.map(String.init) ?? ""
  func say(_ code:Int,_ s:String,_ type:String="text/plain"){Web.reply(c,code,Data(s.utf8),type)}
  guard Click.local(r.head["host"]) else{return say(404,"")}
  switch (r.method,path){
  case ("GET","/jdcheck.js"):say(200,"jdownloader=true;\nvar version='1';\n","text/javascript")
  case ("GET","/flash"),("GET","/flash/"):say(200,"JDownloader\r\n")
  case ("POST","/flash/add"),("POST","/flash/addcrypted2"):
   let f=Click.form(r.body),text=path.hasSuffix("2") ? Click.open(f["crypted"] ?? "",f["jk"] ?? "") ?? "":f["urls"] ?? "",l=Click.links(text)
   guard !l.isEmpty else{return say(400,"failed\r\n")}
   DispatchQueue.main.async{let ok=model.caught(l,Click.site(f["source"]) ?? Click.site(r.head["origin"]) ?? Click.site(r.head["referer"]),f["package"] ?? "",f["passwords"] ?? "")
    self.queue.async{say(ok ? 200:400,ok ? "success\r\n":"failed\r\n")}}
  default:say(404,"")
  }
 }
}
extension Model{
 // 正开着别⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的页面时不打断，让网页显示失败
 func caught(_ l:[String],_ from:String?,_ name:String,_ passwords:String)->Bool{
  guard page.isEmpty,preview==nil,incoming==nil else{return false}
  Naming.shared.clear();Naming.shared.group=Tags.clean(name);batch=l.joined(separator:"\n");batchFrom=from
  batchPasswords=passwords.components(separatedBy:.newlines).map{$0.trimmingCharacters(in:.whitespaces)}.filter{!$0.isEmpty && $0.count<200}.prefix(5).map{$0}
  page="批量下载";showMain();return true
 }
}
// 代理自动⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠配置脚本的内容。地址变了或过了一小时重新读取；读不到时不会改为直接连接
final class PacStore{
 static let shared=PacStore()
 private let lock=NSLock();private var from="",text:String?,at=Date.distantPast,known=[String:String]()
 static func load(_ s:String)->String?{
  guard let u=Pac.source(s) else{return nil};var d:Data?
  if u.isFileURL{d=try? Data(contentsOf:u)}else{let r=FileTools.run(URL(fileURLWithPath:"/usr/bin/curl"),["-q","-fsSL","--proto","=https,http","--connect-timeout","10","-m","20","--max-filesize","1048576","--",u.absoluteString],["PATH":"/usr/bin:/bin"],limit:30);d=r.code==0 ? r.out:nil}
  guard let d,d.count<=1<<20 else{return nil};let t=String(decoding:d,as:UTF8.self);return t.contains("FindProxyForURL") ? t:nil
 }
 func script(_ s:String)->String?{
  lock.lock();defer{lock.unlock()}
  if from != s{from=s;text=nil;at = .distantPast;known=[:]}
  if Date().timeIntervalSince(at)>(text==nil ? 5:3600){at=Date();if let t=Self.load(s){if t != text{known=[:]};text=t}}
  return text
 }
 func route(_ s:String,_ u:URL)->String{
  guard let t=script(s) else{return ""}
  let k=(u.scheme ?? "")+"://"+(u.host ?? "")+u.path;lock.lock();let old=known[k];lock.unlock();if let old{return old}
  let r=Pac.find(t,u);lock.lock();if known.count>2000{known=[:]};known[k]=r;lock.unlock();return r
 }
}
extension Preferences{
 var auto:String?{proxy.isEmpty ? pac.flatMap{$0.trimmingCharacters(in:.whitespaces).isEmpty ? nil:$0}:nil}
 func route(_ u:URL)->String{
  let rule=SiteRule.find(rules ?? [],u.host)?.proxy
  if rule==nil,let a=auto{return PacStore.shared.route(a,u)}
  return Route.pick(rule,proxyOK ? proxy:"")
 }
}
struct PacField:View{
 @ObservedObject var m:Model
 var body:some View{
  Text("自动代理配置（PAC）的网址").padding(.top,6)
  TextField("https://",text:Binding(get:{m.prefs.pac ?? ""},set:{m.prefs.pac=$0.isEmpty ? nil:$0})).accessibilityLabel(tr("自动代理配置（PAC）的网址")).disabled(!m.prefs.proxy.isEmpty)
 }
}
// 按编号下⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠载视频分段并合成一个视频
struct Cut:Codable,Hashable{var pattern:String,first:String?}
extension Worker{
 func numbered(_ item:Item,_ c:Cut,_ report:@escaping(Int64,Int64,Int)->Void)throws->URL{
  let d=item.dir;try fm.createDirectory(at:d,withIntermediateDirectories:true);let list=Series.expand(c.pattern,Self.partsMost).compactMap{URL(string:$0)}
  guard list.count>1 else{throw Failure("没有下载到任何一段，请检查网址和编号")}
  let all=(c.first.flatMap{URL(string:$0)}.map{[$0]} ?? [])+list,off=all.count-list.count
  func seg(_ i:Int)->URL{d.appendingPathComponent("seg-\(i)")}
  try "是".write(to:d.appendingPathComponent("resume"),atomically:true,encoding:.utf8)
  var have=all.indices.map{size(seg($0))>0},bytes=all.indices.reduce(Int64(0)){$0+size(seg($1))},at=0,step=Holds.slow ? 8:24
  let lanes=max(1,min(Holds.slow ? 1:prefs.fragments,8));step=max(step,lanes)
  while at<all.count{
   let part=(at..<min(all.count,at+step)).filter{!have[$0]};at+=step;if part.isEmpty{continue}
   let conf=d.appendingPathComponent("parts.conf"),out=Pipe(),p=Process()
   func q(_ s:String)->String{"\""+s.replacingOccurrences(of:"\\",with:"\\\\").replacingOccurrences(of:"\"",with:"\\\"")+"\""}
   for i in part{try? fm.removeItem(at:d.appendingPathComponent("new-\(i)"))}
   guard fm.createFile(atPath:conf.path,contents:Data(part.map{"url = "+q(all[$0].absoluteString)+"\noutput = "+q("new-\($0)")}.joined(separator:"\n").utf8),attributes:[.posixPermissions:0o600]) else{throw Failure("无法写入文件，请检查磁盘空间")}
   let route=prefs.route(all[part[0]]);var args=["-q","-fsSL","-g","--proto","=https,http","--connect-timeout",String(prefs.timeout),"-Y","1","-y","45","--retry",String(max(1,prefs.retries)),"-Z","--parallel-max",String(lanes)]+Gate.curl(route)
   if !route.isEmpty{args+=["--proxy",route]};if let r=item.referer{args+=["-e",r]};if let ua=prefs.userAgent,!ua.isEmpty{args+=["-A",ua]}
   if let r=item.speedLimit,r>0{args+=["--limit-rate",String(r*1048576/lanes)]}
   p.executableURL=URL(fileURLWithPath:"/usr/bin/curl");p.arguments=args+["-w","%{http_code} %{exitcode} %{filename_effective}\\n","-K",conf.path];p.currentDirectoryURL=d;p.standardInput=FileHandle.nullDevice;p.standardOutput=out;p.standardError=FileHandle.nullDevice
   lock.lock();if stopped{lock.unlock();throw CancellationError()}
   do{try p.run()}catch{lock.unlock();throw error}
   processes=processes.filter(\.isRunning)+[p];lock.unlock()
   while p.isRunning{let now=part.reduce(Int64(0)){$0+size(d.appendingPathComponent("new-\($1)"))};report(bytes+now,0,lanes);Thread.sleep(forTimeInterval:0.2)}
   let said=String(decoding:out.fileHandleForReading.readDataToEndOfFile(),as:UTF8.self);try? fm.removeItem(at:conf);try check()
   var code=[Int:(String,String)]();for l in said.split(separator:"\n"){let w=l.split(separator:" ",maxSplits:2).map(String.init);if w.count==3,let i=Int(w[2].replacingOccurrences(of:"new-",with:"")){code[i]=(w[0],w[1])}}
   for i in part{
    let f=d.appendingPathComponent("new-\(i)")
    if let c=code[i],c.1=="0",size(f)>0{try fm.moveItem(at:f,to:seg(i));have[i]=true;bytes+=size(seg(i))}
    else if ["404","410"].contains(code[i]?.0 ?? ""),i>=off{}
    else if ["401","403"].contains(code[i]?.0 ?? ""){throw Failure("拒绝访问，请检查授权")}
    else{throw Failure("连接失败，请稍后再试")}
   }
   // 一整批都⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠没有，后面也不会有了
   if part.last==min(all.count,at)-1,!part.contains(where:{have[$0]}){break}
  }
  guard let n=Parts.end(have) else{throw Failure(have.contains(true) ? "中间有一段下载不到，不能合成完整的视频":"没有下载到任何一段，请检查网址和编号")}
  guard n>off else{throw Failure("没有下载到任何一段，请检查网址和编号")}
  report(bytes,bytes,-2);let kinds=Set((off..<min(n,off+3)).map{i in Parts.kind((try? FileHandle(forReadingFrom:seg(i)))?.readData(ofLength:4096) ?? Data())})
  let ff=ffmpegTool,made=d.appendingPathComponent("made.mp4"),join=d.appendingPathComponent("joined");try? fm.removeItem(at:made);try? fm.removeItem(at:join)
  var from=["-i",join.path]
  if kinds==[.whole]{
   try (0..<n).map{"file 'seg-\($0)'"}.joined(separator:"\n").write(to:join,atomically:true,encoding:.utf8);from=["-f","concat","-safe","0","-i",join.path]
  }else{
   if kinds.contains(.piece),off==0{throw Failure("这种分段还需要开头文件（init）的网址")}
   if kinds.contains(.unknown){throw Failure("下载到的内容不是能拼接的视频分段")}
   guard fm.createFile(atPath:join.path,contents:nil),let h=try? FileHandle(forWritingTo:join) else{throw Failure("无法写入文件，请检查磁盘空间")};defer{try? h.close()}
   for i in 0..<n{try check();try h.write(contentsOf:Data(contentsOf:seg(i),options:.mappedIfSafe))}
  }
  try check();let p=Process();p.executableURL=ff;p.currentDirectoryURL=d;p.arguments=["-nostdin","-v","error","-y","-protocol_whitelist","file"]+from+["-map","0:v?","-map","0:a?","-c","copy","-movflags","+faststart",made.path]
  p.standardInput=FileHandle.nullDevice;p.standardOutput=FileHandle.nullDevice;p.standardError=FileHandle.nullDevice
  lock.lock();if stopped{lock.unlock();throw CancellationError()}
  do{try p.run()}catch{lock.unlock();throw error}
  processes.append(p);lock.unlock();p.waitUntilExit();try check()
  guard p.terminationStatus==0,size(made)>1000 else{throw Failure("下载到的内容不是能拼接的视频分段")}
  return try finish(item,made,d)
 }
 static let partsMost=5000
}
final class CutDraft:ObservableObject{static let shared=CutDraft();@Published var pattern="";@Published var first="";@Published var name="";@Published var from="";func clear(){pattern="";first="";name="";from=""}}
struct CutPage:View{
 @ObservedObject var m:Model
 @ObservedObject var d=CutDraft.shared
 private func web(_ s:String)->Bool{let u=URL(string:s);return ["http","https"].contains(u?.scheme?.lowercased() ?? "") && u?.host != nil && u?.user==nil}
 private var list:[String]{let l=Series.expand(d.pattern.trimmingCharacters(in:.whitespaces),Worker.partsMost);return l.count>1 && l.allSatisfy(web) ? l:[]}
 var body:some View{
  let l=list,first=d.first.trimmingCharacters(in:.whitespaces),from=d.from.trimmingCharacters(in:.whitespaces)
  VStack(alignment:.leading,spacing:10){
   Text("有的视频分成很多带编号的小段。把编号换成 [1-120] 这样的写法，会全部下载并合成一个视频。").foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   Grid(alignment:.leading,verticalSpacing:8){
    GridRow{Text("分段网址");TextField("https://example.org/video/seg-[001-120].ts",text:$d.pattern).accessibilityLabel(tr("分段网址"))}
    GridRow{Text("开头文件");TextField(tr("可以不填"),text:$d.first).accessibilityLabel(tr("开头文件"))}
    GridRow{Text("来源");TextField(tr("可以不填"),text:$d.from).accessibilityLabel(tr("来源"))}
    GridRow{Text("文件名");TextField("video.mp4",text:$d.name).accessibilityLabel(tr("文件名"))}
   }
   if let a=l.first,let b=l.last{Text(verbatim:a+"\n… "+b+"  (\(l.count))").font(.caption).lineLimit(3).truncationMode(.middle).foregroundStyle(.secondary)}
   Text("编号的最后一个可以写大一些，末尾不存在的会自动忽略。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   HStack{Spacer();Button("取消"){d.clear();m.page=""}.keyboardShortcut(.cancelAction)
    Button("加入队列"){
     var n=Torrent.fileName((d.name as NSString).pathExtension.lowercased()=="mp4" ? (d.name as NSString).deletingPathExtension:d.name);if d.name.trimmingCharacters(in:.whitespaces).isEmpty{n="video"}
     var x=Item(url:URL(string:l[0])!,name:n+".mp4",count:1,speedLimit:m.rate);x.parts=Cut(pattern:d.pattern.trimmingCharacters(in:.whitespaces),first:first.isEmpty ? nil:first);x.referer=from.isEmpty ? nil:from;x.queueName=m.selectedQueue;x.queued=true
     d.clear();m.page="";m.arrange(&x);m.enqueue(x)
    }.keyboardShortcut(.defaultAction).disabled(l.isEmpty || !(first.isEmpty || web(first)) || !(from.isEmpty || web(from)))}
  }
 }
}
// 图集：可⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠以只下载最近一段时间的
final class AlbumDraft:ObservableObject{static let shared=AlbumDraft();@Published var url="";@Published var days=0;@Published var pack=""}
struct AlbumPage:View{
 @ObservedObject var m:Model
 @ObservedObject var d=AlbumDraft.shared
 private var url:URL?{let u=URL(string:d.url.trimmingCharacters(in:.whitespacesAndNewlines));return ["http","https"].contains(u?.scheme?.lowercased() ?? "") && u?.host != nil && u?.user==nil ? u:nil}
 var body:some View{
  VStack(alignment:.leading,spacing:12){
   Text("粘贴图集、相册或作者页面的网址。只能下载不用登录就能看到的图片。").foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   TextField("https://",text:$d.url).accessibilityLabel(tr("地址"))
   Picker("发布时间",selection:$d.days){Text("不限").tag(0);Text("最近 7 天").tag(7);Text("最近 30 天").tag(30);Text("最近一年").tag(365)}.fixedSize()
   Picker("下载后打包",selection:$d.pack){Text("不打包").tag("");Text("打包成漫画（CBZ）").tag("cbz");Text("合成一个 PDF").tag("pdf")}.fixedSize()
   HStack{Spacer();Button("取消"){m.page=""}.keyboardShortcut(.cancelAction);Button("加入队列"){if let u=url{m.page="";m.album(u,d.days,d.pack)}}.keyboardShortcut(.defaultAction).disabled(url==nil)}
  }
 }
}
// 把保存下⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠来的网页变成 PDF。网页是离线的单个文件，不运行里面的脚本，也不联网
final class Paper:NSObject,WKNavigationDelegate{
 private static var live=Set<Paper>()
 private var web:WKWebView!,done:(Data?)->Void={_ in}
 static func make(_ f:URL,_ to:URL)->Bool{
  let s=DispatchSemaphore(value:0);var out:Data?
  DispatchQueue.main.async{
   let p=Paper(),c=WKWebViewConfiguration();c.defaultWebpagePreferences.allowsContentJavaScript=false;c.websiteDataStore = .nonPersistent()
   live.insert(p);p.done={d in guard live.remove(p) != nil else{return};out=d;s.signal()}
   DispatchQueue.main.asyncAfter(deadline:.now()+90){p.done(nil)}
   // 挡住所有⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠联网的内容，准备不好就不转换
   WKContentRuleListStore.default().compileContentRuleList(forIdentifier:"offline",encodedContentRuleList:#"[{"trigger":{"url-filter":"^[a-z]+://","url-filter-is-case-sensitive":false},"action":{"type":"block"}},{"trigger":{"url-filter":"^file:"},"action":{"type":"ignore-previous-rules"}}]"#){r,_ in
    guard let r else{p.done(nil);return};c.userContentController.add(r)
    p.web=WKWebView(frame:NSRect(x:0,y:0,width:1100,height:1400),configuration:c);p.web.navigationDelegate=p;p.web.loadFileURL(f,allowingReadAccessTo:f)
   }
  }
  s.wait();guard let out,out.count>500 else{return false};return (try? out.write(to:to)) != nil
 }
 func webView(_ w:WKWebView,didFail n:WKNavigation!,withError e:Error){done(nil)}
 func webView(_ w:WKWebView,didFailProvisionalNavigation n:WKNavigation!,withError e:Error){done(nil)}
 func webViewWebContentProcessDidTerminate(_ w:WKWebView){done(nil)}
 func webView(_ w:WKWebView,decidePolicyFor a:WKNavigationAction,decisionHandler:@escaping(WKNavigationActionPolicy)->Void){decisionHandler(a.request.url?.isFileURL==true && a.targetFrame?.isMainFrame==true ? .allow:.cancel)}
 func webView(_ w:WKWebView,didFinish n:WKNavigation!){
  w.evaluateJavaScript("Math.max(document.documentElement.scrollHeight,document.body?document.body.scrollHeight:0)"){v,_ in
   let high=min(200_000,max(200,(v as? NSNumber)?.doubleValue ?? 1400));w.frame.size.height=high
   DispatchQueue.main.asyncAfter(deadline:.now()+0.4){self.slice(PDFDocument(),0,high)}
  }
 }
 // 一页最长⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ 14400 点，长网页分成几页
 private func slice(_ doc:PDFDocument,_ y:Double,_ high:Double){
  guard y<high-1 else{done(doc.pageCount>0 ? doc.dataRepresentation():nil);return}
  let c=WKPDFConfiguration(),h=min(14000,high-y);c.rect=NSRect(x:0,y:y,width:1100,height:h)
  web.createPDF(configuration:c){r in
   guard case .success(let d)=r,let p=PDFDocument(data:d)?.page(at:0) else{self.done(nil);return}
   doc.insert(p,at:doc.pageCount);self.slice(doc,y+h,high)
  }
 }
}
extension FileTools{
 static func paper(_ f:URL)throws->URL{
  let to=free(f.deletingPathExtension().appendingPathExtension("pdf"));guard Paper.make(f,to) else{throw Problem("转换失败，原文件已保留")};return to
 }
}
extension Model{
 // 用户要的⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠是 PDF：转好后换掉刚保存的网页文件
 func printed(_ id:UUID){
  guard let i=items.firstIndex(where:{$0.id==id}),let f=items[i].file else{return};items[i].state="已完成 · 正在处理…"
  DispatchQueue.global().async{
   let r=Result{try FileTools.paper(f)}
   DispatchQueue.main.async{[self] in
    guard let i=items.firstIndex(where:{$0.id==id}) else{return}
    switch r{
    case .success(let to):try? fm.removeItem(at:f);items[i].file=to;items[i].name=to.lastPathComponent;items[i].done=size(to);items[i].total=size(to);items[i].state="已完成"
    case .failure(let e):items[i].state="已完成 · "+e.localizedDescription
    }
    save()
   }
  }
 }
 func album(_ u:URL,_ days:Int,_ pack:String=""){
  let last=FileTools.plain(u.pathComponents.last{$0 != "/"} ?? "")
  var x=Item(url:u,name:Torrent.fileName(u.host!.replacingOccurrences(of:"www.",with:"")+(last.isEmpty ? "":" "+last)),count:1,speedLimit:rate);x.gallery=true;x.since=days>0 ? days:nil;x.pack=pack.isEmpty ? nil:pack;x.queueName=selectedQueue;x.queued=true
  filter=0;category="";query="";selected=[x.id];enqueue(x)
 }
}
