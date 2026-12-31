// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
// Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit

// 下载系统⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠文件：苹果公开的 macOS 安装器，以及 iPhone、iPad 的系统文件。文件都从苹果的服务器下载
final class Systems:ObservableObject{
 static let shared=Systems()
 private static let env=isolated ? ProcessInfo.processInfo.environment:[:]
 private static let catalog=env["FLUX_TEST_CATALOG"] ?? "https://swscan.apple.com/content/catalogs/others/index-26-15-14-13-12-10.16-10.15-10.14-10.13-10.12-10.11-10.10-10.9-mountainlion-lion-snowleopard-leopard.merged-1.sucatalog"
 private static let phones=env["FLUX_TEST_IPSW"] ?? "https://api.ipsw.me/v4"
 @Published var kind="macOS"
 @Published var macs=[System]()
 @Published var devices=[System.Device]()
 @Published var device=""
 @Published var firms=[System]()
 @Published var pick:String?
 @Published var busy=false
 @Published var note=""
 private var turn=0
 private static func get(_ s:String,_ p:Preferences,_ cap:Int=60_000_000)->Data?{
  guard let u=URL(string:s) else{return nil};let route=p.route(u)
  let r=FileTools.run(URL(fileURLWithPath:"/usr/bin/curl"),["-q","-fsSL","--compressed","--proto","=https,http","--connect-timeout",String(p.timeout),"-m","120","--retry","2","--max-filesize",String(cap),"-A","DownloadManager/"+version]+Gate.curl(route)+(route.isEmpty ? []:["--proxy",route])+["--",s],["PATH":"/usr/bin:/bin"],limit:200);return r.code==0 ? r.out:nil
 }
 private func run<T>(_ work:@escaping(Preferences)->T?,_ done:@escaping(T)->Void){
  turn+=1;let mine=turn,p=model.prefs;busy=true;note=""
  DispatchQueue.global(qos:.userInitiated).async{let r=work(p);DispatchQueue.main.async{guard mine==self.turn else{return};self.busy=false;if let r{done(r)}else{self.note="没有连上，请检查网络后重试"}}}
 }
 func load(){
  pick=nil;System.local=Self.env["FLUX_TEST_CATALOG"] != nil
  if kind=="macOS"{
   guard macs.isEmpty else{turn+=1;busy=false;note="";return}
   run({p in
    guard let d=Self.get(Self.catalog,p) else{return nil};let l=System.catalog(d);guard !l.isEmpty else{return nil};var out=[System?](repeating:nil,count:l.count);let lock=NSLock()
    DispatchQueue.concurrentPerform(iterations:l.count){i in let x=l[i];guard let t=Self.get(x.about.absoluteString,p,2_000_000),let a=System.about(String(decoding:t,as:UTF8.self)) else{return};let s=System(id:x.id,name:a.name,version:a.version,build:a.build,size:x.size,date:x.date,url:x.url,sum:nil,open:nil);lock.lock();out[i]=s;lock.unlock()}
    let all=out.compactMap{$0};return all.isEmpty ? nil:all.sorted(by:System.newer)
   }){self.macs=$0}
  }else if devices.isEmpty{
   run({p in Self.get(Self.phones+"/devices",p).map(System.devices).flatMap{$0.isEmpty ? nil:$0}}){self.devices=$0;self.choose()}
  }else{choose()}
 }
 var family:[System.Device]{devices.filter{$0.id.hasPrefix(kind)}.sorted{$0.id.compare($1.id,options:.numeric) == .orderedDescending}}
 func choose(_ d:String?=nil){
  pick=nil;device=d ?? family.first?.id ?? "";firms=[];let id=device;guard !id.isEmpty else{return}
  run({p in Self.get(Self.phones+"/device/\(id)?type=ipsw",p).map(System.firmware)}){self.firms=$0.sorted(by:System.newer);if self.firms.isEmpty{self.note="没有可以下载的版本"}}
 }
 var list:[System]{kind=="macOS" ? macs:firms}
 func get(){
  guard let id=pick,let s=list.first(where:{$0.id==id}) else{return}
  let name=kind=="macOS" ? Torrent.fileName("\(s.name) \(s.version) (\(s.build)).pkg"):Torrent.fileName(s.url.lastPathComponent)
  if let old=model.items.first(where:{$0.url==s.url}){model.page="";model.selected=[old.id];if old.file==nil{model.resume([old])}else{model.info(old)};return}
  var x=Item(url:s.url,name:name,count:model.conn(s.url),speedLimit:model.rate);x.sum=s.sum;x.note=s.kindText;model.arrange(&x);model.page="";model.selected=[x.id];model.enqueue(x);model.progress(x.id,auto:true)
 }
}
private extension System{var kindText:String{"\(name) \(version)"}}
struct SystemPage:View{
 @ObservedObject var m:Model
 @ObservedObject var s=Systems.shared
 var body:some View{
  VStack(alignment:.leading,spacing:10){
   Picker("",selection:$s.kind){ForEach(["macOS","iPhone","iPad"],id:\.self){Text(verbatim:$0).tag($0)}}.pickerStyle(.segmented).labelsHidden().accessibilityLabel(tr("系统")).fixedSize().onChange(of:s.kind){s.load()}
   if s.kind != "macOS",!s.family.isEmpty{Picker("机型",selection:Binding(get:{s.device},set:{s.choose($0)})){ForEach(s.family,id:\.id){Text(verbatim:$0.name).tag($0.id)}}}
   ScrollView{LazyVStack(alignment:.leading,spacing:0){
    ForEach(s.list){x in let on=s.pick==x.id
     Button{s.pick=x.id}label:{HStack(spacing:10){
      Text(verbatim:s.kind=="macOS" ? x.name+" "+x.version:x.version).fontWeight(.medium);Text(verbatim:x.build).foregroundStyle(on ? Color.white:.secondary);Spacer()
      if let o=x.open{Text(o ? "苹果还允许安装":"苹果已不允许安装").foregroundStyle(on ? Color.white:o ? .green:.secondary)}
      if let d=x.date{Text(d,format:.dateTime.year().month().day()).foregroundStyle(on ? Color.white:.secondary)}
      Text(verbatim:bytes(x.size)).frame(width:80,alignment:.trailing)
     }.padding(.vertical,6).padding(.horizontal,8).contentShape(Rectangle())}.buttonStyle(.plain).foregroundStyle(on ? Color.white:.primary).background(on ? Color.accentColor:.clear).accessibilityAddTraits(on ? .isSelected:[])
    }
   }}.frame(height:230).background(Color.paper).border(Color.track).overlay{if s.busy{ProgressView()}else if !s.note.isEmpty{VStack{Text(tr(s.note));Button("重试"){s.load()}}}}
   Text(s.kind=="macOS" ? "下载后打开，会在“应用程序”里放一个 macOS 安装器，可以用来升级、重装或做成启动 U 盘。":"用访达或“Apple 配置器”安装。型号和版本来自 ipsw.me，文件从苹果的服务器下载，下完会核对校验值。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   HStack{Spacer();Button("取消"){m.page=""}.keyboardShortcut(.cancelAction);Button("开始下载"){s.get()}.keyboardShortcut(.defaultAction).disabled(s.pick==nil)}
  }.onAppear{s.load()}
 }
}
