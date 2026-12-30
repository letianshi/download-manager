// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import SystemConfiguration

// 同时使用⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠几个网络（Wi-Fi、网线、手机热点）下载一个文件。每个网络先核对内容相同才加入，出错就停用，见 transfer.py
enum Nets{
 struct Net:Identifiable,Equatable{var id:String,title:String;var phone:Bool{title.contains("iPhone") || title.contains("iPad")}}
 static func all()->[Net]{
  var names=[String:String]()
  for i in (SCNetworkInterfaceCopyAll() as? [SCNetworkInterface]) ?? []{if let b=SCNetworkInterfaceGetBSDName(i) as String?{names[b]=SCNetworkInterfaceGetLocalizedDisplayName(i) as String? ?? b}}
  var list:UnsafeMutablePointer<ifaddrs>?;guard getifaddrs(&list)==0 else{return[]};defer{freeifaddrs(list)}
  var out=[Net]()
  for p in sequence(first:list,next:{$0?.pointee.ifa_next}){
   guard let i=p?.pointee,let a=i.ifa_addr,a.pointee.sa_family==UInt8(AF_INET),i.ifa_flags & UInt32(IFF_LOOPBACK)==0,i.ifa_flags & UInt32(IFF_RUNNING) != 0 else{continue}
   let n=String(cString:i.ifa_name),ip=a.withMemoryRebound(to:sockaddr_in.self,capacity:1){UInt32(bigEndian:$0.pointee.sin_addr.s_addr)}
   // 169.⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠254 是没有分到地址
   if n.hasPrefix("en"),ip>>16 != 0xA9FE,!out.contains(where:{$0.id==n}){out.append(Net(id:n,title:names[n] ?? n))}
  }
  return out
 }
 private static let titles=Dictionary(all().map{($0.id,$0.title)},uniquingKeysWith:{a,_ in a})
 static func title(_ n:String)->String{titles[n] ?? n}
 private static let pretend=isolated ? ProcessInfo.processInfo.environment["FLUX_TEST_NETS"]?.split(separator:",").map(String.init):nil
 // 默认网络⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠之外还能用的。走 VPN 时不用，免得绕过 VPN
 static func extra(_ p:Preferences)->[String]{
  guard p.nets==true,!Gate.strict else{return[]}
  if let pretend{return pretend}
  guard let main=Gate.path()?.name,main.hasPrefix("en") else{return[]}
  return all().filter{$0.id != main && !($0.phone && p.saver==true)}.prefix(3).map(\.id)
 }
}
struct NetOptions:View{
 @ObservedObject var m:Model
 var body:some View{
  let list=m.prefs.nets==true ? Nets.all():[]
  Toggle("同时使用多个网络下载一个文件",isOn:Binding(get:{m.prefs.nets==true},set:{m.prefs.nets=$0}))
  if m.prefs.nets==true{
   Text(verbatim:tr("现在连着：")+" "+list.map(\.title).joined(separator:", ")).font(.caption).foregroundStyle(.secondary)
   Text("比如 Wi-Fi 和网线，或 Wi-Fi 和用数据线连着的手机。会用手机流量。使用 VPN 或代理时不生效。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
  }
  Toggle("其他应用用网时自动放慢下载",isOn:Binding(get:{m.prefs.yield==true},set:{m.prefs.yield=$0}))
  Picker("每个网站同时下载的文件数",selection:Binding(get:{m.prefs.perSite ?? 0},set:{m.prefs.perSite=$0>0 ? $0:nil})){Text("不限").tag(0);ForEach(1...4,id:\.self){Text(verbatim:"\($0)").tag($0)}}.fixedSize()
 }
}
// 同一网站⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠同时下载几个
extension Model{
 private func place(_ u:URL)->String{rule(u)?.host ?? NameRule.site(u)}
 func room(_ x:Item)->Bool{
  guard x.torrent != true,let most=rule(x.url)?.files ?? prefs.perSite,most>0 else{return true}
  let h=place(x.url);return h.isEmpty || active.keys.filter{id in id != x.id && items.contains{$0.id==id && $0.torrent != true && place($0.url)==h}}.count<most
 }
}
// 按星期自⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠动开始和停止队列
struct DayPicker:View{
 @Binding var days:[Int]
 var body:some View{
  let c={var c=Calendar.current;c.locale=Locale(identifier:language);return c}(),first=Calendar.current.firstWeekday
  HStack(spacing:4){ForEach((0..<7).map{(first-1+$0)%7+1},id:\.self){d in
   let on=days.isEmpty || days.contains(d)
   Button{var s=Set(days.isEmpty ? Array(1...7):days);if on{s.remove(d)}else{s.insert(d)};if !s.isEmpty{days=s.count==7 ? []:s.sorted()}}label:{
    Text(verbatim:c.shortStandaloneWeekdaySymbols[d-1]).font(.caption).lineLimit(1).minimumScaleFactor(0.7).frame(maxWidth:.infinity).padding(.vertical,4).foregroundStyle(on ? Color.white:.primary).background(on ? Color.accentColor:Color.track).cornerRadius(4)
   }.buttonStyle(.plain).accessibilityLabel(c.standaloneWeekdaySymbols[d-1]).accessibilityAddTraits(on ? .isSelected:[])
  }}
 }
}
final class Weeks:ObservableObject{
 static let shared=Weeks()
 @Published private(set) var list=[String:Weekly]()
 // 已经处理⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠过的那一次，以及还没到停止时间的队列
 private var done=(store.dictionary(forKey:"queueWeekDone") as? [String:Date]) ?? [:],open=Set(store.stringArray(forKey:"queueWeekOpen") ?? [])
 init(){list=(store.object(forKey:"queueWeeks") as? Data).flatMap{try? JSONDecoder().decode([String:Weekly].self,from:$0)} ?? [:]}
 func set(_ q:String,_ w:Weekly?){list[q]=w;if let d=try? JSONEncoder().encode(list){store.set(d,forKey:"queueWeeks")}}
 func tick(_ now:Date=Date()){
  for q in Set(list.keys).union(open){
   let at=model.queueNames.contains(q) ? list[q]?.window(now):nil
   if let at{
    guard done[q] != at else{continue}
    done[q]=at;open.insert(q);model.runQueue(q)
   }else if open.remove(q) != nil{if list[q]?.on==true{model.stopQueue(q)}}else{continue}
   store.set(done,forKey:"queueWeekDone");store.set(Array(open),forKey:"queueWeekOpen")
  }
 }
}
extension Model{
 func runQueue(_ q:String){
  for i in items.indices where items[i].inQueue && items[i].queue==q && active[items[i].id]==nil && (items[i].scheduled ?? .distantPast)<=Date() && items[i].state != "等待中 · 确认"{items[i].queued=true;items[i].scheduled=nil;items[i].queueRetries=nil;items[i].state="等待中"}
  save();pump()
 }
}
struct WeekOptions:View{
 @ObservedObject var m:Model
 @ObservedObject var w=Weeks.shared
 private var now:Weekly{w.list[m.selectedQueue] ?? Weekly()}
 private func edit(_ f:(inout Weekly)->Void){var x=now;f(&x);w.set(m.selectedQueue,x)}
 var body:some View{
  Toggle("按星期自动开始和停止这个队列",isOn:Binding(get:{now.on},set:{v in edit{$0.on=v}}))
  if now.on{
   DayPicker(days:Binding(get:{now.days},set:{v in edit{$0.days=v}}))
   HStack{DatePicker("开始时间",selection:clock(now.from){v in edit{$0.from=v}},displayedComponents:.hourAndMinute);DatePicker("停止时间",selection:clock(now.to){v in edit{$0.to=v}},displayedComponents:.hourAndMinute)}
  }
 }
}
func clock(_ minute:Int,_ set:@escaping(Int)->Void)->Binding<Date>{
 Binding(get:{Calendar.current.date(bySettingHour:minute/60,minute:minute%60,second:0,of:Date()) ?? Date()},set:{let c=Calendar.current.dateComponents([.hour,.minute],from:$0);set((c.hour ?? 0)*60+(c.minute ?? 0))})
}
