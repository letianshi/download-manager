// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import Foundation
// 文件里写⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的时间可能大得离谱，直接转成整数会让应用退出
extension Double{var whole:Int{isFinite ? Int(Swift.max(-9e15,Swift.min(9e15,self)).rounded()):0}}

// 自动命名⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠、订阅、重试、统计和字幕分行的规则。不依赖界面，便于单独测试

// 新任务的⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠文件名和子文件夹，可用 {name} {site} {date} {year} {month} {type}
struct NameRule:Codable,Hashable{
 var on=false,file="{name}",sub=""
 static let words=["name","site","date","year","month","type"]
 // 结果不能⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠含路径、控制字符或以点开头
 private static func safe(_ s:String)->String{
  var t=String(String.UnicodeScalarView(s.unicodeScalars.filter{!CharacterSet.controlCharacters.contains($0)})).replacingOccurrences(of:"/",with:"_").replacingOccurrences(of:":",with:"_").trimmingCharacters(in:.whitespaces)
  while t.hasPrefix("."){t.removeFirst()}
  while t.utf8.count>180{t.removeLast()}
  return t
 }
 func fill(_ s:String,name:String,site:String,type:String,_ now:Date)->String{
  let c=Calendar(identifier:.gregorian).dateComponents([.year,.month,.day],from:now),y=String(format:"%04d",c.year ?? 0),m=String(format:"%02d",c.month ?? 0),d=String(format:"%02d",c.day ?? 0)
  // 一次替换⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠完，文件名里恰好出现的 {date} 不会再被替换
  let v=["name":name,"site":site,"type":type,"date":y+"-"+m+"-"+d,"year":y,"month":m];var out="",rest=Substring(s)
  while let a=rest.firstIndex(of:"{"){
   out+=rest[..<a];let tail=rest[rest.index(after:a)...]
   if let b=tail.firstIndex(of:"}"),let x=v[String(tail[..<b])]{out+=Self.safe(x);rest=tail[tail.index(after:b)...]}else{out+="{";rest=tail}
  }
  return out+rest
 }
 func name(_ old:String,site:String,type:String,_ now:Date=Date())->String{
  guard on else{return old}
  let ext=(old as NSString).pathExtension,stem=ext.isEmpty ? old:(old as NSString).deletingPathExtension
  let t=Self.safe(fill(file,name:stem,site:site,type:type,now))
  return t.isEmpty ? old:ext.isEmpty ? t:t+"."+ext
 }
 func folder(_ base:URL,name:String,site:String,type:String,_ now:Date=Date())->URL{
  guard on else{return base}
  return sub.split(separator:"/").prefix(5).map{Self.safe(fill(String($0),name:(name as NSString).deletingPathExtension,site:site,type:type,now))}.filter{!$0.isEmpty}.reduce(base){$0.appendingPathComponent($1,isDirectory:true)}
 }
 static func site(_ u:URL)->String{let h=u.host?.lowercased() ?? "";return h.hasPrefix("www.") ? String(h.dropFirst(4)):h}
}
// 订阅：R⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠SS、Atom、播客、频道和播放列表
struct Feed:Codable,Identifiable,Hashable{
 var id=UUID()
 var url:URL
 var title:String
 var words="",video=false,on=true,seen=[String]()
 var checked:Date?,problem:String?,keep:Int?
 // 时长（秒⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠）和 Shorts
 var least:Int?,most:Int?,noShorts:Bool?
 struct Entry:Codable{var id:String,url:String,title:String,video:Bool,length:Int?=nil}
 var timed:Bool{least != nil || most != nil}
 // 时长还不⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠知道的先留着，由调用方去查；查不到的照样下载
 func fits(_ e:Entry)->Bool{
  if noShorts==true,e.url.range(of:#"^https?://([a-z]+\.)?youtube\.com/shorts/"#,options:.regularExpression) != nil{return false}
  guard let n=e.length else{return true};return n>=(least ?? 0) && n<=(most ?? Int.max)
 }
 // word⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠s：空格分隔，都要出现；前面加减号表示不能出现
 func wants(_ title:String)->Bool{
  let t=title.lowercased()
  return words.lowercased().split(whereSeparator:\.isWhitespace).allSatisfy{$0.hasPrefix("-") && $0.count>1 ? !t.contains($0.dropFirst()):t.contains($0)}
 }
 // 返回要下⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠载的新条目并记住全部条目。第一次只取最近 first 个
 mutating func take(_ list:[Entry],first:Int?)->[Entry]{
  let old=Set(seen),fresh=list.filter{!old.contains($0.id)}
  seen=Array((list.map(\.id)+seen.filter{s in !list.contains{$0.id==s}}).prefix(3000))
  return Array(fresh.filter{wants($0.title) && fits($0)}.prefix(first ?? 20))
 }
}
// 断网后自⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠动重试的间隔。有进展就重新计数
struct Retry{
 static let waits:[TimeInterval]=[5,15,30,60,120,300,300,300,600,600,600,600]
 var tries=0,at=Date.distantPast,done:Int64=0
 mutating func next(_ now:Date,_ got:Int64,online:Bool)->Bool{
  if got>done{tries=0;done=got}
  if !online{at = .distantFuture;return true}
  guard tries<Self.waits.count else{return false}
  at=now.addingTimeInterval(Self.waits[tries]);tries+=1;return true
 }
 // 网络问题⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠才重试：无权访问、文件不存在、空间不足等重试也没有用
 static func worth(_ s:String,online:Bool)->Bool{
  if ["传输中断，已保留分段，请重试","网络错误","服务器繁忙，请稍后继续","站点限流，请稍后继续","文件长度异常","分段不完整","BT 下载失败，请稍后再试","连接失败，请稍后再试","文件版本、区间或等待时间异常，请稍后重试"].contains(s){return true}
  if let r=s.range(of:#"curl: \((\d+)\)"#,options:.regularExpression){return ["5","6","7","16","18","28","35","52","55","56","92"].contains(String(s[r].dropFirst(7).dropLast()))}
  return !online && s=="视频合并失败，请检查链接、访问权限或媒体格式"
 }
}
// 每天每个⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠网站完成了多少，只存在本机，保留 400 天
struct Totals:Codable{
 var days=[String:[String:[Int64]]]()
 static func key(_ d:Date)->String{let c=Calendar(identifier:.gregorian).dateComponents([.year,.month,.day],from:d);return String(format:"%04d-%02d-%02d",c.year ?? 0,c.month ?? 0,c.day ?? 0)}
 mutating func add(_ site:String,_ bytes:Int64,_ now:Date=Date()){
  let k=Self.key(now),v=days[k]?[site] ?? [0,0];days[k,default:[:]][site]=[v[0]+max(0,bytes),v[1]+1]
  let old=Self.key(now.addingTimeInterval(-400*86400));days=days.filter{$0.key>=old}
 }
 func recent(_ n:Int,_ now:Date=Date())->[(day:String,bytes:Int64)]{(0..<n).reversed().map{let k=Self.key(now.addingTimeInterval(Double(-$0)*86400));return (k,days[k]?.values.reduce(0){$0+$1[0]} ?? 0)}}
 var sites:[(site:String,bytes:Int64,count:Int64)]{
  var t=[String:[Int64]]();for d in days.values{for (s,v) in d{let o=t[s] ?? [0,0];t[s]=[o[0]+v[0],o[1]+v[1]]}}
  return t.map{($0.key,$0.value[0],$0.value[1])}.sorted{($0.bytes,$1.site)>($1.bytes,$0.site)}
 }
}
// 把带时间⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的文字分成一条条字幕
struct Cue:Equatable{
 var from:Double,to:Double,text:String
 static func split(_ parts:[Cue])->[Cue]{
  var out=[Cue](),now:Cue?
  func width(_ s:String)->Int{s.unicodeScalars.reduce(0){$0+($1.value>0x2E80 ? 2:1)}}
  func flush(){if var c=now{c.text=c.text.trimmingCharacters(in:.whitespacesAndNewlines);if !c.text.isEmpty{out.append(c)}};now=nil}
  for p in parts{
   if let c=now,p.from-c.to>0.8 || p.to-c.from>6 || width(c.text)+width(p.text)>42{flush()}
   if now==nil{now=p}else{now!.text+=p.text;now!.to=max(now!.to,p.to)}
   if let l=now!.text.trimmingCharacters(in:.whitespaces).last,"。！？.!?".contains(l),now!.to-now!.from>1{flush()}
  }
  flush()
  for i in out.indices.dropLast() where out[i].to>out[i+1].from{out[i].to=out[i+1].from}
  return out.filter{$0.to>$0.from}
 }
 static func srt(_ l:[Cue])->String{
  func t(_ s:Double)->String{let n=(s*1000).whole;return String(format:"%02d:%02d:%02d,%03d",n/3600000,n/60000%60,n/1000%60,n%1000)}
  return l.enumerated().map{"\($0.offset+1)\n\(t($0.element.from)) --> \(t($0.element.to))\n\($0.element.text)\n"}.joined(separator:"\n")
 }
}
// 编号链接⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠：a[001-120].jpg、part[a-f].rar 展开成一串，保留前导零。一次最多 1000 个
enum Series{
 static let most=1000
 static func expand(_ s:String,_ most:Int=most)->[String]{
  guard let r=s.range(of:#"\[(\d{1,9}-\d{1,9}|[a-z]-[a-z]|[A-Z]-[A-Z])\]"#,options:.regularExpression) else{return [s]}
  let p=s[r].dropFirst().dropLast().split(separator:"-").map(String.init),parts:[String]
  if let a=Int(p[0]),let b=Int(p[1]){
   guard a<=b,b-a<most else{return [s]}
   let pad=p[0].hasPrefix("0") ? p[0].count:1;parts=(a...b).map{n in let t=String(n);return String(repeating:"0",count:max(0,pad-t.count))+t}
  }else{
   let a=p[0].utf8.first!,b=p[1].utf8.first!;guard a<=b else{return [s]};parts=(a...b).map{String(UnicodeScalar($0))}
  }
  let rest=expand(String(s[r.upperBound...]),most);guard parts.count*rest.count<=most else{return [s]}
  return parts.flatMap{x in rest.map{s[..<r.lowerBound]+x+$0}}
 }
 static func lines(_ s:String)->[String]{Array(s.components(separatedBy:.newlines).map{$0.trimmingCharacters(in:.whitespaces)}.filter{!$0.isEmpty}.flatMap{expand($0)}.prefix(most))}
}
// Meta⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠link（.meta4、.metalink）：一个文件的多个地址和校验值
final class Metalink:NSObject,XMLParserDelegate{
 struct File:Equatable{var name="",size:Int64=0,sum:String?,urls=[URL]()}
 private var files=[File](),now:File?,ranked=[(Int,URL)](),path=[String](),text="",rank=0,kind=""
 static func parse(_ d:Data)->[File]{
  guard d.count<5<<20 else{return[]}
  let m=Metalink(),p=XMLParser(data:d);p.shouldResolveExternalEntities=false;p.delegate=m;return p.parse() ? m.files:[]
 }
 // 不需要实⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠体定义，出现就停止，避免恶意展开
 func parser(_ p:XMLParser,foundInternalEntityDeclarationWithName n:String,value:String?){p.abortParsing()}
 func parser(_ p:XMLParser,didStartElement n:String,namespaceURI:String?,qualifiedName q:String?,attributes a:[String:String]){
  path.append(n);text="";kind=(a["type"] ?? "").lowercased()
  if n=="file"{now=File(name:((a["name"] ?? "") as NSString).lastPathComponent);ranked=[]}
  if n=="url"{rank=a["priority"].flatMap{Int($0)} ?? a["preference"].flatMap{Int($0)}.map{1000-max(0,min(1000,$0))} ?? 999_999}
 }
 func parser(_ p:XMLParser,foundCharacters s:String){if text.utf8.count<8192{text+=s}}
 func parser(_ p:XMLParser,didEndElement n:String,namespaceURI:String?,qualifiedName q:String?){
  let t=text.trimmingCharacters(in:.whitespacesAndNewlines);text="";path.removeLast();guard now != nil else{return}
  switch n{
  case "size":if let v=Int64(t),v>0{now!.size=v}
  case "hash" where path.last != "pieces":
   let k=kind.replacingOccurrences(of:"-",with:""),want=["md5":32,"sha1":40,"sha256":64,"sha512":128][k]
   if let want,t.count==want,t.allSatisfy(\.isHexDigit),want>(now!.sum?.count ?? 0){now!.sum=t.lowercased()}
  case "url":if let u=URL(string:t),["http","https"].contains(u.scheme?.lowercased() ?? ""),u.host != nil,u.user==nil,!ranked.contains(where:{$0.1==u}){ranked.append((rank,u))}
  case "file":
   now!.urls=ranked.enumerated().sorted{($0.element.0,$0.offset)<($1.element.0,$1.offset)}.prefix(9).map(\.element.1)
   if !now!.urls.isEmpty,files.count<1000{files.append(now!)};now=nil
  default:break
  }
 }
}
enum Release{
 // “v0.⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠26.0”比“0.25.1”新；看不懂的不算新
 static func newer(_ tag:String,than old:String)->Bool{
  func parts(_ s:String)->[Int]?{let l=(s.hasPrefix("v") ? String(s.dropFirst()):s).split(separator:".",omittingEmptySubsequences:false).map{Int($0)};return l.isEmpty || l.count>4 || l.contains{$0==nil} ? nil:l.map{$0!}+Array(repeating:0,count:4-l.count)}
  guard let a=parts(tag),let b=parts(old) else{return false};return b.lexicographicallyPrecedes(a)
 }
}
extension Cue{
 // SRT ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠和 WebVTT 都能读；去掉样式标记
 static func read(_ s:String)->[Cue]{
  func time(_ t:Substring)->Double?{
   let p=(t.trimmingCharacters(in:.whitespaces).split(separator:" ").first ?? "").replacingOccurrences(of:",",with:".").split(separator:":").map{Double($0)}
   return (2...3).contains(p.count) && !p.contains{$0?.isFinite != true} ? p.reduce(0){$0*60+$1!}:nil
  }
  let lines=s.replacingOccurrences(of:"\r\n",with:"\n").replacingOccurrences(of:"\r",with:"\n").components(separatedBy:"\n");var out=[Cue](),i=0
  while i<lines.count{
   guard let r=lines[i].range(of:"-->"),let a=time(lines[i][..<r.lowerBound]),let b=time(lines[i][r.upperBound...]) else{i+=1;continue}
   i+=1;var text=[String]();while i<lines.count,!lines[i].trimmingCharacters(in:.whitespaces).isEmpty{text.append(lines[i]);i+=1}
   let t=text.joined(separator:"\n").replacingOccurrences(of:"<[^>]*>|\\{\\\\[^}]*\\}",with:"",options:.regularExpression).replacingOccurrences(of:"&amp;",with:"&").replacingOccurrences(of:"&lt;",with:"<").replacingOccurrences(of:"&gt;",with:">").replacingOccurrences(of:"&nbsp;",with:" ").trimmingCharacters(in:.whitespacesAndNewlines)
   if !t.isEmpty,b>a{out.append(Cue(from:a,to:b,text:t))}
  }
  return out
 }
}
// 看一个地⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠址是网页还是文件，只读响应头。有的服务器不接受 HEAD，会回一个错误网页，这时改用 GET 再看一次
final class Peek:NSObject,URLSessionDataDelegate{
 private var got:HTTPURLResponse?;private let done=DispatchSemaphore(value:0)
 func urlSession(_ s:URLSession,dataTask:URLSessionDataTask,didReceive r:URLResponse,completionHandler:@escaping(URLSession.ResponseDisposition)->Void){got=r as? HTTPURLResponse;completionHandler(.cancel)}
 func urlSession(_ s:URLSession,task:URLSessionTask,didCompleteWithError e:Error?){done.signal()}
 private static func ask(_ u:URL,_ method:String)->HTTPURLResponse?{
  var q=URLRequest(url:u,timeoutInterval:8);q.httpMethod=method;if method=="GET"{q.setValue("bytes=0-0",forHTTPHeaderField:"Range")}
  let p=Peek(),s=URLSession(configuration:.ephemeral,delegate:p,delegateQueue:nil);s.dataTask(with:q).resume();p.done.wait();s.finishTasksAndInvalidate();return p.got
 }
 static func page(_ u:URL)->Bool{
  var r=ask(u,"HEAD");if let c=r?.statusCode,!(200..<300).contains(c){r=ask(u,"GET") ?? r}
  return r?.mimeType?.contains("html")==true
 }
}
