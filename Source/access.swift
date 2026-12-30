// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit

// 文字大小⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠：主窗口、进度窗口和对话框一起放大
let textSizes:[(String,Double)]=[("标准",1),("大",1.15),("特大",1.35)]
var zoom:CGFloat{CGFloat(min(1.35,max(1,model.prefs.textScale ?? 1)))}
extension Model{
 func enlarge(_ d:Int){
  let now=textSizes.firstIndex{abs($0.1-Double(zoom))<0.01} ?? 0,to=min(textSizes.count-1,max(0,now+d))
  prefs.textScale=to==0 ? nil:textSizes[to].1;storePrefs()
 }
 // 双击、回⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠车和旁白的“按下”是同一件事
 func glance(_ x:Item){selected=[x.id];anchor=x.id;if active[x.id] != nil{progress(x.id)}else{info(x)}}
 // 方向键移⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠动选择，按住 Shift 连选；返回要滚动到的任务
 func step(_ d:Int,_ extend:Bool)->UUID?{
  let ids=visible.map(\.id);guard !ids.isEmpty else{return nil}
  let from=[cursor,anchor].compactMap{$0}.first{selected.contains($0) && ids.contains($0)} ?? selected.first{ids.contains($0)}
  let next=from.flatMap{ids.firstIndex(of:$0)}.map{min(ids.count-1,max(0,$0+d))} ?? (d>0 ? 0:ids.count-1)
  if extend,let a=anchor,let i=ids.firstIndex(of:a){selected=Set(ids[min(i,next)...max(i,next)])}else{selected=[ids[next]];anchor=ids[next]}
  cursor=ids[next];return ids[next]
 }
 // 空格键：⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠已完成的快速查看，未完成的暂停或继续
 func tapSpace(){
  guard !chosen.isEmpty else{return}
  if let f=current?.file{look=fm.fileExists(atPath:f.path) ? f:nil;return}
  if chosen.contains(where:{active[$0.id] != nil || $0.waiting}){pause(chosen)}else{resume(chosen)}
 }
}
private var cursor:UUID?
// 正在使用⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠旁白时直接念出来，不必去找通知
func announce(_ s:String){
 guard NSWorkspace.shared.isVoiceOverEnabled else{return}
 NSAccessibility.post(element:NSApp.mainWindow ?? NSApp as Any,notification:.announcementRequested,userInfo:[.announcement:s,.priority:NSAccessibilityPriorityLevel.high.rawValue])
}
// 列表里的⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠一行对旁白来说是一个项目：名称、状态，以及能做的事
struct RowVoice:ViewModifier{
 let m:Model,x:Item,selected:Bool,status:String
 private var detail:String{[status,tr(x.sizeText),x.speed>0 ? tr(bytes(x.speed)+"/秒"):"",x.remaining.isEmpty ? "":tr("剩余时间")+" "+x.remaining,x.inQueue ? tr(x.queue):""].filter{!$0.isEmpty}.joined(separator:", ")}
 func body(content:Content)->some View{
  content.accessibilityElement(children:.ignore)
   .accessibilityLabel(Text(verbatim:x.name)).accessibilityValue(Text(verbatim:detail))
   .accessibilityAddTraits(selected ? [.isButton,.isSelected]:.isButton)
   .accessibilityAction{m.glance(x)}
   .accessibilityActions{
    if x.file==nil{
     if m.active[x.id] != nil || x.waiting{Button("停止下载"){m.pause([x])}}else{Button("继续下载"){m.resume([x])}}
     if x.inQueue{Button("在队列中上移"){m.moveInQueue(x,true)};Button("在队列中下移"){m.moveInQueue(x,false)}}
    }
    if let f=x.file{Button("打开"){NSWorkspace.shared.open(f)};Button("打开文件夹"){NSWorkspace.shared.activateFileViewerSelecting([f])}}
    if m.active[x.id]==nil{Button("删除"){m.remove([x])}}
   }
 }
}
// 列表可以⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠全部用键盘操作
struct ListKeys:ViewModifier{
 let m:Model,pane:ScrollViewProxy
 @FocusState private var on:Bool
 private func go(_ d:Int,_ k:KeyPress)->KeyPress.Result{
  guard let id=m.step(d,k.modifiers.contains(.shift)) else{return .ignored}
  pane.scrollTo(id);return .handled
 }
 func body(content:Content)->some View{
  content.focusable().focused($on).focusEffectDisabled(!NSApp.isFullKeyboardAccessEnabled)
   .simultaneousGesture(TapGesture().onEnded{on=true}).defaultFocus($on,true)
   .onKeyPress(keys:[.upArrow,.downArrow,.home,.end,.pageUp,.pageDown],phases:[.down,.repeat]){k in
    switch k.key{case .upArrow:return go(-1,k);case .downArrow:return go(1,k);case .pageUp:return go(-10,k);case .pageDown:return go(10,k);case .home:return go(-m.visible.count,k);default:return go(m.visible.count,k)}
   }
   .onKeyPress(.return){guard let x=m.current else{return .ignored};m.glance(x);return .handled}
   .onKeyPress(.space){guard !m.chosen.isEmpty else{return .ignored};m.tapSpace();return .handled}
   .accessibilityElement(children:.contain).accessibilityLabel(tr("下载列表")).accessibilityHint(tr("按上下方向键选择，按回车键打开，按空格键预览或暂停。"))
 }
}
// 列宽：选⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠中列标题后按 Option 和左右方向键，或用旁白的操作菜单
struct ColumnKeys:ViewModifier{
 let m:Model,column:Int
 private func resize(_ d:CGFloat){m.widths[column]=min(1200,max(column==1 ? 24:55,m.widths[column]+d));m.storeLayout()}
 func body(content:Content)->some View{
  content.onKeyPress(keys:[.leftArrow,.rightArrow],phases:[.down,.repeat]){k in
    guard k.modifiers.contains(.option) else{return .ignored}
    resize((k.key == .rightArrow) != rightToLeft ? 15:-15);return .handled
   }
   .accessibilityAction(named:Text(tr("加宽此列"))){resize(30)}.accessibilityAction(named:Text(tr("缩窄此列"))){resize(-30)}
 }
}
// 开着对话⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠框时也能退出应用、关机；浏览器交来还没确认的下载会在退出时还给浏览器
struct QuitFree:NSViewRepresentable{
 final class Spot:NSView{override func viewDidMoveToWindow(){super.viewDidMoveToWindow();window?.preventsApplicationTerminationWhenModal=false}}
 func makeNSView(context:Context)->Spot{Spot()}
 func updateNSView(_ v:Spot,context:Context){}
}
// 主窗口右⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠上角的地球图标：直接列出全部语言
struct LanguageButton:View{
 var body:some View{
  Menu{ForEach(allLanguages,id:\.0){c,n in Toggle(isOn:Binding(get:{c==language},set:{_ in switchLanguage(c)})){Text(verbatim:n)}}}label:{Image(systemName:"globe").font(.system(size:14*zoom)).accessibilityLabel(tr("更改语言"))}
   .menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize().help(tr("更改语言"))
 }
}
struct TextSizePicker:View{
 @ObservedObject var m:Model
 var body:some View{
  Picker("文字大小",selection:Binding(get:{Double(zoom)},set:{m.prefs.textScale=$0==1 ? nil:$0;m.storePrefs()})){ForEach(textSizes,id:\.1){n,v in Text(tr(n)).tag(v)}}.fixedSize()
 }
}
// 告诉朋友⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠：介绍和下载地址一起发
struct FriendPage:View{
 @ObservedObject var m:Model
 private let intro=tr("Download Manager 是一款适用于 macOS 的下载管理器，支持多连接下载、断点续传、视频合并和站点抓取。")
 private var words:String{intro+"\n"+homepage.absoluteString}
 private func copy(_ s:String){NSPasteboard.general.clearContents();NSPasteboard.general.setString(s,forType:.string)}
 var body:some View{
  VStack(alignment:.leading,spacing:14){
   Text(verbatim:intro).textSelection(.enabled).fixedSize(horizontal:false,vertical:true)
   SwiftUI.Link(destination:homepage){Text(verbatim:homepage.absoluteString)}
   HStack{
    ShareLink(item:words){Text("共享…")}
    Button("复制介绍"){copy(words)};Button("复制链接"){copy(homepage.absoluteString)}
    Spacer();Button("关闭"){m.dismiss()}.keyboardShortcut(.cancelAction)
   }
  }
 }
}
