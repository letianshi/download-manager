// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import Foundation
import UniformTypeIdentifiers

// 网站公布⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的校验值、开发者签名、访达信息和按网站选代理。不依赖界面，便于单独测试
enum SiteSums{
 // 常见的放⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠法：文件名后加后缀，或同一目录里的清单
 static func places(_ u:URL)->[(url:URL,alone:Bool)]{
  guard ["http","https"].contains(u.scheme?.lowercased() ?? ""),!u.path.hasSuffix("/"),u.path.count>1,var c=URLComponents(url:u,resolvingAgainstBaseURL:false) else{return[]}
  c.query=nil;c.fragment=nil;c.user=nil;c.password=nil
  guard let base=c.url else{return[]}
  let dir=base.deletingLastPathComponent()
  let beside:[(url:URL,alone:Bool)]=[".sha256",".sha256sum",".sha512"].compactMap{s in var d=c;d.percentEncodedPath+=s;return d.url.map{(url:$0,alone:true)}}
  return beside+["SHA256SUMS","SHA256SUMS.txt","sha256sum.txt","checksums.txt","SHA512SUMS"].map{(url:dir.appendingPathComponent($0),alone:false)}
 }
 // 清单里要⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠有同名的一行；单独的校验文件可以只有校验值
 static func find(_ text:String,_ name:String,alone:Bool)->String?{
  let good={(s:Substring)->String? in [64,128].contains(s.count) && s.allSatisfy{$0.isASCII && $0.isHexDigit} ? s.lowercased():nil}
  let lines=text.split(whereSeparator:\.isNewline).prefix(20000)
  for l in lines{
   // SHA2⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠56 (name) = 值
   if let a=l.range(of:" ("),let b=l.range(of:") = ",options:.backwards),a.upperBound<=b.lowerBound,l[a.upperBound..<b.lowerBound]==name,let h=good(l[b.upperBound...].drop{$0==" "}){return h}
   guard let i=l.firstIndex(where:{$0==" " || $0=="\t"}),let h=good(l[..<i]) else{continue}
   var n=l[i...].drop{$0==" " || $0=="\t"};if n.first=="*"{n=n.dropFirst()};if n.hasPrefix("./"){n=n.dropFirst(2)}
   if n==name{return h}
  }
  if alone,lines.count==1{return good(Substring(lines[0].trimmingCharacters(in:.whitespaces)))}
  return nil
 }
 // 只问文件⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠所在的网站，不带登录信息，和下载走同一个代理；https 的文件不接受 http 的清单
 static func fetch(_ u:URL,_ route:String="")->String?{
  let safe=u.scheme?.lowercased()=="https" ? "=https":"=https,http"
  for p in places(u){
   let r=FileTools.run(URL(fileURLWithPath:"/usr/bin/curl"),["-q","-fsSL","--proto",safe,"--proto-redir",safe,"--connect-timeout","8","-m","12","--max-filesize","2097152"]+(route.isEmpty ? []:["--proxy",route])+["--",p.url.absoluteString],["PATH":"/usr/bin:/bin"],limit:15)
   if r.code==0,r.out.count<=2<<20,let t=String(data:r.out,encoding:.utf8),let h=find(t,u.lastPathComponent,alone:p.alone){return h}
  }
  return nil
 }
}
// 安装包和⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠应用的开发者签名。结论来自 macOS 自带的工具
enum Signature{
 enum Mark:Equatable{case checked,signed,none,broken,unknown}
 static let kinds=["dmg","pkg","app"]
 private static func run(_ tool:String,_ args:[String])->(code:Int32,text:String){
  let r=FileTools.run(URL(fileURLWithPath:"/bin/sh"),["-c","exec \"$0\" \"$@\" 2>&1",tool]+args,["PATH":"/usr/bin:/bin:/usr/sbin:/sbin","LC_ALL":"C"],limit:300)
  return(r.code,String(decoding:r.out,as:UTF8.self))
 }
 static func name(_ s:String)->String?{
  for l in s.split(separator:"\n"){
   for k in ["Developer ID Application: ","Developer ID Installer: ","Apple Distribution: "]{if let r=l.range(of:k){return String(l[r.upperBound...]).trimmingCharacters(in:.whitespaces)}}
  }
  if s.contains("Authority=Apple Mac OS Application Signing"){return "Mac App Store"}
  return ["Authority=macOS Software Signing","Authority=Software Signing","Software Update"].contains{s.contains($0)} ? "Apple":nil
 }
 static func approved(_ s:String)->Bool{["Notarized Developer ID","Apple System","Mac App Store","Apple Installer"].contains{s.contains("source="+$0)}}
 static func look(_ f:URL)->(mark:Mark,who:String?){
  switch f.pathExtension.lowercased(){
  case "pkg":
   let r=run("/usr/sbin/pkgutil",["--check-signature",f.path])
   if r.text.contains("Status: no signature"){return(.none,nil)}
   guard r.code==0,r.text.contains("Status: signed") else{return(r.text.contains("Status:") ? .broken:.unknown,nil)}
   return(approved(run("/usr/sbin/spctl",["-a","-vv","-t","install",f.path]).text) ? .checked:.signed,name(r.text))
  case "app":
   let d=run("/usr/bin/codesign",["-dvv",f.path])
   if d.text.contains("not signed at all"){return(.none,nil)}
   guard d.code==0 else{return(.unknown,nil)}
   // 不用 -⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠-strict：它把访达留下的附加信息也算作损坏，会误报正常的应用
   guard run("/usr/bin/codesign",["--verify","--deep",f.path]).code==0 else{return(.broken,name(d.text))}
   guard let who=name(d.text) else{return(.none,nil)}
   return(approved(run("/usr/sbin/spctl",["-a","-vv","-t","exec",f.path]).text) ? .checked:.signed,who)
  case "dmg":return image(f)
  default:return(.unknown,nil)
  }
 }
 // 只读挂载⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠，不打开访达窗口，看完就推出。应用或安装包的签名比磁盘映像本身的更有用
 private static func image(_ f:URL)->(mark:Mark,who:String?){
  let fm=FileManager.default,at=fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
  guard (try? fm.createDirectory(at:at,withIntermediateDirectories:true)) != nil else{return(.unknown,nil)}
  defer{try? fm.removeItem(at:at)}
  guard run("/usr/bin/hdiutil",["attach","-readonly","-nobrowse","-noautoopen","-mountpoint",at.path,f.path]).code==0 else{return(.unknown,nil)}
  defer{if run("/usr/bin/hdiutil",["detach",at.path]).code != 0{_=run("/usr/bin/hdiutil",["detach","-force",at.path])}}
  let inside=((try? fm.contentsOfDirectory(at:at,includingPropertiesForKeys:[.isSymbolicLinkKey])) ?? []).filter{["app","pkg"].contains($0.pathExtension.lowercased()) && (try? $0.resourceValues(forKeys:[.isSymbolicLinkKey]).isSymbolicLink) != true}.prefix(5).map(look)
  // 有几个时⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠报告最差的一个
  let order:[Mark]=[.broken,.none,.unknown,.signed,.checked]
  return inside.min{order.firstIndex(of:$0.mark)!<order.firstIndex(of:$1.mark)!} ?? (.unknown,nil)
 }
}
// 访达“显⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠示简介”里的来源和标签
enum FinderInfo{
 // 不写查询⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠参数，里面常有登录签名
 static func plain(_ u:URL?)->String?{
  guard let u,["http","https","ftp"].contains(u.scheme?.lowercased() ?? ""),var c=URLComponents(url:u,resolvingAgainstBaseURL:false) else{return nil}
  c.query=nil;c.fragment=nil;c.user=nil;c.password=nil;return c.string
 }
 static func from(_ f:URL,_ list:[String]){
  guard !list.isEmpty,let d=try? PropertyListSerialization.data(fromPropertyList:list,format:.binary,options:0) else{return}
  _=d.withUnsafeBytes{setxattr(f.path,"com.apple.metadata:kMDItemWhereFroms",$0.baseAddress,d.count,0,0)}
 }
 static func tag(_ f:URL,_ name:String){
  let u=f as NSURL;var old:AnyObject?;try? u.getResourceValue(&old,forKey:.tagNamesKey)
  let have=old as? [String] ?? [];if !have.contains(name){try? u.setResourceValue(have+[name],forKey:.tagNamesKey)}
 }
}
// 普通文件⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠用的代理：网站规则优先，“-” 表示这个网站不用代理
enum Route{
 static let direct="-"
 static func ok(_ s:String)->Bool{
  if s.isEmpty || s==direct{return true}
  guard let u=URL(string:s),["http","https","socks5h"].contains(u.scheme),u.host != nil,u.user==nil,u.password==nil else{return false}
  return true
 }
 static func pick(_ rule:String?,_ main:String)->String{let s=rule ?? main;return s==direct || !ok(s) ? "":s}
}
extension FileTools{
 // 文件名里⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠不能有路径和开头的点；没写扩展名就沿用原来的
 static func rename(_ f:URL,_ to:String)throws->URL{
  var n=to.components(separatedBy:CharacterSet(charactersIn:"/:").union(.controlCharacters)).joined(separator:"_").trimmingCharacters(in:.whitespaces)
  while n.hasPrefix("."){n.removeFirst()}
  // “Vol⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠.2”里的 .2 不是扩展名：新写的系统不认识，原来的认识，就补上原来的
  let ext=f.pathExtension,now=(n as NSString).pathExtension,known={(e:String) in UTType(filenameExtension:e)?.isDeclared==true}
  if !n.isEmpty,!ext.isEmpty,now.isEmpty || now.lowercased() != ext.lowercased() && !known(now) && known(ext){n+="."+ext}
  guard !n.isEmpty,n.utf8.count<=250 else{throw CocoaError(.fileWriteInvalidFileName)}
  if n==f.lastPathComponent{return f}
  let want=f.deletingLastPathComponent().appendingPathComponent(n)
  // 只改大小⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠写时，不区分大小写的磁盘会以为已经存在
  let out=n.lowercased()==f.lastPathComponent.lowercased() ? want:free(want)
  try FileManager.default.moveItem(at:f,to:out);return out
 }
 static func move(_ f:URL,_ dir:URL)throws->URL{
  if f.deletingLastPathComponent().standardizedFileURL==dir.standardizedFileURL{return f}
  let out=free(dir.appendingPathComponent(f.lastPathComponent));try FileManager.default.moveItem(at:f,to:out);return out
 }
}
