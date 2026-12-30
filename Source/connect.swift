// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit

// 桥接、扩⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠展都随应用提供：启动时自动登记，用户只需要在 Chrome 里加载一次扩展
let homepage=URL(string:"https://github.com/letianshi/download-manager")!
let extensionFolder=root.appendingPathComponent("Download Manager Extension")
let firefoxFolder=root.appendingPathComponent("Download Manager Firefox Extension")
// 0.25⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠.4 及以前的文件夹。Chrome 按路径加载扩展，已经装好的要在原处继续更新
let oldExtensionFolder=root.appendingPathComponent("Mac Download Manager Extension")
// 用 re⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠gister.sh 登记过、并且那份应用还在：保持原样，不抢走它的浏览器连接
let registeredElsewhere:Bool={
 guard let path=try? String(contentsOf:root.appendingPathComponent("Runtime/app-path"),encoding:.utf8) else{return false}
 let old=URL(fileURLWithPath:path.trimmingCharacters(in:.whitespacesAndNewlines))
 return fm.fileExists(atPath:old.path) && old.resolvingSymlinksInPath() != Bundle.main.bundleURL.resolvingSymlinksInPath()
}()
// 与 Ch⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠rome 同类的浏览器可以装同一个扩展，只是登记的位置不同
struct Browser{
 let id:String,name:String,folder:String,scheme:String
 var gecko:Bool{folder=="Mozilla"}
 var page:String{gecko ? "about:debugging#/runtime/this-firefox":scheme+"://extensions"}
 var app:URL?{NSWorkspace.shared.urlForApplication(withBundleIdentifier:id)}
 var link:ChromeLink?{(try? Data(contentsOf:root.appendingPathComponent(id==chromeID ? "chrome-connected.json":"connected-\(id).json"))).flatMap{try? JSONDecoder().decode(ChromeLink.self,from:$0)}}
}
let chromeID="com.google.Chrome"
let browsers=[
 Browser(id:chromeID,name:"Chrome",folder:"Google/Chrome",scheme:"chrome"),
 Browser(id:"com.microsoft.edgemac",name:"Microsoft Edge",folder:"Microsoft Edge",scheme:"edge"),
 Browser(id:"com.brave.Browser",name:"Brave",folder:"BraveSoftware/Brave-Browser",scheme:"brave"),
 Browser(id:"com.vivaldi.Vivaldi",name:"Vivaldi",folder:"Vivaldi",scheme:"vivaldi"),
 Browser(id:"com.operasoftware.Opera",name:"Opera",folder:"com.operasoftware.Opera",scheme:"opera"),
 Browser(id:"company.thebrowser.Browser",name:"Arc",folder:"Arc/User Data",scheme:"arc"),
 Browser(id:"org.chromium.Chromium",name:"Chromium",folder:"Chromium",scheme:"chrome"),
 // Fire⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠fox 的安装步骤要反复做，放在最后：都没连过时先选别的
 Browser(id:"org.mozilla.firefox",name:"Firefox",folder:"Mozilla",scheme:"about"),
 Browser(id:"org.mozilla.firefoxdeveloperedition",name:"Firefox Developer Edition",folder:"Mozilla",scheme:"about")]
// 界面文字⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠按 Chrome 写；用的是别的浏览器时换成它的名字
func named(_ s:String,_ b:Browser)->String{
 guard b.id != chromeID else{return s}
 return s.replacingOccurrences(of:"chrome://extensions",with:b.page).replacingOccurrences(of:#"\bChrom\p{L}*"#,with:b.name,options:.regularExpression)
}
// 最近连接⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠过的浏览器；都没连过时优先 Chrome，其次已安装的第一个
func currentBrowser()->Browser{
 browsers.compactMap{b in b.link.map{(b,$0.time)}}.max{$0.1<$1.1}?.0 ?? browsers.first{$0.app != nil} ?? browsers[0]
}
func trBrowser(_ s:String)->String{named(tr(s),currentBrowser())}
func registerBridge(){
 if registeredElsewhere{return}
 let app=Bundle.main.bundleURL.path
 // 系统把刚⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠下载的应用放在随机的只读位置运行，此时登记的路径很快会失效
 if app.contains("/AppTranslocation/") || app.hasPrefix("/Volumes/"){
  let a=NSAlert();a.messageText=tr("请先把 Download Manager 移到「应用程序」文件夹")
  a.informativeText=tr("从那里打开后，才能连接浏览器扩展。");a.runModal();return
 }
 let host="local.flux.bridge"
 let base:[String:Any]=["name":host,"description":"Download Manager download bridge","path":(Bundle.main.resourceURL ?? Bundle.main.bundleURL).appendingPathComponent("bridge-host").path,"type":"stdio"]
 let support=fm.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0]
 for b in browsers where b.id==chromeID || b.app != nil{
  // Fire⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠fox 按扩展编号放行，写法与 Chrome 不同
  let info=base.merging(b.gecko ? ["allowed_extensions":["download-manager@lts"]]:["allowed_origins":["chrome-extension://knpplbgcnagfcnhepjaefcgjaeicjcai/"]]){$1}
  guard let data=try? JSONSerialization.data(withJSONObject:info,options:[.sortedKeys,.withoutEscapingSlashes]) else{continue}
  let dir=support.appendingPathComponent(b.folder+"/NativeMessagingHosts"),file=dir.appendingPathComponent(host+".json")
  if (try? Data(contentsOf:file))==data{continue}
  try? fm.createDirectory(at:dir,withIntermediateDirectories:true)
  try? data.write(to:file,options:.atomic)
 }
}
// 每次启动⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠把最新的扩展放到固定文件夹，扩展发现新版本后自己重新载入
func installExtension(){
 place("Extension",(fm.fileExists(atPath:oldExtensionFolder.path) ? [oldExtensionFolder]:[])+[extensionFolder])
 // 装了 F⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠irefox 才准备 Firefox 用的那一份
 if fm.fileExists(atPath:firefoxFolder.path) || browsers.contains(where:{$0.gecko && $0.app != nil}){place("FirefoxExtension",[firefoxFolder])}
}
private func place(_ name:String,_ targets:[URL]){
 guard let from=Bundle.main.resourceURL?.appendingPathComponent(name),fm.fileExists(atPath:from.appendingPathComponent("manifest.json").path) else{return}
 let next=root.appendingPathComponent("Extension.next")
 for to in targets where !fm.contentsEqual(atPath:from.path,andPath:to.path){
  try? fm.createDirectory(at:root,withIntermediateDirectories:true);try? fm.removeItem(at:next)
  do{
   try fm.copyItem(at:from,to:next)
   if fm.fileExists(atPath:to.path){_=try fm.replaceItemAt(to,withItemAt:next)}else{try fm.moveItem(at:next,to:to)}
  }catch{try? fm.removeItem(at:next)}
 }
}
// 扩展每分⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠钟报到一次；从没连上过时返回 nil
struct ChromeLink:Decodable{var version:String;var time:Double;var live:Bool{abs(Date().timeIntervalSince1970-time)<150}}
// 第一次打⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠开时提示一次连接 Chrome
func offerExtension(){
 guard model.page.isEmpty,store.object(forKey:"extensionOffered")==nil else{return}
 store.set(true,forKey:"extensionOffered")
 if browsers.allSatisfy({$0.link==nil}),!registeredElsewhere{model.page="连接浏览器"}
}
final class LinkWatch:ObservableObject{
 @Published var pick=currentBrowser(){didSet{link=pick.link}}
 @Published var link=currentBrowser().link
 func look(){link=pick.link}
}
private let linkWatch=LinkWatch()
struct ConnectChrome:View{
 @ObservedObject var m:Model
 @ObservedObject private var watch=linkWatch
 private let found=browsers.filter{$0.app != nil}
 private func say(_ s:String)->String{named(tr(s),watch.pick)}
 private func step<V:View>(_ n:Int,_ text:String,@ViewBuilder _ more:()->V)->some View{
  HStack(alignment:.top,spacing:8){
   Text("\(n).").monospacedDigit().foregroundStyle(.secondary)
   VStack(alignment:.leading,spacing:6){Text(say(text)).fixedSize(horizontal:false,vertical:true);more()}
  }
 }
 var body:some View{
  VStack(alignment:.leading,spacing:14){
   if found.count>1{Picker("浏览器",selection:Binding(get:{watch.pick.id},set:{id in if let b=found.first(where:{$0.id==id}){watch.pick=b}})){ForEach(found,id:\.id){b in Text(verbatim:b.name).tag(b.id)}}.fixedSize()}
   Text(say(watch.pick.gecko ? "装上扩展后，在 Chrome 里点下载会交给 Download Manager，网页视频上会出现下载按钮。":"装上扩展后，在 Chrome 里点下载会交给 Download Manager，网页视频上会出现下载按钮。只需要设置一次。")).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   step(1,"打开 Chrome，把地址 chrome://extensions 粘贴到地址栏并按回车。"){
    HStack{
     Button("复制地址"){NSPasteboard.general.clearContents();NSPasteboard.general.setString(watch.pick.page,forType:.string)}
     if let app=watch.pick.app{Button(say("打开 Chrome")){NSWorkspace.shared.openApplication(at:app,configuration:NSWorkspace.OpenConfiguration())}}
     else{Text("没有找到 Chrome，请先安装。").foregroundStyle(.red)}
    }
   }
   if watch.pick.gecko{
    step(2,"点载入临时附加组件的按钮，选择访达里这个文件夹中的 manifest.json。"){
     Button("在访达中显示文件夹"){installExtension();NSWorkspace.shared.activateFileViewerSelecting([firefoxFolder.appendingPathComponent("manifest.json")])}
    }
    Text(tr("Firefox 关闭后会移除这样装的扩展，重新打开 Firefox 后需要再装一次。")).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   }else{
    step(2,"打开页面右上角的“开发者模式”，之后请保持打开。"){EmptyView()}
    step(3,"把访达里的 Download Manager Extension 文件夹拖到这个页面上。"){
     Button("在访达中显示文件夹"){installExtension();NSWorkspace.shared.activateFileViewerSelecting([extensionFolder])}
    }
   }
   Divider()
   HStack{
    if let link=watch.link{
     Image(systemName:link.live ? "checkmark.circle.fill":"circle").foregroundStyle(link.live ? Color.green:Color.secondary)
     Text(say(link.live ? "已连接，扩展版本 \(link.version)":watch.pick.gecko ? "以前连接过，现在没有收到扩展的消息。如果 Firefox 重新打开过，请再装一次扩展。":"以前连接过，现在没有收到扩展的消息。请打开 Chrome，确认“开发者模式”仍开着，再等一分钟。")).fixedSize(horizontal:false,vertical:true)
    }else{ProgressView().controlSize(.small);Text("正在等待扩展连接…")}
    Spacer()
    Button("关闭"){m.dismiss()}.keyboardShortcut(.cancelAction)
   }
  }.onReceive(Timer.publish(every:1,on:.main,in:.common).autoconnect()){_ in watch.look()}
 }
}
let version=Bundle.main.object(forInfoDictionaryKey:"CFBundleShortVersionString") as? String ?? "0"
struct About:View{
 var body:some View{
  Text("Download Manager \(version)").font(.title2).bold()
  Text("macOS 下载管理器，免费，仅限非商业用途。").foregroundStyle(.secondary)
  Text("© 2026 lts")
  // 只打开网⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠页，应用自己不联网检查
  HStack{Button("查看新版本"){NSWorkspace.shared.open(homepage.appendingPathComponent("releases"))};Button("反馈问题"){NSWorkspace.shared.open(homepage.appendingPathComponent("issues"))}}
 }
}
