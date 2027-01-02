// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit

// 下载列表⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的右键菜单。最常用的放在最外面，其余按用途收进子菜单；右键点在已选中的一行上时，对所有选中的起作用
extension Model{
 func aim(_ x:Item)->[Item]{selected.contains(x.id) ? chosen:[x]}
 @ViewBuilder func rowMenu(_ x:Item)->some View{
  let l=aim(x)
  if let f=x.file{doneMenu(x,l,f)}else{waitMenu(x,l)}
  Divider()
  setMenu(x);tagMenu(x)
  Button("复制链接"){NSPasteboard.general.clearContents();NSPasteboard.general.setString(l.map(\.url.absoluteString).joined(separator:"\n"),forType:.string)}
  Divider()
  Button("删除"){self.remove(l)}.disabled(l.contains{active[$0.id] != nil})
  if l.count==1{Button("属性"){self.info(x)}}
 }
 // 还没下完
 @ViewBuilder private func waitMenu(_ x:Item,_ l:[Item])->some View{
  let one=l.count==1,plain=x.stream != true && x.torrent != true && x.zip==nil && x.gallery != true,busy=active[x.id] != nil,bad=failed(x)
  if l.contains(where:{$0.file==nil && active[$0.id]==nil && !$0.waiting}){Button("继续下载"){self.resume(l.filter{$0.file==nil})}}
  if l.contains(where:{active[$0.id] != nil || $0.waiting}){Button("停止"){self.pause(l.filter{$0.file==nil})}}
  if one{
   if busy,x.state.contains("正在录制直播"){Button("停止录制并保存"){self.active[x.id]?.finishRecording()}}
   if Theater.fits(x){Button("边下边看"){Theater.show(x)}}else if partial(x) != nil{Button("预览已下载的部分"){self.peek(x)}}
   // 出错时，⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠换地址是最可能要做的事，直接放在外面
   if plain,bad,pageOf(x) != nil{Button("打开原网页重新获取地址"){self.catchAgain(x)}}
   if plain,bad{Button("更换下载地址…"){self.info(x)}}
   Button("显示下载进度"){self.progress(x.id)}
   Divider()
   Button("马上下载，其他的先停"){Holds.shared.urgent(x)}.disabled(Holds.shared.rush==x.id)
  }
  Button("定时下载…"){self.book(l.filter{$0.file==nil})}.disabled(l.contains{active[$0.id] != nil})
  Menu("队列"){
   Menu("加入队列"){ForEach(queueNames,id:\.self){q in Button(tr(q)){self.assignQueue(l,q)}}}
   if l.contains(where:\.inQueue){Button("从队列移除"){self.markQueue(l,false)}}
   if one,x.inQueue{Button("优先下载"){self.prioritize(x)};Button("在队列中上移"){self.moveInQueue(x,true)};Button("在队列中下移"){self.moveInQueue(x,false)}}
  }
  if one{linkMenu(x,plain,busy,bad)}
 }
 @ViewBuilder private func linkMenu(_ x:Item,_ plain:Bool,_ busy:Bool,_ bad:Bool)->some View{
  let web=["http","https"].contains(x.url.scheme?.lowercased() ?? "") && x.torrent != true,net=web || x.url.scheme?.lowercased()=="ftp"
  let relic = !busy && plain && x.sessionSource != true && !x.waiting && Relic.fits(x.url),change=plain && !busy && !bad
  if net || relic || change || x.torrent==true{Menu("链接和网络"){
   if net{Button("检查连接…"){Checkup.shared.look(x)}}
   if change{if pageOf(x) != nil{Button("打开原网页重新获取地址"){self.catchAgain(x)}};Button("更换下载地址…"){self.info(x)}}
   if relic{Button("去互联网档案馆找旧副本…"){self.relic(x)}}
   if web,Nas.shared.place != nil,x.sessionSource != true{Button("交给 NAS 下载"){self.toNas(x)}}
   if x.torrent==true{Button("手动添加连接对象…"){self.addPeers(x)}}
  }}
 }
 // 下完了
 @ViewBuilder private func doneMenu(_ x:Item,_ l:[Item],_ f:URL)->some View{
  let one=l.count==1,dir=f.hasDirectoryPath,kind=dir ? "":classify(f.lastPathComponent),files=l.compactMap(\.file)
  Button("打开"){for g in files{NSWorkspace.shared.open(g)}}
  Button("打开文件夹"){NSWorkspace.shared.activateFileViewerSelecting(files)}
  if one,Lost.gone.contains(x.id){Button("文件移到了别处…"){self.relocate(x)}}
  if again(x){Button("重新下载"){self.refetch(l)}}
  if Seeds.shared.active(x.id){Button("停止做种"){Seeds.shared.stop(x.id)}}
  if !dir,FileTools.archive(f) != nil{Button("解压"){for y in l where y.file.map({FileTools.archive($0) != nil})==true{self.unpack(y)}}}
  Divider()
  editMenu(x,l,f,kind)
  if one,["视频","音乐"].contains(kind){Menu("字幕"){
   if kind=="视频",x.stream==true{Button("下载字幕"){self.process(x){try FileTools.subtitles(x.url,x.referer,$0,engineTools)}}}
   Button("自动生成字幕…"){self.caption(x)};Button("翻译字幕…"){self.translate(x)};Button("搜索字幕…"){Talk.shared.open(x)};Button("字幕工具…"){Studio.shared.open(x,"字幕工具")}
   if kind=="视频"{Button("把字幕放进视频"){self.process(x){[try FileTools.embed($0,ffmpegTool)]}}}
  }}
  checkMenu(x,l,f,dir)
  Menu("发送到"){
   Button("发送到附近的设备…"){Nearby.shared.open(files)}
   castMenu(x)
   if kind=="音乐"{Button("加入“音乐”应用"){for y in l where y.file.map({classify($0.lastPathComponent)=="音乐"})==true{self.toMusic(y)}}}
   if prefs.depot?.place != nil{Button("上传到自己的服务器"){for y in l where y.file != nil{self.send(y)}}}
  }
  Divider()
  if one{Button("重命名…"){self.renameFile(x)}.disabled(Seeds.shared.active(x.id))}else{Button("批量改名…"){self.page="批量改名"}}
  Button("移动到文件夹…"){self.moveFiles(l)}
 }
 @ViewBuilder private func checkMenu(_ x:Item,_ l:[Item],_ f:URL,_ dir:Bool)->some View{
  if !dir || Signature.kinds.contains(f.pathExtension.lowercased()) || Fresh.fits(x){Menu("检查"){
   if !dir{
    Button("核对文件…"){self.verify(x)};Button("计算校验值…"){Sums.shared.open(x)}
    if x.torrent != true,x.stream != true,!SiteSums.places(x.url).isEmpty{Button("核对网站公布的校验值"){self.published(x)}}
   }
   if Signature.kinds.contains(f.pathExtension.lowercased()){Button("检查开发者签名"){self.signature(x)}}
   if Fresh.fits(x){Toggle("有新版本时提醒我",isOn:Binding(get:{x.watch==true},set:{v in for y in l where Fresh.fits(y){if let i=self.items.firstIndex(where:{$0.id==y.id}){self.items[i].watch=v ? true:nil;self.items[i].looked=nil}};self.save()}))}
  }}
 }
 // 转换和编⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠辑：结果都另存一份，原文件保留
 @ViewBuilder private func editMenu(_ x:Item,_ l:[Item],_ f:URL,_ kind:String)->some View{
  let gallery=x.gallery==true,dir=f.hasDirectoryPath,ext=f.pathExtension.lowercased(),pics=l.filter{$0.file.map(Pictures.fits)==true},songs=media(x)
  let web = !dir && ["html","htm"].contains(ext) && x.note != tr("离线网站"),text = !dir && Self.readable.contains(ext),picture=Pictures.fits(f) && !dir || gallery,av=["视频","音乐"].contains(kind)
  if av || picture || web || text{Menu("转换和编辑"){
   if av{Button("剪辑…"){Studio.shared.open(x,"剪辑")}}
   if kind=="视频"{
    Button("截取片段…"){self.cut(x)}
    convertMenu(x);soundMenu(x)
    Button("做成预览图"){self.process(x){[try FileTools.sheet($0,ffmpegTool)]}}
    if let id=FileTools.youtube(x.url){Button(tr("去掉标记的广告片段")+" (SponsorBlock)"){self.process(x){[try FileTools.keep($0,FileTools.rest(try FileTools.sponsors(id)),ffmpegTool)]}}}
   }
   if av{Button("按章节拆成多个文件"){self.chapters(x)};sideMenu(x)}
   if songs.count>1{Button("做成播放列表文件…"){self.makeList(songs)}}
   if songs.contains(where:{classify($0.file!.lastPathComponent)=="音乐"}){Button("合成有声书…"){BookDraft.shared.open(songs.compactMap(\.file))}}
   if picture{Menu("转换图片"){ForEach(["jpg","png","heic"],id:\.self){k in Button{for y in pics.isEmpty ? [x]:pics{self.process(y){[try Pictures.convert($0,k)]}}}label:{Text(verbatim:k=="jpg" ? "JPEG":k.uppercased())}}}}
   if gallery{Button("打包成漫画（CBZ）"){self.process(x){[try Pictures.pack($0,"cbz")]}};Button("合成一个 PDF"){self.process(x){[try Pictures.pack($0,"pdf")]}}}
   else if pics.count>1{Button("打包成漫画（CBZ）"){self.bind(pics,"cbz")};Button("合成一个 PDF"){self.bind(pics,"pdf")}}
   if web{Button("存成 PDF"){self.process(x){[try FileTools.paper($0)]}};Button("存成文字"){self.process(x){[try FileTools.plainPage($0)]}}}
   if text{Button("读成音频"){self.speak(x)}}
  }}
 }
}
// 选项里和⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠别的页面相关的入口。这些页面关掉后回到选项
struct Related:View{
 @ObservedObject var m:Model
 let pages:[(String,String)]
 var body:some View{HStack(spacing:8){ForEach(pages,id:\.1){p in Button(tr(p.0)){m.visit(p.1)}}}}
}
extension Model{
 // 从选项里⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠打开别的页面：先存好改动，关掉后回到选项
 func visit(_ p:String){storePrefs();back=true;page=p}
}
// 选项 →⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ 完成后：检查、解压
struct DoneOptions:View{
 @ObservedObject var m:Model
 var body:some View{
  Toggle("下载完成后自动解压",isOn:Binding(get:{m.prefs.unpack ?? false},set:{m.prefs.unpack=$0}))
  Toggle("下载完成后检查压缩包有没有损坏",isOn:Binding(get:{m.prefs.testZip != false},set:{m.prefs.testZip=$0}))
  HStack{
   Text("完成后检查文件")
   TextField("程序路径，例如 /usr/local/bin/clamscan",text:Binding(get:{m.prefs.scanPath ?? ""},set:{m.prefs.scanPath=$0}))
   TextField("参数",text:Binding(get:{m.prefs.scanArgs ?? "[File]"},set:{m.prefs.scanArgs=$0})).frame(width:110)
  }
  FinishOptions(m:m)
  Related(m:m,pages:[("按分类处理…","按分类处理"),("自动命名…","自动命名"),("自动上传…","自动上传")])
 }
}
// 选项 →⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ 常规：外观、停在哪里、提醒、其他，各成一组
struct GeneralOptions:View{
 @ObservedObject var m:Model
 var body:some View{
  VStack(alignment:.leading,spacing:12){
   HStack(spacing:20){Picker("外观",selection:Binding(get:{m.prefs.appearance ?? appearances[0]},set:{m.prefs.appearance=$0})){ForEach(appearances,id:\.self){Text(tr($0))}}.fixedSize();TextSizePicker(m:m)}
   Toggle("显示分类树",isOn:$m.showTree)
   Toggle("使用小图标工具栏",isOn:$m.prefs.compact)
   Divider()
   Toggle("在菜单栏显示下载进度",isOn:Binding(get:{m.prefs.menuProgress != false},set:{m.prefs.menuProgress=$0}))
   Toggle("只留在菜单栏，不在程序坞显示",isOn:Binding(get:{m.prefs.menuOnly==true},set:{m.prefs.menuOnly=$0 ? true:nil;dockShown()}))
   if m.prefs.menuOnly==true{Text("点菜单栏的图标，或再打开一次 Download Manager，就能回到主窗口。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)}
   Toggle("登录 Mac 时自动打开 Download Manager",isOn:Binding(get:{LoginItem.on},set:{LoginItem.set($0);m.objectWillChange.send()}))
   Divider()
   Toggle("完成后保留下载完成窗口",isOn:$m.prefs.completed)
   Toggle("下载完成或失败时发系统通知",isOn:Binding(get:{m.prefs.notify != false},set:{m.prefs.notify=$0}))
   Toggle("播放提示音",isOn:$m.prefs.sound)
   HStack{
    Picker("下载完成",selection:Binding(get:{m.prefs.doneSound ?? "Glass"},set:{m.prefs.doneSound=$0;m.playSound($0)})){ForEach(soundNames,id:\.self){Text($0)}}
    Picker("下载失败",selection:Binding(get:{m.prefs.failSound ?? "Basso"},set:{m.prefs.failSound=$0;m.playSound($0)})){ForEach(soundNames,id:\.self){Text($0)}}
   }.disabled(!m.prefs.sound)
   Toggle("全屏时先不提示，退出全屏后再说",isOn:Binding(get:{m.prefs.quiet != false},set:{m.prefs.quiet=$0}))
   Divider()
   Toggle("监视剪贴板中的下载链接",isOn:$m.prefs.clip)
   Toggle("下载时不让 Mac 自动睡眠",isOn:Binding(get:{m.prefs.keepAwake != false},set:{m.prefs.keepAwake=$0}))
   Toggle("每天检查一次新版本",isOn:Binding(get:{m.prefs.updates==true},set:{m.prefs.updates=$0}))
   Related(m:m,pages:[("快捷键…","快捷键"),("标签…","标签")])
  }
 }
}
// 选项 →⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ 浏览器：接管哪些下载，接管时怎么问
struct BrowserOptions:View{
 @ObservedObject var m:Model
 var body:some View{
  VStack(alignment:.leading,spacing:10){
   Text(trBrowser("Chrome 自动接管的扩展名（空格分隔）"))
   TextEditor(text:$m.prefs.extensions).frame(height:64).border(.gray.opacity(0.4))
   Text("仅作用于扩展支持的常用类型，浏览器安全检查保持启用。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   Text("不接管以下网站及子域名")
   TextField("例如 example.org example.net",text:$m.prefs.skipped)
   Divider()
   Toggle("浏览器接管前显示下载文件信息",isOn:$m.askBrowser)
   Toggle("显示浏览器下载文件信息时立即开始下载",isOn:Binding(get:{m.prefs.prefetchBrowser ?? true},set:{m.prefs.prefetchBrowser=$0})).disabled(!m.askBrowser)
   Text("确认前只写入临时目录。取消或稍后下载会丢弃临时内容。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   Toggle("点「稍后下载」时选择队列",isOn:Binding(get:{m.prefs.askQueue ?? false},set:{m.prefs.askQueue=$0}))
   Related(m:m,pages:[("连接浏览器…","连接浏览器")])
  }
 }
}
extension Model{
 // 恢复默认⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠会一起清掉代理、网站规则等，先问一声。带密码的（站点登录、自动上传）留着
 func resetPrefs(){
  let a=NSAlert();a.messageText=tr("把所有选项恢复成默认？");a.informativeText=tr("网站规则、代理、自动命名等设置也会清掉。站点登录、下载列表和文件不受影响。");a.addButton(withTitle:tr("恢复默认设置"));a.addButton(withTitle:tr("取消"));a.alertStyle = .warning
  guard a.runModal() == .alertFirstButtonReturn else{return};let logins=prefs.siteLogins,depot=prefs.depot;prefs=Preferences();prefs.siteLogins=logins;prefs.depot=depot;limit=3;connections=8;rate=0;showTree=true;askBrowser=true;dockShown()
 }
}
// 列表是空⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的时候，告诉用户怎么开始
struct EmptyHint:View{
 @ObservedObject var m:Model
 var body:some View{
  if m.items.isEmpty{VStack(spacing:12){
   Image(systemName:"arrow.down.circle").font(.system(size:44*zoom,weight:.light)).foregroundStyle(.tertiary).accessibilityHidden(true)
   Text("还没有下载").font(.system(size:16*zoom,weight:.semibold))
   Text("粘贴链接，把链接拖进来，或者在浏览器里点下载。").foregroundStyle(.secondary).multilineTextAlignment(.center)
   HStack{Button("添加 URL…"){m.newURL()};Button("连接浏览器…"){m.page="连接浏览器"}}
  }.padding(30)}
 }
}
// 单独成一⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠个视图，点右键时才生成菜单，刷新进度时不用为每一行重做
struct RowMenu:View{
 @ObservedObject var m:Model;let x:Item
 var body:some View{m.rowMenu(x)}
}
