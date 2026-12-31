// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import Foundation
import ImageIO
import CoreGraphics
import UniformTypeIdentifiers

// 0.33⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ 新功能里不依赖界面的部分，便于单独测试
private let files=FileManager.default
private func weigh(_ f:URL)->Int64{((try? files.attributesOfItem(atPath:f.path))?[.size] as? NSNumber)?.int64Value ?? 0}
private let kept="转换失败，原文件已保留"

// 图片：用⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠系统自带的解码器，不联网
enum Pictures{
 static let kinds=["jpg","jpeg","png","webp","avif","heic","heif","gif","tif","tiff","bmp","jp2"]
 static func fits(_ f:URL)->Bool{kinds.contains(f.pathExtension.lowercased())}
 // 文件夹里⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的图片，按访达里看到的顺序
 static func list(_ dir:URL)->[URL]{
  ((try? files.contentsOfDirectory(at:dir,includingPropertiesForKeys:nil)) ?? []).filter{fits($0) && !$0.lastPathComponent.hasPrefix(".")}.sorted{$0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending}
 }
 private static let types:[String:UTType]=["jpg":.jpeg,"png":.png,"heic":.heic]
 private static func flat(_ i:CGImage)->CGImage?{
  // JPEG⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ 没有透明，垫成白底
  guard let c=CGContext(data:nil,width:i.width,height:i.height,bitsPerComponent:8,bytesPerRow:0,space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:CGImageAlphaInfo.noneSkipLast.rawValue) else{return nil}
  let r=CGRect(x:0,y:0,width:i.width,height:i.height);c.setFillColor(CGColor(red:1,green:1,blue:1,alpha:1));c.fill(r);c.draw(i,in:r);return c.makeImage()
 }
 private static func clear(_ i:CGImage)->Bool{![.none,.noneSkipFirst,.noneSkipLast].contains(i.alphaInfo)}
 static func write(_ f:URL,_ to:URL,_ kind:String)throws{
  guard let type=types[kind],let s=CGImageSourceCreateWithURL(f as CFURL,nil),let i=CGImageSourceCreateImageAtIndex(s,0,nil) else{throw FileTools.Problem("无法读取这张图片")}
  guard CGImageSourceGetCount(s)<2 || ["heic","heif","avif","tif","tiff"].contains(f.pathExtension.lowercased()) else{throw FileTools.Problem("动图转换后不会动，所以没有转换")}
  guard let d=CGImageDestinationCreateWithURL(to as CFURL,type.identifier as CFString,1,nil) else{throw FileTools.Problem(kept)}
  // 方向、拍⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠摄信息和颜色跟着走
  var p=CGImageSourceCopyPropertiesAtIndex(s,0,nil) as? [CFString:Any] ?? [:];p[kCGImageDestinationLossyCompressionQuality]=0.92
  if kind=="jpg",clear(i){guard let j=flat(i) else{throw FileTools.Problem(kept)};CGImageDestinationAddImage(d,j,p as CFDictionary)}else{CGImageDestinationAddImage(d,i,p as CFDictionary)}
  guard CGImageDestinationFinalize(d) else{throw FileTools.Problem(kept)}
 }
 // 一张图片⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠得到一张新图片；一个文件夹得到一个新文件夹，本来就是这种格式的照样放进去
 static func convert(_ f:URL,_ kind:String)throws->URL{
  let same=kind=="jpg" ? ["jpg","jpeg"]:[kind]
  if f.hasDirectoryPath || (try? f.resourceValues(forKeys:[.isDirectoryKey]).isDirectory)==true{
   let l=list(f);if l.isEmpty{throw FileTools.Problem("这个文件夹里没有图片")}
   let to=FileTools.free(f.deletingLastPathComponent().appendingPathComponent(f.lastPathComponent+" "+(kind=="jpg" ? "JPEG":kind.uppercased()))),tmp=to.deletingLastPathComponent().appendingPathComponent("."+UUID().uuidString)
   try files.createDirectory(at:tmp,withIntermediateDirectories:true);defer{try? files.removeItem(at:tmp)}
   for one in l{try autoreleasepool{
    if same.contains(one.pathExtension.lowercased()) || one.pathExtension.lowercased()=="gif"{try files.copyItem(at:one,to:FileTools.free(tmp.appendingPathComponent(one.lastPathComponent)))}
    else{try write(one,FileTools.free(tmp.appendingPathComponent(one.deletingPathExtension().lastPathComponent+"."+kind)),kind)}
   }}
   try files.moveItem(at:tmp,to:to);return URL(fileURLWithPath:to.path,isDirectory:true)
  }
  if same.contains(f.pathExtension.lowercased()){throw FileTools.Problem("已经是这种格式了")}
  let to=FileTools.free(f.deletingPathExtension().appendingPathExtension(kind)),tmp=to.deletingLastPathComponent().appendingPathComponent("."+UUID().uuidString+"."+kind);defer{try? files.removeItem(at:tmp)}
  try write(f,tmp,kind);guard weigh(tmp)>50 else{throw FileTools.Problem(kept)};try files.moveItem(at:tmp,to:to);return to
 }
 // 漫画阅读⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠器用的 CBZ：不压缩的 ZIP，图片改成按顺序的编号
 static func cbz(_ l:[URL],_ to:URL)throws->URL{
  let to=FileTools.free(to),dir=files.temporaryDirectory.appendingPathComponent(UUID().uuidString);try files.createDirectory(at:dir,withIntermediateDirectories:true);defer{try? files.removeItem(at:dir)}
  let wide=max(3,String(l.count).count);var names=[String]()
  for (i,f) in l.enumerated(){let n=String(repeating:"0",count:wide-String(i+1).count)+"\(i+1)."+f.pathExtension.lowercased();names.append(n);try files.createSymbolicLink(at:dir.appendingPathComponent(n),withDestinationURL:f)}
  let r=FileTools.run(URL(fileURLWithPath:"/usr/bin/zip"),["-q","-0","-X","out.zip"]+names,["PATH":"/usr/bin:/bin"],dir)
  let out=dir.appendingPathComponent("out.zip");guard r.code==0,weigh(out)>100 else{throw FileTools.Problem(kept)}
  try files.moveItem(at:out,to:to);return to
 }
 // 一张图片⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠一页，页面和图片一样大
 static func pdf(_ l:[URL],_ to:URL)throws->URL{
  let to=FileTools.free(to),tmp=to.deletingLastPathComponent().appendingPathComponent("."+UUID().uuidString+".pdf");defer{try? files.removeItem(at:tmp)}
  guard let c=CGContext(tmp as CFURL,mediaBox:nil,nil) else{throw FileTools.Problem(kept)};var pages=0
  for f in l{autoreleasepool{
   guard let s=CGImageSourceCreateWithURL(f as CFURL,nil) else{return}
   let p=CGImageSourceCopyPropertiesAtIndex(s,0,nil) as? [CFString:Any] ?? [:],turn=(p[kCGImagePropertyOrientation] as? Int ?? 1)
   var image:CGImage?
   if turn>1{let big=max(p[kCGImagePropertyPixelWidth] as? Int ?? 0,p[kCGImagePropertyPixelHeight] as? Int ?? 0);image=CGImageSourceCreateThumbnailAtIndex(s,0,[kCGImageSourceCreateThumbnailFromImageAlways:true,kCGImageSourceCreateThumbnailWithTransform:true,kCGImageSourceThumbnailMaxPixelSize:big] as CFDictionary)}
   else{image=CGImageSourceCreateImageAtIndex(s,0,nil)}
   // 不是 J⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠PEG 的照片原样放进去会非常大，先压成高质量 JPEG
   if turn>1 || !["jpg","jpeg","png","gif"].contains(f.pathExtension.lowercased()),let i=image,let j=clear(i) ? flat(i):i{
    let d=NSMutableData();if let o=CGImageDestinationCreateWithData(d,UTType.jpeg.identifier as CFString,1,nil){CGImageDestinationAddImage(o,j,[kCGImageDestinationLossyCompressionQuality:0.92] as CFDictionary);if CGImageDestinationFinalize(o),let q=CGDataProvider(data:d),let k=CGImage(jpegDataProviderSource:q,decode:nil,shouldInterpolate:true,intent:.defaultIntent){image=k}}
   }
   guard let i=image else{return}
   let k=min(1,14000/Double(max(i.width,i.height)));var box=CGRect(x:0,y:0,width:Double(i.width)*k,height:Double(i.height)*k)
   c.beginPage(mediaBox:&box);c.draw(i,in:box);c.endPage();pages+=1
  }}
  c.closePDF();guard pages==l.count,pages>0 else{throw FileTools.Problem(pages==0 ? kept:"有的图片无法读取，没有打包")}
  try files.moveItem(at:tmp,to:to);return to
 }
 static func pack(_ f:URL,_ kind:String)throws->URL{
  let l=list(f);if l.isEmpty{throw FileTools.Problem("这个文件夹里没有图片")}
  let to=f.deletingLastPathComponent().appendingPathComponent(f.lastPathComponent+"."+kind);return kind=="pdf" ? try pdf(l,to):try cbz(l,to)
 }
}
// 播放列表⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠文件：UTF-8 的 M3U，同一个文件夹里的写相对位置
enum Tunes{
 static func text(_ title:String,_ id:String,_ l:[(name:String,file:URL)],_ dir:URL)->String{
  func one(_ s:String)->String{s.components(separatedBy:.newlines).joined(separator:" ")}
  var out="#EXTM3U\n#PLAYLIST:"+one(title)+"\n# Download Manager "+id+"\n"
  for x in l{let near=x.file.deletingLastPathComponent().standardizedFileURL.path==dir.standardizedFileURL.path,p=near ? x.file.lastPathComponent:x.file.path;out+="#EXTINF:-1,"+one(x.name)+"\n"+(p.hasPrefix("#") ? "./":"")+one(p)+"\n"}
  return out
 }
 // 只改自己⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠写的那个文件，别的同名文件不动
 static func save(_ title:String,_ id:String,_ l:[(name:String,file:URL)],_ dir:URL)throws->URL{
  let first=dir.appendingPathComponent(title+".m3u8");var to=first,k=1
  while files.fileExists(atPath:to.path),(try? String(contentsOf:to,encoding:.utf8))?.contains("# Download Manager "+id+"\n") != true{to=dir.appendingPathComponent("\(k)-"+first.lastPathComponent);k+=1}
  try text(title,id,l,dir).write(to:to,atomically:true,encoding:.utf8);return to
 }
}
// 有声书：⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠每个文件一章，合成一个 M4B
struct Book{
 var title="",author="",image:URL?
 static func escape(_ s:String)->String{var o="";for c in s.components(separatedBy:.newlines).joined(separator:" "){if "=;#\\".contains(c){o+="\\"};o.append(c)};return o}
 func make(_ l:[(name:String,file:URL)],_ to:URL,_ ffmpeg:URL,_ said:@escaping(Double)->Void={_ in})throws->URL{
  let to=FileTools.free(to),dir=to.deletingLastPathComponent().appendingPathComponent("."+UUID().uuidString);try files.createDirectory(at:dir,withIntermediateDirectories:true);defer{try? files.removeItem(at:dir)}
  let info=l.map{MediaInfo($0.file,ffmpeg)};guard info.allSatisfy({!$0.audio.isEmpty}) else{throw FileTools.Problem("有的文件里没有声音")}
  // 全部已经⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠是同样参数的 AAC 就不重新编码
  func form(_ s:String)->String{(s.range(of:"[0-9]+ Hz, [a-z0-9.]+",options:.regularExpression).map{String(s[$0])} ?? "")}
  let same=info.allSatisfy{$0.audio[0].contains("Audio: aac (LC)")} && Set(info.map{form($0.audio[0])}).count==1
  let lock=NSLock();var bad=false,n=0
  DispatchQueue.concurrentPerform(iterations:l.count){i in
   lock.lock();let quit=bad;lock.unlock();if quit{return}
   let out=dir.appendingPathComponent("\(i).m4a"),r=FileTools.run(ffmpeg,["-nostdin","-v","error","-y","-i",l[i].file.path,"-map","0:a:0","-vn","-map_metadata","-1","-map_chapters","-1"]+(same ? ["-c:a","copy"]:["-ar","44100","-ac","2","-c:a","aac","-b:a","96k"])+[out.path],limit:6*3600)
   lock.lock();if r.code != 0 || weigh(out)<200{bad=true};n+=1;let d=Double(n)/Double(l.count+1);lock.unlock();said(d)
  }
  if bad{throw FileTools.Problem(kept)}
  var at=0.0,meta=";FFMETADATA1\n"+(title.isEmpty ? "":"title=\(Self.escape(title))\nalbum=\(Self.escape(title))\n")+(author.isEmpty ? "":"artist=\(Self.escape(author))\nalbum_artist=\(Self.escape(author))\n")+"genre=Audiobook\n"
  for i in l.indices{
   guard let long=FileTools.length(dir.appendingPathComponent("\(i).m4a"),ffmpeg) else{throw FileTools.Problem(kept)}
   meta+="[CHAPTER]\nTIMEBASE=1/1000\nSTART=\(Int(at*1000))\nEND=\(Int((at+long)*1000))\ntitle=\(Self.escape(l[i].name))\n";at+=long
  }
  try meta.write(to:dir.appendingPathComponent("meta"),atomically:true,encoding:.utf8);try l.indices.map{"file '\($0).m4a'\n"}.joined().write(to:dir.appendingPathComponent("list"),atomically:true,encoding:.utf8)
  var args=["-nostdin","-v","error","-y","-f","concat","-safe","0","-i",dir.appendingPathComponent("list").path,"-f","ffmetadata","-i",dir.appendingPathComponent("meta").path]
  if let image{let j=dir.appendingPathComponent("cover.jpg");if (try? Pictures.write(image,j,"jpg")) != nil || (try? files.copyItem(at:image,to:j)) != nil{args+=["-i",j.path]}else{throw FileTools.Problem("无法读取这张图片")}}
  let out=dir.appendingPathComponent("out.m4b");args+=["-map","0:a"]+(image != nil ? ["-map","2:v","-c:v","copy","-disposition:v:0","attached_pic"]:[])+["-map_metadata","1","-map_chapters","1","-c:a","copy","-movflags","+faststart","-f","mp4",out.path]
  guard FileTools.run(ffmpeg,args,limit:3600).code==0,weigh(out)>500 else{throw FileTools.Problem(kept)}
  try files.moveItem(at:out,to:to);said(1);return to
 }
}
// 自动上传⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的目的地：WebDAV 或 SFTP。不加密的 HTTP 只允许家里的设备
struct Depot:Codable,Hashable{
 var url="",user="",on=false
 static func near(_ h:String)->Bool{h=="localhost" || h.hasSuffix(".local") || !h.contains(".") && !h.contains(":") || h.range(of:#"^(127|10|192\.168|172\.(1[6-9]|2[0-9]|3[01]))\.[0-9.]+$"#,options:.regularExpression) != nil}
 static func read(_ s:String)->URL?{
  let t=s.trimmingCharacters(in:.whitespacesAndNewlines)
  guard t.count<1000,let u=URL(string:t),let h=u.host?.lowercased(),!h.isEmpty,u.password==nil,u.query==nil,u.fragment==nil else{return nil}
  switch u.scheme?.lowercased(){case "https":return u.user==nil ? u:nil;case "http":return u.user==nil && near(h) ? u:nil;case "sftp":return u;default:return nil}
 }
 var place:URL?{Self.read(url)}
 var account:String{"upload|"+(place.map{($0.scheme ?? "")+"://"+($0.host ?? "")+($0.port.map{":\($0)"} ?? "")} ?? "")+"|"+user}
}
// 互联网档⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠案馆里的旧副本
struct Relic:Equatable{
 var date:String,url:URL
 // 带令牌、⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠签名或登录信息的私人链接不能发给别人
 static func fits(_ u:URL)->Bool{
  guard ["http","https"].contains(u.scheme?.lowercased() ?? ""),let h=u.host?.lowercased(),h.contains("."),!Depot.near(h),u.user==nil,u.absoluteString.count<2000,!h.hasSuffix("archive.org") else{return false}
  let secret="^(token|sig|sign|signature|auth|key|x-amz-.*|x-goog-.*|once|ticket|download_token|access_token|session|sid|hash|expires?|policy)$"
  // 名字看不⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠出来的，再看内容：又长又乱的多半是令牌
  let random="^(?=.*[0-9])(?=.*[A-Za-z])[A-Za-z0-9_+/=.~-]{24,}$"
  return !(URLComponents(url:u,resolvingAgainstBaseURL:false)?.queryItems ?? []).contains{$0.name.lowercased().range(of:secret,options:.regularExpression) != nil || ($0.value ?? "").range(of:random,options:.regularExpression) != nil}
 }
 static func ask(_ u:URL,_ base:String)->URL?{
  var c=URLComponents(string:base+"/cdx/search/cdx");c?.queryItems=[URLQueryItem(name:"url",value:u.absoluteString),URLQueryItem(name:"output",value:"json"),URLQueryItem(name:"fl",value:"timestamp,original,mimetype"),URLQueryItem(name:"filter",value:"statuscode:200"),URLQueryItem(name:"limit",value:"-5")]
  let q=c?.percentEncodedQuery?.replacingOccurrences(of:"+",with:"%2B");c?.percentEncodedQuery=q;return c?.url
 }
 // 最新的一⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠份。要文件时不要网页。id_ 表示要原来的内容，不要加过工具栏的
 static func read(_ d:Data,_ asked:URL,_ base:String)->Relic?{
  guard let rows=try? JSONSerialization.jsonObject(with:d) as? [[String]] else{return nil}
  let page=["","htm","html","php","asp","aspx"].contains(asked.pathExtension.lowercased())
  guard let r=rows.dropFirst().last(where:{$0.count==3 && $0[0].range(of:"^[0-9]{14}$",options:.regularExpression) != nil && (page || !$0[2].contains("text/html"))}),let u=URL(string:base+"/web/\(r[0])id_/"+r[1]) else{return nil}
  let t=Array(r[0]).map(String.init);return Relic(date:t[0..<4].joined()+"-"+t[4..<6].joined()+"-"+t[6..<8].joined(),url:u)
 }
}
// 用电池时要不要停
enum Power{
 static func low(_ battery:Bool,_ level:Int,_ rule:Int?)->Bool{rule.map{battery && level<=$0} ?? false}
}
// 直播录好⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠以后：只留最近一段，或者按时间分成几个文件
extension FileTools{
 static func tail(_ f:URL,_ seconds:Int,_ ffmpeg:URL)->Bool{
  guard let long=length(f,ffmpeg),long>Double(seconds)+3 else{return true}
  let to=f.deletingLastPathComponent().appendingPathComponent("tail.mp4"),r=run(ffmpeg,["-nostdin","-v","error","-y","-ss",String(long-Double(seconds)),"-i",f.path,"-map","0","-c","copy","-avoid_negative_ts","make_zero","-movflags","+faststart",to.path])
  guard r.code==0,weigh(to)>1000 else{try? files.removeItem(at:to);return false}
  return (try? files.removeItem(at:f)) != nil && (try? files.moveItem(at:to,to:f)) != nil
 }
 // 不够分成⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠两份时返回空
 static func shelves(_ f:URL,_ name:String,_ seconds:Int,_ ffmpeg:URL)->URL?{
  guard let long=length(f,ffmpeg),long>Double(seconds)*1.1 else{return nil}
  let dir=f.deletingLastPathComponent().appendingPathComponent("shelves");try? files.removeItem(at:dir);guard (try? files.createDirectory(at:dir,withIntermediateDirectories:true)) != nil else{return nil}
  let r=run(ffmpeg,["-nostdin","-v","error","-y","-i",f.path,"-map","0","-c","copy","-f","segment","-segment_time",String(seconds),"-segment_start_number","1","-reset_timestamps","1","-segment_format","mp4","-segment_format_options","movflags=+faststart","part-%03d.mp4"],nil,dir)
  let l=((try? files.contentsOfDirectory(atPath:dir.path)) ?? []).sorted();guard r.code==0,l.count>1 else{try? files.removeItem(at:dir);return nil}
  for (i,n) in l.enumerated(){guard (try? files.moveItem(at:dir.appendingPathComponent(n),to:dir.appendingPathComponent(name+String(format:" %02d.mp4",i+1)))) != nil else{try? files.removeItem(at:dir);return nil}}
  return dir
 }
}
