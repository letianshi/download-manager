// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import Foundation

// B 站弹⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠幕（XML）换成 ASS 字幕：滚动的从右往左，每条占一行，挤不下的不显示，免得叠在一起
enum Danmaku{
 struct Line:Equatable{var at:Double,kind:Int,size:Int,color:Int,text:String}
 private final class Reader:NSObject,XMLParserDelegate{
  var out=[Line](),now:Line?
  func parser(_ p:XMLParser,didStartElement n:String,namespaceURI:String?,qualifiedName:String?,attributes a:[String:String]){
   now=nil;guard n=="d",let v=a["p"]?.split(separator:",",omittingEmptySubsequences:false),v.count>3,let t=Double(v[0]),t>=0,t<360_000,let k=Int(v[1]),let s=Int(v[2]),let c=Int(v[3]) else{return}
   now=Line(at:t,kind:k,size:min(64,max(12,s)),color:c & 0xFFFFFF,text:"")
  }
  func parser(_ p:XMLParser,foundCharacters s:String){if (now?.text.count ?? 999)<200{now?.text+=s}}
  func parser(_ p:XMLParser,didEndElement n:String,namespaceURI:String?,qualifiedName:String?){
   guard n=="d",let l=now else{return};now=nil
   if [1,2,3,4,5,6].contains(l.kind),!l.text.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty{out.append(l)};if out.count>=200_000{p.abortParsing()}
  }
 }
 static func read(_ d:Data)->[Line]{
  guard d.count<100<<20,d.range(of:Data("<!ENTITY".utf8))==nil else{return[]}
  let p=XMLParser(data:d),r=Reader();p.delegate=r;p.parse();return r.out.sorted{$0.at<$1.at}
 }
 private static func wide(_ s:String,_ size:Double)->Double{s.unicodeScalars.reduce(0){$0+($1.value<0x2E80 ? 0.55:1)}*size}
 private static func time(_ t:Double)->String{let c=Int((t*100).rounded());return String(format:"%d:%02d:%02d.%02d",c/360000,c/6000%60,c/100%60,c%100)}
 // 画面高按⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ 1080 算，宽按视频比例
 static func ass(_ list:[Line],width:Int=1920)->String{
  let W=Double(width),high=54.0,lanes=15,roll=10.0,stay=4.0
  var last=[(at:Double,w:Double)?](repeating:nil,count:lanes),top=[Double](repeating:-1,count:lanes),low=top,out=""
  for l in list{
   let size=(Double(l.size)*1.8).rounded(),text=l.text.replacingOccurrences(of:"\\",with:"＼").replacingOccurrences(of:"{",with:"｛").replacingOccurrences(of:"}",with:"｝").components(separatedBy:.newlines).joined(separator:" "),w=wide(text,size)
   var place="",end=l.at+stay
   if l.kind>=4,l.kind<6{
    let bottom=l.kind==4,busy=bottom ? low:top
    guard let i=busy.firstIndex(where:{$0<=l.at}) else{continue}
    if bottom{low[i]=end}else{top[i]=end}
    place="\\an8\\pos(\(Int(W/2)),\(Int(bottom ? 1080-high*Double(i+1):high*Double(i))))"
   }else{
    // 前一条已⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠经完全出现，并且不会在它离开之前追上它
    let speed=(W+w)/roll
    guard let i=last.firstIndex(where:{p in guard let p else{return true};return l.at>=p.at+(p.w+30)*roll/(W+p.w) && l.at+W/speed>=p.at+roll}) else{continue}
    last[i]=(l.at,w);end=l.at+roll;let y=Int(high*Double(i)),a=Int(W),b = -Int(w.rounded(.up))
    place=l.kind==6 ? "\\move(\(b),\(y),\(a),\(y))":"\\move(\(a),\(y),\(b),\(y))"
   }
   let c=l.color,tint=c==0xFFFFFF ? "":String(format:"\\c&H%02X%02X%02X&",c & 255,c>>8 & 255,c>>16)
   out+="Dialogue: 0,\(time(l.at)),\(time(end)),D,,0,0,0,,{\(place)\(size==45 ? "":"\\fs\(Int(size))")\(tint)}\(text)\n"
  }
  return "[Script Info]\nScriptType: v4.00+\nPlayResX: \(width)\nPlayResY: 1080\nWrapStyle: 2\nScaledBorderAndShadow: yes\n\n[V4+ Styles]\nFormat: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding\nStyle: D,PingFang SC,45,&H33FFFFFF,&H33FFFFFF,&H66000000,&H66000000,0,0,0,0,100,100,0,0,1,1.5,0,7,0,0,0,1\n\n[Events]\nFormat: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text\n"+out
 }
}
// 一行一段⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠，例如 1:30-2:45。写错时返回 nil
enum Pieces{
 static func read(_ s:String)->[(Double,Double?)]?{
  var out=[(Double,Double?)]()
  for l in s.components(separatedBy:CharacterSet(charactersIn:"\n,，;；")){
   let t=l.trimmingCharacters(in:.whitespaces);if t.isEmpty{continue}
   let p=t.replacingOccurrences(of:"\\s*(-|–|—|~|～|→|\\u5230|\\s)\\s*",with:"-",options:.regularExpression).split(separator:"-",omittingEmptySubsequences:false).map(String.init)
   guard p.count==2,let r=VideoOptions.range(p[0],p[1]),r.0>0 || r.1 != nil else{return nil};out.append(r)
  }
  return out.isEmpty || out.count>200 ? nil:out
 }
}
struct MediaInfo{
 var length:Double?,wide=0,high=0,rate=30.0,video="",audio=[String]()
 init(_ f:URL,_ ffmpeg:URL){
  let t=String(decoding:FileTools.run(URL(fileURLWithPath:"/bin/sh"),["-c","exec \"$0\" -nostdin -hide_banner -i \"$1\" 2>&1",ffmpeg.path,f.path]).out,as:UTF8.self)
  if let r=t.range(of:"Duration: [0-9:.]+",options:.regularExpression){length=VideoOptions.seconds(String(t[r].dropFirst(10)))}
  let rows=t.components(separatedBy:"\n");video=rows.first{$0.contains(": Video: ") && !$0.contains("attached pic")} ?? "";audio=rows.filter{$0.contains(": Audio: ")}
  if let r=video.range(of:"[1-9][0-9]+x[1-9][0-9]+",options:.regularExpression){let p=video[r].split(separator:"x").compactMap{Int($0)};wide=p[0];high=p[1]}
  if let r=video.range(of:"[0-9.]+ fps",options:.regularExpression),let v=Double(video[r].dropLast(4)),v>0{rate=v}
  // 竖着拍的⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠视频存成横的，另记一个旋转角度
  if t.range(of:"rotation of -?90",options:.regularExpression) != nil{swap(&wide,&high)}
 }
}
extension FileTools{
 private static func bulk(_ f:URL)->Int64{((try? FileManager.default.attributesOfItem(atPath:f.path))?[.size] as? NSNumber)?.int64Value ?? 0}
 // 先在旁边⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的隐藏文件夹里做好，成功才移到位，失败不留下任何东西
 private static func beside(_ to:URL,_ work:(URL)throws->Void)throws->URL{
  let fm=FileManager.default,to=free(to),dir=to.deletingLastPathComponent().appendingPathComponent("."+UUID().uuidString);try fm.createDirectory(at:dir,withIntermediateDirectories:true);defer{try? fm.removeItem(at:dir)}
  let out=dir.appendingPathComponent("out."+to.pathExtension);try work(out);guard bulk(out)>100 else{throw Problem("转换失败，原文件已保留")}
  try fm.moveItem(at:out,to:to);return to
 }
 static func danmaku(_ page:URL,_ referer:String?,_ video:URL,_ e:Engine,_ ffmpeg:URL)throws->URL{
  let fm=FileManager.default,dir=fm.temporaryDirectory.appendingPathComponent(UUID().uuidString);try fm.createDirectory(at:dir,withIntermediateDirectories:true);defer{try? fm.removeItem(at:dir)}
  _=engine(e,["--no-playlist","--skip-download","--ignore-no-formats-error","--write-subs","--sub-langs","danmaku","--sub-format","xml","-o","s.%(ext)s"]+(referer.map{["--add-headers","Referer:"+$0]} ?? [])+["--",page.absoluteString],dir)
  let list=(try? Data(contentsOf:dir.appendingPathComponent("s.danmaku.xml"))).map(Danmaku.read) ?? [];if list.isEmpty{throw Problem("这个视频没有弹幕")}
  let i=MediaInfo(video,ffmpeg),w=i.high>0 ? max(480,min(3840,1080*i.wide/i.high)):1920
  let to=free(video.deletingPathExtension().appendingPathExtension("danmaku.ass"));try Danmaku.ass(list,width:w).write(to:to,atomically:true,encoding:.utf8);return to
 }
 static func pieces(_ f:URL,_ parts:[(Double,Double?)],_ join:Bool,_ ffmpeg:URL)throws->[URL]{
  if join || parts.count==1{return [try keep(f,parts,ffmpeg)]}
  var out=[URL]()
  do{for p in parts{out.append(try keep(f,[p],ffmpeg))}}catch{for u in out{try? FileManager.default.removeItem(at:u)};throw error}
  return out
 }
 // 按大小倒⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠推画质：先留出声音，剩下的给画面；太糊时缩小画面。做完核对，超了就再压一次。1 MB 按 100 万字节算
 static func plan(_ bytes:Double,_ long:Double,_ i:(wide:Int,high:Int,rate:Double),sound:Bool)->(video:Double,audio:Double,high:Int?,rate:Double?)?{
  let all=bytes*8*0.97/long,audio=sound ? (all>900_000 ? 128_000.0:all>300_000 ? 96_000:all>130_000 ? 48_000:32_000):0,video=all-audio
  guard video>=40_000,i.high>0,i.wide>0 else{return nil}
  let rate=video<1_500_000 ? min(30,i.rate):i.rate
  var high=min(i.high,i.wide)
  for h in [2160,1440,1080,720,540,360,240] where h<=high || h==240{high=min(high,h);if video/(Double(h)*Double(h)*Double(max(i.high,i.wide))/Double(min(i.high,i.wide))*rate)>=0.045{break}}
  return (video,audio,high<min(i.high,i.wide) ? high:nil,rate<i.rate ? rate:nil)
 }
 static func fit(_ f:URL,_ megabytes:Double,_ ffmpeg:URL)throws->URL{
  let most=megabytes*1_000_000,i=MediaInfo(f,ffmpeg)
  if Double(bulk(f))<=most{throw Problem("这个文件已经比这个大小还小")}
  guard let long=i.length,long>0.1,!i.video.isEmpty else{throw Problem("转换失败，原文件已保留")}
  guard let first=plan(most,long,(i.wide,i.high,i.rate),sound:!i.audio.isEmpty) else{throw Problem("视频太长，压不到这么小")}
  let to=f.deletingPathExtension().appendingPathExtension("mp4")
  return try beside(to){out in
   var rate=first.video
   for _ in 0..<5{
    var filter=[String]();if let h=first.high{filter.append(i.wide>=i.high ? "scale=-2:\(h)":"scale=\(h):-2")};if let r=first.rate{filter.append("fps=\(r)")};filter.append("format=yuv420p")
    let r=run(ffmpeg,["-nostdin","-v","error","-y","-i",f.path,"-map","0:V:0","-map","0:a:0?","-map_metadata","0","-vf",filter.joined(separator:","),"-c:v","h264_videotoolbox","-profile:v","high","-b:v",String(Int(rate)),"-maxrate",String(Int(rate*1.5)),"-bufsize",String(Int(rate*2)),"-g",String(Int((first.rate ?? i.rate)*5)),"-c:a","aac","-ac","2","-b:a",String(Int(first.audio)),"-movflags","+faststart",out.path],limit:12*3600)
    guard r.code==0 else{throw Problem("转换失败，原文件已保留")}
    let got=Double(bulk(out));if got<=most{return}
    rate=max(30_000,rate-(got-most*0.98)*8/long)
   }
   throw Problem("视频太长，压不到这么小")
  }
 }
}
// 歌词：从⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ LRCLIB 按歌名和歌手查找。只在用户点了或打开了自动查找时才发送歌名、歌手和时长
struct Song:Equatable{
 var title="",artist="",album="",band="",year="",track="",genre=""
 var rows:[(String,String)]{[("title",title),("artist",artist),("album",album),("album_artist",band),("date",year),("track",track),("genre",genre)]}
 // 网页标题⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠里常见的说明文字不参与查找
 static func clean(_ s:String)->String{
  s.replacingOccurrences(of:"\\s*[\\(\\[（【][^\\)\\]）】]*(official|video|audio|lyric|visuali[sz]er|\\bmv\\b|\\bhd\\b|\\b4k\\b|remaster|\\u5b8c\\u6574\\u7248|\\u9ad8\\u6e05|\\u5b98\\u65b9|\\u6b4c\\u8bcd|\\u52d5\\u614b\\u6b4c\\u8a5e)[^\\)\\]）】]*[\\)\\]）】]",with:"",options:[.regularExpression,.caseInsensitive]).trimmingCharacters(in:.whitespaces)
 }
 // 没有歌曲⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠信息时按“歌手 - 歌名”拆开文件名
 static func guess(_ tags:[String:String],_ name:String)->Song{
  var s=Song(tags)
  let from=s.title.isEmpty ? name:s.title,p=from.components(separatedBy:" - ")
  if s.artist.isEmpty || s.title.isEmpty,p.count>1{if s.artist.isEmpty{s.artist=p[0]};s.title=p.dropFirst().joined(separator:" - ")}else if s.title.isEmpty{s.title=name}
  s.title=clean(s.title);s.artist=s.artist.replacingOccurrences(of:"( - Topic|VEVO)$",with:"",options:.regularExpression);return s
 }
 struct Found:Equatable{var text:String,timed:Bool}
 // 时长要对⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠得上，优先带时间的
 static func pick(_ list:[[String:Any]],_ long:Double?)->Found?{
  let ok=list.filter{x in x["instrumental"] as? Bool != true && (long==nil || (x["duration"] as? Double).map{abs($0-long!)<=4}==true)}
  for (k,t) in [("syncedLyrics",true),("plainLyrics",false)]{for x in ok{if let s=x[k] as? String,s.utf8.count<200_000,!s.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty{return Found(text:s,timed:t)}}}
  return nil
 }
}
extension Song{
 init(_ t:[String:String]){self.init();title=t["title"] ?? "";artist=t["artist"] ?? "";album=t["album"] ?? "";band=t["album_artist"] ?? t["albumartist"] ?? "";year=t["date"] ?? t["year"] ?? "";track=t["track"] ?? t["tracknumber"] ?? "";genre=t["genre"] ?? ""}
}
struct Page{
 var title="",by="",about="",day="",kind="",id="",link="",image="",long=0.0,tags=[String](),notes=[Note]()
 struct Note:Equatable{var id:String,parent:String,by:String,text:String,likes:Int}
 init(_ o:[String:Any]){
  func s(_ k:String)->String{o[k] as? String ?? ""}
  title=s("title");by=s("uploader").isEmpty ? s("channel"):s("uploader");about=s("description");day=s("upload_date");kind=s("extractor_key").lowercased();id=s("id");link=s("webpage_url");image=s("thumbnail");long=(o["duration"] as? NSNumber)?.doubleValue ?? 0
  tags=(o["tags"] as? [String] ?? []).prefix(30).map{$0}
  notes=((o["comments"] as? [[String:Any]]) ?? []).prefix(2000).compactMap{x in guard let t=x["text"] as? String,!t.isEmpty else{return nil};return Note(id:"\(x["id"] ?? "")",parent:"\(x["parent"] ?? "root")",by:x["author"] as? String ?? "",text:t,likes:(x["like_count"] as? NSNumber)?.intValue ?? 0)}
 }
 var date:String{day.range(of:"^[0-9]{8}$",options:.regularExpression) != nil ? day.prefix(4)+"-"+day.dropFirst(4).prefix(2)+"-"+day.suffix(2):""}
 private static func safe(_ s:String)->String{String(String.UnicodeScalarView(s.unicodeScalars.filter{$0.value>=32 || $0=="\n" || $0=="\t"})).replacingOccurrences(of:"&",with:"&amp;").replacingOccurrences(of:"<",with:"&lt;").replacingOccurrences(of:">",with:"&gt;").replacingOccurrences(of:"\"",with:"&quot;")}
 // Jell⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠yfin、Kodi 和 Emby 都能读的说明文件
 var nfo:String{
  var out="<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>\n<movie>\n"
  func add(_ k:String,_ v:String,_ a:String=""){if !v.isEmpty{out+=" <\(k)\(a)>\(Self.safe(v))</\(k)>\n"}}
  add("title",title);add("plot",about);add("premiered",date);add("year",String(date.prefix(4)));if long>=30{add("runtime",String(Int((long/60).rounded(.up))))}
  add("studio",by);for t in tags{add("tag",t)};if !id.isEmpty{add("uniqueid",id," type=\"\(Self.safe(kind.isEmpty ? "web":kind))\" default=\"true\"")}
  return out+"</movie>\n"
 }
 // 简介和评⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠论存成普通文本，回复缩进排在原评论下面
 func text(_ comments:Bool)->String{
  var out=[title,[by,date].filter{!$0.isEmpty}.joined(separator:"  "),link].filter{!$0.isEmpty}.joined(separator:"\n")+"\n\n"+about+"\n"
  guard comments,!notes.isEmpty else{return out}
  func put(_ n:Note,_ pad:String){out+="\n"+pad+n.by+(n.likes>0 ? "  ♥ \(n.likes)":"")+"\n"+n.text.components(separatedBy:.newlines).map{pad+$0}.joined(separator:"\n")+"\n"}
  let known=Set(notes.map(\.id)),under=Dictionary(grouping:notes,by:{$0.parent});out+="\n————————————\n"
  for n in notes where n.parent=="root" || !known.contains(n.parent){put(n,"");for r in under[n.id] ?? [] where r.id != n.id{put(r,"    ")}}
  return out
 }
}
extension FileTools{
 private static let two=DispatchSemaphore(value:2)
 static func tags(_ f:URL,_ ffmpeg:URL)->[String:String]{
  let t=String(decoding:run(URL(fileURLWithPath:"/bin/sh"),["-c","exec \"$0\" -nostdin -hide_banner -i \"$1\" 2>&1",ffmpeg.path,f.path]).out,as:UTF8.self);var out=[String:String]()
  for l in t.components(separatedBy:"\n"){
   if l.contains("Stream #"),l.contains("Video:"){break}
   if let r=l.range(of:"^\\s+(title|artist|album|album_artist|albumartist|date|year|track|tracknumber|genre)\\s*: ",options:[.regularExpression,.caseInsensitive]){let k=l[r].lowercased().trimmingCharacters(in:CharacterSet(charactersIn:": "));if out[k]==nil{out[k]=String(l[r.upperBound...])}}
  }
  return out
 }
 // 改歌名、⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠歌手、专辑和封面：声音和画面原样保留，换好后替换原文件
 static func retag(_ f:URL,_ s:Song,_ image:URL?,_ ffmpeg:URL)throws{
  let fm=FileManager.default,ext=f.pathExtension.lowercased(),dir=f.deletingLastPathComponent().appendingPathComponent("."+UUID().uuidString),out=dir.appendingPathComponent("out."+f.pathExtension),art=dir.appendingPathComponent("a.jpg"),bad=Problem("转换失败，原文件已保留")
  if image != nil,!["mp3","m4a","flac","mp4","m4v","mov"].contains(ext){throw Problem("这种格式不能放封面")}
  try fm.createDirectory(at:dir,withIntermediateDirectories:true);defer{try? fm.removeItem(at:dir)}
  var args=["-nostdin","-v","error","-y","-i",f.path]
  if let image{
   guard run(URL(fileURLWithPath:"/usr/bin/sips"),["-s","format","jpeg","-Z","1400",image.path,"--out",art.path],limit:60).code==0,bulk(art)>100 else{throw Problem("无法读取这个文件")}
   args+=["-i",art.path,"-map","0:V?","-map","0:a","-map","0:s?","-map","1:v"]
  }else{args+=["-map","0"]}
  args+=["-c","copy","-map_metadata","0"]
  for (k,v) in s.rows{args+=["-metadata",k+"="+v];if ["opus","ogg","oga"].contains(ext){args+=["-metadata:s:a:0",k+"="+v]}}
  if image != nil{let n=MediaInfo(f,ffmpeg).video.isEmpty ? 0:1;args+=["-disposition:v:\(n)","attached_pic"]}
  if ext=="mp3"{args+=["-id3v2_version","3"]};if ["mp4","m4v","mov","m4a"].contains(ext){args+=["-movflags","+faststart"]}
  guard run(ffmpeg,args+[out.path]).code==0,bulk(out)>bulk(f)/2 else{throw bad}
  guard (try? fm.replaceItemAt(f,withItemAt:out)) != nil else{throw bad}
 }
 // 统一音量⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠到 -14 LUFS（各大音乐网站常用的响度）：先量一遍，再整体调整。画面不变，声音会重新编码
 static func level(_ f:URL,_ ffmpeg:URL)throws->URL{
  two.wait();defer{two.signal()}
  let aim="loudnorm=I=-14:TP=-1:LRA=11",ext=f.pathExtension.lowercased(),info=MediaInfo(f,ffmpeg);if info.audio.isEmpty{throw Problem("没有可保存的声音")}
  let t=String(decoding:run(URL(fileURLWithPath:"/bin/sh"),["-c","exec \"$0\" -nostdin -hide_banner -i \"$1\" -map 0:a:0 -af \"$2:print_format=json\" -f null - 2>&1",ffmpeg.path,f.path,aim]).out,as:UTF8.self)
  guard let a=t.range(of:"{",options:.backwards),let b=t.range(of:"}",options:.backwards),a.lowerBound<b.lowerBound,let m=(try? JSONSerialization.jsonObject(with:Data(t[a.lowerBound..<b.upperBound].utf8))) as? [String:String],
   let i=m["input_i"].flatMap(Double.init),i.isFinite,i > -70,let tp=m["input_tp"],let lra=m["input_lra"],let th=m["input_thresh"],let off=m["target_offset"] else{throw Problem("没有可保存的声音")}
  let hz=info.audio[0].range(of:"[0-9]+ Hz",options:.regularExpression).flatMap{Int(info.audio[0][$0].dropLast(3))} ?? 48000,film = !info.video.isEmpty,kind=film ? (["mov","mkv"].contains(ext) ? ext:"mp4"):["mp3","flac"].contains(ext) ? ext:"m4a"
  let codec=["mp3":["-c:a","libmp3lame","-q:a","0"],"flac":["-c:a","flac"]][kind] ?? ["-c:a","aac","-b:a","256k"]
  let to=f.deletingLastPathComponent().appendingPathComponent(f.deletingPathExtension().lastPathComponent+"-1."+kind)
  return try beside(to){out in
   let r=run(ffmpeg,["-nostdin","-v","error","-y","-i",f.path]+(film ? ["-map","0:V:0"]:["-map","0:v?"])+["-map","0:a:0","-map_metadata","0","-c:v","copy","-af",aim+":measured_I=\(i):measured_TP=\(tp):measured_LRA=\(lra):measured_thresh=\(th):offset=\(off):linear=true","-ar",String(min(48000,hz))]+codec+(film ? []:["-disposition:v","attached_pic"])+(["mp4","mov","m4a"].contains(kind) ? ["-movflags","+faststart"]:[])+[out.path])
   guard r.code==0 else{throw Problem("转换失败，原文件已保留")}
  }
 }
 static func page(_ u:URL,_ referer:String?,_ comments:Bool,_ e:Engine)throws->Page{
  let r=engine(e,["--no-playlist","--skip-download","--ignore-no-formats-error"]+(comments ? ["--write-comments","--extractor-args","youtube:max_comments=500,all,100,10"]:[])+(referer.map{["--add-headers","Referer:"+$0]} ?? [])+["--print","%(.{id,title,uploader,channel,description,upload_date,extractor_key,webpage_url,thumbnail,duration,tags,comments})j","--",u.absoluteString],FileManager.default.temporaryDirectory)
  guard let l=r.out.split(separator:10).last,let o=(try? JSONSerialization.jsonObject(with:Data(l))) as? [String:Any],!(o["title"] as? String ?? "").isEmpty else{throw Problem("没有取到视频说明")}
  return Page(o)
 }
 private static func fetch(_ u:URL,_ most:Int)->Data?{
  var q=URLRequest(url:u,timeoutInterval:20);q.setValue("DownloadManager",forHTTPHeaderField:"User-Agent")
  let done=DispatchSemaphore(value:0),s=URLSession(configuration:.ephemeral);var out:Data?
  s.dataTask(with:q){d,r,_ in if (r as? HTTPURLResponse)?.statusCode==200,let d,d.count<=most{out=d};done.signal()}.resume();done.wait();s.finishTasksAndInvalidate();return out
 }
 static func nfo(_ p:Page,_ f:URL)throws->[URL]{
  let base=f.deletingPathExtension(),to=base.appendingPathExtension("nfo");if FileManager.default.fileExists(atPath:to.path){throw Problem("已经有同名的 NFO 文件")};try p.nfo.write(to:to,atomically:true,encoding:.utf8);var out=[to]
  // 系统不让⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠应用取 http 图片；有的网站仍给 http 网址，但同一张图也有 https
  if let u=URL(string:p.image.hasPrefix("http://") ? "https"+p.image.dropFirst(4):p.image),["http","https"].contains(u.scheme ?? ""),let d=fetch(u,20<<20){
   let fm=FileManager.default,raw=fm.temporaryDirectory.appendingPathComponent(UUID().uuidString);defer{try? fm.removeItem(at:raw)}
   let art=f.deletingLastPathComponent().appendingPathComponent(base.lastPathComponent+"-poster.jpg")
   if (try? d.write(to:raw)) != nil,run(URL(fileURLWithPath:"/usr/bin/sips"),["-s","format","jpeg",raw.path,"--out",art.path],limit:60).code==0{out.append(art)}
  }
  return out
 }
 static func words(_ p:Page,_ comments:Bool,_ f:URL)throws->URL{
  if comments,p.notes.isEmpty{throw Problem("没有取到评论")}
  let to=free(f.deletingPathExtension().appendingPathExtension("txt"));try p.text(comments).write(to:to,atomically:true,encoding:.utf8);return to
 }
 static var lyricSite=URL(string:"https://lrclib.net/api/search")!
 static func lyrics(_ f:URL,_ name:String,_ ffmpeg:URL)throws->URL{
  let s=Song.guess(tags(f,ffmpeg),name);var c=URLComponents(url:lyricSite,resolvingAgainstBaseURL:false)!
  c.queryItems=[URLQueryItem(name:"track_name",value:s.title)]+(s.artist.isEmpty ? []:[URLQueryItem(name:"artist_name",value:s.artist)])
  c.percentEncodedQuery=c.percentEncodedQuery?.replacingOccurrences(of:"+",with:"%2B")
  guard let u=c.url,let d=fetch(u,8<<20),let l=(try? JSONSerialization.jsonObject(with:d)) as? [[String:Any]] else{throw Problem("连接失败，请稍后再试")}
  guard let w=Song.pick(l,length(f,ffmpeg)) else{throw Problem("没有找到歌词")}
  let to=free(f.deletingPathExtension().appendingPathExtension(w.timed ? "lrc":"txt"));try (w.text+"\n").write(to:to,atomically:true,encoding:.utf8);return to
 }
}
