// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI

// 协议有实⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠质变化时改这里，日期要与 TERMS.md、PRIVACY.md 和 docs/legal 里的一致，应用会请用户重新同意
let legalVersion="2026-12-31"
// 只处理协⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠议用到的写法：标题、列表和加粗
private func paper(_ source:String,rtl:Bool)->NSAttributedString{
 let out=NSMutableAttributedString();var text=source
 // GitH⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ub 上用的语言栏和排版标记不显示
 if let a=text.range(of:"<!--nav-->"),let b=text.range(of:"<!--/nav-->"){text.removeSubrange(a.lowerBound..<b.upperBound)}
 for line in text.components(separatedBy:"\n") where !line.trimmingCharacters(in:.whitespaces).isEmpty && !line.hasPrefix("<"){
  var text=line,size:CGFloat=13,bold=false
  let style=NSMutableParagraphStyle();style.lineSpacing=3;style.baseWritingDirection=rtl ? .rightToLeft:.leftToRight;style.paragraphSpacing=7
  if text.hasPrefix("# "){text.removeFirst(2);size=20;bold=true;style.paragraphSpacingBefore=out.length>0 ? 30:0}
  else if text.hasPrefix("## "){text.removeFirst(3);size=15;bold=true;style.paragraphSpacingBefore=8}
  else if text.hasPrefix("- "){text="•  "+text.dropFirst(2);style.headIndent=15}
  for (i,part) in (text+"\n").components(separatedBy:"**").enumerated(){
   out.append(NSAttributedString(string:part,attributes:[.font:bold || i%2==1 ? NSFont.boldSystemFont(ofSize:size):NSFont.systemFont(ofSize:size),.foregroundColor:NSColor.textColor,.paragraphStyle:style]))
  }
 }
 return out
}
// 显示界面⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠语言的译文；original 为真或没有译文时显示英文正本
private func document(_ name:String,original:Bool=false)->NSAttributedString{
 let dir=Bundle.main.resourceURL ?? Bundle.main.bundleURL
 if name != "第三方许可"{
  let kind=name=="用户协议" ? "TERMS":"PRIVACY"
  if !original,language != "en",let t=try? String(contentsOf:dir.appendingPathComponent("Legal/\(kind).\(language).md"),encoding:.utf8){return paper(t,rtl:rightToLeft)}
  return paper((try? String(contentsOf:dir.appendingPathComponent(kind+".md"),encoding:.utf8)) ?? "",rtl:false)
 }
 let files=((try? fm.contentsOfDirectory(at:dir.appendingPathComponent("LICENSES"),includingPropertiesForKeys:nil)) ?? []).sorted{$0.lastPathComponent.lowercased()<$1.lastPathComponent.lowercased()}
 // 说明在前⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠，许可全文在后
 let body=(files.filter{$0.pathExtension=="md"}+[dir.appendingPathComponent("LICENSE")]+files.filter{$0.pathExtension=="txt"}).compactMap{f in
  (try? String(contentsOf:f,encoding:.utf8)).map{(f.pathExtension=="md" ? "":"\n\n━━━━━━  \(f.lastPathComponent=="LICENSE" ? "Download Manager":f.deletingPathExtension().lastPathComponent)  ━━━━━━\n\n")+$0}
 }.joined()
 return NSAttributedString(string:body,attributes:[.font:NSFont.systemFont(ofSize:12),.foregroundColor:NSColor.textColor])
}
private final class Reader:NSObject{
 let scroll=NSTextView.scrollableTextView(),swap=NSButton(title:"English",target:nil,action:nil)
 private var name="",original=false
 var text:NSTextView{scroll.documentView as! NSTextView}
 override init(){
  super.init()
  // 旧版排版⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠先算好全文高度；新版边滚边估算，滚动条会跳
  _=text.layoutManager
  text.isEditable=false;text.textContainerInset=NSSize(width:20,height:16);text.backgroundColor = .textBackgroundColor
  swap.image=NSImage(systemSymbolName:"globe",accessibilityDescription:nil);swap.imagePosition = .imageLeading;swap.isBordered=false;swap.contentTintColor = .linkColor;swap.target=self;swap.action=#selector(flip)
 }
 func show(_ n:String){
  name=n;swap.isHidden=language=="en" || n=="第三方许可"
  let l=Locale(identifier:language),own=l.localizedString(forIdentifier:language) ?? language
  swap.title=original ? own.prefix(1).uppercased(with:l)+own.dropFirst():"English"
  text.textStorage?.setAttributedString(document(n,original:original));text.scrollToBeginningOfDocument(nil)
 }
 @objc func flip(){original.toggle();show(name)}
}
private var papers=[String:(NSWindow,Reader)]()
func showDocument(_ name:String){
 if let (w,_)=papers[name]{w.makeKeyAndOrderFront(nil);return}
 let r=Reader();r.show(name)
 let w=NSWindow(contentRect:NSRect(x:0,y:0,width:680,height:620),styleMask:[.titled,.closable,.resizable,.miniaturizable],backing:.buffered,defer:false)
 w.title=tr(name);w.contentView=r.scroll;w.isReleasedWhenClosed=false;w.appearance=NSAppearance(named:.aqua);w.center()
 if !r.swap.isHidden{
  let bar=NSTitlebarAccessoryViewController(),box=NSStackView(views:[r.swap]);box.edgeInsets=NSEdgeInsets(top:0,left:10,bottom:0,right:12);box.frame.size=NSSize(width:130,height:28)
  bar.view=box;bar.layoutAttribute = .trailing;w.addTitlebarAccessoryViewController(bar)
 }
 papers[name]=(w,r);w.makeKeyAndOrderFront(nil)
}
// 弹出窗口⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠要等用户操作，不能在 DispatchQueue.main 的任务里等：那样队列一直被占着，触控板滚动和下载进度都会停住
func present(_ go:@escaping()->Void){RunLoop.main.perform(inModes:[.common],block:go)}
// 第一次打⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠开、或协议更新后：同意之前不登记浏览器、不处理任务
final class Consent:NSObject{
 let window=NSWindow(contentRect:NSRect(x:0,y:0,width:640,height:560),styleMask:[.titled],backing:.buffered,defer:false)
 let tabs=NSSegmentedControl(labels:[tr("用户协议"),tr("隐私政策")],trackingMode:.selectOne,target:nil,action:nil)
 let check=NSButton(checkboxWithTitle:tr("我同意用户协议，并已阅读隐私政策"),target:nil,action:nil)
 let accept=NSButton(title:tr("同意并继续"),target:nil,action:nil),quit=NSButton(title:tr("不同意并退出"),target:nil,action:nil)
 private let pane=Reader()
 override init(){
  super.init()
  window.title=tr("欢迎使用 Download Manager");window.appearance=NSAppearance(named:.aqua);window.isReleasedWhenClosed=false
  for (c,a) in [(tabs,#selector(pick)),(check,#selector(tick)),(accept,#selector(agree)),(quit,#selector(refuse))] as [(NSControl,Selector)]{c.target=self;c.action=a}
  tabs.selectedSegment=0;accept.isEnabled=false;accept.keyEquivalent="\r";quit.keyEquivalent="\u{1b}"
  let v=window.contentView!
  for x in [tabs,pane.scroll,pane.swap,check,accept,quit] as [NSView]{x.translatesAutoresizingMaskIntoConstraints=false;v.addSubview(x)}
  pane.scroll.borderType = .lineBorder
  if rightToLeft{for x in [v,tabs,pane.scroll,pane.swap,check,accept,quit] as [NSView]{x.userInterfaceLayoutDirection = .rightToLeft}}
  NSLayoutConstraint.activate([
   tabs.topAnchor.constraint(equalTo:v.topAnchor,constant:16),tabs.centerXAnchor.constraint(equalTo:v.centerXAnchor),
   pane.scroll.topAnchor.constraint(equalTo:tabs.bottomAnchor,constant:12),pane.scroll.leadingAnchor.constraint(equalTo:v.leadingAnchor,constant:20),pane.scroll.trailingAnchor.constraint(equalTo:v.trailingAnchor,constant:-20),
   pane.swap.centerYAnchor.constraint(equalTo:tabs.centerYAnchor),pane.swap.trailingAnchor.constraint(equalTo:pane.scroll.trailingAnchor),pane.swap.leadingAnchor.constraint(greaterThanOrEqualTo:tabs.trailingAnchor,constant:8),
   check.topAnchor.constraint(equalTo:pane.scroll.bottomAnchor,constant:14),check.leadingAnchor.constraint(equalTo:pane.scroll.leadingAnchor),
   accept.topAnchor.constraint(equalTo:check.bottomAnchor,constant:14),accept.trailingAnchor.constraint(equalTo:pane.scroll.trailingAnchor),accept.bottomAnchor.constraint(equalTo:v.bottomAnchor,constant:-18),
   quit.centerYAnchor.constraint(equalTo:accept.centerYAnchor),quit.trailingAnchor.constraint(equalTo:accept.leadingAnchor,constant:-10)])
  pick()
 }
 @objc func pick(){pane.show(tabs.selectedSegment==0 ? "用户协议":"隐私政策")}
 @objc func tick(){accept.isEnabled=check.state == .on}
 @objc func agree(){NSApp.stopModal(withCode:.OK)}
 @objc func refuse(){NSApp.stopModal(withCode:.cancel)}
}
var agreed:Bool{store.string(forKey:"agreedTerms")==legalVersion}
// 同意之前⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠主窗口一直隐藏：放进窗口时先设为透明，不会闪现
struct Curtain:NSViewRepresentable{
 static weak var window:NSWindow?
 final class Cover:NSView{
  override func viewWillMove(toWindow w:NSWindow?){super.viewWillMove(toWindow:w);if let w,!agreed{w.alphaValue=0;w.ignoresMouseEvents=true;Curtain.window=w}}
 }
 func makeNSView(context:Context)->NSView{Cover()}
 func updateNSView(_ v:NSView,context:Context){}
}
func whenAgreed(_ go:@escaping()->Void){
 if agreed{return go()}
 present{
  Curtain.window?.orderOut(nil)
  // 先选语言⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠，协议窗口就能用用户的语言显示
  if store.string(forKey:"language")==nil,let l=chooseLanguage(first:true),l != language{return reopen()}
  let c=Consent();c.window.center();NSApp.activate(ignoringOtherApps:true)
  let r=NSApp.runModal(for:c.window);c.window.orderOut(nil)
  guard r == .OK else{exit(0)}
  store.set(legalVersion,forKey:"agreedTerms")
  if let w=Curtain.window{w.alphaValue=1;w.ignoresMouseEvents=false;w.makeKeyAndOrderFront(nil)}else{model.showMain()}
  go()
 }
}
