// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI

// 协议有实⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠质变化时改这里和 TERMS.md、PRIVACY.md 里的日期，应用会请用户重新同意
let legalVersion="2026-12-29"
// 只处理协⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠议用到的写法：标题、列表和加粗
private func paper(_ source:String)->NSAttributedString{
 let out=NSMutableAttributedString()
 for line in source.components(separatedBy:"\n") where !line.trimmingCharacters(in:.whitespaces).isEmpty{
  var text=line,size:CGFloat=13,bold=false
  let style=NSMutableParagraphStyle();style.lineSpacing=3;style.baseWritingDirection = .leftToRight;style.paragraphSpacing=7
  if text.hasPrefix("# "){text.removeFirst(2);size=20;bold=true;style.paragraphSpacingBefore=out.length>0 ? 30:0}
  else if text.hasPrefix("## "){text.removeFirst(3);size=15;bold=true;style.paragraphSpacingBefore=8}
  else if text.hasPrefix("- "){text="•  "+text.dropFirst(2);style.headIndent=15}
  for (i,part) in (text+"\n").components(separatedBy:"**").enumerated(){
   out.append(NSAttributedString(string:part,attributes:[.font:bold || i%2==1 ? NSFont.boldSystemFont(ofSize:size):NSFont.systemFont(ofSize:size),.foregroundColor:NSColor.textColor,.paragraphStyle:style]))
  }
 }
 return out
}
private func document(_ name:String)->NSAttributedString{
 let dir=Bundle.main.resourceURL ?? Bundle.main.bundleURL
 if name != "第三方许可"{
  let s=(try? String(contentsOf:dir.appendingPathComponent(name=="用户协议" ? "TERMS.md":"PRIVACY.md"),encoding:.utf8)) ?? ""
  // 文件里英⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠文在前、中文在后；中文界面先显示中文
  let parts=s.components(separatedBy:"\n# ")
  return paper(language.hasPrefix("zh") && parts.count==2 ? "# "+parts[1]+"\n"+parts[0]:s)
 }
 let files=((try? fm.contentsOfDirectory(at:dir.appendingPathComponent("LICENSES"),includingPropertiesForKeys:nil)) ?? []).sorted{$0.lastPathComponent.lowercased()<$1.lastPathComponent.lowercased()}
 // 说明在前⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠，许可全文在后
 let body=(files.filter{$0.pathExtension=="md"}+[dir.appendingPathComponent("LICENSE")]+files.filter{$0.pathExtension=="txt"}).compactMap{f in
  (try? String(contentsOf:f,encoding:.utf8)).map{(f.pathExtension=="md" ? "":"\n\n━━━━━━  \(f.lastPathComponent=="LICENSE" ? "Mac Download Manager":f.deletingPathExtension().lastPathComponent)  ━━━━━━\n\n")+$0}
 }.joined()
 return NSAttributedString(string:body,attributes:[.font:NSFont.systemFont(ofSize:12),.foregroundColor:NSColor.textColor])
}
private func reader()->(NSScrollView,NSTextView){
 let s=NSTextView.scrollableTextView(),v=s.documentView as! NSTextView
 v.isEditable=false;v.textContainerInset=NSSize(width:20,height:16);v.backgroundColor = .textBackgroundColor
 return (s,v)
}
private var papers=[String:NSWindow]()
func showDocument(_ name:String){
 if let w=papers[name]{w.makeKeyAndOrderFront(nil);return}
 let (scroll,view)=reader();view.textStorage?.setAttributedString(document(name))
 let w=NSWindow(contentRect:NSRect(x:0,y:0,width:680,height:620),styleMask:[.titled,.closable,.resizable,.miniaturizable],backing:.buffered,defer:false)
 w.title=tr(name);w.contentView=scroll;w.isReleasedWhenClosed=false;w.appearance=NSAppearance(named:.aqua);w.center()
 papers[name]=w;w.makeKeyAndOrderFront(nil)
}
// 第一次打⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠开、或协议更新后：同意之前不登记浏览器、不处理任务
final class Consent:NSObject{
 let window=NSWindow(contentRect:NSRect(x:0,y:0,width:640,height:560),styleMask:[.titled],backing:.buffered,defer:false)
 let tabs=NSSegmentedControl(labels:[tr("用户协议"),tr("隐私政策")],trackingMode:.selectOne,target:nil,action:nil)
 let check=NSButton(checkboxWithTitle:tr("我已阅读并同意用户协议和隐私政策"),target:nil,action:nil)
 let accept=NSButton(title:tr("同意并继续"),target:nil,action:nil),quit=NSButton(title:tr("不同意并退出"),target:nil,action:nil)
 private let pane=reader()
 override init(){
  super.init()
  window.title=tr("欢迎使用 Mac Download Manager");window.appearance=NSAppearance(named:.aqua);window.isReleasedWhenClosed=false
  for (c,a) in [(tabs,#selector(pick)),(check,#selector(tick)),(accept,#selector(agree)),(quit,#selector(refuse))] as [(NSControl,Selector)]{c.target=self;c.action=a}
  tabs.selectedSegment=0;accept.isEnabled=false;accept.keyEquivalent="\r";quit.keyEquivalent="\u{1b}"
  let v=window.contentView!
  for x in [tabs,pane.0,check,accept,quit] as [NSView]{x.translatesAutoresizingMaskIntoConstraints=false;v.addSubview(x)}
  pane.0.borderType = .lineBorder
  if rightToLeft{for x in [v,tabs,pane.0,check,accept,quit] as [NSView]{x.userInterfaceLayoutDirection = .rightToLeft}}
  NSLayoutConstraint.activate([
   tabs.topAnchor.constraint(equalTo:v.topAnchor,constant:16),tabs.centerXAnchor.constraint(equalTo:v.centerXAnchor),
   pane.0.topAnchor.constraint(equalTo:tabs.bottomAnchor,constant:12),pane.0.leadingAnchor.constraint(equalTo:v.leadingAnchor,constant:20),pane.0.trailingAnchor.constraint(equalTo:v.trailingAnchor,constant:-20),
   check.topAnchor.constraint(equalTo:pane.0.bottomAnchor,constant:14),check.leadingAnchor.constraint(equalTo:pane.0.leadingAnchor),
   accept.topAnchor.constraint(equalTo:check.bottomAnchor,constant:14),accept.trailingAnchor.constraint(equalTo:pane.0.trailingAnchor),accept.bottomAnchor.constraint(equalTo:v.bottomAnchor,constant:-18),
   quit.centerYAnchor.constraint(equalTo:accept.centerYAnchor),quit.trailingAnchor.constraint(equalTo:accept.leadingAnchor,constant:-10)])
  pick()
 }
 @objc func pick(){pane.1.textStorage?.setAttributedString(document(tabs.selectedSegment==0 ? "用户协议":"隐私政策"));pane.1.scrollToBeginningOfDocument(nil)}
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
 DispatchQueue.main.async{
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
