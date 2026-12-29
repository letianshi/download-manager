// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI

// 程序内部⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠和任务记录一律使用中文原文，只在显示时翻译，所以切换语言不影响已有任务。
// 对照表来⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠自 Locale/语言.tsv；没有对应语言时系统会选英文
let language=Bundle.main.preferredLocalizations.first ?? "en"
let translated=language != "zh-Hans"
let rightToLeft=NSLocale.characterDirection(forLanguage:language) == .rightToLeft
private let phrases=phraseTable(language)
private func phraseTable(_ code:String)->([String:String],[(NSRegularExpression,String)]){
 guard code != "zh-Hans",let u=Bundle.main.url(forResource:"Phrases",withExtension:"tsv",subdirectory:nil,localization:code),let text=try? String(contentsOf:u,encoding:.utf8) else{return ([:],[])}
 var exact=[String:String](),patterns=[(NSRegularExpression,String)]()
 for line in text.split(separator:"\n"){
  let p=line.components(separatedBy:"\t");guard p.count==2 else{continue}
  if p[0].contains("{}"){
   let r="^"+p[0].components(separatedBy:"{}").map(NSRegularExpression.escapedPattern).joined(separator:"(.+?)")+"$"
   if let x=try? NSRegularExpression(pattern:r){patterns.append((x,p[1]))}
  }else{exact[p[0]]=p[1]}
 }
 return (exact,patterns)
}
func tr(_ s:String)->String{
 guard translated else{return s}
 if let x=phrases.0[s]{return x}
 guard s.unicodeScalars.contains(where:{$0.value>=0x3000 && $0.value<0xFFF0}) else{return s}
 let parts=s.components(separatedBy:" · ")
 if parts.count>1{return parts.map(tr).joined(separator:" · ")}
 let n=s as NSString
 for (r,out) in phrases.1{
  guard let m=r.firstMatch(in:s,range:NSRange(location:0,length:n.length)) else{continue}
  let bits=out.components(separatedBy:"{}")
  return bits.indices.map{bits[$0]+($0+1<bits.count && $0+1<m.numberOfRanges ? tr(n.substring(with:m.range(at:$0+1))):"")}.joined()
 }
 return s
}
// 阿拉伯语⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠、波斯语、希伯来语和乌尔都语从右往左排
extension View{func directed()->some View{environment(\.layoutDirection,rightToLeft ? .rightToLeft:.leftToRight)}}

// 语言用它⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠自己的写法，英语排最前
func nativeName(_ c:String)->String{let l=Locale(identifier:c),s=l.localizedString(forIdentifier:c) ?? c;return s.prefix(1).uppercased(with:l)+s.dropFirst()}
let allLanguages=Bundle.main.localizations.filter{$0 != "Base"}.map{c in (c,nativeName(c))}.sorted{(x:(String,String),y:(String,String))->Bool in if x.0=="en" || y.0=="en"{return x.0=="en" && y.0 != "en"};return x.1.localizedStandardCompare(y.1) == .orderedAscending}

// 选择语言⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠：第一次打开时先出现，默认选中英语，之后可在“查看”菜单更换。
// 选择写进⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ macOS 的“单个应用语言”设置，与“系统设置 → 语言与地区 → 应用程序”是同一项
private final class Pick:ObservableObject{
 @Published var code:String{didSet{words=phraseTable(code).0}}
 @Published var words:[String:String]
 init(_ c:String){code=c;words=phraseTable(c).0}
}
private struct LanguageList:View{
 @ObservedObject var pick:Pick
 let first:Bool,done:(String?)->Void
 private var code:String{pick.code}
 private func say(_ s:String)->String{pick.words[s] ?? s}
 var body:some View{
  VStack(alignment:.leading,spacing:12){
   Label(say("选择语言"),systemImage:"globe").font(.title3.bold())
   ScrollViewReader{pane in
    List(allLanguages,id:\.0,selection:Binding(get:{code},set:{if let c=$0{pick.code=c}})){Text(verbatim:$0.1).padding(.vertical,2)}
     .onAppear{pane.scrollTo(code,anchor:.center)}
   }.border(Color.gray.opacity(0.3)).environment(\.layoutDirection,.leftToRight)
   if !first{Text(say("退出并重新打开 Download Manager 后生效")).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)}
   HStack{Spacer()
    if !first{Button(say("取消")){done(nil)}.keyboardShortcut(.cancelAction)}
    Button(say("确定")){done(code)}.keyboardShortcut(.defaultAction)
   }
  }.padding(20).frame(width:380,height:460)
  .environment(\.layoutDirection,NSLocale.characterDirection(forLanguage:code) == .rightToLeft ? .rightToLeft:.leftToRight)
 }
}
func chooseLanguage(first:Bool)->String?{
 var picked:String?
 let w=NSWindow(contentRect:NSRect(x:0,y:0,width:380,height:460),styleMask:[.titled],backing:.buffered,defer:false)
 w.title="Download Manager";w.isReleasedWhenClosed=false;w.appearance=NSAppearance(named:.aqua)
 w.contentView=NSHostingView(rootView:LanguageList(pick:Pick(first ? "en":language),first:first){picked=$0;NSApp.stopModal()})
 w.center();NSApp.activate(ignoringOtherApps:true);NSApp.runModal(for:w);w.orderOut(nil)
 if let c=picked{remember(c)}
 return picked
}
private func remember(_ c:String){UserDefaults.standard.set([c],forKey:"AppleLanguages");UserDefaults.standard.synchronize();store.set(c,forKey:"language")}
// 右上角换⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠语言：提示用刚选的语言写，看不懂现在界面的人也能明白
func switchLanguage(_ c:String){
 guard c != language else{return}
 present{
  let words=phraseTable(c).0,a=NSAlert();func say(_ s:String)->String{let t=words[s] ?? s;return t.prefix(1).uppercased()+t.dropFirst()}
  a.messageText=say("退出并重新打开 Download Manager 后生效");if !model.active.isEmpty{a.informativeText=say("正在进行的下载会在重新打开后继续。")}
  a.addButton(withTitle:say("现在重新打开"));a.addButton(withTitle:say("稍后"));a.addButton(withTitle:say("取消"))
  let r=a.runModal();guard r != .alertThirdButtonReturn else{return}
  remember(c);if r == .alertFirstButtonReturn{restart()}
 }
}
// 等这个进⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠程完全退出后再打开，两个进程不会同时写下载记录；进行中的下载记下来，打开后接着下
func restart(){
 store.set(model.active.keys.map(\.uuidString),forKey:"resumeAfterRestart")
 let p=Process();p.executableURL=URL(fileURLWithPath:"/bin/sh")
 p.arguments=["-c","while /bin/kill -0 $1 2>/dev/null;do /bin/sleep 0.1;done;"+(isolated ? "exec \"$2/Contents/MacOS/$3\"":"exec /usr/bin/open \"$2\""),"sh",String(getpid()),Bundle.main.bundlePath,Bundle.main.executableURL?.lastPathComponent ?? ""]
 do{try p.run()}catch{return}
 NSApp.terminate(nil)
}
func resumeAfterRestart(){
 guard let ids=store.stringArray(forKey:"resumeAfterRestart") else{return}
 store.removeObject(forKey:"resumeAfterRestart");for x in model.items where ids.contains(x.id.uuidString){model.start(x)}
}
// 语言在启⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠动时载入，所以选了别的语言要重新打开一次
func reopen(){
 let c=NSWorkspace.OpenConfiguration();c.createsNewApplicationInstance=true
 if isolated{c.environment=ProcessInfo.processInfo.environment}
 NSWorkspace.shared.openApplication(at:Bundle.main.bundleURL,configuration:c){_,_ in exit(0)}
}
