// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit

// 和附近的⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠手机、电脑互传文件。对方装 LocalSend 就能收发；没装的可以扫码用浏览器。
// 网络部分⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠在 nearby.py，只在打开窗口时运行，除非用户选择一直接收
final class Nearby:ObservableObject{
 static let shared=Nearby()
 struct Device:Identifiable,Equatable{var id:String,name:String,kind:String,host:String,port:Int,proto:String;var seen=Date()}
 struct Picked{var url:URL,name:String}
 @Published var devices=[Device]()
 @Published var files=[URL]()
 @Published var note=""
 @Published var part:Double?
 @Published var web=""
 @Published var running=false
 private var process:Process?,input:Pipe?,rest=Data(),target:Device?,pin:String?,asking=false
 static let home=root.appendingPathComponent("Nearby"),box=root.appendingPathComponent("Nearby/in")
 var visible:Bool{model.page=="附近的设备"}
 func open(_ list:[URL]=[]){if !list.isEmpty{files=list};note="";part=nil;model.page="附近的设备";start()}
 func close(){if model.prefs.nearby != true{stop()}else if !web.isEmpty{share(false)}}
 func apply(){if model.prefs.nearby==true{start()}else if !visible{stop()}}
 func start(){
  guard process==nil else{return}
  try? fm.removeItem(at:Self.box);try? fm.createDirectory(at:Self.home,withIntermediateDirectories:true)
  let p=Process(),i=Pipe(),o=Pipe();p.executableURL=python;p.arguments=["-I","-B",helper("nearby")];p.standardInput=i;p.standardOutput=o;p.standardError=FileHandle.nullDevice;p.currentDirectoryURL=Self.home
  o.fileHandleForReading.readabilityHandler={h in let b=h.availableData;if b.isEmpty{h.readabilityHandler=nil}else{DispatchQueue.main.async{if self.process===p{self.feed(b)}}}}
  p.terminationHandler={_ in DispatchQueue.main.async{if self.process===p{self.process=nil;self.running=false;self.devices=[];self.web="";self.part=nil}}}
  guard (try? p.run()) != nil else{note="连接失败，请稍后再试";return}
  process=p;input=i;rest=Data();running=true
  var cfg:[String:Any]=["alias":Self.name,"home":Self.home.path,"dir":Self.box.path]
  if isolated,let n=ProcessInfo.processInfo.environment["FLUX_TEST_NEARBY"].flatMap({Int($0)}){cfg["port"]=n}
  say(cfg)
 }
 static var name:String{Host.current().localizedName ?? "Mac"}
 func stop(){let p=process;process=nil;running=false;devices=[];web="";part=nil;try? input?.fileHandleForWriting.close();input=nil;p?.terminate()}
 private func say(_ o:[String:Any]){if let d=try? JSONSerialization.data(withJSONObject:o){try? input?.fileHandleForWriting.write(contentsOf:d+Data("\n".utf8))}}
 private func feed(_ d:Data){
  rest.append(d)
  while let i=rest.firstIndex(of:10){
   let l=Data(rest[rest.startIndex..<i]);rest=Data(rest[rest.index(after:i)...])
   if let o=(try? JSONSerialization.jsonObject(with:l)) as? [String:Any]{handle(o)}
  }
 }
 private func handle(_ o:[String:Any]){
  if let d=o["device"] as? [String:Any],let id=d["id"] as? String,let n=d["name"] as? String,let h=d["host"] as? String,let p=d["port"] as? Int,let k=d["proto"] as? String{
   let x=Device(id:id,name:Torrent.clean(n),kind:d["kind"] as? String ?? "",host:h,port:p,proto:k)
   if let i=devices.firstIndex(where:{$0.id==id}){devices[i]=x}else{devices.append(x);devices.sort{$0.name.localizedCompare($1.name) == .orderedAscending}}
  }else if let a=o["ask"] as? [String:Any]{ask(a)
  }else if let g=(o["got"] ?? o["sending"]) as? [String:Any],let n=g["bytes"] as? NSNumber,let t=g["total"] as? NSNumber{part=t.doubleValue>0 ? min(1,n.doubleValue/t.doubleValue):0;note=o["got"] != nil ? "正在接收…":"正在发送…"
  }else if let r=o["received"] as? [String:Any],let p=r["path"] as? String{keep(URL(fileURLWithPath:p),r["all"] as? Bool==true)
  }else if o["closed"] != nil{part=nil;note="传输已取消"
  }else if let s=o["sent"] as? [String:Any]{sent(s["how"] as? String ?? "")
  }else if let w=o["web"] as? String{web=w.isEmpty ? "":"http://"+(Control.address ?? "127.0.0.1")+":"+w
  }else if let n=o["note"] as? String{note=n=="full" ? "无法写入文件，请检查磁盘空间":"找不到附近的设备，可以改用浏览器收发"}
 }
 private func ask(_ a:[String:Any]){
  guard let id=a["id"] as? String else{return}
  asking=true;NSApp.requestUserAttention(.criticalRequest)
  present{[self] in
   let n=NSAlert(),names=(a["files"] as? [String] ?? []).map(Torrent.clean),count=a["count"] as? Int ?? names.count
   n.messageText=tr("“\(Torrent.clean(a["name"] as? String ?? ""))”想给你发送文件");n.informativeText=names.joined(separator:"\n")+(count>names.count ? "\n… \(count)":"")+"\n"+bytes((a["bytes"] as? NSNumber)?.int64Value ?? 0)+"\n\n"+tr("只接收你认识的人发来的文件。")
   n.addButton(withTitle:tr("接收"));n.addButton(withTitle:tr("拒绝"));NSApp.activate(ignoringOtherApps:true)
   say(["cmd":"answer","id":id,"yes":n.runModal() == .alertFirstButtonReturn]);asking=false
  }
 }
 // 收到的文⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠件加上“来自网上”的标记，再放进下载文件夹
 private func keep(_ d:URL,_ all:Bool){
  part=nil;let to=URL(fileURLWithPath:model.prefs.directory)
  DispatchQueue.global().async{
   defer{try? fm.removeItem(at:d)}
   FileTools.mark(d,Array(("0083;"+String(Int(Date().timeIntervalSince1970),radix:16)+";Download Manager;").utf8));try? fm.createDirectory(at:to,withIntermediateDirectories:true)
   var made=[URL]()
   for f in (try? fm.contentsOfDirectory(at:d,includingPropertiesForKeys:nil)) ?? []{let t=FileTools.free(to.appendingPathComponent(f.lastPathComponent));if (try? fm.moveItem(at:f,to:t)) != nil{made.append(t)}}
   DispatchQueue.main.async{self.note=made.isEmpty ? "连接失败，请稍后再试":all ? "已接收，放在下载文件夹":"只收到一部分文件";if !made.isEmpty{NSWorkspace.shared.activateFileViewerSelecting(made)}}
  }
 }
 private func sent(_ how:String){
  part=nil
  if how=="pin",let t=target{
   present{[self] in if let s=model.ask("对方设置了 PIN","请输入对方屏幕上的 PIN"),!s.isEmpty{send(t,s)}else{note="传输已取消"}};return
  }
  note=["done":"已发送","refused":"对方没有接收","busy":"对方正忙，请稍后再试","cancelled":"传输已取消"][how] ?? "连接失败，请稍后再试"
 }
 func send(_ d:Device,_ pin:String?=nil){
  let l=expand();guard !l.isEmpty else{return}
  target=d;part=0;note="等待对方确认…"
  var o:[String:Any]=["cmd":"send","id":d.id,"host":d.host,"port":d.port,"proto":d.proto,"files":l];o["pin"]=pin;say(o)
 }
 func cancel(){say(["cmd":"stop"])}
 func share(_ on:Bool){
  guard on else{say(["cmd":"web","on":false]);web="";return}
  say(["cmd":"web","on":true,"files":expand(),"rtl":rightToLeft,"words":["Download Manager",tr("可以下载的文件"),tr("发送到这台 Mac"),tr("选择文件…")]])
 }
 // 文件夹展⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠开成里面的文件，保留相对位置
 private func expand()->[[String:String]]{
  var out=[[String:String]]()
  for f in files{
   var dir:ObjCBool=false;guard fm.fileExists(atPath:f.path,isDirectory:&dir) else{continue}
   guard dir.boolValue else{out.append(["path":f.path,"name":f.lastPathComponent]);continue}
   let base=f.standardizedFileURL.pathComponents.count-1
   for case let u as URL in fm.enumerator(at:f.standardizedFileURL,includingPropertiesForKeys:[.isRegularFileKey],options:[.skipsHiddenFiles]) ?? .init(){
    if (try? u.resourceValues(forKeys:[.isRegularFileKey]).isRegularFile)==true{out.append(["path":u.path,"name":u.standardizedFileURL.pathComponents.dropFirst(base).joined(separator:"/")])};if out.count>=20000{break}
   }
  }
  return out
 }
 func choose(){let p=NSOpenPanel();p.allowsMultipleSelection=true;p.canChooseDirectories=true;if p.runModal() == .OK{files=p.urls;note="";if !web.isEmpty{share(true)}}}
}
struct NearbyPage:View{
 @ObservedObject var m:Model
 @ObservedObject var n=Nearby.shared
 private func icon(_ k:String)->String{["mobile":"iphone","desktop":"desktopcomputer","web":"globe"][k] ?? "laptopcomputer"}
 var body:some View{
  VStack(alignment:.leading,spacing:12){
   HStack{Button("选择文件…"){n.choose()};Text(verbatim:n.files.prefix(3).map(\.lastPathComponent).joined(separator:", ")+(n.files.count>3 ? " … \(n.files.count)":"")).lineLimit(1).truncationMode(.middle).foregroundStyle(.secondary)}
   if n.web.isEmpty{
    ScrollView{VStack(alignment:.leading,spacing:8){
     ForEach(n.devices){d in HStack{Image(systemName:icon(d.kind)).frame(width:22).accessibilityHidden(true);Text(verbatim:d.name).lineLimit(1);Text(verbatim:d.host).font(.caption).foregroundStyle(.secondary);Spacer();Button("发送"){n.send(d)}.disabled(n.files.isEmpty || n.part != nil).accessibilityLabel(tr("发送")+" "+d.name)}}
     if n.devices.isEmpty{HStack{ProgressView().controlSize(.small);Text("正在寻找附近的设备…").foregroundStyle(.secondary)}}
    }.padding(10).frame(maxWidth:.infinity,alignment:.leading)}.frame(height:150).background(Color.paper).border(Color.track)
    Text("对方需要在同一个网络，并打开 LocalSend 或 Download Manager 的这个窗口。LocalSend 免费，手机和电脑都有。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   }else{
    HStack(spacing:16){if let i=Control.code(n.web){Image(nsImage:i).interpolation(.none).resizable().frame(width:150,height:150).accessibilityLabel(tr("二维码"))};VStack(alignment:.leading,spacing:8){Text("用手机相机扫码，在浏览器里收发文件。").fixedSize(horizontal:false,vertical:true);Text(verbatim:n.web).font(.caption).textSelection(.enabled).lineLimit(2);Text("内容不加密，请只在信任的网络里使用。关掉窗口后网址失效。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)}}.frame(height:150)
   }
   Toggle("对方没有安装应用，用浏览器收发",isOn:Binding(get:{!n.web.isEmpty},set:{n.share($0)})).disabled(!n.running)
   Toggle("关掉窗口后也能接收",isOn:Binding(get:{m.prefs.nearby==true},set:{m.prefs.nearby=$0;m.storePrefs()}))
   if let p=n.part{HStack{ProgressView(value:p);Button("取消"){n.cancel()}}}
   if !n.note.isEmpty{Text(tr(n.note)).fixedSize(horizontal:false,vertical:true)}
   HStack{Spacer();Button("关闭"){m.dismiss()}.keyboardShortcut(.cancelAction)}
  }.onDisappear{n.close()}
 }
}
