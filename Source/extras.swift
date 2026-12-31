// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit

var engineTools:FileTools.Engine{FileTools.Engine(python:python,script:(Bundle.main.resourceURL ?? Bundle.main.bundleURL).appendingPathComponent("engine.py"),modules:EngineStore.modules)}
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
   present{self.tell(same ? "文件与校验值一致":"文件与校验值不一致，请重新下载")}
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
   let all=FileTools.listing(u,engineTools),list=all.list
   present{[self] in
    if list.isEmpty{tell("没有找到可导入的视频");return}
    let a=NSAlert(),box=NSStackView(),habits=prefs.habits ?? [],pop=NSPopUpButton(),mark=NSButton(checkboxWithTitle:tr("附一个播放列表文件（M3U），播放器按原来的顺序播放"),target:nil,action:nil)
    a.messageText=tr("加入队列");a.informativeText=list.prefix(8).map(\.title).joined(separator:"\n")+(list.count>8 ? "\n… \(list.count)":"")
    box.orientation = .vertical;box.alignment = .leading;box.spacing=8;pop.addItem(withTitle:tr("默认"))
    for h in habits{pop.menu?.addItem(NSMenuItem(title:h.name,action:nil,keyEquivalent:""))}
    if !habits.isEmpty{let line=NSStackView(views:[NSTextField(labelWithString:tr("常用设置")),pop]);pop.setAccessibilityLabel(tr("常用设置"));box.addArrangedSubview(line)}
    mark.state=store.object(forKey:"listFile") as? Bool==true ? .on:.off;box.addArrangedSubview(mark);box.frame=NSRect(origin:.zero,size:box.fittingSize);a.accessoryView=box
    a.addButton(withTitle:tr("确定"));a.addButton(withTitle:tr("取消"))
    guard a.runModal() == .alertFirstButtonReturn else{return}
    let file=mark.state == .on,k=pop.indexOfSelectedItem;store.set(file,forKey:"listFile")
    addPlaylist(all.title,list,q,habits.indices.contains(k-1) ? habits[k-1].options:nil,file)
   }
  }
 }
 func addPlaylist(_ title:String,_ list:[FileTools.Entry],_ q:String,_ o:VideoOptions?,_ file:Bool){
  let id=UUID(),name=Torrent.fileName(title.isEmpty ? NameRule.site(list[0].url):String(title.prefix(80)))
  // 新任务插⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠在最前，倒序加入后仍按列表顺序下载
  for (n,e) in list.enumerated().reversed() where !items.contains(where:{$0.url==e.url}){
   var x=Item(url:e.url,name:e.title+".mp4",count:connections,speedLimit:rate,stream:true)
   if let o{if !o.empty{x.options=o}}else if prefs.cap != nil || prefs.saveAs != nil{var v=VideoOptions();v.cap=prefs.cap;v.sound=prefs.saveAs;x.options=v}
   if file{x.row=Row(id:id,title:name,at:n)}
   x.queued=true;x.queueName=q;arrange(&x);enqueue(x)
  }
 }
 @ViewBuilder func fileMenu(_ x:Item)->some View{
  if let f=x.file,!f.hasDirectoryPath{
   Divider()
   self.castMenu(x)
   Button("核对文件…"){self.verify(x)}
   Button("计算校验值…"){Sums.shared.open(x)}
   if FileTools.archive(f) != nil{Button("解压"){self.unpack(x)}}
   if ["视频","音乐"].contains(classify(f.lastPathComponent)){Button("自动生成字幕…"){self.caption(x)};Button("翻译字幕…"){self.translate(x)};Button("按章节拆成多个文件"){self.chapters(x)};self.sideMenu(x);self.studioMenu(x)}
   if classify(f.lastPathComponent)=="视频"{
    self.soundMenu(x)
    self.videoMenu(x)
    if x.stream==true{Button("下载字幕"){self.process(x){try FileTools.subtitles(x.url,x.referer,$0,engineTools)}}}
   }
  }
  moreMenu(x)
  macMenu(x)
 }
}
