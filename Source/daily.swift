// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit
import UserNotifications
import ServiceManagement

// 有任务在⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠下载时不让 Mac 因闲置而睡眠。合上盖子、手动睡眠不受影响
final class Awake{
 static let shared=Awake()
 private var token:NSObjectProtocol?
 func update(_ on:Bool){
  if on,token==nil{token=ProcessInfo.processInfo.beginActivity(options:.idleSystemSleepDisabled,reason:"Download Manager downloads")}
  else if !on,let t=token{ProcessInfo.processInfo.endActivity(t);token=nil}
 }
}
// 系统通知⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠：Download Manager 在前台时不发。第一次要发时才请求权限
final class Notices:NSObject,UNUserNotificationCenterDelegate{
 static let shared=Notices()
 func setup(){
  guard !isolated else{return};let c=UNUserNotificationCenter.current();c.delegate=self
  func act(_ id:String,_ s:String,_ front:Bool=false)->UNNotificationAction{UNNotificationAction(identifier:id,title:tr(s),options:front ? [.foreground]:[])}
  c.setNotificationCategories([UNNotificationCategory(identifier:"done",actions:[act("open","打开"),act("reveal","在访达中显示")],intentIdentifiers:[]),UNNotificationCategory(identifier:"failed",actions:[act("retry","重试"),act("show","显示",true)],intentIdentifiers:[])])
 }
 func post(_ x:Item,_ text:String){
  announce(x.name+", "+text)
  guard !isolated,model.prefs.notify != false,!NSApp.isActive else{return}
  let c=UNMutableNotificationContent();c.title=x.name;c.body=text;c.userInfo=["id":x.id.uuidString];c.categoryIdentifier=x.file==nil ? "failed":"done"
  let center=UNUserNotificationCenter.current()
  center.requestAuthorization(options:[.alert]){ok,_ in if ok{center.add(UNNotificationRequest(identifier:x.id.uuidString,content:c,trigger:nil))}}
 }
 func userNotificationCenter(_ center:UNUserNotificationCenter,didReceive r:UNNotificationResponse,withCompletionHandler done:@escaping()->Void){
  let id=(r.notification.request.content.userInfo["id"] as? String).flatMap{UUID(uuidString:$0)}
  DispatchQueue.main.async{
   if r.actionIdentifier != UNNotificationDismissActionIdentifier,let id{Self.act(r.actionIdentifier,id)};done()
  }
 }
 // 点通知本⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠身等于“显示”
 static func act(_ what:String,_ id:UUID){
  guard let x=model.items.first(where:{$0.id==id}) else{return}
  if let f=x.file,fm.fileExists(atPath:f.path){if what=="open"{NSWorkspace.shared.open(f)}else{NSWorkspace.shared.activateFileViewerSelecting([f])};return}
  if what=="retry"{model.wake([x])}else{model.selected=[x.id];model.showMain()}
 }
}
enum LoginItem{
 static var on:Bool{SMAppService.mainApp.status == .enabled}
 static func set(_ v:Bool){
  guard !isolated else{return}
  do{if v{try SMAppService.mainApp.register()}else{try SMAppService.mainApp.unregister()}}catch{NSApp.presentError(error)}
  if v,SMAppService.mainApp.status == .requiresApproval{SMAppService.openSystemSettingsLoginItems()}
 }
 // 登录时由⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠系统打开的，不弹出主窗口
 static var launched:Bool{
  guard let e=NSAppleEventManager.shared().currentAppleEvent,e.eventID==AEEventID(kAEOpenApplication) else{return false}
  return e.paramDescriptor(forKeyword:AEKeyword(keyAEPropData))?.enumCodeValue==OSType(keyAELaunchedAsLogInItem)
 }
}
struct DailyOptions:View{
 @ObservedObject var m:Model
 var body:some View{
  Toggle("网络中断或睡眠后自动继续下载",isOn:Binding(get:{m.prefs.autoResume != false},set:{m.prefs.autoResume=$0}))
  Toggle("下载时不让 Mac 自动睡眠",isOn:Binding(get:{m.prefs.keepAwake != false},set:{m.prefs.keepAwake=$0}))
  Toggle("下载完成或失败时发系统通知",isOn:Binding(get:{m.prefs.notify != false},set:{m.prefs.notify=$0}))
  Toggle("全屏时先不提示，退出全屏后再说",isOn:Binding(get:{m.prefs.quiet != false},set:{m.prefs.quiet=$0}))
  Toggle("下载完成后检查压缩包有没有损坏",isOn:Binding(get:{m.prefs.testZip != false},set:{m.prefs.testZip=$0}))
  Toggle("登录 Mac 时自动打开 Download Manager",isOn:Binding(get:{LoginItem.on},set:{LoginItem.set($0);m.objectWillChange.send()}))
  TextSizePicker(m:m)
  Toggle("在菜单栏显示下载进度",isOn:Binding(get:{m.prefs.menuProgress != false},set:{m.prefs.menuProgress=$0}))
  Toggle("只留在菜单栏，不在程序坞显示",isOn:Binding(get:{m.prefs.menuOnly==true},set:{m.prefs.menuOnly=$0 ? true:nil;dockShown()}))
  if m.prefs.menuOnly==true{Text("点菜单栏的图标，或再打开一次 Download Manager，就能回到主窗口。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)}
  FinishOptions(m:m)
 }
}
// 按网站设⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠置：连接数、限速和保存目录，包含子域名，更具体的域名优先
struct SiteRule:Codable,Hashable{
 var host:String,count:Int?,rate:Int?,folder:String?,proxy:String?,files:Int?
 static func clean(_ s:String)->String?{
  let t=s.trimmingCharacters(in:.whitespacesAndNewlines).lowercased()
  let h=(t.contains("://") ? URL(string:t)?.host:t.split(separator:"/").first.map(String.init)) ?? ""
  let bare=h.hasPrefix("*.") ? String(h.dropFirst(2)):h
  return bare.range(of:#"^[a-z0-9]([a-z0-9.-]*[a-z0-9])?$"#,options:.regularExpression) != nil && !bare.contains("..") ? bare:nil
 }
 static func find(_ list:[SiteRule],_ host:String?)->SiteRule?{
  guard let h=host?.lowercased() else{return nil}
  return list.filter{h==$0.host || h.hasSuffix("."+$0.host)}.max{$0.host.count<$1.host.count}
 }
}
// 每天固定⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠时段内每个任务的速度上限，可以跨过午夜
struct SpeedPlan:Codable,Hashable{
 var on=false,from=540,to=1080,rate=1,days:[Int]?
 func active(_ d:Date=Date())->Bool{Weekly(on:on,from:from,to:to,days:days ?? []).window(d) != nil}
}
private var planned=false
extension Model{
 func rule(_ u:URL?)->SiteRule?{SiteRule.find(prefs.rules ?? [],u?.host)}
 func conn(_ u:URL)->Int{rule(u)?.count ?? connections}
 // 网站规则⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠里的目录优先于分类目录
 func home(_ kind:String,_ u:URL?)->URL{rule(u)?.folder.map{URL(fileURLWithPath:$0)} ?? defaultDir(kind)}
 // 任务自己⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的限速 > 网站规则 > 分时段 > 限速器，单位 MiB/s
 func cap(_ x:Item)->Int?{
  if Holds.slow{return 1}
  if let r=x.speedLimit,r>0{return r}
  if let r=rule(x.url)?.rate,r>0{return r}
  if let p=prefs.plan,p.active(){return p.rate}
  return prefs.limiterOn==true ? prefs.limiterRate ?? 2:nil
 }
 func dailyTick(){
  Updates.shared.tick();Link.shared.tick();Feeds.shared.tick();watchTick()
  Awake.shared.update(prefs.keepAwake != false && !active.isEmpty)
  let now=prefs.plan?.active() ?? false
  if now != planned{planned=now;applyLimiter()}
 }
 func announce(_ x:Item,_ ok:Bool){
  if !ok,Quiet.shared.on,!(x.inQueue && (x.queueRetries ?? 0)<queueRetryLimit && busyQueues.contains(x.queue)){_=Quiet.shared.keep(x,false);Hook.report(x,false,trBrowser(x.state));return}
  if ok,Quiet.shared.on{return}
  // 队列会自⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠动重试的失败先不打扰
  if !ok,x.inQueue,(x.queueRetries ?? 0)<queueRetryLimit,busyQueues.contains(x.queue){return}
  if !ok{Hook.report(x,false,trBrowser(x.state))}
  Notices.shared.post(x,ok ? tr("下载完成"):trBrowser(x.state))
 }
}
private let speeds=[1,2,5,10,20,50]
final class RuleDraft:ObservableObject{
 @Published var site=""
 @Published var count=0
 @Published var rate=0
 @Published var files=0
 @Published var folder:URL?
 // 0 跟随⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠总设置，1 不用代理，2 用下面填的
 @Published var way=0
 @Published var proxy=""
 var route:String?{way==1 ? Route.direct:way==2 ? proxy.trimmingCharacters(in:.whitespaces):nil}
 var routeOK:Bool{way != 2 || (!(route ?? "").isEmpty && route != Route.direct && Route.ok(route ?? ""))}
}
private let rules=RuleDraft()
struct RulesPage:View{
 @ObservedObject var m:Model
 @ObservedObject var d=rules
 var body:some View{
  VStack(alignment:.leading,spacing:10){
   Text("对这些网站和它们的子域名，使用单独的连接数、限速和保存目录。").foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   ScrollView{VStack(alignment:.leading,spacing:6){ForEach(m.prefs.rules ?? [],id:\.host){r in
    HStack{
     Text(verbatim:r.host).frame(width:170,alignment:.leading).lineLimit(1)
     Text(verbatim:[r.count.map{"× \($0)"},r.files.map{tr("同时下载的文件数")+" \($0)"},r.rate.map{"\($0) MiB/s"},r.proxy.map{$0==Route.direct ? tr("不使用代理"):$0},r.folder].compactMap{$0}.joined(separator:"    ")).lineLimit(1).truncationMode(.middle).foregroundStyle(.secondary)
     Spacer();Button("删除"){m.prefs.rules?.removeAll{$0==r};m.storePrefs()}
    }
   }}.padding(8).frame(maxWidth:.infinity,alignment:.leading)}.frame(height:140).background(Color.paper).border(Color.track)
   TextField("域名，例如 example.org",text:$d.site)
   HStack{
    Picker("最大连接数",selection:$d.count){Text("默认").tag(0);ForEach([1,2,4,8,16,32],id:\.self){Text(verbatim:"\($0)").tag($0)}}
    Picker("限速",selection:$d.rate){Text("默认").tag(0);ForEach(speeds,id:\.self){Text(verbatim:"\($0) MiB/s").tag($0)}}
   }
   Picker("同时下载的文件数",selection:$d.files){Text("默认").tag(0);ForEach([1,2,3,4,8],id:\.self){Text(verbatim:"\($0)").tag($0)}}
   HStack{Text("保存到");Text(verbatim:d.folder?.path ?? tr("默认")).lineLimit(1).truncationMode(.middle).foregroundStyle(.secondary);Spacer();Button("浏览…"){d.folder=chooseDir(d.folder ?? downloads) ?? d.folder}}
   HStack{
    Picker("普通文件代理",selection:$d.way){Text("默认").tag(0);Text("不使用代理").tag(1);Text("自定义").tag(2)}.fixedSize()
    if d.way==2{TextField("http://host:port 或 socks5h://host:port",text:$d.proxy)}
    Spacer()
   }
   HStack{Spacer()
    Button("添加"){
     guard let h=SiteRule.clean(d.site) else{return}
     m.prefs.rules=((m.prefs.rules ?? []).filter{$0.host != h}+[SiteRule(host:h,count:d.count>0 ? d.count:nil,rate:d.rate>0 ? d.rate:nil,folder:d.folder?.path,proxy:d.route,files:d.files>0 ? d.files:nil)]).sorted{$0.host<$1.host}
     m.storePrefs();d.site="";d.count=0;d.rate=0;d.files=0;d.folder=nil;d.way=0;d.proxy=""
    }.disabled(SiteRule.clean(d.site)==nil || !d.routeOK || (d.count==0 && d.rate==0 && d.files==0 && d.folder==nil && d.way==0))
    Button("关闭"){m.page=""}.keyboardShortcut(.cancelAction)
   }
  }
 }
}
struct PlanPage:View{
 @ObservedObject var m:Model
 private func time(_ k:WritableKeyPath<SpeedPlan,Int>)->Binding<Date>{clock(plan[keyPath:k]){v in edit{$0[keyPath:k]=v}}}
 private var plan:SpeedPlan{m.prefs.plan ?? SpeedPlan()}
 private func edit(_ f:(inout SpeedPlan)->Void){var p=plan;f(&p);m.prefs.plan=p}
 var body:some View{
  VStack(alignment:.leading,spacing:12){
   Toggle("在这个时段限速",isOn:Binding(get:{plan.on},set:{v in edit{$0.on=v}}))
   HStack{DatePicker("开始时间",selection:time(\.from),displayedComponents:.hourAndMinute);DatePicker("停止时间",selection:time(\.to),displayedComponents:.hourAndMinute)}.disabled(!plan.on)
   DayPicker(days:Binding(get:{plan.days ?? []},set:{v in edit{$0.days=v.isEmpty ? nil:v}})).disabled(!plan.on)
   Picker("每个任务的速度上限",selection:Binding(get:{plan.rate},set:{v in edit{$0.rate=v}})){ForEach(speeds,id:\.self){Text(verbatim:"\($0) MiB/s").tag($0)}}.disabled(!plan.on)
   HStack{Spacer();Button("确定"){m.storePrefs();m.applyLimiter();m.page=""}.keyboardShortcut(.defaultAction)}
  }
 }
}
// 悬浮小窗⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠：总在最前，把链接或种子拖上去就下载，点一下打开主窗口
final class DropSpot:NSView{
 static var window:NSPanel?
 private var hot=false{didSet{needsDisplay=true}}
 private var moved=false
 static func show(_ on:Bool){
  store.set(on,forKey:"dropSpot")
  guard on else{window?.orderOut(nil);window=nil;return}
  guard window==nil else{return}
  let w=NSPanel(contentRect:NSRect(x:0,y:0,width:64,height:64),styleMask:[.borderless,.nonactivatingPanel],backing:.buffered,defer:false)
  w.level = .floating;w.isOpaque=false;w.backgroundColor = .clear;w.hasShadow=true;w.hidesOnDeactivate=false;w.collectionBehavior=[.canJoinAllSpaces,.fullScreenAuxiliary]
  let v=DropSpot(frame:NSRect(x:0,y:0,width:64,height:64));v.registerForDraggedTypes([.fileURL,.URL,.string]);v.toolTip=tr("把链接拖到这里下载");v.setAccessibilityElement(true);v.setAccessibilityRole(.image);v.setAccessibilityLabel(tr("把链接拖到这里下载"));w.contentView=v
  let at=store.string(forKey:"dropSpotAt").map(NSPointFromString),f=NSScreen.main?.visibleFrame ?? .zero
  let p=at ?? NSPoint(x:f.maxX-96,y:f.minY+96)
  w.setFrameOrigin(NSScreen.screens.contains{$0.frame.insetBy(dx:-20,dy:-20).contains(p)} ? p:NSPoint(x:f.maxX-96,y:f.minY+96))
  w.orderFrontRegardless();window=w
 }
 static var on:Bool{store.object(forKey:"dropSpot") as? Bool ?? false}
 override func draw(_ r:NSRect){
  (hot ? NSColor.controlAccentColor:NSColor.windowBackgroundColor.withAlphaComponent(0.9)).setFill()
  NSBezierPath(roundedRect:bounds.insetBy(dx:2,dy:2),xRadius:16,yRadius:16).fill()
  NSApp.applicationIconImage.draw(in:bounds.insetBy(dx:9,dy:9))
 }
 override func draggingEntered(_ s:NSDraggingInfo)->NSDragOperation{hot=true;return .copy}
 override func draggingExited(_ s:NSDraggingInfo?){hot=false}
 override func performDragOperation(_ s:NSDraggingInfo)->Bool{hot=false;return Self.accept(s.draggingPasteboard)}
 static func accept(_ p:NSPasteboard)->Bool{
  let urls=(p.readObjects(forClasses:[NSURL.self]) as? [URL]) ?? []
  if let f=urls.first(where:{$0.isFileURL}){return agreed && model.openFile(f)}
  let text=urls.isEmpty ? p.string(forType:.string) ?? "":urls.map(\.absoluteString).joined(separator:"\n")
  guard agreed,model.page.isEmpty,Magnet(text.trimmingCharacters(in:.whitespacesAndNewlines)) != nil || text.range(of:#"(?m)^\s*https?://\S"#,options:.regularExpression) != nil else{return false}
  model.showMain();model.acceptLinks(text);return true
 }
 override func mouseDown(with e:NSEvent){moved=false}
 override func mouseDragged(with e:NSEvent){
  guard let w=window else{return};moved=true
  w.setFrameOrigin(NSPoint(x:w.frame.origin.x+e.deltaX,y:w.frame.origin.y-e.deltaY))
 }
 override func mouseUp(with e:NSEvent){
  if moved,let w=window{store.set(NSStringFromPoint(w.frame.origin),forKey:"dropSpotAt")}else{model.showMain()}
 }
}
