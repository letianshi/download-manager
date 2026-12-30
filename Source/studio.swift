// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit
import AVKit

// 字幕工具⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠、剪辑和搜索字幕的界面
final class Studio:ObservableObject{
 static let shared=Studio()
 var item:Item?
 @Published var name=""
 @Published var files=[URL]()
 @Published var file:URL?
 @Published var kind="srt"
 @Published var shift="0"
 @Published var edit=Edit()
 var seconds:Double?{Double(shift.trimmingCharacters(in:.whitespaces).replacingOccurrences(of:",",with:".").replacingOccurrences(of:"−",with:"-")).flatMap{abs($0)<36000 ? $0:nil}}
 static func beside(_ f:URL)->[URL]{let n=f.deletingPathExtension().lastPathComponent+".";return ((try? fm.contentsOfDirectory(at:f.deletingLastPathComponent(),includingPropertiesForKeys:nil)) ?? []).filter{$0.lastPathComponent.hasPrefix(n) && ["srt","vtt","ass","ssa"].contains($0.pathExtension.lowercased())}.sorted{$0.lastPathComponent<$1.lastPathComponent}}
 func open(_ x:Item,_ page:String){
  guard let f=x.file else{return};item=x;name=f.lastPathComponent;files=Self.beside(f);file=files.first;shift="0";kind=file.map{Cue.kinds.contains($0.pathExtension.lowercased()) ? $0.pathExtension.lowercased():"srt"} ?? "srt";edit=Edit();model.page=page
 }
 func choose(){let p=NSOpenPanel();p.allowedContentTypes=["srt","vtt","ass","ssa"].compactMap{.init(filenameExtension:$0)};if p.runModal() == .OK,let u=p.url{if !files.contains(u){files.append(u)};file=u}}
 func save(){
  guard let f=file,let by=seconds else{return};let k=kind;guard let s=Cue.convert(f,k,by) else{model.tell("无法读取这个文件");return}
  let to=FileTools.free(f.deletingPathExtension().appendingPathExtension(k));do{try s.write(to:to,atomically:true,encoding:.utf8)}catch{model.tell("无法写入，请检查文件夹权限");return}
  model.page="";NSWorkspace.shared.activateFileViewerSelecting([to])
 }
 func burn(){
  guard let f=file,let by=seconds,let x=item else{return};let l=Cue.load(f).compactMap{c in c.to+by>0 ? Cue(from:max(0,c.from+by),to:c.to+by,text:c.text):nil};guard !l.isEmpty else{model.tell("无法读取这个文件");return}
  model.page="";model.process(x){[try FileTools.burn($0,l,ffmpegTool)]}
 }
 func cut(){guard let x=item,!edit.empty else{return};let e=edit;model.page="";model.process(x){[try FileTools.edit($0,e,ffmpegTool)]}}
}
struct SubtitlePage:View{
 @ObservedObject var m:Model
 @ObservedObject var s=Studio.shared
 var body:some View{
  VStack(alignment:.leading,spacing:12){
   Text(verbatim:s.name).lineLimit(1).truncationMode(.middle).foregroundStyle(.secondary)
   HStack{Picker("字幕",selection:$s.file){if s.files.isEmpty{Text("没有找到字幕").tag(URL?.none)};ForEach(s.files,id:\.self){Text(verbatim:$0.lastPathComponent).tag(URL?.some($0))}};Button("浏览…"){s.choose()}}
   HStack{Text("推后几秒");TextField("0",text:$s.shift).frame(width:80).accessibilityLabel(tr("推后几秒"));Text("负数表示提前，例如 -1.5").font(.caption).foregroundStyle(.secondary)}
   Picker("格式",selection:$s.kind){ForEach(Cue.kinds,id:\.self){Text(verbatim:$0.uppercased()).tag($0)}}.pickerStyle(.segmented).fixedSize()
   Text("印进画面后不能关掉，任何播放器都能看到。要重新编码视频，时间较长。原文件都会保留。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   HStack{Button("印进画面"){s.burn()}.disabled(s.file==nil || s.seconds==nil || classify(s.name) != "视频");Spacer();Button("取消"){m.page=""}.keyboardShortcut(.cancelAction);Button("保存字幕"){s.save()}.keyboardShortcut(.defaultAction).disabled(s.file==nil || s.seconds==nil)}
  }
 }
}
struct EditPage:View{
 @ObservedObject var m:Model
 @ObservedObject var s=Studio.shared
 var body:some View{
  let film=classify(s.name)=="视频"
  VStack(alignment:.leading,spacing:12){
   Text(verbatim:s.name).lineLimit(1).truncationMode(.middle).foregroundStyle(.secondary)
   if film{
    Picker("旋转",selection:$s.edit.turn){Text("不改动").tag(0);Text(verbatim:"90° ↻").tag(90);Text(verbatim:"180°").tag(180);Text(verbatim:"90° ↺").tag(270)}.fixedSize()
    Picker("裁剪画面",selection:$s.edit.shape){Text("不改动").tag("");ForEach(["16:9","9:16","1:1","4:3","4:5","21:9"],id:\.self){Text(verbatim:$0).tag($0)}}.fixedSize()
    Toggle("左右翻转",isOn:$s.edit.flip)
   }
   Toggle("去掉没人说话的停顿",isOn:$s.edit.quiet)
   Toggle("减少背景噪音",isOn:$s.edit.clean)
   Text("裁剪时保留画面中间。另存为新文件，原文件会保留。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   HStack{Spacer();Button("取消"){m.page=""}.keyboardShortcut(.cancelAction);Button("开始"){s.cut()}.keyboardShortcut(.defaultAction).disabled(s.edit.empty)}
  }
 }
}
// 在字幕里⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠搜索，点一下从那句开始播放
final class Talk:ObservableObject{
 static let shared=Talk()
 struct Hit:Identifiable{var id:String,file:URL,cue:Cue}
 @Published var text=""
 @Published var hits=[Hit]()
 @Published var busy=false
 @Published var count=0
 @Published var player:AVPlayer?
 @Published var note=""
 private var all=[(URL,[Cue])](),turn=0,playing:URL?
 var only:Item?
 func open(_ x:Item?){only=x;model.page="搜索字幕"}
 @discardableResult func load()->Int{
  turn+=1;let mine=turn;text="";hits=[];note="";player=nil;playing=nil;busy=true;all=[]
  let files=(only.map{[$0]} ?? model.items).compactMap(\.file).filter{["视频","音乐"].contains(classify($0.lastPathComponent))}.prefix(2000)
  DispatchQueue.global(qos:.userInitiated).async{
   // 同一个视⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠频有几种语言时都搜
   let l=files.map{f in (f,Studio.beside(f).filter{!$0.lastPathComponent.contains(".danmaku.") && !$0.lastPathComponent.contains(".chat.")}.prefix(6).flatMap(Cue.load))}.filter{!$0.1.isEmpty}
   DispatchQueue.main.async{guard mine==self.turn else{return};self.all=l;self.count=l.count;self.busy=false;self.search()}
  }
  return mine
 }
 func search(){
  let q=text.trimmingCharacters(in:.whitespaces);guard !q.isEmpty || only != nil else{hits=[];return};var out=[Hit]()
  for (f,l) in all{for (i,c) in l.enumerated() where q.isEmpty || c.text.range(of:q,options:[.caseInsensitive,.diacriticInsensitive,.widthInsensitive]) != nil{out.append(Hit(id:f.path+"\(i)",file:f,cue:c));if out.count>=500{break}};if out.count>=500{break}}
  hits=out
 }
 func play(_ h:Hit){
  let at=CMTime(seconds:max(0,h.cue.from-0.2),preferredTimescale:600);note=""
  if playing==h.file,let p=player{p.seek(to:at,toleranceBefore:.zero,toleranceAfter:.zero);p.play();return}
  let a=AVURLAsset(url:h.file)
  Task{@MainActor in
   guard (try? await a.load(.isPlayable))==true else{self.player=nil;self.playing=nil;self.note="这种格式不能在这里播放，已用别的应用打开";NSWorkspace.shared.open(h.file);return}
   let p=AVPlayer(playerItem:AVPlayerItem(asset:a));self.player=p;self.playing=h.file;await p.seek(to:at,toleranceBefore:.zero,toleranceAfter:.zero);p.play()
  }
 }
 // 很快重开⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠同一页时，旧页面的消失事件可能晚到，不能清掉新页面的内容
 func close(_ mine:Int){guard mine==turn else{return};turn+=1;player?.pause();player=nil;all=[];hits=[]}
}
private struct Screen:NSViewRepresentable{
 let player:AVPlayer
 func makeNSView(context:Context)->AVPlayerView{let v=AVPlayerView();v.controlsStyle = .inline;v.player=player;return v}
 func updateNSView(_ v:AVPlayerView,context:Context){if v.player !== player{v.player=player}}
}
private final class Visit:ObservableObject{var turn=0}
struct TalkPage:View{
 @ObservedObject var m:Model
 @ObservedObject var t=Talk.shared
 @StateObject private var visit=Visit()
 var body:some View{
  VStack(alignment:.leading,spacing:10){
   TextField("输入视频里说过的话",text:$t.text).textFieldStyle(.roundedBorder).onChange(of:t.text){_,_ in t.search()}
   if let p=t.player{Screen(player:p).frame(height:260)}
   ScrollView{LazyVStack(alignment:.leading,spacing:0){ForEach(t.hits){h in
    Button{t.play(h)}label:{HStack(alignment:.top,spacing:8){
     Text(verbatim:VideoTime.text(h.cue.from)).font(.system(size:11*zoom,design:.monospaced)).foregroundStyle(.secondary).frame(width:62*zoom,alignment:.trailing)
     VStack(alignment:.leading,spacing:1){Text(verbatim:h.cue.text.replacingOccurrences(of:"\n",with:" ")).lineLimit(2);if t.only==nil{Text(verbatim:h.file.lastPathComponent).font(.caption).foregroundStyle(.secondary).lineLimit(1)}};Spacer(minLength:0)
    }.padding(.vertical,4).padding(.horizontal,6).contentShape(Rectangle())}.buttonStyle(.plain)
   }}}.frame(height:t.player==nil ? 300:170).background(Color.paper).border(Color.track)
   if t.busy{ProgressView().controlSize(.small)}else if t.count==0{Text("还没有带字幕的视频。请先下载或自动生成字幕。").foregroundStyle(.secondary)}else if !t.note.isEmpty{Text(tr(t.note))}
   HStack{Text("点一句，从那里开始播放").font(.caption).foregroundStyle(.secondary);Spacer();Button("关闭"){t.close(visit.turn);m.page=""}.keyboardShortcut(.cancelAction)}
  }.onAppear{visit.turn=t.load()}.onDisappear{t.close(visit.turn)}
 }
}
enum VideoTime{static func text(_ t:Double)->String{let s=Int(t);return s>=3600 ? String(format:"%d:%02d:%02d",s/3600,s/60%60,s%60):String(format:"%d:%02d",s/60,s%60)}}
extension Model{
 @ViewBuilder func studioMenu(_ x:Item)->some View{
  Button("字幕工具…"){Studio.shared.open(x,"字幕工具")}
  Button("剪辑…"){Studio.shared.open(x,"剪辑")}
  Button("搜索字幕…"){Talk.shared.open(x)}
 }
}
