// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import Foundation
import CryptoKit

// 下载完成⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠后的文件处理：核对校验值、解压、取出声音、字幕和播放列表。不依赖界面，便于单独测试
enum FileTools{
 struct Problem:LocalizedError{var errorDescription:String?;init(_ s:String){errorDescription=s}}
 // 运行程序⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠并返回标准输出；不经过 shell，日志不保存
 static func run(_ exe:URL,_ args:[String],_ env:[String:String]?=nil,_ dir:URL?=nil,limit:TimeInterval=3600)->(code:Int32,out:Data){
  let p=Process(),pipe=Pipe();p.executableURL=exe;p.arguments=args
  if let env{p.environment=env};if let dir{p.currentDirectoryURL=dir}
  p.standardInput=FileHandle.nullDevice;p.standardOutput=pipe;p.standardError=FileHandle.nullDevice
  guard (try? p.run()) != nil else{return(-1,Data())}
  let timer=DispatchWorkItem{if p.isRunning{p.terminate()}}
  DispatchQueue.global().asyncAfter(deadline:.now()+limit,execute:timer)
  let d=pipe.fileHandleForReading.readDataToEndOfFile();p.waitUntilExit();timer.cancel()
  return(p.terminationStatus,d)
 }
 // 目录里还没有的名字
 static func free(_ u:URL)->URL{
  let dir=u.deletingLastPathComponent(),name=u.lastPathComponent;var r=u,k=1
  while FileManager.default.fileExists(atPath:r.path){r=dir.appendingPathComponent("\(k)-"+name);k+=1}
  return r
 }
 // 校验值：⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠按长度判断算法，允许空格、大小写和“SHA256:”前缀
 static func checksum(_ s:String)->String?{
  let t=s.lowercased().replacingOccurrences(of:"^\\s*(md5|sha-?(1|256|512))\\s*[:=]\\s*",with:"",options:.regularExpression).filter{!$0.isWhitespace}
  return [32,40,64,128].contains(t.count) && t.allSatisfy{"0123456789abcdef".contains($0)} ? t:nil
 }
 static func digest(_ f:URL,_ length:Int)throws->String{
  func all<H:HashFunction>(_ kind:H.Type)throws->String{
   let h=try FileHandle(forReadingFrom:f);defer{try? h.close()};var x=H()
   while try autoreleasepool(invoking:{()->Bool in guard let d=try h.read(upToCount:4<<20),!d.isEmpty else{return false};x.update(data:d);return true}){}
   return x.finalize().map{String(format:"%02x",$0)}.joined()
  }
  switch length{case 32:return try all(Insecure.MD5.self);case 40:return try all(Insecure.SHA1.self);case 64:return try all(SHA256.self);default:return try all(SHA512.self)}
 }
 static let archives=[".tar.gz",".tar.bz2",".tar.xz",".tgz",".tbz",".txz",".tar",".zip",".7z",".rar"]
 static func archive(_ f:URL)->String?{archives.first{f.lastPathComponent.lowercased().hasSuffix($0) && f.lastPathComponent.count>$0.count}}
 // 解到同目⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠录的新文件夹。系统自带的 tar 会拒绝绝对路径、.. 和穿过符号链接的条目；网上文件的安全标记也一并带过去
 static var python:URL?,unlocker:URL?
 static let needsPassword="解压需要密码"
 static func unpack(_ f:URL,_ passwords:[String]=[])throws->URL{
  guard let ext=archive(f) else{throw Problem("解压失败，文件可能已损坏或有密码")}
  let to=free(f.deletingLastPathComponent().appendingPathComponent(String(f.lastPathComponent.dropLast(ext.count))))
  // 密码经管⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠道交给脚本，不出现在进程参数里
  let p=Process(),i=Pipe(),o=Pipe();p.executableURL=python;p.arguments=["-I","-B",unlocker?.path ?? ""];p.standardInput=i;p.standardOutput=o;p.standardError=FileHandle.nullDevice
  try p.run();try? i.fileHandleForWriting.write(contentsOf:JSONSerialization.data(withJSONObject:["file":f.path,"to":to.path,"passwords":passwords]));try? i.fileHandleForWriting.close()
  let out=o.fileHandleForReading.readDataToEndOfFile();p.waitUntilExit()
  let r=(try? JSONSerialization.jsonObject(with:out)) as? [String:Any] ?? [:]
  guard r["ok"] != nil else{
   try? FileManager.default.removeItem(at:to)
   throw Problem(r["error"] as? String=="password" ? needsPassword:r["error"] as? String=="kind" ? "这种加密方式的压缩包不支持":"解压失败，文件可能已损坏或有密码")
  }
  let key="com.apple.quarantine",size=getxattr(f.path,key,nil,0,0,0)
  if size>0{
   var b=[UInt8](repeating:0,count:size)
   if getxattr(f.path,key,&b,size,0,0)==size{mark(to,b)}
  }
  return to
 }
 // 给文件或⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠整个文件夹加上“来自网上”的安全标记
 static func mark(_ to:URL,_ b:[UInt8]){
  let key="com.apple.quarantine"
  _=setxattr(to.path,key,b,b.count,0,XATTR_NOFOLLOW)
  guard let all=FileManager.default.enumerator(at:to,includingPropertiesForKeys:nil) else{return}
  for case let u as URL in all{
   // 只读文件⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠要先放开写权限才能加标记，之后还原
   if setxattr(u.path,key,b,b.count,0,XATTR_NOFOLLOW) != 0,errno==EACCES{var s=stat();if lstat(u.path,&s)==0,s.st_mode & S_IFMT != S_IFLNK{chmod(u.path,s.st_mode|0o200);_=setxattr(u.path,key,b,b.count,0,XATTR_NOFOLLOW);chmod(u.path,s.st_mode)}}
  }
 }
 // 声音本身⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠是 AAC 时原样取出，否则转成 AAC
 static func audio(_ f:URL,_ ffmpeg:URL)throws->URL{
  let to=free(f.deletingPathExtension().appendingPathExtension("m4a")),tmp=to.deletingLastPathComponent().appendingPathComponent("."+UUID().uuidString+".m4a")
  defer{try? FileManager.default.removeItem(at:tmp)}
  for codec in [["copy"],["aac","-b:a","192k"]]{
   let r=run(ffmpeg,["-nostdin","-v","error","-y","-i",f.path,"-map","0:a:0","-vn","-c:a"]+codec+["-movflags","+faststart",tmp.path])
   if r.code==0,((try? FileManager.default.attributesOfItem(atPath:tmp.path)[.size] as? Int) ?? 0)>1000{try FileManager.default.moveItem(at:tmp,to:to);return to}
  }
  throw Problem("没有可保存的声音")
 }
 // 存为 M⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠P3：声音本身是 MP3 时原样取出，否则按约 190 kb/s 的可变码率转换，保留标题等信息
 static func mp3(_ f:URL,_ ffmpeg:URL)throws->URL{
  let to=free(f.deletingPathExtension().appendingPathExtension("mp3")),tmp=to.deletingLastPathComponent().appendingPathComponent("."+UUID().uuidString+".mp3")
  defer{try? FileManager.default.removeItem(at:tmp)}
  let head=String(decoding:run(URL(fileURLWithPath:"/bin/sh"),["-c","exec \"$0\" -nostdin -hide_banner -i \"$1\" 2>&1",ffmpeg.path,f.path]).out,as:UTF8.self)
  let first=head.components(separatedBy:"\n").first{$0.contains(": Audio: ")} ?? ""
  let codec=first.contains("Audio: mp3") ? ["copy"]:["libmp3lame","-q:a","2"]
  let r=run(ffmpeg,["-nostdin","-v","error","-y","-i",f.path,"-map","0:a:0","-vn","-c:a"]+codec+["-id3v2_version","3",tmp.path])
  guard r.code==0,((try? FileManager.default.attributesOfItem(atPath:tmp.path)[.size] as? Int) ?? 0)>1000 else{throw Problem("没有可保存的声音")}
  try FileManager.default.moveItem(at:tmp,to:to);return to
 }
 // 引擎：不⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠带登录信息，不读取用户的配置
 struct Engine{var python:URL,script:URL,modules:URL}
 // 只在 V⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠PN 连着时下载的设置也管这些请求
 static var more:()->[String:String]={[:]}
 // all：⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠连同出错信息一起返回，只在内存里用来判断原因
 static func engine(_ e:Engine,_ args:[String],_ dir:URL,all:Bool=false)->(code:Int32,out:Data){
  run(all ? URL(fileURLWithPath:"/bin/sh"):e.python,(all ? ["-c","exec \"$0\" \"$@\" 2>&1",e.python.path]:[])+["-P",e.script.path,"--ignore-config","--no-plugin-dirs","--no-cache-dir"]+(all ? []:["--no-warnings"])+args,["PYTHONPATH":e.modules.path,"PYTHONDONTWRITEBYTECODE":"1","PATH":"/usr/bin:/bin","HOME":dir.path,"PYTHONNOUSERSITE":"1"].merging(more()){a,_ in a},dir,limit:180)
 }
 static func subtitles(_ page:URL,_ referer:String?,_ video:URL,_ e:Engine)throws->[URL]{
  let fm=FileManager.default,dir=fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
  try fm.createDirectory(at:dir,withIntermediateDirectories:true);defer{try? fm.removeItem(at:dir)}
  _=engine(e,["--no-playlist","--skip-download","--write-subs","--sub-langs","all,-live_chat,-danmaku","--sub-format","srt/vtt/best","-o","s.%(ext)s"]+(referer.map{["--add-headers","Referer:"+$0]} ?? [])+["--",page.absoluteString],dir)
  var saved=[URL]()
  for n in ((try? fm.contentsOfDirectory(atPath:dir.path)) ?? []).sorted() where n.hasPrefix("s.") && ["srt","vtt","ass","ttml"].contains((n as NSString).pathExtension){
   let to=free(video.deletingLastPathComponent().appendingPathComponent(video.deletingPathExtension().lastPathComponent+"."+n.dropFirst(2)))
   try fm.moveItem(at:dir.appendingPathComponent(n),to:to);saved.append(to)
  }
  if saved.isEmpty{throw Problem("没有找到字幕")}
  return saved
 }
 struct Entry:Equatable{var url:URL,title:String,length:Int?}
 // YouTube 频道主页列出的是几个栏目，改取“视频”栏目
 static func channel(_ u:URL)->URL{
  guard let h=u.host?.lowercased(),h=="youtube.com" || h.hasSuffix(".youtube.com") else{return u}
  let p=u.path.split(separator:"/");return p.count==1 && p[0].hasPrefix("@") || p.count==2 && ["channel","c","user"].contains(p[0]) ? u.appendingPathComponent("videos"):u
 }
 static func playlist(_ page:URL,_ e:Engine,_ most:Int=200)->[Entry]{listing(page,e,most).list}
 static func listing(_ page:URL,_ e:Engine,_ most:Int=200)->(title:String,list:[Entry]){
  let page=channel(page)
  let dir=FileManager.default.temporaryDirectory
  let r=engine(e,["--flat-playlist","--playlist-end",String(most),"-J","--",page.absoluteString],dir)
  guard let o=(try? JSONSerialization.jsonObject(with:r.out)) as? [String:Any] else{return("",[])}
  return(o["title"] as? String ?? "",entries(o))
 }
 // 视频多长⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠（秒）。只读信息，不下载
 static func duration(_ page:URL,_ e:Engine)->Int?{
  let r=engine(e,["--no-playlist","--skip-download","--print","duration","--",page.absoluteString],FileManager.default.temporaryDirectory)
  return Double(String(decoding:r.out,as:UTF8.self).trimmingCharacters(in:.whitespacesAndNewlines)).map{Int($0)}
 }
 static func entries(_ o:[String:Any])->[Entry]{
  var seen=Set<URL>(),list=[Entry]()
  for x in (o["entries"] as? [Any] ?? []).compactMap({$0 as? [String:Any]}){
   guard let s=(x["url"] ?? x["webpage_url"]) as? String,s.count<4000,let u=URL(string:s),["http","https"].contains(u.scheme?.lowercased() ?? ""),u.host != nil,u.user==nil,seen.insert(u).inserted else{continue}
   let raw=(x["title"] as? String ?? "").components(separatedBy:CharacterSet(charactersIn:"/:\\").union(.controlCharacters)).joined(separator:"_").trimmingCharacters(in:.whitespaces.union(CharacterSet(charactersIn:".")))
   list.append(Entry(url:u,title:raw.isEmpty ? "video \(list.count+1)":String(raw.prefix(70)),length:(x["duration"] as? NSNumber)?.intValue))
  }
  return list
 }
}
