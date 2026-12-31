// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import AppKit
import SwiftUI
import CoreSpotlight
import UniformTypeIdentifiers

// 视频下载⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠完以后可以一起保存的东西
let sideKinds=[("nfo","影音库信息（NFO 和封面）"),("about","简介"),("comments","简介和评论"),("danmaku","弹幕（B 站）"),("lyrics","歌词（向 LRCLIB 查询）"),("chat","直播聊天记录（YouTube、Twitch）")]
extension Model{
 // 视频所在⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的网页。直接的视频地址没有说明可取，改用来源页
 private func home(_ x:Item)->URL{
  let file=["m3u8","mpd","mp4","ts","m4s"].contains(x.url.pathExtension.lowercased())
  if file,let r=x.referer.flatMap({URL(string:$0)}),r.path.count>1{return r};return x.url
 }
 private func side(_ k:String,_ x:Item,_ f:URL)throws->[URL]{
  let page=home(x)
  switch k{
  case "nfo":return try FileTools.nfo(try FileTools.page(page,nil,false,engineTools),f)
  case "about","comments":return [try FileTools.words(try FileTools.page(page,nil,k=="comments",engineTools),k=="comments",f)]
  case "danmaku":return [try FileTools.danmaku(page,x.referer,f,engineTools,ffmpegTool)]
  case "chat":return try FileTools.chat(page,f,engineTools)
  default:return [try FileTools.lyrics(f,(x.name as NSString).deletingPathExtension,ffmpegTool)]
  }
 }
 private func fits(_ k:String,_ x:Item,_ f:URL)->Bool{
  let kind=classify(f.lastPathComponent)
  switch k{case "lyrics":return kind=="音乐";case "chat":let h=home(x).host?.lowercased() ?? "";return kind=="视频" && ["youtube.com","youtu.be","twitch.tv"].contains{h==$0 || h.hasSuffix("."+$0)};case "danmaku":return Self.bilibili(home(x)) && kind=="视频";default:return x.stream==true && x.options?.wait != true}
 }
 // 自动保存⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠时，没有找到不算出错
 func gather(_ x:Item){
  guard let f=x.file,!f.hasDirectoryPath,let want=prefs.beside,!want.isEmpty,Gate.shared.reason==nil else{return}
  let list=want.filter{fits($0,x,f) && !($0=="about" && want.contains("comments"))};if list.isEmpty{return}
  process(x){f in for k in list{_=try? self.side(k,x,f)};return[]}
 }
 // 选中多个时一起处理
 private func each(_ x:Item,_ kind:Set<String>,_ work:@escaping(URL)throws->[URL]){
  let l=selected.contains(x.id) ? chosen:[x];for y in l where y.file != nil && kind.contains(classify(y.file!.lastPathComponent)){process(y,work)}
 }
 @ViewBuilder func sideMenu(_ x:Item)->some View{
  if let f=x.file{
   let list=sideKinds.filter{fits($0.0,x,f)}
   if !list.isEmpty{Menu("一起保存"){ForEach(list,id:\.0){k in Button(tr(k.1)){self.process(x){try self.side(k.0,x,$0)}}}}}
   Button("统一音量"){self.each(x,["视频","音乐"]){[try FileTools.level($0,ffmpegTool)]}}
   Button("编辑歌曲信息…"){SongDraft.shared.open(x)}
  }
 }
}
final class SongDraft:ObservableObject{
 static let shared=SongDraft()
 @Published var song=Song()
 @Published var image:URL?
 @Published private(set) var name=""
 private var item:UUID?
 func open(_ x:Item){
  guard let f=x.file,model.page.isEmpty else{return}
  item=x.id;name=x.name;image=nil;song=Song();model.page="编辑歌曲信息"
  DispatchQueue.global().async{let t=FileTools.tags(f,ffmpegTool);DispatchQueue.main.async{if self.item==x.id{self.song=t.isEmpty ? Song.guess([:],(x.name as NSString).deletingPathExtension):Song(t)}}}
 }
 func choose(){let p=NSOpenPanel();p.allowedContentTypes=[.image];if p.runModal() == .OK{image=p.url}}
 func save(){
  guard let x=model.items.first(where:{$0.id==item}) else{return}
  let s=song,i=image;model.page="";model.process(x){try FileTools.retag($0,s,i,ffmpegTool);return[]}
 }
}
struct SongPage:View{
 @ObservedObject var m:Model
 @ObservedObject var d=SongDraft.shared
 var body:some View{
  VStack(alignment:.leading,spacing:12){
   Text(verbatim:d.name).lineLimit(1).truncationMode(.middle).foregroundStyle(.secondary)
   Grid(alignment:.leading,verticalSpacing:8){
    GridRow{Text("歌名");TextField("",text:$d.song.title).accessibilityLabel(tr("歌名"))}
    GridRow{Text("歌手");TextField("",text:$d.song.artist).accessibilityLabel(tr("歌手"))}
    GridRow{Text("专辑");TextField("",text:$d.song.album).accessibilityLabel(tr("专辑"))}
    GridRow{Text("专辑歌手");TextField("",text:$d.song.band).accessibilityLabel(tr("专辑歌手"))}
    GridRow{Text("年份");HStack{TextField("2024",text:$d.song.year).frame(width:90).accessibilityLabel(tr("年份"));Text("曲号");TextField("3/12",text:$d.song.track).frame(width:70).accessibilityLabel(tr("曲号"));Text("流派");TextField("",text:$d.song.genre).accessibilityLabel(tr("流派"))}}
    GridRow{Text("封面");HStack{Text(verbatim:d.image?.lastPathComponent ?? tr("不改动")).lineLimit(1).truncationMode(.middle).foregroundStyle(.secondary);Spacer();Button("浏览…"){d.choose()}}}
   }
   HStack{Spacer();Button("取消"){m.page=""}.keyboardShortcut(.cancelAction);Button("保存"){d.save()}.keyboardShortcut(.defaultAction)}
  }
 }
}
// 下载完成⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠或失败时，向用户自己填的网址发一条消息。只含文件名、大小、网站和结果，不含下载地址
enum Hook{
 static func url(_ s:String?)->URL?{
  guard let s=s?.trimmingCharacters(in:.whitespaces),s.count<2000,let u=URL(string:s),let h=u.host?.lowercased(),!h.isEmpty,u.user==nil else{return nil}
  if u.scheme=="https"{return u}
  // 不加密的⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠只允许发给本机和家里的设备
  let near=h=="localhost" || h.hasSuffix(".local") || !h.contains(".") || h.range(of:#"^(127|10|192\.168|172\.(1[6-9]|2[0-9]|3[01]))\.[0-9.]+$"#,options:.regularExpression) != nil
  return u.scheme=="http" && near ? u:nil
 }
 static func request(_ u:URL,_ title:String,_ text:String,_ more:[String:Any])->URLRequest{
  let h=u.host?.lowercased() ?? "",line=title+"\n"+text;var to=u,body:[String:Any]
  if h=="discord.com" || h=="discordapp.com"{body=["content":String(line.prefix(1900)),"allowed_mentions":["parse":[String]()]]}
  else if h=="hooks.slack.com"{body=["text":line.replacingOccurrences(of:"&",with:"&amp;").replacingOccurrences(of:"<",with:"&lt;").replacingOccurrences(of:">",with:"&gt;")]}
  else if h=="api.telegram.org"{
   var c=URLComponents(url:u,resolvingAgainstBaseURL:false)!;body=["text":line];for q in c.queryItems ?? []{body[q.name]=q.value};c.queryItems=nil;to=c.url ?? u
  }else if h=="ntfy.sh" || h.hasPrefix("ntfy."),u.pathComponents.count==2{
   var c=URLComponents(url:u,resolvingAgainstBaseURL:false)!;c.path="/";to=c.url ?? u;body=["topic":u.lastPathComponent,"title":title,"message":text]
  }else{body=["title":title,"body":text,"text":line].merging(more){a,_ in a}}
  var r=URLRequest(url:to,timeoutInterval:20);r.httpMethod="POST";r.setValue("application/json; charset=utf-8",forHTTPHeaderField:"Content-Type");r.setValue("DownloadManager",forHTTPHeaderField:"User-Agent")
  r.httpBody=try? JSONSerialization.data(withJSONObject:body);return r
 }
 private final class Straight:NSObject,URLSessionTaskDelegate{func urlSession(_ s:URLSession,task:URLSessionTask,willPerformHTTPRedirection r:HTTPURLResponse,newRequest:URLRequest)async->URLRequest?{nil}}
 static func send(_ s:String?,_ title:String,_ text:String,_ more:[String:Any],_ done:((Bool)->Void)?=nil){
  guard let u=url(s) else{done?(false);return}
  let c=URLSession(configuration:.ephemeral,delegate:Straight(),delegateQueue:nil)
  c.dataTask(with:request(u,title,text,more)){_,r,_ in c.finishTasksAndInvalidate();let ok=(200..<300).contains((r as? HTTPURLResponse)?.statusCode ?? 0);DispatchQueue.main.async{done?(ok)}}.resume()
 }
 static func report(_ x:Item,_ ok:Bool,_ text:String){
  guard model.prefs.hook != nil,Gate.shared.reason==nil else{return}
  send(model.prefs.hook,x.name,text,["event":ok ? "finished":"failed","name":x.name,"size":x.total,"site":x.torrent==true ? "":NameRule.site(x.url)])
 }
}
// 让聚焦搜⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠索按名称、网站和备注找到下载过的文件。索引只在这台 Mac 上，关掉就删除
final class Spot{
 static let shared=Spot()
 private var kept=[String:Int](),fresh=false,look=Date.distantPast
 func tick(){
  guard !isolated,Date().timeIntervalSince(look)>5,CSSearchableIndex.isIndexingAvailable() else{return};look=Date()
  let index=CSSearchableIndex.default()
  guard model.prefs.spotlight==true else{if store.object(forKey:"spotted") as? Bool==true{store.set(false,forKey:"spotted");kept=[:];fresh=false;index.deleteAllSearchableItems()};return}
  if !fresh{fresh=true;store.set(true,forKey:"spotted");kept=[:];index.deleteAllSearchableItems()}
  let now=Dictionary(model.items.filter{$0.file != nil && $0.hush != true}.map{($0.id.uuidString,[$0.name,$0.file!.path,$0.note ?? ""].hashValue)},uniquingKeysWith:{a,_ in a})
  if now==kept{return}
  let gone=kept.keys.filter{now[$0]==nil},made=model.items.filter{$0.file != nil && now[$0.id.uuidString] != kept[$0.id.uuidString]};kept=now
  if !gone.isEmpty{index.deleteSearchableItems(withIdentifiers:Array(gone))}
  if !made.isEmpty{index.indexSearchableItems(made.map(Self.entry))}
 }
 static func entry(_ x:Item)->CSSearchableItem{
  let f=x.file!,a=CSSearchableItemAttributeSet(contentType:UTType(filenameExtension:f.pathExtension) ?? .data),site=x.torrent==true ? "":NameRule.site(x.url)
  a.title=x.name;a.displayName=x.name;a.contentDescription=[site,x.note ?? ""].filter{!$0.isEmpty}.joined(separator:" · ");a.contentURL=f;a.keywords=[site].filter{!$0.isEmpty};a.contentCreationDate=x.added
  let i=CSSearchableItem(uniqueIdentifier:x.id.uuidString,domainIdentifier:"downloads",attributeSet:a);i.expirationDate = .distantFuture;return i
 }
 static func open(_ a:NSUserActivity)->Bool{
  guard a.activityType==CSSearchableItemActionType,let id=(a.userInfo?[CSSearchableItemActivityIdentifier] as? String).flatMap({UUID(uuidString:$0)}),let x=model.items.first(where:{$0.id==id}) else{return false}
  if let f=x.file,fm.fileExists(atPath:f.path){NSWorkspace.shared.open(f)}else{model.selected=[id];model.showMain()};return true
 }
}
struct LibraryOptions:View{
 @ObservedObject var m:Model
 @ObservedObject private var t=Trial.shared
 private final class Trial:ObservableObject{static let shared=Trial();@Published var note=""}
 var body:some View{
  Text("下载完成后一起保存").font(.headline)
  ForEach(sideKinds,id:\.0){k in Toggle(tr(k.1),isOn:Binding(get:{m.prefs.beside?.contains(k.0)==true},set:{v in var s=(m.prefs.beside ?? []).filter{$0 != k.0};if v{s.append(k.0)};m.prefs.beside=s.isEmpty ? nil:s}))}
  Text("查歌词时，会把歌名、歌手发给 lrclib.net。").font(.caption).foregroundStyle(.secondary)
  Divider()
  Toggle("YouTube 视频换成网友投票选出的标题（DeArrow）",isOn:Binding(get:{m.prefs.honest==true},set:{m.prefs.honest=$0 ? true:nil}))
  Text("用来去掉夸张的标题。会把视频编号的加密摘要前四位发给 sponsor.ajay.app，自己改过名字的不会换。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
  Divider()
  Toggle("让聚焦搜索能找到下载过的文件",isOn:Binding(get:{m.prefs.spotlight==true},set:{m.prefs.spotlight=$0}))
  HStack{
   Text("完成后发消息到");TextField("https://…",text:Binding(get:{m.prefs.hook ?? ""},set:{m.prefs.hook=$0.isEmpty ? nil:$0;t.note=""})).accessibilityLabel(tr("完成后发消息到"))
   Button("试一下"){t.note="";Hook.send(m.prefs.hook,"Download Manager",tr("这是一条测试消息"),["event":"test"]){t.note=$0 ? "已发出":"没有发出，请检查网址"}}.disabled(Hook.url(m.prefs.hook)==nil)
  }
  if !t.note.isEmpty{Text(tr(t.note)).font(.caption)}
  Text("支持 Discord、Slack、Telegram、ntfy、Bark 和能接收 JSON 的服务。只发送文件名、大小、网站和结果。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
 }
}
