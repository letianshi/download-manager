// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import AppKit
import SwiftUI
import CryptoKit

// 换新地址⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠后接着下载，以及同一文件从多个地址同时下载。内容核对在 transfer.py
struct Origin:Decodable{var host:String,state:String,bytes:Int64,net:String?
 var title:String{(net ?? "").isEmpty ? host:host+" · "+Nets.title(net!)}
 var label:String{["checking":"正在核对","used":"使用中"][state] ?? "已停用"}
}
func parseMirrors(_ text:String,_ main:URL)->[URL]?{
 var out=[URL]()
 for s in text.split(whereSeparator:{$0.isWhitespace || $0.isNewline}){
  guard let u=URL(string:String(s)),["http","https"].contains(u.scheme?.lowercased()),u.host != nil,u.user==nil,u.password==nil,u != main,!out.contains(u),out.count<8 else{continue}
  out.append(u)
 }
 return out.isEmpty ? nil:out
}
extension Worker{
 // 主地址打⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠不开时先改用其他地址。登录信息只属于主地址，用了授权就不访问其他地址
 func run(_ item:Item,report:@escaping(Int64,Int64,Int)->Void)throws->URL{
  guard let list=item.mirrors,!list.isEmpty,item.stream != true,item.torrent != true,item.sessionSource != true else{return try fetch(item,report:report)}
  var job=item;job.mirrors=nil
  guard basic==nil,ftpLogin==nil else{return try fetch(job,report:report)}
  let all=[item.url]+list
  for u in all{job.url=u;if try answers(job){job.mirrors=all.filter{$0 != u};return try fetch(job,report:report)}}
  job.url=item.url
  return try fetch(job,report:report)
 }
 private func answers(_ x:Item)throws->Bool{
  try fm.createDirectory(at:x.dir,withIntermediateDirectories:true)
  let head=x.dir.appendingPathComponent("head");try Data().write(to:head)
  try? curl(x,["-r","0-0","--max-filesize","1","-D",head.path,"-o","/dev/null"],x.dir.appendingPathComponent("probe.log"))
  try check()
  let last=((try? String(contentsOf:head,encoding:.isoLatin1)) ?? "").components(separatedBy:"\r\n\r\n").last{$0.hasPrefix("HTTP/")} ?? ""
  let rows=last.lowercased().components(separatedBy:"\r\n")
  guard rows[0].split(separator:" ").dropFirst().first=="206",let r=rows.first(where:{$0.hasPrefix("content-range:")}),let n=r.split(separator:"/").last.flatMap({Int64($0)}) else{return false}
  return n>0 && (x.total<=0 || x.total==n)
 }
 // 任务目录⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠里已有的进度，以及它是否来自另一个地址
 func kept(_ x:Item)->(ranges:Bool,moved:Bool){
  if let s=MapState.read(x.dir),s.durable>0{
   let now=SHA256.hash(data:Data(x.url.absoluteString.utf8)).map{String(format:"%02x",$0)}.joined()
   return (true,s.src != nil && s.src != now)
  }
  guard let s=try? String(contentsOf:x.dir.appendingPathComponent("stamp"),encoding:.utf8),!s.hasPrefix("v3/\(x.url.absoluteString)/") else{return (false,false)}
  return (false,(0..<512).contains{size(x.dir.appendingPathComponent("part\($0)"))>0})
 }
}
extension Model{
 // 链接过期⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠后回网页重新点下载：发现未完成的同名任务时，可用新地址接着下
 func renewOld(_ url:URL)->Bool{
  let expected=incoming?.expected ?? 0
  guard editing==nil,!media,!auth,incoming?.sessionSource != true,["http","https"].contains(url.scheme?.lowercased()),
   let old=items.first(where:{$0.file==nil && active[$0.id]==nil && $0.id != incoming?.id && $0.state != "等待中 · 确认" && $0.stream != true && $0.torrent != true && $0.sessionSource != true && $0.url != url && $0.done>0 && ($0.name==filename || $0.url.lastPathComponent==url.lastPathComponent) && (expected<=0 || $0.total<=0 || $0.total==expected)}) else{return false}
  let a=NSAlert();a.messageText=tr("列表里有一个未完成的同名文件，要用新地址接着下载吗？")
  a.informativeText="“\(old.name)”    "+tr(old.status)+"\n"+tr("Download Manager 会先核对内容，一致才接着下载。")
  for t in ["接着下载","作为新任务添加","取消"]{a.addButton(withTitle:tr(t))}
  switch a.runModal(){
  case .alertFirstButtonReturn:renew(old.id,url);return true
  case .alertSecondButtonReturn:return false
  default:return true
  }
 }
 func renew(_ id:UUID,_ url:URL){
  if incoming != nil{dismiss()}
  guard let i=items.firstIndex(where:{$0.id==id}),active[id]==nil else{return}
  items[i].url=url;items[i].expected=nil;authorization[id]=nil;save()
  filter=0;category="";query="";projectOnly=false;tagOnly="";queueOnly=false;selected=[id];page="";link="";editing=nil;media=false
  resume([items[i]])
 }
}
struct Origins:View{
 let list:[Origin]
 var body:some View{
  if list.count>1{VStack(spacing:3){ForEach(list.indices,id:\.self){i in
   HStack{Text(verbatim:list[i].title).lineLimit(1).truncationMode(.middle);Spacer();Text(bytes(list[i].bytes));Text(tr(list[i].label)).frame(width:110,alignment:.trailing).foregroundStyle(list[i].state=="used" ? Color.green:.secondary)}
  }}.font(.caption)}
 }
}
