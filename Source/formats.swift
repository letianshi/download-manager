// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import Foundation
import CryptoKit
import CoreGraphics
import CoreText
import ImageIO
import UniformTypeIdentifiers
import NaturalLanguage
import AVFoundation

// 0.34⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ 新功能里不依赖界面的部分，便于单独测试
private let files=FileManager.default
private func weigh(_ f:URL)->Int64{((try? files.attributesOfItem(atPath:f.path))?[.size] as? NSNumber)?.int64Value ?? 0}
private let kept="转换失败，原文件已保留"

// 已经下到⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的部分。每段是 [开头, 已写到, 结尾)
struct Got{
 var ranges:[[Int64]]
 // 从 at⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ 起连续有多少字节可以读
 func ready(_ at:Int64)->Int64{
  var p=at
  for r in ranges.sorted(by:{$0[0]<$1[0]}) where r.count==3 && r[2]>p{
   if r[0]>p || r[1]<=p{break}
   p=r[1];if r[1]<r[2]{break}
  }
  return p-at
 }
}
// 其他下载⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠器导出的列表（.ef2）：每个任务写在 < 和 > 之间。只取网址、来源页和文件名，不读 Cookie 和登录信息
enum OldList{
 struct One:Equatable{var url:String,referer:String?,name:String?}
 static func text(_ d:Data)->String?{
  if d.starts(with:[0xFF,0xFE]) || d.starts(with:[0xFE,0xFF]){return String(data:d,encoding:.utf16)}
  let gbk=String.Encoding(rawValue:CFStringConvertEncodingToNSStringEncoding(CFStringEncoding(CFStringEncodings.GB_18030_2000.rawValue)))
  return (String(data:d,encoding:.utf8) ?? String(data:d,encoding:gbk) ?? String(data:d,encoding:.isoLatin1))?.replacingOccurrences(of:"\u{FEFF}",with:"")
 }
 static func good(_ s:String)->Bool{s.count<8000 && s.range(of:"^(https?|ftp)://[^\\s]+$",options:[.regularExpression,.caseInsensitive]) != nil && URL(string:s)?.host != nil && URL(string:s)?.password==nil}
 // nil ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠表示不是这种文件
 static func read(_ s:String)->[One]?{
  let rows=s.components(separatedBy:.newlines).map{$0.trimmingCharacters(in:.whitespaces)};guard rows.contains("<"),rows.contains(">") else{return nil}
  var out=[One](),now:One?,inside=false,form=false
  for l in rows{
   if l=="<"{inside=true;now=nil;form=false}
   else if l==">"{if inside,!form,let n=now,!out.contains(where:{$0.url==n.url}){out.append(n)};inside=false}
   else if inside,!l.isEmpty{
    if now==nil{if good(l){now=One(url:l,referer:nil,name:nil)};continue}
    let p=l.split(separator:":",maxSplits:1).map{$0.trimmingCharacters(in:.whitespaces)};guard p.count==2 else{continue}
    switch p[0].lowercased(){
    case "referer":if good(p[1]){now?.referer=p[1]}
    case "filename":let n=p[1].components(separatedBy:CharacterSet(charactersIn:"/\\")).last ?? "";if !n.isEmpty,!n.hasPrefix("."),!n.contains(":"),n.utf8.count<200{now?.name=n}
    // 提交表单⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠得到的文件不能只凭网址再下一次
    case "postdata","post":form=true
    default:break
    }
   }
  }
  return out
 }
}
// 添加前先⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠问一下：多大、能不能打开
enum Glimpse:Equatable{
 case size(Int64),unknown,page,bad(String)
 // 读 cu⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠rl 存下的响应头；跳转时有好几段，看最后一段
 static func read(_ head:String,_ name:String)->Glimpse{
  let last=head.replacingOccurrences(of:"\r\n",with:"\n").components(separatedBy:"\n\n").last{$0.hasPrefix("HTTP/")} ?? "",rows=last.components(separatedBy:"\n")
  guard let code=rows[0].split(separator:" ").dropFirst().first.flatMap({Int($0)}) else{return .bad("连不上")}
  func field(_ k:String)->String?{rows.first{$0.lowercased().hasPrefix(k+":")}.map{$0.dropFirst(k.count+1).trimmingCharacters(in:.whitespaces)}}
  switch code{
  case 200..<300:
   if (field("content-type") ?? "").lowercased().contains("text/html"),!["","htm","html"].contains((name as NSString).pathExtension.lowercased()){return .page}
   if code==206{return field("content-range").flatMap{$0.split(separator:"/").last}.flatMap{Int64($0)}.map{.size($0)} ?? .unknown}
   return field("content-length").flatMap{Int64($0)}.flatMap{$0>0 ? .size($0):nil} ?? .unknown
  case 401,403:return .bad("需要登录或已过期")
  case 404,410:return .bad("文件不存在")
  case 416:return field("content-range")?.hasSuffix("/0")==true ? .size(0):.unknown
  default:return .bad("服务器返回 \(code)")
  }
 }
}
// BT：不⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠连接的 IP，和手动添加的连接对象
enum Peers{
 private static func number(_ s:String)->UInt32?{
  let p=s.trimmingCharacters(in:.whitespaces).split(separator:".",omittingEmptySubsequences:false);guard p.count==4 else{return nil};var n:UInt32=0
  for x in p{guard x.count<=3,!x.isEmpty,x.allSatisfy({$0.isASCII && $0.isNumber}),let v=UInt32(x),v<256 else{return nil};n=n<<8|v};return n
 }
 // 支持单个⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠地址、1.2.3.0/24、1.2.3.4-1.2.3.9，以及常见的 P2P 和 DAT 名单
 static func line(_ raw:String)->(UInt32,UInt32)?{
  var s=raw.trimmingCharacters(in:.whitespaces);let parts=s.components(separatedBy:",")
  if parts.count>1{if let level=Int(parts[1].trimmingCharacters(in:.whitespaces)),level>127{return nil};s=parts[0]}
  if let c=s.range(of:":",options:.backwards){s=String(s[c.upperBound...])}
  if let k=s.firstIndex(of:"/"){guard let a=number(String(s[..<k])),let n=UInt32(s[s.index(after:k)...].trimmingCharacters(in:.whitespaces)),(1...32).contains(n) else{return nil};let mask:UInt32=n==32 ? 0:(1<<(32-n))-1;return (a & ~mask,a|mask)}
  let p=s.components(separatedBy:"-");guard let a=number(p[0]) else{return nil};if p.count==1{return (a,a)}
  guard p.count==2,let b=number(p[1]),b>=a else{return nil};return (a,b)
 }
 static func read(_ s:String)->(list:[(UInt32,UInt32)],bad:Int){
  var l=[(UInt32,UInt32)](),bad=0
  s.enumerateLines{raw,_ in let x=raw.trimmingCharacters(in:.whitespaces);if x.isEmpty || x.hasPrefix("#") || x.hasPrefix("//"){return};if let r=line(x){l.append(r)}else if !(x.contains(",") && x.first?.isNumber==true){bad+=1}}
  l.sort{$0.0<$1.0};var out=[(UInt32,UInt32)]()
  for r in l{if let z=out.last,UInt64(r.0)<=UInt64(z.1)+1{out[out.count-1].1=max(z.1,r.1)}else{out.append(r)}}
  return (out,bad)
 }
 static func pack(_ l:[(UInt32,UInt32)])->String{l.map{"\($0.0) \($0.1)\n"}.joined()}
 // “地址:⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠端口”，IPv6 写成 [地址]:端口
 static func hosts(_ s:String)->[String]{
  var out=[String]()
  for w in s.split(whereSeparator:{$0.isWhitespace || $0==","}).map(String.init){
   guard let c=w.lastIndex(of:":"),let port=UInt16(w[w.index(after:c)...]),port>0 else{continue};var h=String(w[..<c])
   if h.hasPrefix("["),h.hasSuffix("]"){h=String(h.dropFirst().dropLast());var a=in6_addr();guard inet_pton(AF_INET6,h,&a)==1 else{continue}}else{guard number(h) != nil else{continue}}
   let one=h+" \(port)";if !out.contains(one),out.count<100{out.append(one)}
  }
  return out
 }
}
// 去掉标题⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠党：DeArrow 网友投票选出的标题。只发送视频编号摘要的前四位，服务器不知道具体是哪个视频
enum Honest{
 static func key(_ id:String)->String{String(SHA256.hash(data:Data(id.utf8)).map{String(format:"%02x",$0)}.joined().prefix(4))}
 static func pick(_ d:Data,_ id:String)->String?{
  guard let all=(try? JSONSerialization.jsonObject(with:d)) as? [String:Any],let one=all[id] as? [String:Any],let t=(one["titles"] as? [[String:Any]])?.first else{return nil}
  guard t["original"] as? Bool != true,t["locked"] as? Bool==true || (t["votes"] as? NSNumber)?.intValue ?? -1>=0,let s=t["title"] as? String else{return nil}
  let clean=s.replacingOccurrences(of:"(^|\\s)>(\\S)",with:"$1$2",options:.regularExpression).trimmingCharacters(in:.whitespacesAndNewlines);return clean.isEmpty || clean.count>300 ? nil:clean
 }
 private static func norm(_ s:String)->String{String(String.UnicodeScalarView(s.lowercased().unicodeScalars.filter{CharacterSet.alphanumerics.contains($0)}))}
 // 用户自己⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠起的名字不改：只有名字来自原标题，或者是没有意义的默认名时才换
 static func mine(_ name:String,_ title:String)->Bool{
  let a=norm((name as NSString).deletingPathExtension),b=norm(title);if ["watch","video","download","shorts",""].contains(a){return false}
  return !(a.count>=4 && b.hasPrefix(a) || b.count>=4 && a.hasPrefix(b) || a==b)
 }
}
// 苹果公开⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的系统安装文件
struct System:Identifiable,Equatable{
 var id:String,name:String,version:String,build:String,size:Int64,date:Date?,url:URL,sum:String?,open:Bool?
 static var local=false // 只在测试里用本机服务器
 static func ours(_ s:String?)->URL?{guard let s,let u=URL(string:s),["http","https"].contains(u.scheme),let h=u.host?.lowercased(),h.hasSuffix(".apple.com") || h.hasSuffix(".cdn-apple.com") || local && h=="127.0.0.1",u.user==nil else{return nil};return u}
 // 软件更新⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠目录里的 macOS 安装器：大小、下载地址、说明文件
 static func catalog(_ d:Data)->[(id:String,size:Int64,url:URL,about:URL,date:Date?)]{
  guard let o=(try? PropertyListSerialization.propertyList(from:d,format:nil)) as? [String:Any],let all=o["Products"] as? [String:[String:Any]] else{return[]}
  return all.compactMap{k,p in
   guard let pkg=(p["Packages"] as? [[String:Any]])?.first(where:{($0["URL"] as? String)?.hasSuffix("/InstallAssistant.pkg")==true}),let u=ours(pkg["URL"] as? String),let n=(pkg["Size"] as? NSNumber)?.int64Value,
    let t=p["Distributions"] as? [String:String],let a=ours(t["English"] ?? t["en"]) else{return nil}
   return (k,n,u,a,p["PostDate"] as? Date)
  }
 }
 static func about(_ s:String)->(name:String,version:String,build:String)?{
  func get(_ p:String)->String?{guard let r=s.range(of:p,options:.regularExpression) else{return nil};return s[r].replacingOccurrences(of:"<[^>]*>",with:"\n",options:.regularExpression).components(separatedBy:"\n").map{$0.trimmingCharacters(in:.whitespaces)}.last{!$0.isEmpty}}
  guard let v=get("<key>VERSION</key>\\s*<string>[^<]{1,30}</string>"),let b=get("<key>BUILD</key>\\s*<string>[^<]{1,30}</string>") else{return nil}
  return (get("<title>[^<]{1,60}</title>").flatMap{$0.hasPrefix("macOS") ? $0:nil} ?? "macOS",v,b)
 }
 struct Device:Hashable{var name:String,id:String}
 static func devices(_ d:Data)->[Device]{
  ((try? JSONSerialization.jsonObject(with:d)) as? [[String:Any]] ?? []).compactMap{x in guard let n=x["name"] as? String,let i=x["identifier"] as? String,i.range(of:"^[A-Za-z]{2,20}[0-9]{1,3},[0-9]{1,3}$",options:.regularExpression) != nil,["iPhone","iPad","iPod","Mac"].contains(where:{i.hasPrefix($0)}) else{return nil};return Device(name:n,id:i)}
 }
 static func firmware(_ d:Data)->[System]{
  let o=(try? JSONSerialization.jsonObject(with:d)) as? [String:Any],f=ISO8601DateFormatter(),name=o?["name"] as? String ?? ""
  return (o?["firmwares"] as? [[String:Any]] ?? []).compactMap{x in
   guard let v=x["version"] as? String,let b=x["buildid"] as? String,let u=ours(x["url"] as? String) else{return nil}
   let s=[x["sha256sum"],x["sha1sum"]].compactMap{$0 as? String}.first{[40,64].contains($0.count) && $0.allSatisfy(\.isHexDigit)}
   return System(id:b+u.lastPathComponent,name:name,version:v,build:b,size:(x["filesize"] as? NSNumber)?.int64Value ?? 0,date:(x["releasedate"] as? String).flatMap{f.date(from:$0)},url:u,sum:s?.lowercased(),open:x["signed"] as? Bool)
  }
 }
 static func newer(_ a:System,_ b:System)->Bool{let r=a.version.compare(b.version,options:.numeric);return r == .orderedSame ? a.build.compare(b.build,options:.numeric) == .orderedDescending:r == .orderedDescending}
}
// 只读 W⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ebDAV 的回答
enum Dav{
 struct Node{var path:String,name:String,size:Int64,folder:Bool,date:Date,type:String}
 static func escape(_ s:String)->String{var ok=CharacterSet.alphanumerics.intersection(CharacterSet(charactersIn:Unicode.Scalar(0)..<Unicode.Scalar(128)));ok.insert(charactersIn:"-._~");return s.addingPercentEncoding(withAllowedCharacters:ok) ?? ""}
 static func safe(_ s:String)->String{String(String.UnicodeScalarView(s.unicodeScalars.filter{$0.value>=32})).replacingOccurrences(of:"&",with:"&amp;").replacingOccurrences(of:"<",with:"&lt;").replacingOccurrences(of:">",with:"&gt;").replacingOccurrences(of:"\"",with:"&quot;")}
 static func stamp(_ d:Date)->String{let f=DateFormatter();f.locale=Locale(identifier:"en_US_POSIX");f.timeZone=TimeZone(identifier:"GMT");f.dateFormat="EEE, dd MMM yyyy HH:mm:ss 'GMT'";return f.string(from:d)}
 static func xml(_ l:[Node])->Data{
  Data(("<?xml version=\"1.0\" encoding=\"utf-8\"?>\n<D:multistatus xmlns:D=\"DAV:\">"+l.map{n in
   "<D:response><D:href>\(safe(n.path))</D:href><D:propstat><D:prop><D:displayname>\(safe(n.name))</D:displayname><D:getlastmodified>\(stamp(n.date))</D:getlastmodified>"
   + (n.folder ? "<D:resourcetype><D:collection/></D:resourcetype>":"<D:resourcetype/><D:getcontentlength>\(n.size)</D:getcontentlength><D:getcontenttype>\(safe(n.type))</D:getcontenttype><D:getetag>\"\(n.size)-\(Int(n.date.timeIntervalSince1970))\"</D:getetag>")
   + "</D:prop><D:status>HTTP/1.1 200 OK</D:status></D:propstat></D:response>"}.joined()+"</D:multistatus>\n").utf8)
 }
 // 把请求里⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的路径拆成一段一段；带 .. 或空字符的一律不认
 static func split(_ raw:String)->[String]?{
  var p=raw;if let u=URLComponents(string:raw),u.scheme != nil{p=u.percentEncodedPath};p=p.components(separatedBy:"?")[0]
  var out=[String]();for x in p.split(separator:"/"){guard let s=String(x).removingPercentEncoding,s != "..",s != ".",!s.contains("/"),!s.contains("\0") else{return nil};out.append(s)};return out
 }
 static func same(_ a:String,_ b:String)->Bool{let x=Array(a.utf8),y=Array(b.utf8);guard x.count==y.count,!x.isEmpty else{return false};return zip(x,y).reduce(UInt8(0)){$0|($1.0^$1.1)}==0}
 // 只接受自⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠己家里网络的设备
 static func near(_ ip:String)->Bool{
  let s=ip.components(separatedBy:"%")[0].lowercased().replacingOccurrences(of:"::ffff:",with:"");if s=="::1" || s.hasPrefix("fe8") || s.hasPrefix("fe9") || s.hasPrefix("fea") || s.hasPrefix("feb") || s.hasPrefix("fc") || s.hasPrefix("fd"){return s.contains(":")}
  let p=s.split(separator:".").compactMap{Int($0)};guard p.count==4 else{return false}
  return p[0]==10 || p[0]==127 || p[0]==192 && p[1]==168 || p[0]==172 && (16...31).contains(p[1]) || p[0]==169 && p[1]==254
 }
}
extension FileTools{
 // 文章里要⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠读出来的文字：去掉标记、网址和代码
 static func spoken(_ raw:String)->String{
  var s=raw.replacingOccurrences(of:"\r\n",with:"\n")
  for (a,b) in [("(?s)```.*?```","\n"),("!\\[[^\\]]*\\]\\([^)]*\\)",""),("\\[([^\\]]+)\\]\\([^)]*\\)","$1"),("https?://\\S+",""),("(?m)^[ \\t]{0,3}#{1,6}[ \\t]*",""),("(?m)^[ \\t]{0,3}>[ \\t]?",""),("(?m)^[ \\t]*[-*+][ \\t]+",""),("(?m)^[ \\t]*([-*_][ \\t]*){3,}$",""),("(?m)^\\|?[ \\t:|-]+\\|?$",""),("[*`~]{1,3}",""),("(?<![A-Za-z0-9])_+|_+(?![A-Za-z0-9])",""),("\\|"," "),("\\[\\[","") ,("\n{3,}","\n\n")]{s=s.replacingOccurrences(of:a,with:b,options:.regularExpression)}
  return s.trimmingCharacters(in:.whitespacesAndNewlines)
 }
 static func tongue(_ s:String)->String?{let r=NLLanguageRecognizer();r.processString(String(s.prefix(4000)));return r.dominantLanguage?.rawValue}
 // 这种语言⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠最合适的系统声音，名字和 say 命令里的一样
 static func voice(_ language:String)->String?{
  let list=String(decoding:run(URL(fileURLWithPath:"/usr/bin/say"),["-v","?"]).out,as:UTF8.self).components(separatedBy:"\n").compactMap{l->(String,String)? in
   guard let r=l.range(of:"\\s+[a-z]{2,3}_[A-Z0-9]{2,3}\\s+#",options:.regularExpression) else{return nil};return (String(l[..<r.lowerBound]),l[r].trimmingCharacters(in:CharacterSet(charactersIn:" #")))
  }
  let home=["zh-Hans":"zh_CN","zh-Hant":"zh_TW","en":"en_US","es":"es_ES","pt":"pt_BR","fr":"fr_FR","de":"de_DE"],want=home[language],short=String(language.prefix(2))
  let fit=list.filter{x in want.map{x.1==$0} ?? x.1.hasPrefix(short+"_")};guard !fit.isEmpty else{return nil}
  let all=AVSpeechSynthesisVoice.speechVoices(),fun=Set(all.filter{$0.voiceTraits.contains(.isNoveltyVoice)}.map(\.name)),main=AVSpeechSynthesisVoice(language:fit[0].1.replacingOccurrences(of:"_",with:"-"))?.name
  func rank(_ n:String)->Int{let q=all.first{$0.name==n}?.quality.rawValue ?? 1;return q*10+(main.map{n==$0 || n.hasPrefix($0+" (")}==true ? 5:0)-(n.contains(" (") && q<2 ? 2:0)-(fun.contains(n) ? 100:0)}
  return fit.enumerated().max{(rank($0.element.0),-$0.offset)<(rank($1.element.0),-$1.offset)}?.element.0
 }
 static func speak(_ f:URL,_ ffmpeg:URL)throws->URL{
  guard weigh(f)<5_000_000,let d=try? Data(contentsOf:f),let raw=OldList.text(d) else{throw Problem("无法读取这个文件")}
  let s=spoken(raw);guard s.count>=2 else{throw Problem("没有可以朗读的文字")}
  let dir=files.temporaryDirectory.appendingPathComponent(UUID().uuidString);try files.createDirectory(at:dir,withIntermediateDirectories:true);defer{try? files.removeItem(at:dir)}
  let text=dir.appendingPathComponent("t.txt"),made=dir.appendingPathComponent("a.m4a"),out=dir.appendingPathComponent("b.m4a");try s.write(to:text,atomically:true,encoding:.utf8)
  let tail=["-o",made.path,"--file-format=m4af","--data-format=aac","-f",text.path],say=URL(fileURLWithPath:"/usr/bin/say"),who=tongue(s).flatMap(voice)
  if who==nil || run(say,["-v",who!]+tail,limit:6*3600).code != 0 || weigh(made)<1000{try? files.removeItem(at:made);_=run(say,tail,limit:6*3600)}
  guard weigh(made)>1000 else{throw Problem("没有可以朗读的文字")}
  let title=s.components(separatedBy:"\n").first.map{String($0.prefix(120))} ?? f.deletingPathExtension().lastPathComponent
  let r=run(ffmpeg,["-nostdin","-v","error","-y","-i",made.path,"-c","copy","-metadata","title="+title,"-movflags","+faststart",out.path])
  let to=free(f.deletingPathExtension().appendingPathExtension("m4a"));try files.moveItem(at:r.code==0 && weigh(out)>1000 ? out:made,to:to);return to
 }
 // 预览图：⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠均匀取一些画面拼成一张，标出时间
 static func sheet(_ f:URL,_ ffmpeg:URL)throws->URL{
  let i=MediaInfo(f,ffmpeg);guard let long=i.length,long>0.2,!i.video.isEmpty else{throw Problem("无法读取这个文件")}
  let across=i.high>i.wide ? 6:4,count=min(across*5,max(across,Int(long))/across*across),wide=i.high>i.wide ? 270:480
  let dir=files.temporaryDirectory.appendingPathComponent(UUID().uuidString);try files.createDirectory(at:dir,withIntermediateDirectories:true);defer{try? files.removeItem(at:dir)}
  let times=(0..<count).map{(Double($0)+0.5)*long/Double(count)}
  DispatchQueue.concurrentPerform(iterations:count){k in _=run(ffmpeg,["-nostdin","-v","error","-y","-threads","2","-ss",String(format:"%.3f",times[k]),"-i",f.path,"-map","0:V:0","-frames:v","1","-vf","scale=\(wide):-2","-pix_fmt","rgb24",dir.appendingPathComponent("\(k).png").path],limit:120)}
  let shots=(0..<count).map{k in CGImageSourceCreateWithURL(dir.appendingPathComponent("\(k).png") as CFURL,nil).flatMap{CGImageSourceCreateImageAtIndex($0,0,nil)}}
  guard let one=shots.compactMap({$0}).first,shots.compactMap({$0}).count*2>=count else{throw Problem(kept)}
  let gap=8,high=one.height,top=84,rows=count/across,w=across*(wide+gap)+gap,h=top+rows*(high+gap)+gap
  guard let c=CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:0,space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:CGImageAlphaInfo.noneSkipLast.rawValue) else{throw Problem(kept)}
  func grey(_ v:CGFloat,_ a:CGFloat=1)->CGColor{CGColor(srgbRed:v,green:v,blue:v,alpha:a)}
  func line(_ s:String,_ size:CGFloat,_ color:CGColor,_ limit:CGFloat)->(CTLine,CGFloat){
   let font=CTFontCreateUIFontForLanguage(.system,size,nil)!,a=NSAttributedString(string:s,attributes:[NSAttributedString.Key(kCTFontAttributeName as String):font,NSAttributedString.Key(kCTForegroundColorAttributeName as String):color])
   let l=CTLineCreateWithAttributedString(a),dots=CTLineCreateWithAttributedString(NSAttributedString(string:"…",attributes:a.attributes(at:0,effectiveRange:nil))),r=CTLineCreateTruncatedLine(l,Double(limit),.middle,dots) ?? l;return (r,CGFloat(CTLineGetTypographicBounds(r,nil,nil,nil)))
  }
  func clock(_ t:Double)->String{let n=Int(t);return n>=3600 ? String(format:"%d:%02d:%02d",n/3600,n/60%60,n%60):String(format:"%d:%02d",n/60,n%60)}
  c.setFillColor(grey(0.09));c.fill(CGRect(x:0,y:0,width:w,height:h))
  c.textPosition=CGPoint(x:gap+6,y:h-38);CTLineDraw(line(f.lastPathComponent,24,grey(1),CGFloat(w-40)).0,c)
  let codec=i.video.range(of:"Video: [a-z0-9]+",options:.regularExpression).map{String(i.video[$0].dropFirst(7)).uppercased()} ?? ""
  c.textPosition=CGPoint(x:gap+6,y:h-68);CTLineDraw(line(["\(i.wide) × \(i.high)",clock(long),ByteCountFormatter.string(fromByteCount:weigh(f),countStyle:.file),codec].filter{!$0.isEmpty}.joined(separator:"   ·   "),18,grey(0.72),CGFloat(w-40)).0,c)
  for (k,s) in shots.enumerated(){
   let x=gap+(k%across)*(wide+gap),y=h-top-(k/across+1)*(high+gap)+gap;c.setFillColor(grey(0.16));c.fill(CGRect(x:x,y:y,width:wide,height:high))
   if let s{c.draw(s,in:CGRect(x:x,y:y,width:wide,height:high))}
   let (t,n)=line(clock(times[k]),16,grey(1),200),box=CGRect(x:CGFloat(x+wide)-n-20,y:CGFloat(y)+6,width:n+14,height:24);c.setFillColor(grey(0,0.62));c.addPath(CGPath(roundedRect:box,cornerWidth:5,cornerHeight:5,transform:nil));c.fillPath()
   c.textPosition=CGPoint(x:box.minX+7,y:box.minY+7);CTLineDraw(t,c)
  }
  let to=free(f.deletingPathExtension().appendingPathExtension("preview.jpg")),tmp=dir.appendingPathComponent("out.jpg")
  guard let g=c.makeImage(),let d=CGImageDestinationCreateWithURL(tmp as CFURL,UTType.jpeg.identifier as CFString,1,nil) else{throw Problem(kept)}
  CGImageDestinationAddImage(d,g,[kCGImageDestinationLossyCompressionQuality:0.88] as CFDictionary);guard CGImageDestinationFinalize(d) else{throw Problem(kept)}
  try files.moveItem(at:tmp,to:to);return to
 }
}
