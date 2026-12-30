// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit
import CryptoKit

// 控制装在⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ NAS 或其他电脑上的 Download Manager 服务端（Server/server.py）。每个请求都用密钥签名，密钥只存在这台 Mac 上仅本人可读的文件里
struct NasTask:Decodable,Identifiable,Equatable{var id:String,name:String,state:String,done:Int64,total:Int64,speed:Int64,active:Bool,waiting:Bool,finished:Bool}
final class Nas:ObservableObject{
 static let shared=Nas()
 struct Place:Codable,Equatable{
  var base:URL,key:String
  // 粘贴服务⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠端显示的完整网址：http://地址:47822/#密钥
  init?(_ s:String){
   let t=s.trimmingCharacters(in:.whitespacesAndNewlines)
   guard let u=URL(string:t),let k=u.fragment,k.range(of:"^[A-Za-z0-9_-]{20,100}$",options:.regularExpression) != nil,var c=URLComponents(url:u,resolvingAgainstBaseURL:false) else{return nil}
   c.fragment=nil;c.query=nil;c.path="";guard let b=c.url,Hook.url(b.absoluteString) != nil else{return nil};base=b;key=k
  }
 }
 private let file=root.appendingPathComponent("nas.json")
 @Published private(set) var place:Place?
 @Published private(set) var list=[NasTask]()
 @Published private(set) var free:Int64=0
 @Published var note=""
 @Published var link=""
 @Published var urls=""
 @Published var video=false
 private var busy=false,look=Date.distantPast
 private let session:URLSession={let c=URLSessionConfiguration.ephemeral;c.timeoutIntervalForRequest=15;c.connectionProxyDictionary=[:];return URLSession(configuration:c)}()
 init(){place=(try? Data(contentsOf:file)).flatMap{try? JSONDecoder().decode(Place.self,from:$0)}}
 func pair(){
  guard let p=Place(link) else{note="网址不对，请粘贴服务端显示的完整网址";return}
  note="正在连接…"
  call("GET","/api/list",nil,p){o in guard o != nil else{return}
   self.place=p;self.link="";if let d=try? JSONEncoder().encode(p){try? fm.removeItem(at:self.file);fm.createFile(atPath:self.file.path,contents:d,attributes:[.posixPermissions:0o600])};self.take(o)}
 }
 func forget(){place=nil;list=[];note="";try? fm.removeItem(at:file)}
 private struct Reply:Decodable{var items:[NasTask]?,free:Int64?,added:[String]?,count:Int?}
 private func take(_ r:Reply?){guard let r,let l=r.items else{return};if l != list{list=l};if let f=r.free{free=f}}
 private func call(_ method:String,_ path:String,_ data:[String:Any]?,_ other:Place?=nil,_ done:@escaping(Reply?)->Void){
  guard let p=other ?? place else{return}
  let body=data.flatMap{try? JSONSerialization.data(withJSONObject:$0,options:.withoutEscapingSlashes)} ?? Data(),time=String(Int(Date().timeIntervalSince1970)),nonce=Signing.random()
  let mac=HMAC<SHA256>.authenticationCode(for:Data([method,path,time,nonce,""].joined(separator:"\n").utf8)+body,using:SymmetricKey(data:Data(p.key.utf8))).map{String(format:"%02x",$0)}.joined()
  var r=URLRequest(url:p.base.appendingPathComponent(path));r.httpMethod=method;if !body.isEmpty{r.httpBody=body};r.setValue([time,nonce,mac].joined(separator:"."),forHTTPHeaderField:"X-Flux");r.setValue("1",forHTTPHeaderField:"X-Raw")
  session.dataTask(with:r){d,a,_ in
   let code=(a as? HTTPURLResponse)?.statusCode ?? 0,o=code==200 ? d.flatMap{try? JSONDecoder().decode(Reply.self,from:$0)}:nil
   DispatchQueue.main.async{
    let why=o != nil ? "":code==401 ? "密钥不对，或两台设备的时间相差太多":"连不上 NAS，请检查网址和网络";if self.note != why{self.note=why};done(o)
   }
  }.resume()
 }
 // 页面打开⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠时每 2 秒刷新
 func tick(){
  guard model.page=="NAS",place != nil,!busy,Date().timeIntervalSince(look)>=2 else{return};busy=true;look=Date()
  call("GET","/api/list",nil){self.take($0);self.busy=false}
 }
 func act(_ what:String,_ id:String){call("POST","/api/"+what,["id":id]){_ in self.look = .distantPast}}
 func add(_ l:[String],_ video:Bool,_ done:@escaping(Bool)->Void){
  call("POST","/api/add",["urls":l,"video":video]){r in self.look = .distantPast;done(r?.added?.count==l.count)}
 }
 func send(){
  let l=Links.lines(urls).map(Links.plain).filter{URL(string:$0).map{["http","https"].contains($0.scheme?.lowercased() ?? "") && $0.host != nil}==true};guard !l.isEmpty else{note="没有找到可下载的内容";return}
  add(l,video){ok in if ok{self.urls=""}else if self.note.isEmpty{self.note="有的网址没有添加成功"}}
 }
}
extension Model{
 // 交给 N⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠AS 下载：那边收下以后，这边的任务暂停，不删除
 func toNas(_ x:Item){
  Nas.shared.add([x.url.absoluteString],x.stream==true){ok in
   guard ok else{self.tell(Nas.shared.note.isEmpty ? "有的网址没有添加成功":Nas.shared.note);return}
   self.pause([x]);if let i=self.items.firstIndex(where:{$0.id==x.id}){self.items[i].state="已暂停 · 已交给 NAS";self.save()}
  }
 }
}
struct NasPage:View{
 @ObservedObject var m:Model
 @ObservedObject var n=Nas.shared
 var body:some View{
  VStack(alignment:.leading,spacing:10){
   if n.place==nil{
    Text("让 NAS 或一直开着的电脑替你下载，Mac 关机也不影响。先在那台设备上装好服务端，再把它显示的完整网址粘贴到这里。").fixedSize(horizontal:false,vertical:true)
    TextField("http://192.168.1.10:47822/#…",text:$n.link).accessibilityLabel(tr("地址"))
    HStack{Button("怎么安装服务端…"){NSWorkspace.shared.open(URL(string:homepage.absoluteString+"/blob/main/docs/server"+(language.hasPrefix("zh-Hans") ? ".zh-CN":"")+".md")!)};Spacer();Button("确定"){n.pair()}.disabled(n.link.isEmpty).keyboardShortcut(.defaultAction)}
   }else{
    HStack{Text(verbatim:n.place?.base.host ?? "").bold();Spacer();if n.free>0{Text(verbatim:tr("可用空间")+" "+bytes(n.free)).foregroundStyle(.secondary)}}
    TextField("每行一个 HTTP、HTTPS 或 FTP 链接",text:$n.urls,axis:.vertical).lineLimit(2...4)
    HStack{Toggle("视频",isOn:$n.video);Spacer();Button("添加"){n.send()}.disabled(n.urls.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty).keyboardShortcut(.defaultAction)}
    ScrollView{LazyVStack(alignment:.leading,spacing:8){ForEach(n.list){x in
     HStack(spacing:8){
      VStack(alignment:.leading,spacing:3){
       Text(verbatim:x.name).lineLimit(1).truncationMode(.middle)
       if !x.finished{ProgressView(value:x.total>0 ? min(1,Double(x.done)/Double(x.total)):0).accessibilityLabel(x.name)}
       Text(verbatim:[tr(x.state),x.total>0 ? bytes(x.finished ? x.total:x.done)+(x.finished ? "":" / "+bytes(x.total)):"",x.speed>0 ? tr(bytes(x.speed)+"/秒"):""].filter{!$0.isEmpty}.joined(separator:" · ")).font(.caption).foregroundStyle(.secondary)
      }
      Spacer()
      if !x.finished{Button(x.active || x.waiting ? "暂停":"继续"){n.act(x.active || x.waiting ? "pause":"resume",x.id)}}
      Button{n.act("remove",x.id)}label:{Image(systemName:"xmark")}.accessibilityLabel(tr("从列表移除")+", "+x.name).help(tr("从列表移除"))
     }
    }}.padding(8)}.frame(height:240).background(Color.paper).border(Color.track)
   }
   if !n.note.isEmpty{Text(tr(n.note)).font(.caption).foregroundStyle(.red)}
   HStack{if n.place != nil{Button("断开这台 NAS"){n.forget()}};Spacer();Button("关闭"){m.page=""}.keyboardShortcut(.cancelAction)}
  }
 }
}
