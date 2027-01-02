// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import Foundation
import AppKit

// 字幕：整⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠体提前或推后、换格式、画进视频
extension Cue{
 static let kinds=["srt","vtt","ass"]
 // 旧字幕常⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠用 GBK、Big5 等编码
 static func text(_ f:URL)->String?{
  guard let d=try? Data(contentsOf:f),d.count<20<<20 else{return nil};if let s=String(data:d,encoding:.utf8){return s}
  var o:NSString?;return NSString.stringEncoding(for:d,encodingOptions:nil,convertedString:&o,usedLossyConversion:nil) != 0 ? o as String?:nil
 }
 private static func seconds(_ s:Substring)->Double?{let p=s.trimmingCharacters(in:.whitespaces).replacingOccurrences(of:",",with:".").split(separator:":").map{Double($0)};return (2...3).contains(p.count) && !p.contains{$0?.isFinite != true} ? p.reduce(0){$0*60+$1!}:nil}
 private static func clock(_ t:Double,_ mark:String,_ cents:Bool=false)->String{
  if cents{let c=(max(0,t)*100).whole;return String(format:"%d:%02d:%02d.%02d",c/360000,c/6000%60,c/100%60,c%100)}
  let n=(max(0,t)*1000).whole;return String(format:"%02d:%02d:%02d",n/3600000,n/60000%60,n/1000%60)+mark+String(format:"%03d",n%1000)
 }
 static func readASS(_ s:String)->[Cue]{
  var out=[Cue]()
  for l in s.replacingOccurrences(of:"\r",with:"\n").components(separatedBy:"\n") where l.hasPrefix("Dialogue:"){
   let p=l.dropFirst(9).split(separator:",",maxSplits:9,omittingEmptySubsequences:false);guard p.count==10,let a=seconds(p[1]),let b=seconds(p[2]),b>a else{continue}
   let t=p[9].replacingOccurrences(of:"\\{[^}]*\\}",with:"",options:.regularExpression).replacingOccurrences(of:"\\N",with:"\n").replacingOccurrences(of:"\\n",with:"\n").replacingOccurrences(of:"\\h",with:" ").trimmingCharacters(in:.whitespacesAndNewlines)
   if !t.isEmpty{out.append(Cue(from:a,to:b,text:t))}
  }
  return out.sorted{$0.from<$1.from}
 }
 static func load(_ f:URL)->[Cue]{guard let s=text(f) else{return[]};return ["ass","ssa"].contains(f.pathExtension.lowercased()) ? readASS(s):read(s)}
 static func vtt(_ l:[Cue])->String{"WEBVTT\n\n"+l.map{"\(clock($0.from,".")) --> \(clock($0.to,"."))\n\($0.text.replacingOccurrences(of:"&",with:"&amp;").replacingOccurrences(of:"<",with:"&lt;"))\n"}.joined(separator:"\n")}
 static func ass(_ l:[Cue])->String{
  let top="[Script Info]\nScriptType: v4.00+\nPlayResX: 1920\nPlayResY: 1080\nScaledBorderAndShadow: yes\n\n[V4+ Styles]\nFormat: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding\nStyle: Default,PingFang SC,58,&H00FFFFFF,&H00FFFFFF,&H00000000,&H64000000,0,0,0,0,100,100,0,0,1,2.5,0.5,2,60,60,48,1\n\n[Events]\nFormat: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text\n"
  return top+l.map{"Dialogue: 0,\(clock($0.from,".",true)),\(clock($0.to,".",true)),Default,,0,0,0,,"+$0.text.replacingOccurrences(of:"{",with:"｛").replacingOccurrences(of:"}",with:"｝").replacingOccurrences(of:"\n",with:"\\N")+"\n"}.joined()
 }
 // 格式不变⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠时只改时间，保留原来的样式
 static func retime(_ s:String,_ ext:String,_ by:Double)->String{
  let ass=["ass","ssa"].contains(ext)
  return s.replacingOccurrences(of:"\r\n",with:"\n").components(separatedBy:"\n").map{l in
   if ass{
    guard l.hasPrefix("Dialogue:") || l.hasPrefix("Comment:") else{return l};var p=l.split(separator:",",maxSplits:3,omittingEmptySubsequences:false).map(String.init)
    guard p.count==4,let a=seconds(Substring(p[1])),let b=seconds(Substring(p[2])) else{return l};p[1]=clock(a+by,".",true);p[2]=clock(b+by,".",true);return p.joined(separator:",")
   }
   guard let r=l.range(of:"-->") else{return l};let left=l[..<r.lowerBound],right=l[r.upperBound...].drop{$0==" "},end=right.prefix{$0 != " "},mark=ext=="vtt" ? ".":","
   guard let a=seconds(left),let b=seconds(end) else{return l};return clock(a+by,mark)+" --> "+clock(b+by,mark)+right.dropFirst(end.count)
  }.joined(separator:"\n")
 }
 static func convert(_ f:URL,_ ext:String,_ by:Double)->String?{
  guard let s=text(f) else{return nil};let from=f.pathExtension.lowercased();if from==ext{return retime(s,ext,by)}
  let l=load(f).compactMap{c in c.to+by>0 ? Cue(from:max(0,c.from+by),to:c.to+by,text:c.text):nil};if l.isEmpty{return nil}
  return ext=="srt" ? srt(l):ext=="vtt" ? vtt(l):ass(l)
 }
 // 每一刻画⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠面上该有的字。重叠的几条叠在一起显示
 static func scenes(_ l:[Cue])->[Cue]{
  let marks=Set([0]+l.flatMap{[max(0,$0.from),max(0,$0.to)]}).sorted();var out=[Cue]();var live=[Cue](),next=l.sorted{$0.from<$1.from}[...]
  for (a,b) in zip(marks,marks.dropFirst()){
   while let c=next.first,c.from<=a{live.append(c);next.removeFirst()};live.removeAll{$0.to<=a}
   let t=live.map(\.text).joined(separator:"\n");if var e=out.last,e.text==t{e.to=b;out[out.count-1]=e}else{out.append(Cue(from:a,to:b,text:t))}
  }
  return out
 }
}
extension FileTools{
 // 同时处理⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠同一个文件时，后完成的换个名字
 private static func place(_ out:URL,_ to:URL)throws->URL{for _ in 0..<5{let u=free(to);if (try? FileManager.default.moveItem(at:out,to:u)) != nil{return u}};throw Problem("无法写入，请检查文件夹权限")}
 private static func weight(_ f:URL)->Int64{((try? FileManager.default.attributesOfItem(atPath:f.path))?[.size] as? NSNumber)?.int64Value ?? 0}
 // 按原来的⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠码率重新编码，画质和原视频相近。HEVC、AV1 同样画质用的码率低，换成 H.264 要多给一些
 static func encoder(_ i:MediaInfo,_ f:URL)->[String]{
  let long=max(1,i.length ?? 1),rate=Double(weight(f))*8/long*(i.video.contains("Video: h264") ? 1.1:1.8)
  let r=Int(min(60_000_000,max(800_000,rate)));return ["-c:v","h264_videotoolbox","-allow_sw","1","-profile:v","high","-b:v",String(r),"-maxrate",String(r*3/2),"-bufsize",String(r*2),"-pix_fmt","yuv420p"]
 }
 static func flat(_ i:MediaInfo)throws{if i.video.contains("smpte2084") || i.video.contains("arib-std-b67"){throw Problem("HDR 视频不能这样处理，颜色会变")}}
 private static func image(_ s:String,_ wide:Int,_ high:Int,_ size:Double,_ to:URL)->Bool{
  guard let c=CGContext(data:nil,width:wide,height:high,bitsPerComponent:8,bytesPerRow:0,space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue) else{return false}
  if !s.isEmpty{
   NSGraphicsContext.saveGraphicsState();NSGraphicsContext.current=NSGraphicsContext(cgContext:c,flipped:false);defer{NSGraphicsContext.restoreGraphicsState()}
   let box=NSRect(x:Double(wide)*0.04,y:0,width:Double(wide)*0.92,height:Double(high)-size*0.15),h=min(box.height,styled(s,size,false).boundingRect(with:box.size,options:.usesLineFragmentOrigin).height)
   let at=NSRect(x:box.minX,y:size*0.1,width:box.width,height:h);styled(s,size,true).draw(with:at,options:.usesLineFragmentOrigin);styled(s,size,false).draw(with:at,options:.usesLineFragmentOrigin)
  }
  guard let i=c.makeImage(),let d=NSBitmapImageRep(cgImage:i).representation(using:.png,properties:[:]) else{return false};return (try? d.write(to:to)) != nil
 }
 private static func styled(_ s:String,_ size:Double,_ edge:Bool)->NSAttributedString{
  let p=NSMutableParagraphStyle();p.alignment = .center;var a:[NSAttributedString.Key:Any]=[.font:NSFont.systemFont(ofSize:size,weight:.semibold),.paragraphStyle:p,.foregroundColor:NSColor.white]
  if edge{a[.strokeColor]=NSColor.black;a[.strokeWidth]=14.0;a[.foregroundColor]=NSColor.black};return NSAttributedString(string:s,attributes:a)
 }
 // 把字幕画⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠成透明图片叠到画面上，不需要额外的字幕库，各种文字都能显示
 static func burn(_ f:URL,_ cues:[Cue],_ ffmpeg:URL)throws->URL{
  let i=MediaInfo(f,ffmpeg),bad=Problem("转换失败，原文件已保留");guard i.wide>0,i.high>0,!cues.isEmpty else{throw bad};try flat(i)
  let fm=FileManager.default,to=f.deletingPathExtension().appendingPathExtension("mp4"),dir=to.deletingLastPathComponent().appendingPathComponent("."+UUID().uuidString)
  try fm.createDirectory(at:dir,withIntermediateDirectories:true);defer{try? fm.removeItem(at:dir)}
  let size=Double(min(i.wide,i.high))*(i.wide>i.high ? 0.052:0.05),l=Cue.scenes(cues),room=NSSize(width:Double(i.wide)*0.92,height:Double(i.high)*0.6)
  let need=l.map{$0.text.isEmpty ? 0:styled($0.text,size,false).boundingRect(with:room,options:.usesLineFragmentOrigin).height}.max() ?? 0,high=min(i.high,Int(need+size*0.4)/2*2+2)
  var names=[String:String](),list="ffconcat version 1.0\n"
  for c in l{
   let n=names[c.text] ?? "\(names.count).png";if names[c.text]==nil{guard autoreleasepool(invoking:{image(c.text,i.wide,high,size,dir.appendingPathComponent(n))}) else{throw bad};names[c.text]=n}
   list+="file '\(n)'\noption framerate 1000\nduration \(String(format:"%.3f",c.to-c.from))\n"
  }
  if names[""]==nil{guard image("",i.wide,high,size,dir.appendingPathComponent("end.png")) else{throw bad};names[""]="end.png"}
  list+="file '\(names[""]!)'\noption framerate 1000\n";let index=dir.appendingPathComponent("list"),out=dir.appendingPathComponent("out.mp4");try list.write(to:index,atomically:true,encoding:.utf8)
  let r=run(ffmpeg,["-nostdin","-v","error","-y","-i",f.path,"-f","concat","-safe","0","-i",index.path,"-filter_complex","[0:V:0][1:v]overlay=0:H-h-\(Int(Double(i.high)*0.04)):eof_action=repeat,format=yuv420p[v]","-map","[v]","-map","0:a?","-map_metadata","0"]+encoder(i,f)+["-c:a","aac","-b:a","192k","-movflags","+faststart",out.path],limit:12*3600)
  guard r.code==0,weight(out)>1000 else{throw bad};return try place(out,to)
 }
}
// 简单剪辑⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠：转向、裁成常用比例、去掉没人说话的地方、降噪。都另存为新文件
struct Edit:Hashable{
 var turn=0,flip=false,shape="",quiet=false,clean=false,steady=false
 var picture:Bool{turn != 0 || flip || steady || !shape.isEmpty}
 var empty:Bool{!picture && !quiet && !clean}
 var filters:[String]{
  // 防抖：对⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠齐前后画面，再裁掉四周露出来的一圈，放大回原来的大小
  let calm=steady ? ["deshake=rx=32:ry=32:edge=mirror","crop='trunc(iw*0.92/2)*2':'trunc(ih*0.92/2)*2'","scale=WIDE:HIGH:flags=bicubic","setsar=1"]:[]
  var l=calm+[[90:"transpose=1",180:"hflip,vflip",270:"transpose=2"][turn],flip ? "hflip":nil].compactMap{$0};let p=shape.split(separator:":").compactMap{Double($0)}
  if p.count==2{let r=p[0]/p[1];l.append("crop='trunc(min(iw,ih*\(r))/2)*2':'trunc(min(ih,iw/\(r))/2)*2'")};return l
 }
 static func silences(_ log:String,_ long:Double)->[(Double,Double)]{
  var out=[(Double,Double)](),from:Double?
  for l in log.components(separatedBy:"\n"){
   if let r=l.range(of:"silence_start: -?[0-9.]+",options:.regularExpression){from=max(0,Double(l[r].dropFirst(15)) ?? 0)}
   if let r=l.range(of:"silence_end: [0-9.]+",options:.regularExpression),let a=from,let b=Double(l[r].dropFirst(13)){out.append((a,b));from=nil}
  }
  if let a=from{out.append((a,long))};return out
 }
 // 要保留的⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠帧。说话前后各留一点，听起来不突兀
 static func keep(_ quiet:[(Double,Double)],_ long:Double,_ rate:Double,pad:Double=0.15)->[(Int,Int)]{
  var out=[(Int,Int)](),at=0.0;let end=Int((long*rate).rounded(.down))
  func add(_ a:Double,_ b:Double){let x=Int((a*rate).rounded()),y=min(end,Int((b*rate).rounded()));if y-x>=max(1,Int(rate*0.1)){out.append((x,y))}}
  for (a,b) in quiet{let x=a<=0.05 ? 0:a+pad,y=b>=long-0.05 ? long:b-pad;if y-x>0.1{add(at,x);at=y}};if at<long-0.01{add(at,long)};return out
 }
}
extension FileTools{
 static func edit(_ f:URL,_ e:Edit,_ ffmpeg:URL)throws->URL{
  let i=MediaInfo(f,ffmpeg),film = !i.video.isEmpty,bad=Problem("转换失败，原文件已保留"),ext=f.pathExtension.lowercased(),fm=FileManager.default;guard let long=i.length,long>0.1,!e.empty else{throw bad}
  if !film,!e.quiet,!e.clean{throw bad};if e.quiet || e.clean,i.audio.isEmpty{throw Problem("没有可保存的声音")}
  let kind=film ? "mp4":["mp3","flac"].contains(ext) ? ext:"m4a",to=f.deletingPathExtension().appendingPathExtension(kind),dir=to.deletingLastPathComponent().appendingPathComponent("."+UUID().uuidString)
  try fm.createDirectory(at:dir,withIntermediateDirectories:true);defer{try? fm.removeItem(at:dir)};let out=dir.appendingPathComponent("out."+kind)
  let calm=e.clean ? ["highpass=f=80","afftdn=nr=14:nf=-32:tn=1"]:[],voice=["mp3":["-c:a","libmp3lame","-q:a","0"],"flac":["-c:a","flac"]][kind] ?? ["-c:a","aac","-b:a","192k"],tail=(kind=="mp4" || kind=="m4a" ? ["-movflags","+faststart"]:[])+[out.path],head=["-nostdin","-v","error","-y"]
  var shape=film ? e.filters.map{$0.replacingOccurrences(of:"WIDE:HIGH",with:"\(i.wide/2*2):\(i.high/2*2)")}:[]
  // 画面不用⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠动时原样保留
  let redo=film && (e.picture || e.quiet);if redo{try flat(i)}
  if e.quiet{
   let log=String(decoding:run(URL(fileURLWithPath:"/bin/sh"),["-c","exec \"$0\" -nostdin -hide_banner -i \"$1\" -map 0:a:0 -af \"$2\" -f null - 2>&1",ffmpeg.path,f.path,(calm+["silencedetect=noise=-36dB:d=0.7"]).joined(separator:",")]).out,as:UTF8.self)
   let rate=film ? min(60,i.rate):100,list=Edit.keep(Edit.silences(log,long),long,rate),kept=Double(list.reduce(0){$0+$1.1-$1.0})/rate
   if list.isEmpty{throw Problem("没有识别到说话声")};if kept>long-0.3{throw Problem("没有找到可以去掉的停顿")};if list.count>4000{throw bad}
   // 声音按采⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠样点精确地剪，剪很多处也不会和画面错开
   let raw=dir.appendingPathComponent("a.raw"),cut=dir.appendingPathComponent("b.raw"),hz=48000
   guard run(ffmpeg,head+["-i",f.path,"-map","0:a:0","-af",(["aresample=async=1:first_pts=0"]+calm).joined(separator:","),"-ac","2","-ar",String(hz),"-f","s16le",raw.path]).code==0,fm.createFile(atPath:cut.path,contents:nil) else{throw bad}
   let a=try FileHandle(forReadingFrom:raw),b=try FileHandle(forWritingTo:cut),all=weight(raw);func spot(_ n:Int)->UInt64{UInt64((Double(n)/rate*Double(hz)).rounded())*4}
   for (x,y) in list{
    let from=spot(x);var left=Int(spot(y)-from);try a.seek(toOffset:min(from,UInt64(all)))
    while left>0{let d=try a.read(upToCount:min(left,1<<20)) ?? Data();if d.isEmpty{try b.write(contentsOf:Data(count:left));break};try b.write(contentsOf:d);left-=d.count}
   }
   try a.close();try b.close();try? fm.removeItem(at:raw)
   let sound=["-f","s16le","-ar",String(hz),"-ac","2","-i",cut.path]
   if film{
    shape=["fps=\(rate)","select='"+list.map{"between(n,\($0.0),\($0.1-1))"}.joined(separator:"+")+"'","setpts=N/\(rate)/TB"]+shape+["format=yuv420p"]
    // 段数多时⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠表达式很长，写进文件
    let script=dir.appendingPathComponent("f");try ("[0:V:0]"+shape.joined(separator:",")+"[v]").write(to:script,atomically:true,encoding:.utf8)
    guard run(ffmpeg,head+["-i",f.path]+sound+["-/filter_complex",script.path,"-map","[v]","-map","1:a","-map_metadata","0"]+encoder(i,f)+voice+tail,limit:12*3600).code==0 else{throw bad}
   }else{guard run(ffmpeg,head+["-i",f.path]+sound+["-map","1:a","-map_metadata","0"]+voice+tail).code==0 else{throw bad}}
  }else{
   let picture=redo ? ["-map","0:V:0","-vf",(shape+["format=yuv420p"]).joined(separator:",")]+encoder(i,f):film ? ["-map","0:V:0","-c:v","copy"]+(i.video.contains("Video: hevc") ? ["-tag:v","hvc1"]:[]):["-vn"]
   guard run(ffmpeg,head+["-i",f.path]+picture+["-map","0:a?","-map_metadata","0"]+(calm.isEmpty ? []:["-af",calm.joined(separator:",")])+voice+tail,limit:12*3600).code==0 else{throw bad}
  }
  guard weight(out)>1000 else{throw bad};return try place(out,to)
 }
}
// 直播聊天⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠记录：YouTube 回放和 Twitch 录像
enum Chat{
 struct Line:Equatable{var at:Double,by:String,text:String}
 private static func words(_ o:Any?)->String{((o as? [String:Any])?["runs"] as? [[String:Any]] ?? []).map{r in r["text"] as? String ?? (((r["emoji"] as? [String:Any])?["shortcuts"] as? [String])?.first ?? "")}.joined()}
 static func read(_ d:Data)->[Line]{
  // Twit⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ch：一整个数组
  if let a=(try? JSONSerialization.jsonObject(with:d)) as? [[String:Any]],a.first?["message"] != nil || a.first?["contentOffsetSeconds"] != nil{
   return a.compactMap{x in let m=x["message"] as? [String:Any],t=(m?["fragments"] as? [[String:Any]] ?? []).compactMap{$0["text"] as? String}.joined();guard !t.isEmpty else{return nil};return Line(at:(x["contentOffsetSeconds"] as? NSNumber)?.doubleValue ?? 0,by:(x["commenter"] as? [String:Any])?["displayName"] as? String ?? "",text:t)}.sorted{$0.at<$1.at}
  }
  // YouTube：一行一个
  var out=[Line]()
  for l in d.split(separator:10) where l.count<200_000{
   guard let o=(try? JSONSerialization.jsonObject(with:Data(l))) as? [String:Any],let r=o["replayChatItemAction"] as? [String:Any] else{continue}
   let at=(Double(r["videoOffsetTimeMsec"] as? String ?? "") ?? (r["videoOffsetTimeMsec"] as? NSNumber)?.doubleValue ?? 0)/1000
   for a in r["actions"] as? [[String:Any]] ?? []{
    guard let i=(a["addChatItemAction"] as? [String:Any])?["item"] as? [String:Any],let m=(i["liveChatTextMessageRenderer"] ?? i["liveChatPaidMessageRenderer"]) as? [String:Any] else{continue}
    let pay=(m["purchaseAmountText"] as? [String:Any])?["simpleText"] as? String,t=[pay.map{"["+$0+"]"},words(m["message"])].compactMap{$0}.filter{!$0.isEmpty}.joined(separator:" ")
    if !t.isEmpty,out.count<1_000_000{out.append(Line(at:at,by:(m["authorName"] as? [String:Any])?["simpleText"] as? String ?? "",text:t))}
   }
  }
  return out.sorted{$0.at<$1.at}
 }
 static func plain(_ l:[Line])->String{l.map{x in let s=x.at.rounded(.down).whole;return String(format:"[%d:%02d:%02d] ",s/3600,s/60%60,s%60)+x.by+": "+x.text.components(separatedBy:.newlines).joined(separator:" ")}.joined(separator:"\n")+"\n"}
}
extension FileTools{
 static func chat(_ page:URL,_ video:URL,_ e:Engine)throws->[URL]{
  let fm=FileManager.default,dir=fm.temporaryDirectory.appendingPathComponent(UUID().uuidString);try fm.createDirectory(at:dir,withIntermediateDirectories:true);defer{try? fm.removeItem(at:dir)}
  _=engine(e,["--no-playlist","--skip-download","--ignore-no-formats-error","--write-subs","--sub-langs","live_chat,rechat","-o","s.%(ext)s","--",page.absoluteString],dir)
  let l=((try? fm.contentsOfDirectory(at:dir,includingPropertiesForKeys:nil)) ?? []).filter{$0.lastPathComponent.hasPrefix("s.") && $0.pathExtension=="json"}.lazy.compactMap{try? Data(contentsOf:$0)}.map(Chat.read).first{!$0.isEmpty} ?? []
  guard !l.isEmpty else{throw Problem("没有聊天记录。直播结束后网站可能要过一会儿才提供。")}
  let base=video.deletingPathExtension(),a=free(base.appendingPathExtension("chat.txt")),b=free(base.appendingPathExtension("chat.ass"))
  try Chat.plain(l).write(to:a,atomically:true,encoding:.utf8);try Danmaku.ass(l.map{Danmaku.Line(at:$0.at,kind:1,size:25,color:0xFFFFFF,text:$0.text)}).write(to:b,atomically:true,encoding:.utf8);return [a,b]
 }
}
