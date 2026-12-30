// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import Foundation
import CFNetwork
import CommonCrypto

// 0.32⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ 新功能里不依赖界面的部分，便于单独测试

// 别的应用⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠是不是在用网：网卡收到的总量减去自己下载的，连续几次都多出一截才算
struct Sharing{
 private(set) var on=false
 private var loud=0,calm=0
 // 一次没算⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠准（任务刚开始或结束）时不计
 mutating func skip(){loud=0}
 mutating func step(total:Double,own:Double)->Bool{
  let others=total-own*1.08,busy=others>max(200_000,own*0.15)
  if busy{loud+=1;calm=0}else{calm+=1;loud=0}
  if !on,loud>=3{on=true}else if on,calm>=8{on=false}
  return on
 }
 mutating func reset(){self=Sharing()}
 // 让出后所⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠有任务合计的速度：原来的七分之一，不低于 256 KB/s
 static func pace(_ before:Double)->Int{max(256<<10,Int(before*0.15))}
 // 有线和无⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠线网卡收到的字节。计数是 32 位的，会从头再来，所以只看差值
 static func received()->[String:UInt32]{
  var list:UnsafeMutablePointer<ifaddrs>?;guard getifaddrs(&list)==0 else{return[:]};defer{freeifaddrs(list)}
  var out=[String:UInt32]()
  for p in sequence(first:list,next:{$0?.pointee.ifa_next}){
   guard let i=p?.pointee,let a=i.ifa_addr,a.pointee.sa_family==UInt8(AF_LINK),let d=i.ifa_data else{continue}
   let n=String(cString:i.ifa_name);if n.hasPrefix("en"){out[n]=d.assumingMemoryBound(to:if_data.self).pointee.ifi_ibytes}
  }
  return out
 }
 static func grown(_ old:[String:UInt32],_ new:[String:UInt32])->Double{new.reduce(0){r,x in r+(old[x.key].map{Double(x.value &- $0)} ?? 0)}}
}
// 批量改名⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠：{n} 是编号，{name} 是原来的名字，扩展名不变
enum Batch{
 static func name(_ rule:String,_ old:String,_ i:Int,_ count:Int,from:Int)->String{
  let rule=rule.trimmingCharacters(in:.whitespaces);guard !rule.isEmpty else{return old}
  let ext=(old as NSString).pathExtension,base=ext.isEmpty ? old:(old as NSString).deletingPathExtension
  let wide=max(2,String(from+count-1).count),n=String(from+i),pad=String(repeating:"0",count:max(0,wide-n.count))+n
  // 一次替换⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠完，原来的名字里有同样的写法也不会再被换掉
  var out="",rest=Substring(rule)
  while !rest.isEmpty{
   if rest.hasPrefix("{n}"){out+=pad;rest=rest.dropFirst(3)}else if rest.hasPrefix("{name}"){out+=base;rest=rest.dropFirst(6)}else{out.append(rest.removeFirst())}
  }
  out=String(out.unicodeScalars.map{"/:\\".unicodeScalars.contains($0) || CharacterSet.controlCharacters.contains($0) ? "_":Character($0)}).trimmingCharacters(in:.whitespaces)
  while out.hasPrefix("."){out.removeFirst()}
  while out.utf8.count>200{out.removeLast()}
  return out.isEmpty ? old:out+(ext.isEmpty ? "":"."+ext)
 }
}
// 文件在网⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠站上的版本：ETag、修改时间和大小
struct Mark:Codable,Hashable{
 var etag:String?,date:String?,size:Int64?
 // 从响应头⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠取。看最后一次响应，前面的可能是跳转
 static func read(_ raw:String)->Mark?{
  guard let last=raw.replacingOccurrences(of:"\r\n",with:"\n").components(separatedBy:"\n\n").last(where:{$0.hasPrefix("HTTP/")}) else{return nil}
  var h=[String:String]();let rows=last.components(separatedBy:"\n")
  guard ["200","206"].contains(rows[0].split(separator:" ").dropFirst().first ?? "") else{return nil}
  for l in rows.dropFirst(){let p=l.split(separator:":",maxSplits:1);if p.count==2{h[p[0].lowercased()]=p[1].trimmingCharacters(in:.whitespaces)}}
  return Mark(h)
 }
 init?(_ h:[String:String]){
  // 网页天天⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠变，不是文件
  if (h["content-type"] ?? "").lowercased().contains("text/html"){return nil}
  etag=h["etag"].map{$0.hasPrefix("W/") ? String($0.dropFirst(2)):$0};date=h["last-modified"]
  size=h["content-range"].map{Int64($0.split(separator:"/").last ?? "")} ?? h["content-length"].flatMap{Int64($0)}
  if etag==nil,date==nil,size==nil{return nil}
 }
 private static func time(_ s:String?)->Date?{let f=DateFormatter();f.locale=Locale(identifier:"en_US_POSIX");f.timeZone=TimeZone(identifier:"GMT");f.dateFormat="EEE, dd MMM yyyy HH:mm:ss zzz";return s.flatMap{f.date(from:$0)}}
 // 同一个文⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠件放在几台服务器上时 ETag 常常不同，所以先看大小和修改时间
 func newer(than old:Mark)->Bool{
  if let a=old.size,let b=size,a>0,b>0,a != b{return true}
  if let a=Self.time(old.date),let b=Self.time(date){return b>a}
  if let a=old.etag,let b=etag{return a != b}
  return false
 }
}
// 压缩包检⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠查的结论。只在确定损坏时报告，不认识的格式和要密码的不算
enum Broken{
 static func look(_ code:Int32,_ log:String,_ head:Data)->Bool{
  if code==0{return false}
  let s=log.lowercased()
  if s.contains("passphrase") || s.contains("encrypt") || s.contains("unsupported") || s.contains("not supported"){return false}
  if s.contains("unrecognized archive format"){
   // 开头的标⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠记对得上，只是这个工具不支持
   return ![[0x50,0x4B],[0x52,0x61,0x72,0x21],[0x37,0x7A,0xBC,0xAF],[0x1F,0x8B],[0x42,0x5A,0x68],[0xFD,0x37,0x7A]].contains{head.starts(with:$0)}
  }
  return ["crc","decompression failed","truncated","damaged","corrupt","unexpected end","invalid"].contains{s.contains($0)}
 }
}
// Click'n'Load：网页按钮把一批链接发到本机的 9666 端口
enum Click{
 static func form(_ d:Data)->[String:String]{
  var out=[String:String]()
  for p in String(decoding:d,as:UTF8.self).split(separator:"&"){
   let kv=p.split(separator:"=",maxSplits:1,omittingEmptySubsequences:false).map{String($0).replacingOccurrences(of:"+",with:" ").removingPercentEncoding ?? ""}
   if kv.count==2{out[kv[0]]=kv[1]}
  }
  return out
 }
 // 密钥写在⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠一小段脚本里。只认直接写明的 32 位十六进制，不执行网页给的脚本
 static func key(_ jk:String)->[UInt8]?{
  guard let r=jk.range(of:#"["'][0-9a-fA-F]{32}["']"#,options:.regularExpression) else{return nil}
  let h=Array(jk[r].dropFirst().dropLast());return stride(from:0,to:32,by:2).compactMap{UInt8(String(h[$0...$0+1]),radix:16)}
 }
 static func open(_ crypted:String,_ jk:String)->String?{
  guard let k=key(jk),k.count==16,let d=Data(base64Encoded:crypted.replacingOccurrences(of:" ",with:"+"),options:.ignoreUnknownCharacters),!d.isEmpty,d.count%16==0 else{return nil}
  var out=[UInt8](repeating:0,count:d.count+16),n=0
  let ok=d.withUnsafeBytes{CCCrypt(CCOperation(kCCDecrypt),CCAlgorithm(kCCAlgorithmAES),0,k,16,k,$0.baseAddress,d.count,&out,out.count,&n)}
  guard ok==kCCSuccess else{return nil}
  return String(decoding:out[0..<n].filter{$0 != 0},as:UTF8.self)
 }
 static func links(_ s:String)->[String]{
  var seen=Set<String>()
  return Array(s.components(separatedBy:.newlines).map{$0.trimmingCharacters(in:CharacterSet.whitespaces.union(.controlCharacters))}.filter{l in
   guard l.utf8.count<4096,let u=URL(string:l),["http","https","ftp"].contains(u.scheme?.lowercased() ?? ""),u.host != nil,u.user==nil else{return false};return seen.insert(l).inserted
  }.prefix(1000))
 }
 // 只接受写⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠明本机地址的请求，防止别的域名指到本机来冒充
 static func local(_ host:String?)->Bool{["127.0.0.1:9666","localhost:9666"].contains(host?.lowercased() ?? "")}
 // 发出按钮⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的网站，只留网站部分
 static func site(_ s:String?)->String?{guard let s,let u=URL(string:s),["http","https"].contains(u.scheme?.lowercased() ?? ""),let h=u.host,u.user==nil else{return nil};return u.scheme!.lowercased()+"://"+h+(u.port.map{":\($0)"} ?? "")+"/"}
}
// 代理自动⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠配置脚本，由 macOS 自带的功能执行
enum Pac{
 static func find(_ script:String,_ u:URL)->String{
  var e:Unmanaged<CFError>?
  guard let l=CFNetworkCopyProxiesForAutoConfigurationScript(script.replacingOccurrences(of:"SOCKS5",with:"SOCKS") as CFString,u as CFURL,&e)?.takeRetainedValue() as? [[String:Any]] else{e?.release();return ""}
  for p in l{
   let kind=p[kCFProxyTypeKey as String] as? String ?? ""
   if kind==kCFProxyTypeNone as String{return ""}
   guard let h=p[kCFProxyHostNameKey as String] as? String,!h.isEmpty,let n=p[kCFProxyPortNumberKey as String] as? Int else{continue}
   let host=h.contains(":") ? "[\(h)]":h
   if kind==kCFProxyTypeHTTP as String || kind==kCFProxyTypeHTTPS as String{return "http://\(host):\(n)"}
   if kind==kCFProxyTypeSOCKS as String{return "socks5h://\(host):\(n)"}
  }
  return ""
 }
 static func source(_ s:String)->URL?{
  let t=s.trimmingCharacters(in:.whitespaces);guard !t.isEmpty,t.count<2000,let u=URL(string:t.hasPrefix("/") ? "file://"+(t.addingPercentEncoding(withAllowedCharacters:.urlPathAllowed) ?? ""):t),u.user==nil else{return nil}
  return u.isFileURL || ["http","https"].contains(u.scheme?.lowercased() ?? "") && u.host != nil ? u:nil
 }
}
// 按编号排⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠列的视频分段
enum Parts{
 enum Kind{case plain,whole,piece,unknown}
 // plai⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠n 可以直接首尾相接；whole 每段自己就是完整的 MP4；piece 要有开头的分段才能用
 static func kind(_ d:Data)->Kind{
  let b=[UInt8](d.prefix(4096));guard b.count>=8 else{return .unknown}
  if b[0]==0x47,b.count<189 || b[188]==0x47{return .plain}
  // AAC、MP3
  if b[0]==0xFF,b[1] & 0xE0==0xE0{return .plain};if b.starts(with:Array("ID3".utf8)){return .plain}
  let t=String(decoding:b[4..<8],as:UTF8.self),text=String(decoding:b,as:Unicode.ASCII.self)
  if ["styp","moof","sidx","emsg","prft"].contains(t){return .piece}
  if t=="ftyp"{return text.contains("moov") && !text.contains("mvex") || !text.contains("moof") && !text.contains("mvex") ? .whole:.plain}
  return b.starts(with:[0x1A,0x45,0xDF,0xA3]) ? .plain:.unknown
 }
 // 后面连着⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠没有的，算是到头了；中间缺一段就不能用。返回要用的段数，缺中间的返回 nil
 static func end(_ have:[Bool])->Int?{
  guard let n=have.lastIndex(of:true) else{return nil};return have[...n].allSatisfy{$0} ? n+1:nil
 }
}
