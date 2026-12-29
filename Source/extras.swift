// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit

let engineTools=FileTools.Engine(python:python,script:(Bundle.main.resourceURL ?? Bundle.main.bundleURL).appendingPathComponent("engine.py"),modules:(Bundle.main.resourceURL ?? Bundle.main.bundleURL).appendingPathComponent("modules"))
private var busy=Set<UUID>()
extension Model{
 // 上次退出⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠时没处理完的，恢复为已完成
 func clearBusy(){for i in items.indices where items[i].file != nil && items[i].state=="已完成 · 正在处理…"{items[i].state="已完成"}}
 // 在后台处⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠理已完成的文件，状态栏显示进行中和失败原因
 func process(_ x:Item,_ work:@escaping(URL)throws->[URL]){
  guard let f=x.file,!busy.contains(x.id),let j=items.firstIndex(where:{$0.id==x.id}) else{return}
  busy.insert(x.id);items[j].state="已完成 · 正在处理…"
  DispatchQueue.global().async{
   let r=Result{try work(f)}
   DispatchQueue.main.async{[self] in
    busy.remove(x.id);var note="已完成"
    switch r{case .success(let made):if !made.isEmpty{NSWorkspace.shared.activateFileViewerSelecting(made)};case .failure(let e):note+=" · "+e.localizedDescription}
    if let j=items.firstIndex(where:{$0.id==x.id}){items[j].state=note;save()}
   }
  }
 }
 func unpackFinished(_ id:UUID){
  if prefs.unpack==true,let x=items.first(where:{$0.id==id}),let f=x.file,FileTools.archive(f) != nil{process(x){_=try FileTools.unpack($0,Passwords.list);return[]}}
 }
 func ask(_ title:String,_ detail:String,_ text:String="")->String?{
  let a=NSAlert(),field=NSTextField(frame:NSRect(x:0,y:0,width:380,height:24))
  a.messageText=tr(title);a.informativeText=tr(detail);field.stringValue=text;a.accessoryView=field
  a.addButton(withTitle:tr("确定"));a.addButton(withTitle:tr("取消"));a.window.initialFirstResponder=field
  return a.runModal() == .alertFirstButtonReturn ? field.stringValue:nil
 }
 func tell(_ s:String){let a=NSAlert();a.messageText=tr(s);a.runModal()}
 func verify(_ x:Item){
  guard let s=ask("核对文件…","粘贴网站给出的 MD5、SHA-1、SHA-256 或 SHA-512 校验值") else{return}
  guard let want=FileTools.checksum(s) else{tell("校验值格式不对");return}
  process(x){f in
   let same=try FileTools.digest(f,want.count)==want
   DispatchQueue.main.async{self.tell(same ? "文件与校验值一致":"文件与校验值不一致，请重新下载")}
   if !same{throw FileTools.Problem("文件与校验值不一致，请重新下载")}
   return[]
  }
 }
 func importPlaylist(){
  let c=NSPasteboard.general.string(forType:.string) ?? ""
  guard let s=ask("导入播放列表…","粘贴播放列表网址",c.hasPrefix("http") && c.count<2000 && !c.contains("\n") ? c:""),
   let u=URL(string:s.trimmingCharacters(in:.whitespacesAndNewlines)),["http","https"].contains(u.scheme),u.host != nil,u.user==nil else{return}
  let q=selectedQueue
  DispatchQueue.global().async{
   let list=FileTools.playlist(u,engineTools)
   DispatchQueue.main.async{[self] in
    if list.isEmpty{tell("没有找到可导入的视频");return}
    let a=NSAlert();a.messageText=tr("加入队列");a.informativeText=list.prefix(8).map(\.title).joined(separator:"\n")+(list.count>8 ? "\n… \(list.count)":"")
    a.addButton(withTitle:tr("确定"));a.addButton(withTitle:tr("取消"))
    guard a.runModal() == .alertFirstButtonReturn else{return}
    // 新任务插⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠在最前，倒序加入后仍按列表顺序下载
    for e in list.reversed() where !items.contains(where:{$0.url==e.url}){
     var x=Item(url:e.url,name:e.title+".mp4",count:connections,speedLimit:rate,stream:true)
     if prefs.cap != nil || prefs.saveAs != nil{var v=VideoOptions();v.cap=prefs.cap;v.sound=prefs.saveAs;x.options=v}
     x.queued=true;x.queueName=q;arrange(&x);enqueue(x)
    }
   }
  }
 }
 @ViewBuilder func fileMenu(_ x:Item)->some View{
  if let f=x.file,!f.hasDirectoryPath{
   Divider()
   Button("核对文件…"){self.verify(x)}
   if FileTools.archive(f) != nil{Button("解压"){self.unpack(x)}}
   if ["视频","音乐"].contains(classify(f.lastPathComponent)){Button("自动生成字幕…"){self.caption(x)}}
   if classify(f.lastPathComponent)=="视频"{
    Button("另存为音频（M4A）"){self.process(x){[try FileTools.audio($0,Bundle.main.executableURL!.deletingLastPathComponent().appendingPathComponent("ffmpeg"))]}}
    Button("另存为音频（MP3）"){self.process(x){[try FileTools.mp3($0,ffmpegTool)]}}
    self.videoMenu(x)
    if x.stream==true{Button("下载字幕"){self.process(x){try FileTools.subtitles(x.url,x.referer,$0,engineTools)}}}
   }
  }
  macMenu(x)
 }
}
