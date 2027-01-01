// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import Foundation
import CryptoKit

// 视频下载⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠时的可选项。时间可写成 90、1:30 或 1:02:03
struct VideoOptions:Codable,Hashable{
 var from="",to="",lang="",cover=false,cap:Int?,sound:String?,codec:String?,wait:Bool?
 // 字幕语言⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠；直播：录够多久停、多久分一个文件、只留最近多久（秒）
 var subs:String?,stop:Int?,split:Int?,last:Int?
 // 正在直播⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠时从头录起（网站保留了回看时）
 var start:Bool?
 static func codes(_ s:String)->[String]{s.split(whereSeparator:{", ，、".contains($0)}).map(String.init)}
 static func fits(_ s:String)->Bool{codes(s).count<=8 && codes(s).allSatisfy{$0.range(of:"^[A-Za-z]{2,3}(-[A-Za-z0-9]{2,8})*$",options:.regularExpression) != nil}}
 // 填了几种⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠语言，或填 all，就保留几条音轨
 var several:Bool{Self.codes(lang).count>1 || Self.codes(lang).first?.lowercased()=="all"}
 // 存成常用⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠设置时不带时间段和预约
 var habit:VideoOptions{var v=self;v.from="";v.to="";v.wait=nil;return v}
 static func seconds(_ s:String)->Double?{
  let p=s.trimmingCharacters(in:.whitespaces).split(separator:":",omittingEmptySubsequences:false).map(String.init)
  guard (1...3).contains(p.count),p.allSatisfy({!$0.isEmpty && $0.allSatisfy{"0123456789.".contains($0)}}) else{return nil}
  var t=0.0;for x in p{guard let v=Double(x) else{return nil};t=t*60+v}
  return t
 }
 // nil ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠表示写法不对；两边都空表示整段
 static func range(_ a:String,_ b:String)->(Double,Double?)?{
  let a=a.trimmingCharacters(in:.whitespaces),b=b.trimmingCharacters(in:.whitespaces)
  guard let x=a.isEmpty ? 0:seconds(a) else{return nil}
  if b.isEmpty{return (x,nil)}
  guard let y=seconds(b),y>x else{return nil};return (x,y)
 }
 var valid:Bool{Self.range(from,to) != nil && Self.fits(lang) && Self.fits(subs ?? "")}
 var empty:Bool{self==Self()}
 func args(_ height:Int?)->[String]{
  var out=[String]()
  if let (a,b)=Self.range(from,to),a>0 || b != nil{out+=["--download-sections","*\(a)-"+(b.map{"\($0)"} ?? "inf")]}
  let every=Self.codes(lang),lang=every.first{$0.lowercased() != "all"} ?? ""
  if let sound,["mp3","m4a","flac","opus"].contains(sound){
   let a=["m4a":"ba[ext=m4a]/ba/b","opus":"ba[acodec^=opus]/ba/b"][sound] ?? "ba/b";out+=["-f",(lang.isEmpty ? "":"ba[language^=\(lang)]/")+a]
  }else if several{
   out+=["--audio-multistreams","--embed-metadata","-f","FLUXAUDIO:\(height ?? 0):"+every.joined(separator:",").lowercased()]
  }else if !lang.isEmpty{
   let h=height.map{"[height=\($0)]"} ?? "",l="ba[language^=\(lang)]"
   out+=["-f","bv\(h)+\(l)/b\(h)[language^=\(lang)]/bv\(h)+ba/b\(h)/bv\(h)"]
  }
  // 指定的编⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠码排在清晰度前面：没有这种编码时才用别的
  let sort=(sound==nil ? codec.flatMap{["h264":"vcodec:h264","hevc":"vcodec:h265","av1":"vcodec:av01"][$0]}.map{[$0]} ?? []:[])+(height==nil ? cap.map{["res:\($0)"]} ?? []:[])
  if !sort.isEmpty{out+=["-S",sort.joined(separator:",")]}
  if sound==nil,let s=subs.map(Self.codes),!s.isEmpty{out+=["--write-subs","--embed-subs","--sub-langs",(s.map{$0.lowercased()=="all" ? "all":$0+".*"}+["-live_chat","-danmaku"]).joined(separator:",")]}
  if start==true{out+=["--live-from-start","--skip-unavailable-fragments"]}
  if cover{out+=["--embed-chapters","--embed-metadata","--write-thumbnail","--convert-thumbnails","jpg"]}
  return out
 }
}
extension FileTools{
 private static func made(_ f:URL)->Bool{((try? FileManager.default.attributesOfItem(atPath:f.path)[.size] as? Int) ?? 0)>1000}
 // 封面作为⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠附图写入，失败时保留原视频
 static func cover(_ video:URL,_ image:URL,_ ffmpeg:URL){
  let ext=video.pathExtension.lowercased(),tmp=video.deletingLastPathComponent().appendingPathComponent("cover."+ext),song=["mp3","m4a","flac"].contains(ext)
  let r=run(ffmpeg,["-nostdin","-v","error","-y","-i",video.path,"-i",image.path,"-map","0","-map","1","-c","copy"]+(song ? ["-disposition:v:0","attached_pic"]:["-disposition:v:1","attached_pic"])+(ext=="mp3" ? ["-id3v2_version","3"]:ext=="flac" ? []:["-movflags","+faststart"])+[tmp.path])
  if r.code==0,made(tmp){try? FileManager.default.removeItem(at:video);try? FileManager.default.moveItem(at:tmp,to:video)}else{try? FileManager.default.removeItem(at:tmp)}
 }
 static func length(_ f:URL,_ ffmpeg:URL)->Double?{
  let t=String(decoding:run(URL(fileURLWithPath:"/bin/sh"),["-c","exec \"$0\" -nostdin -hide_banner -i \"$1\" 2>&1",ffmpeg.path,f.path]).out,as:UTF8.self)
  guard let r=t.range(of:"Duration: [0-9:.]+",options:.regularExpression) else{return nil}
  return VideoOptions.seconds(String(t[r].dropFirst(10)))
 }
 // 保留若干⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠时间段，另存为新文件。不重新编码，所以每段会从前面最近的关键帧开始
 static func keep(_ f:URL,_ parts:[(Double,Double?)],_ ffmpeg:URL)throws->URL{
  let fm=FileManager.default,ext=f.pathExtension.isEmpty ? "mp4":f.pathExtension
  let to=free(f.deletingLastPathComponent().appendingPathComponent(f.deletingPathExtension().lastPathComponent+"-1."+ext)),dir=to.deletingLastPathComponent().appendingPathComponent("."+UUID().uuidString)
  try fm.createDirectory(at:dir,withIntermediateDirectories:true);defer{try? fm.removeItem(at:dir)}
  var list="";let end=length(f,ffmpeg)
  for (i,p) in parts.enumerated() where end==nil || p.0<end!-0.3{
   let one=dir.appendingPathComponent("\(i).\(ext)")
   let r=run(ffmpeg,["-nostdin","-v","error","-y","-ss","\(p.0)"]+(p.1.map{["-t","\($0-p.0)"]} ?? [])+["-i",f.path,"-map","0:v?","-map","0:a?","-map","0:s?","-c","copy","-avoid_negative_ts","make_zero",one.path])
   guard r.code==0 else{throw Problem("无法截取，请检查时间")}
   if made(one){list+="file '\(i).\(ext)'\n"}
  }
  guard !list.isEmpty else{throw Problem("无法截取，请检查时间")}
  let index=dir.appendingPathComponent("list"),out=dir.appendingPathComponent("out."+ext);try list.write(to:index,atomically:true,encoding:.utf8)
  let r=run(ffmpeg,["-nostdin","-v","error","-y","-f","concat","-safe","0","-i",index.path,"-map","0","-c","copy"]+(["mp4","m4v","mov"].contains(ext.lowercased()) ? ["-movflags","+faststart"]:[])+[out.path])
  guard r.code==0,made(out) else{throw Problem("无法截取，请检查时间")}
  if size(of:f,"com.apple.quarantine")>0{mark(out,read(f,"com.apple.quarantine"))}
  try fm.moveItem(at:out,to:to);return to
 }
 private static func size(of f:URL,_ k:String)->Int{getxattr(f.path,k,nil,0,0,0)}
 private static func read(_ f:URL,_ k:String)->[UInt8]{var b=[UInt8](repeating:0,count:max(0,size(of:f,k)));_=getxattr(f.path,k,&b,b.count,0,0);return b}
 static func youtube(_ u:URL)->String?{
  guard let h=u.host?.lowercased(),h=="youtu.be" || h=="youtube.com" || h.hasSuffix(".youtube.com") else{return nil}
  let v=h=="youtu.be" ? u.lastPathComponent:u.path.hasPrefix("/shorts/") ? u.lastPathComponent:URLComponents(url:u,resolvingAgainstBaseURL:false)?.queryItems?.first{$0.name=="v"}?.value ?? ""
  return v.range(of:"^[A-Za-z0-9_-]{11}$",options:.regularExpression) != nil ? v:nil
 }
 // 标记的广⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠告段 → 要保留的段
 static func rest(_ skip:[(Double,Double)])->[(Double,Double?)]{
  var at=0.0,out=[(Double,Double?)]()
  for (a,b) in skip.sorted(by:{$0.0<$1.0}) where b>at{if a>at+0.5{out.append((at,a))};at=max(at,b)}
  out.append((at,nil));return out
 }
 // Spon⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠sorBlock：只发送视频编号哈希的前 4 位，对方无法确定是哪个视频
 static func sponsors(_ id:String)throws->[(Double,Double)]{
  let hash=SHA256.hash(data:Data(id.utf8)).map{String(format:"%02x",$0)}.joined()
  let u=URL(string:"https://sponsor.ajay.app/api/skipSegments/"+hash.prefix(4)+"?categories=%5B%22sponsor%22%5D")!
  let done=DispatchSemaphore(value:0);var body:Data?,code=0
  let s=URLSession(configuration:.ephemeral);s.dataTask(with:URLRequest(url:u,timeoutInterval:20)){d,r,_ in body=d;code=(r as? HTTPURLResponse)?.statusCode ?? 0;done.signal()}.resume();done.wait();s.finishTasksAndInvalidate()
  guard code==200 || code==404 else{throw Problem("连接失败，请稍后再试")}
  let all=(body.flatMap{try? JSONSerialization.jsonObject(with:$0)} as? [[String:Any]]) ?? []
  let segments=all.first{$0["videoID"] as? String==id}?["segments"] as? [[String:Any]] ?? []
  let out=segments.compactMap{x->(Double,Double)? in guard x["actionType"] as? String=="skip",let p=x["segment"] as? [Double],p.count==2,p[1]>p[0] else{return nil};return (p[0],p[1])}
  if out.isEmpty{throw Problem("这个视频没有标记的广告片段")}
  return out
 }
}
extension FileTools{
 private static func about(_ f:URL,_ ffmpeg:URL)->String{String(decoding:run(URL(fileURLWithPath:"/bin/sh"),["-c","exec \"$0\" -nostdin -hide_banner -i \"$1\" 2>&1",ffmpeg.path,f.path]).out,as:UTF8.self)}
 private static func filled(_ f:URL)->Bool{((try? FileManager.default.attributesOfItem(atPath:f.path)[.size] as? Int) ?? 0)>500}
 // 下到的只⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠有声音（音乐、播客网站）时该用的格式；有画面就返回 nil
 static func voice(_ f:URL,_ ffmpeg:URL)->String?{
  let t=about(f,ffmpeg);guard !t.contains(": Video: "),let r=t.range(of:": Audio: [a-z0-9]+",options:.regularExpression) else{return nil}
  let c=String(t[r].dropFirst(9));return ["mp3","flac","opus"].contains(c) ? c:"m4a"
 }
 static func sound(_ kind:String,_ f:URL,_ ffmpeg:URL)throws->URL{
  switch kind{case "mp3":return try mp3(f,ffmpeg);case "flac","opus":return try other(kind,f,ffmpeg);default:return try audio(f,ffmpeg)}
 }
 // FLAC⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ 不再损失音质，但补不回原来已经丢掉的部分。Opus 能原样取出就不转换，否则用 macOS 自带的编码器
 private static func other(_ kind:String,_ f:URL,_ ffmpeg:URL)throws->URL{
  let fm=FileManager.default,to=free(f.deletingPathExtension().appendingPathExtension(kind)),dir=to.deletingLastPathComponent().appendingPathComponent("."+UUID().uuidString),out=dir.appendingPathComponent("out."+kind),bad=Problem("没有可保存的声音")
  try fm.createDirectory(at:dir,withIntermediateDirectories:true);defer{try? fm.removeItem(at:dir)}
  let first=about(f,ffmpeg).components(separatedBy:"\n").first{$0.contains(": Audio: ")} ?? "",same=first.contains("Audio: "+kind)
  let take={(codec:[String],more:[String]) in run(ffmpeg,["-nostdin","-v","error","-y","-i",f.path]+more+["-map",more.isEmpty ? "0:a:0":"1:a:0","-vn","-map_metadata","0","-c:a"]+codec+[out.path]).code==0}
  if kind=="flac" || same{guard take([same ? "copy":"flac"],[]),filled(out) else{throw bad}}
  else{
   let wav=dir.appendingPathComponent("a.wav"),caf=dir.appendingPathComponent("a.caf")
   guard run(ffmpeg,["-nostdin","-v","error","-y","-i",f.path,"-map","0:a:0","-vn","-ac","2","-ar","48000","-c:a","pcm_s16le",wav.path]).code==0,
    run(URL(fileURLWithPath:"/usr/bin/afconvert"),["-f","caff","-d","opus","-b","128000",wav.path,caf.path]).code==0,take(["copy"],["-i",caf.path]),filled(out) else{throw bad}
  }
  try fm.moveItem(at:out,to:to);return to
 }
 // 章节：先⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠看文件里有没有，没有再问视频网页
 static func chapters(_ f:URL,_ ffmpeg:URL)->[(Double,Double,String)]{
  var out=[(Double,Double,String)]()
  for l in about(f,ffmpeg).components(separatedBy:"\n"){
   if let r=l.range(of:"Chapter #[0-9:]+: start [0-9.]+, end [0-9.]+",options:.regularExpression){let n=l[r].components(separatedBy:" ").map{$0.trimmingCharacters(in:CharacterSet(charactersIn:","))};if n.count==6,let a=Double(n[3]),let b=Double(n[5]){out.append((a,b,""))}}
   else if l.contains("Stream #"){if !out.isEmpty{break}}
   else if !out.isEmpty,out[out.count-1].2.isEmpty,let r=l.range(of:"^\\s+title\\s+: ",options:.regularExpression){out[out.count-1].2=String(l[r.upperBound...])}
  }
  return out.filter{$0.1-$0.0>0.5}
 }
 static func chapters(_ page:URL,_ e:Engine)->[(Double,Double,String)]{
  let r=engine(e,["--no-playlist","--skip-download","--print","%(chapters)j","--",page.absoluteString],FileManager.default.temporaryDirectory)
  return ((try? JSONSerialization.jsonObject(with:r.out)) as? [[String:Any]] ?? []).compactMap{x in guard let a=x["start_time"] as? Double,let b=x["end_time"] as? Double,b-a>0.5 else{return nil};return (a,b,x["title"] as? String ?? "")}
 }
 static func plain(_ s:String)->String{String(s.components(separatedBy:CharacterSet(charactersIn:"/:\\").union(.controlCharacters)).joined(separator:"_").trimmingCharacters(in:.whitespaces.union(CharacterSet(charactersIn:"."))).prefix(60))}
 static func split(_ f:URL,_ list:[(Double,Double,String)],_ ffmpeg:URL)throws->URL{
  let fm=FileManager.default,base=f.deletingPathExtension(),ext=f.pathExtension
  guard list.count>1 else{throw Problem("这个文件没有章节")}
  let to=free(ext.isEmpty ? base.appendingPathExtension("chapters"):base),tmp=to.deletingLastPathComponent().appendingPathComponent("."+UUID().uuidString)
  try fm.createDirectory(at:tmp,withIntermediateDirectories:true);defer{try? fm.removeItem(at:tmp)}
  let wide=String(list.count).count
  for (i,c) in list.enumerated(){
   let t=plain(c.2),n=String(repeating:"0",count:max(0,max(2,wide)-String(i+1).count))+String(i+1)+(t.isEmpty ? "":" "+t)
   let r=run(ffmpeg,["-nostdin","-v","error","-y","-ss","\(c.0)","-t","\(c.1-c.0)","-i",f.path,"-map","0:V?","-map","0:a?","-map_chapters","-1","-metadata","title="+c.2,"-metadata","track=\(i+1)/\(list.count)","-c","copy","-avoid_negative_ts","make_zero",tmp.appendingPathComponent(n+(ext.isEmpty ? "":"."+ext)).path])
   guard r.code==0 else{throw Problem("无法截取，请检查时间")}
  }
  let n=getxattr(f.path,"com.apple.quarantine",nil,0,0,0);if n>0{var b=[UInt8](repeating:0,count:n);if getxattr(f.path,"com.apple.quarantine",&b,n,0,0)==n{mark(tmp,b)}}
  try fm.moveItem(at:tmp,to:to);return to
 }
}
