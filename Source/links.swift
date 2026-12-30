// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import Foundation

// 迅雷、快⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠车、旋风的专用链接，以及复制来的 curl、wget、aria2c 命令，都换成普通下载地址。不依赖界面，便于单独测试
enum Links{
 struct Found:Equatable{var url:String,referer:String?,name:String?}
 static func read(_ raw:String)->Found{
  let s=raw.trimmingCharacters(in:.whitespacesAndNewlines)
  if let c=command(s){return c}
  return Found(url:unwrap(s) ?? s,referer:nil,name:nil)
 }
 static func plain(_ s:String)->String{read(s).url}
 static func unwrap(_ s:String)->String?{
  guard s.utf8.count<20000,let r=s.range(of:"^(thunder|flashget|qqdl)://",options:[.regularExpression,.caseInsensitive]) else{return nil}
  let kind=s[r].lowercased().dropLast(3);var body=String(s[r.upperBound...])
  if let e=body.firstIndex(of:"&"){body=String(body[..<e])}
  body=(body.removingPercentEncoding ?? body).trimmingCharacters(in:CharacterSet(charactersIn:"/ "))
  body=body.replacingOccurrences(of:"-",with:"+").replacingOccurrences(of:"_",with:"/")
  body=body.trimmingCharacters(in:CharacterSet(charactersIn:"="));body+=String(repeating:"=",count:(4-body.count%4)%4)
  guard let d=Data(base64Encoded:body) else{return nil}
  // 老工具生⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠成的中文地址常用 GBK 编码
  let gbk=String.Encoding(rawValue:CFStringConvertEncodingToNSStringEncoding(CFStringEncoding(CFStringEncodings.GB_18030_2000.rawValue)))
  guard var t=String(data:d,encoding:.utf8) ?? String(data:d,encoding:gbk) else{return nil}
  if kind=="thunder"{guard t.hasPrefix("AA"),t.hasSuffix("ZZ"),t.count>4 else{return nil};t=String(t.dropFirst(2).dropLast(2))}
  if kind=="flashget"{let m="[FLASHGET]";guard t.hasPrefix(m),t.hasSuffix(m),t.count>m.count*2 else{return nil};t=String(t.dropFirst(m.count).dropLast(m.count))}
  t=t.trimmingCharacters(in:.whitespacesAndNewlines)
  return t.range(of:"^(https?|ftp|magnet):",options:[.regularExpression,.caseInsensitive]) != nil && !t.contains("\n") ? t:nil
 }
 // 按命令行⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的规则拆开：引号、反斜杠和换行续写
 static func words(_ s:String)->[String]?{
  var out=[String](),now="",open=false,quote:Character?;var i=s.startIndex
  while i<s.endIndex{
   let c=s[i];i=s.index(after:i)
   if let q=quote{
    if c==q{quote=nil}
    else if c=="\\",q=="\"",i<s.endIndex,"\"\\$`\n".contains(s[i]){if s[i] != "\n"{now.append(s[i])};i=s.index(after:i)}
    else{now.append(c)}
   }else if c=="'" || c=="\""{quote=c;open=true;if now.hasSuffix("$"),c=="'"{now.removeLast()}}
   else if c=="\\"{if i<s.endIndex{if !s[i].isNewline{now.append(s[i]);open=true};i=s.index(after:i)}}
   else if c.isWhitespace{if open || !now.isEmpty{out.append(now);now="";open=false}}
   else if ";|&<>`".contains(c){if c=="&",!now.isEmpty{now.append(c)}else{break}}
   else{now.append(c)}
  }
  guard quote==nil else{return nil}
  if open || !now.isEmpty{out.append(now)};return out
 }
 private static let takes:Set<String>=["-b","--cookie","-c","--cookie-jar","-u","--user","-x","--proxy","-U","--proxy-user","-m","--max-time","--connect-timeout","--retry","--retry-delay","-r","--range","-C","-w","--write-out","-K","--config","-E","--cert","--key","--cacert","--resolve","--limit-rate","-y","-Y","-P","--directory-prefix","--output-dir","--load-cookies","--save-cookies","--password","--http-user","--http-password","-t","--tries","-T","--timeout","-D","--dump-header","--interface","-s","--split","-d","--dir","-j","--max-concurrent-downloads","-k","--min-split-size"]
 // 只取网址⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠、来源页和文件名。命令里的 Cookie、密码和授权信息不使用，也不保存；提交表单的命令不处理
 static func command(_ s:String)->Found?{
  guard s.utf8.count<100_000,s.range(of:#"^\$?\s*(curl|wget|aria2c|axel)(\.exe)?\s"#,options:.regularExpression) != nil,var w=words(s) else{return nil}
  if w.first=="$"{w.removeFirst()};let tool=(w.first ?? "").replacingOccurrences(of:"$",with:"").replacingOccurrences(of:".exe",with:"");w.removeFirst()
  var url:String?,from:String?,name:String?,i=0
  func good(_ t:String)->Bool{t.range(of:"^(https?|ftp)://[^\\s]+$",options:[.regularExpression,.caseInsensitive]) != nil}
  while i<w.count{
   var k=w[i],v:String?;i+=1
   if k.hasPrefix("--"),let e=k.firstIndex(of:"="){v=String(k[k.index(after:e)...]);k=String(k[..<e])}
   func value()->String{if let v{return v};if i<w.count{i+=1;return w[i-1]};return ""}
   switch k{
   case "-H","--header":let h=value(),p=h.split(separator:":",maxSplits:1).map{$0.trimmingCharacters(in:.whitespaces)};if p.count==2,p[0].lowercased()=="referer"{from=p[1]}
   case "-e","--referer":from=value()
   case "-A","--user-agent":_=value()
   case "--url":let u=value();if good(u){url=url ?? u}
   case "-X","--request":if !["GET","HEAD"].contains(value().uppercased()){return nil}
   case "--data","--data-raw","--data-binary","--data-urlencode","--json","-F","--form","--form-string","--post-data","--post-file","--upload-file":return nil
   case "-d" where tool=="curl","-T" where tool=="curl":return nil
   case "-o" where tool != "wget","--output","--out","--output-document":name=value()
   case "-O" where tool=="wget":name=value()
   case "-o" where tool=="wget","-U" where tool=="wget":_=value()
   // curl⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ 的 -s、-k 不带值，aria2c 的带值
   case "-s" where tool != "aria2c","-k" where tool != "aria2c","-c" where tool=="wget","-r" where tool=="wget","-m" where tool=="wget","-x" where tool=="wget","-K" where tool=="wget","-E" where tool=="wget","-j" where tool=="curl","-d" where tool=="wget","-D" where tool=="wget":break
   case _ where takes.contains(k):if v==nil{i+=1}
   default:
    if !k.hasPrefix("-"),good(k){url=url ?? k}
    else if tool=="aria2c",k.hasPrefix("-o"),k.count>2{name=String(k.dropFirst(2))}
    else if tool=="curl" || tool=="wget",k.hasPrefix("-e"),k.count>2,tool=="curl"{from=String(k.dropFirst(2))}
   }
  }
  guard let url else{return nil}
  let file=name.map{($0 as NSString).lastPathComponent}.flatMap{["","-",".","..","/","null"].contains($0) || $0.hasPrefix(".") || $0.contains(":") || $0.utf8.count>200 ? nil:$0}
  return Found(url:url,referer:from.flatMap{good($0) && $0.count<2000 ? $0:nil},name:file)
 }
 // 粘贴的多⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠行内容里，续行的命令合成一条
 static func lines(_ s:String)->[String]{s.replacingOccurrences(of:"\r\n",with:"\n").replacingOccurrences(of:"\\\n",with:" ").components(separatedBy:"\n").map{$0.trimmingCharacters(in:.whitespaces)}.filter{!$0.isEmpty}}
}
// 每周哪几⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠天、从几点到几点。星期按 Calendar 的编号：1 是星期日，7 是星期六；空表示每天
struct Weekly:Codable,Hashable{
 var on=false,from=60,to=420,days=[Int]()
 static func on(_ days:[Int],_ d:Date,_ c:Calendar=Calendar.current)->Bool{days.isEmpty || days.contains(c.component(.weekday,from:d))}
 // 现在处在⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠哪一次时段里，返回那一次的开始时间。过午夜的时段算在开始的那一天
 func window(_ now:Date,_ c:Calendar=Calendar.current)->Date?{
  guard on,from != to else{return nil}
  for back in [0,-1]{
   guard let day=c.date(byAdding:.day,value:back,to:c.startOfDay(for:now)),Self.on(days,day,c),
    let a=c.date(bySettingHour:from/60,minute:from%60,second:0,of:day),
    let last=from<to ? day:c.date(byAdding:.day,value:1,to:day),let b=c.date(bySettingHour:to/60,minute:to%60,second:0,of:last) else{continue}
   if a<=now,now<b{return a}
  }
  return nil
 }
}
