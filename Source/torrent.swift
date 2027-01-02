// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import Foundation
import CryptoKit

// 种子文件⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠和磁力链接的解析、aria2 的参数与进度。不依赖界面，便于单独测试
struct Torrent{
 struct File:Identifiable{var id:Int,path:String,size:Int64,pad:Bool}
 var name:String,hash:String,files:[File],secret:Bool,trackers:[String]
 private indirect enum Node{case number(Int64),text(Range<Int>),list([Node]),table([String:(Node,Range<Int>)])}
 private struct Reader{
  let b:[UInt8];var i=0,count=0
  init(_ d:Data){b=[UInt8](d)}
  mutating func digits(_ end:UInt8)->Int64?{
   let start=i;while i<b.count,b[i] != end,i-start<20{i+=1}
   guard i<b.count,b[i]==end,let s=String(bytes:b[start..<i],encoding:.ascii),s.range(of:"^(0|-?[1-9][0-9]*)$",options:.regularExpression) != nil,let n=Int64(s) else{return nil}
   i+=1;return n
  }
  mutating func text()->Range<Int>?{
   guard let n=digits(58),n>=0,n<=Int64(b.count-i) else{return nil}
   let r=i..<i+Int(n);i=r.upperBound;return r
  }
  mutating func node(_ depth:Int)->Node?{
   count+=1;guard i<b.count,depth<24,count<2_000_000 else{return nil}
   switch b[i]{
   case 105:i+=1;return digits(101).map{.number($0)}
   case 108:
    i+=1;var l=[Node]()
    while i<b.count,b[i] != 101{guard let x=node(depth+1) else{return nil};l.append(x)}
    guard i<b.count else{return nil};i+=1;return .list(l)
   case 100:
    i+=1;var t=[String:(Node,Range<Int>)]()
    while i<b.count,b[i] != 101{
     guard let k=text() else{return nil};let start=i
     guard let x=node(depth+1),k.count<200 else{return nil}
     let key=String(decoding:b[k],as:UTF8.self);guard t[key]==nil else{return nil};t[key]=(x,start..<i)
    }
    guard i<b.count else{return nil};i+=1;return .table(t)
   default:return text().map{.text($0)}
   }
  }
 }
 // 界面和文⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠件名里不显示控制字符和改变书写方向的字符
 static func clean(_ s:String)->String{
  String(String.UnicodeScalarView(s.unicodeScalars.filter{!CharacterSet.controlCharacters.contains($0) && !(0x202A...0x202E).contains($0.value) && !(0x2066...0x2069).contains($0.value)}))
 }
 // 名字太长⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠时从中间截短，扩展名留着
 static func fit(_ s:String,_ most:Int=200)->String{
  guard s.utf8.count>most else{return s}
  let tail=s.range(of:"(\\.tar)?\\.[A-Za-z0-9]{1,8}$",options:[.regularExpression,.caseInsensitive]).map{String(s[$0])} ?? ""
  var t=String(s.dropLast(tail.count));while t.utf8.count+tail.utf8.count>most || t.last==" "{t.removeLast()};return t+tail
 }
 // 网址最后⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠一段做文件名，太长时截短，扩展名留着
 static func name(_ u:URL)->String{
  let s=clean(u.lastPathComponent).replacingOccurrences(of:"/",with:"_").replacingOccurrences(of:":",with:"_");return s.isEmpty || s=="_" || s.hasPrefix(".") ? "download":fit(s)
 }
 // 只去掉真⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠正的扩展名，名字里本来就有的点（第1.5集）留着
 static func stem(_ s:String)->String{["mp4","m4v","mov","mkv","webm","flv","ts","avi","mp3","m4a","m3u8","mpd"].contains((s as NSString).pathExtension.lowercased()) ? (s as NSString).deletingPathExtension:s}
 static func fileName(_ s:String)->String{
  var t=clean(s).replacingOccurrences(of:"/",with:"_").replacingOccurrences(of:":",with:"_").trimmingCharacters(in:.whitespaces)
  t=fit(t)
  return t.isEmpty || t.hasPrefix(".") ? "torrent"+t:t
 }
 init?(_ d:Data){
  guard d.count<=32<<20 else{return nil}
  var r=Reader(d)
  guard case .table(let top)?=r.node(0),r.i==r.b.count,let (raw,span)=top["info"],case .table(let info)=raw else{return nil}
  let b=r.b
  func text(_ n:Node?)->String?{if case .text(let x)?=n{return String(decoding:b[x],as:UTF8.self)};return nil}
  func number(_ n:Node?)->Int64?{if case .number(let x)?=n{return x};return nil}
  // 只有 v⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠2 哈希的种子没有 pieces，aria2 不支持
  guard case .text(let pieces)?=info["pieces"]?.0,!pieces.isEmpty,pieces.count%20==0,let step=number(info["piece length"]?.0),step>0,step<=1<<30,
   let title=text(info["name.utf-8"]?.0) ?? text(info["name"]?.0),!title.isEmpty else{return nil}
  var list=[File](),total:Int64=0
  if let n=number(info["length"]?.0){list=[File(id:1,path:Torrent.clean(title),size:n,pad:false)];total=n}
  else if case .list(let rows)?=info["files"]?.0{
   for row in rows{
    guard case .table(let f)=row,let n=number(f["length"]?.0),n>=0,n<=1<<50,case .list(let parts)?=f["path.utf-8"]?.0 ?? f["path"]?.0 else{return nil}
    let names=parts.compactMap{text($0)};guard !names.isEmpty,names.count==parts.count,!names.contains(where:{$0.isEmpty || $0==".." || $0=="." || $0.contains("/")}) else{return nil}
    list.append(File(id:list.count+1,path:Torrent.clean(names.joined(separator:"/")),size:n,pad:text(f["attr"]?.0)?.contains("p")==true));total+=n
    guard total<=1<<52 else{return nil}
   }
  }
  guard !list.isEmpty,total>0,total<=1<<52,(total+step-1)/step==Int64(pieces.count/20) else{return nil}
  name=Torrent.fileName(title);files=list
  hash=Insecure.SHA1.hash(data:Data(b[span])).map{String(format:"%02x",$0)}.joined()
  secret=number(info["private"]?.0)==1
  var all=[text(top["announce"]?.0)].compactMap{$0}
  if case .list(let tiers)?=top["announce-list"]?.0{for case .list(let t) in tiers{all+=t.compactMap{text($0)}}}
  trackers=Torrent.usable(all)
 }
 static func usable(_ l:[String])->[String]{
  var seen=Set<String>()
  return Array(l.filter{s in s.count<500 && ["http","https","udp"].contains(URL(string:s)?.scheme?.lowercased() ?? "") && URL(string:s)?.host != nil && seen.insert(s).inserted}.prefix(20))
 }
 func size(_ chosen:Set<Int>)->Int64{files.reduce(0){$0+(chosen.contains($1.id) ? $1.size:0)}}
 // 私有种子⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的追踪地址里可能有个人密钥，不放进可以复制的链接
 var link:URL{Magnet(hash:hash,name:name,trackers:secret ? []:trackers).url}
}
struct Magnet:Equatable{
 var hash:String,name:String?,trackers:[String]
 init(hash:String,name:String?,trackers:[String]){self.hash=hash;self.name=name;self.trackers=trackers}
 // 只取哈希⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠、名称和追踪地址，其他参数不使用
 init?(_ s:String){
  let t=s.trimmingCharacters(in:.whitespacesAndNewlines)
  guard t.count<=16000,t.lowercased().hasPrefix("magnet:?"),let q=URLComponents(string:t)?.queryItems else{return nil}
  guard let h=q.lazy.filter({$0.name.lowercased()=="xt" || $0.name.lowercased().hasPrefix("xt.")}).compactMap({Magnet.digest($0.value ?? "")}).first else{return nil}
  hash=h;name=q.first{$0.name=="dn"}?.value.flatMap{$0.isEmpty ? nil:Torrent.fileName($0.replacingOccurrences(of:"+",with:" "))}
  trackers=Torrent.usable(q.filter{$0.name=="tr" || $0.name.hasPrefix("tr.")}.compactMap(\.value))
 }
 static func digest(_ s:String)->String?{
  let p="urn:btih:";guard s.lowercased().hasPrefix(p) else{return nil}
  let h=s.dropFirst(p.count).lowercased()
  if h.count==40,h.allSatisfy({"0123456789abcdef".contains($0)}){return h}
  guard h.count==32 else{return nil}
  var bits:UInt64=0,n=0,out=""
  for c in h{
   guard let v=Array("abcdefghijklmnopqrstuvwxyz234567").firstIndex(of:c) else{return nil}
   bits=(bits<<5 | UInt64(v)) & 0xFFFFFF;n+=5
   if n>=8{n-=8;out+=String(format:"%02x",Int((bits>>UInt64(n)) & 0xFF))}
  }
  return out
 }
 var url:URL{
  var ok=CharacterSet.alphanumerics;ok.insert(charactersIn:"-._~")
  func e(_ s:String)->String{s.addingPercentEncoding(withAllowedCharacters:ok) ?? ""}
  return URL(string:"magnet:?xt=urn:btih:"+hash+(name.map{"&dn="+e($0)} ?? "")+trackers.map{"&tr="+e($0)}.joined())!
 }
}
enum Aria{
 static func ranges(_ s:[Int])->String{
  var out=[String](),a=0,b=0
  for i in s.sorted()+[Int.max]{if i==b+1,a>0{b=i;continue};if a>0{out.append(a==b ? "\(a)":"\(a)-\(b)")};a=i;b=i}
  return out.joined(separator:",")
 }
 // 不读取用⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠户的 aria2 配置，不开放控制端口；Download Manager 退出后自动停止；下载完不继续做种
 // 做种：到⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠达分享率或满 24 小时就停。文件已核对过，不再下载
 static func seed(_ ratio:Double)->[String]{["--seed-ratio=\(ratio)","--seed-time=1440","--check-integrity=true","--bt-hash-check-seed=true","--bt-stop-timeout=0","--bt-remove-unselected-file=false"]}
 // 交给改过⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的 aria2（见 aria2.patch）：按客户端名称的开头拒绝连接。迅雷、影音先锋、QQ 旋风、百度网盘
 static func block(_ on:Bool?)->[String:String]{on==true ? ["FLUX_BLOCK":"-XL,-SD,-XF,-QD,-BN"]:[:]}
 static func extra(_ trackers:[String])->[String]{trackers.isEmpty ? []:["--bt-tracker="+trackers.joined(separator:",")]}
 // aria⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠2 只能优先下载开头和结尾，不能严格按顺序
 static let ends=["--bt-prioritize-piece=head=16M,tail=4M"]
 static func options(_ dir:URL,_ dht:URL?,upload:Int,download:Int=0)->[String]{
  let network=dht.map{["--enable-dht=true","--dht-file-path="+$0.path,"--dht-entry-point=dht.transmissionbt.com:6881"]} ?? ["--enable-dht=false"]
  return network+["--no-conf=true","--enable-rpc=false","--stop-with-process=\(ProcessInfo.processInfo.processIdentifier)","--file-allocation=none","--auto-save-interval=10",
   "--summary-interval=0","--human-readable=false","--download-result=hide","--enable-color=false","--console-log-level=error","--check-certificate=true",
   "--seed-time=0","--bt-stop-timeout=600","--bt-remove-unselected-file=true","--max-overall-upload-limit=\(max(0,upload))K","--max-overall-download-limit=\(max(0,download))M","--dir="+dir.path]
 }
 static func metadata(_ m:Magnet)->[String]{["--bt-metadata-only=true","--bt-save-metadata=true",m.url.absoluteString]}
 static func files(_ meta:URL,_ select:[Int]?)->[String]{(select.map{["--select-file="+ranges($0)]} ?? [])+[meta.path]}
 // [#20⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠89b0 400000B/34000000B(1%) CN:1 SD:1 DL:115700B]
 static func progress(_ line:String)->(done:Int64,total:Int64,peers:Int)?{
  guard let m=line.range(of:"^\\[#[0-9a-f]+ [0-9]+B/[0-9]+B",options:.regularExpression) else{return nil}
  let n=line[m].split(separator:" ")[1].split(separator:"/").compactMap{Int64($0.dropLast())}
  let c=line.range(of:" CN:[0-9]+",options:.regularExpression).flatMap{Int(line[$0].dropFirst(4))} ?? 0
  return n.count==2 ? (n[0],n[1],c):nil
 }
}
struct Unreadable:LocalizedError{var errorDescription:String?{"无法读取这个文件"}}
// 制作种子
enum Maker{
 static func bencode(_ v:Any)->Data{
  switch v{
  case let d as Data:return Data("\(d.count):".utf8)+d
  case let s as String:return bencode(Data(s.utf8))
  case let n as Int64:return Data("i\(n)e".utf8)
  case let l as [Any]:return l.reduce(Data("l".utf8)){$0+bencode($1)}+Data("e".utf8)
  case let t as [String:Any]:return t.sorted{Data($0.key.utf8).lexicographicallyPrecedes(Data($1.key.utf8))}.reduce(Data("d".utf8)){$0+bencode($1.key)+bencode($1.value)}+Data("e".utf8)
  default:return Data()
  }
 }
 // 每块 1⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠6 KB 到 16 MB，尽量不超过两千块
 static func step(_ total:Int64)->Int{var n=16384;while n<16<<20,total/Int64(n)>2000{n*=2};return n}
 static func make(_ f:URL,_ trackers:[String],_ secret:Bool,_ step:(Double)->Bool)throws->Data{
  let bad=Unreadable(),fm=FileManager.default;var folder:ObjCBool=false
  guard fm.fileExists(atPath:f.path,isDirectory:&folder) else{throw bad}
  var list=[(url:URL,path:[String],size:Int64)]()
  func length(_ u:URL)->Int64?{((try? fm.attributesOfItem(atPath:u.path))?[.size] as? NSNumber)?.int64Value}
  if folder.boolValue{
   let base=f.standardizedFileURL.pathComponents.count
   guard let all=fm.enumerator(at:f.standardizedFileURL,includingPropertiesForKeys:[.isRegularFileKey,.isSymbolicLinkKey],options:[.skipsHiddenFiles]) else{throw bad}
   for case let u as URL in all{
    let v=try u.resourceValues(forKeys:[.isRegularFileKey,.isSymbolicLinkKey]);guard v.isRegularFile==true,v.isSymbolicLink != true,let n=length(u) else{continue}
    list.append((u,Array(u.standardizedFileURL.pathComponents.dropFirst(base)),n))
   }
   list.sort{$0.path.joined(separator:"/")<$1.path.joined(separator:"/")}
  }else{guard let n=length(f) else{throw bad};list=[(f,[],n)]}
  let total=list.reduce(0){$0+$1.size};guard total>0 else{throw bad}
  let one=Self.step(total);var pieces=Data(),now=Insecure.SHA1(),inside=0,done:Int64=0
  for x in list{
   let h=try FileHandle(forReadingFrom:x.url);defer{try? h.close()};var left=x.size
   while left>0{
    let go=try autoreleasepool{()->Bool in
     guard let d=try h.read(upToCount:Int(min(left,Int64(one-inside)))),!d.isEmpty else{throw bad}
     now.update(data:d);inside+=d.count;left-=Int64(d.count);done+=Int64(d.count)
     if inside==one{pieces.append(contentsOf:now.finalize());now=Insecure.SHA1();inside=0}
     return step(Double(done)/Double(total))
    }
    if !go{throw CancellationError()}
   }
   // 制作时文⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠件变长了，得到的种子会对不上
   if length(x.url) != x.size{throw bad}
  }
  if inside>0{pieces.append(contentsOf:now.finalize())}
  var info:[String:Any]=["name":f.lastPathComponent,"piece length":Int64(one),"pieces":pieces]
  if folder.boolValue{info["files"]=list.map{["length":$0.size,"path":$0.path as [Any]] as [String:Any]}}else{info["length"]=total}
  if secret{info["private"]=Int64(1)}
  var top:[String:Any]=["info":info];if let a=trackers.first{top["announce"]=a};if trackers.count>1{top["announce-list"]=trackers.map{[$0] as [Any]} as [Any]}
  return bencode(top)
 }
}
