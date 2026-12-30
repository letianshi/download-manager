// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit
import NaturalLanguage
import Translation

extension Cue{
 static func beside(_ f:URL)->[URL]{
  let base=f.deletingPathExtension().lastPathComponent+"."
  return ((try? fm.contentsOfDirectory(at:f.deletingLastPathComponent(),includingPropertiesForKeys:nil)) ?? []).filter{$0.lastPathComponent.hasPrefix(base) && ["srt","vtt"].contains($0.pathExtension.lowercased())}.sorted{$0.lastPathComponent<$1.lastPathComponent}
 }
 static func language(_ l:[Cue])->String?{let r=NLLanguageRecognizer();r.processString(l.prefix(200).map(\.text).joined(separator:"\n"));return r.dominantLanguage?.rawValue}
}
// 章节、声⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠音和字幕的处理在 clips.swift 和 rules.swift
extension Model{
 func chapters(_ x:Item){
  process(x){f in
   var l=FileTools.chapters(f,ffmpegTool)
   if l.count<2,x.stream==true,!Gate.shared.shut{l=FileTools.chapters(x.url,engineTools)}
   return[try FileTools.split(f,l,ffmpegTool)]
  }
 }
 func translate(_ x:Item){
  guard let f=x.file else{return}
  guard #available(macOS 15,*) else{tell("翻译字幕需要 macOS 15 或更高版本");return}
  Subtitles.video=f;guard !Cue.beside(f).isEmpty else{tell("视频旁边没有字幕。请先下载或自动生成字幕。");return}
  page="翻译字幕"
 }
 @ViewBuilder func soundMenu(_ x:Item)->some View{
  Menu("另存为音频"){ForEach([("m4a","M4A"),("mp3","MP3"),("flac","FLAC"),("opus","Opus")],id:\.0){k in Button{self.process(x){[try FileTools.sound(k.0,$0,ffmpegTool)]}}label:{Text(verbatim:k.1)}}}
 }
}
enum Subtitles{static var video:URL?}
struct TranslatePage:View{
 @ObservedObject var m:Model
 var body:some View{if #available(macOS 15,*){Translating(m:m)}}
}
// 翻译用 ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠macOS 自带的功能，在这台 Mac 上进行；缺少语言时由系统询问并从 Apple 下载
@available(macOS 15,*) private final class Translator:ObservableObject{
 static let shared=Translator()
 @Published var files=[URL]()
 @Published var file:URL?
 @Published var all=[String]()
 @Published var target=""
 @Published var both=true
 @Published var config:TranslationSession.Configuration?
 @Published var part:Double?
 @Published var note=""
 func title(_ c:String)->String{Locale(identifier:language).localizedString(forIdentifier:c) ?? c}
 @MainActor func open() async{
  files=Subtitles.video.map(Cue.beside) ?? [];file=files.first;note="";part=nil;config=nil
  let l=await LanguageAvailability().supportedLanguages.map(\.minimalIdentifier);all=Array(Set(l)).sorted{title($0).localizedCompare(title($1)) == .orderedAscending}
  let want=store.string(forKey:"subtitleLanguage") ?? language
  target=all.first{$0==want} ?? all.first{$0.prefix(2)==want.prefix(2)} ?? all.first{$0=="en"} ?? all.first ?? ""
 }
 func begin(){
  guard let file,let s=try? String(contentsOf:file,encoding:.utf8),let from=Cue.language(Cue.read(s)) else{note="无法读取这个文件";return}
  guard from.prefix(2) != target.prefix(2) || from.hasPrefix("zh") && target.contains("Hant") != from.contains("Hant") else{note="字幕已经是这种语言";return}
  note="";part=0;store.set(target,forKey:"subtitleLanguage")
  let next=TranslationSession.Configuration(source:.init(identifier:from),target:.init(identifier:target))
  if config==next{config?.invalidate()}else{config=next}
 }
 @MainActor func work(_ s:TranslationSession) async{
  guard let file,let video=Subtitles.video,let text=try? String(contentsOf:file,encoding:.utf8) else{part=nil;return}
  var cues=Cue.read(text)
  do{
   try await s.prepareTranslation()
   for at in stride(from:0,to:cues.count,by:50){
    let end=min(cues.count,at+50)
    let r=try await s.translations(from:(at..<end).map{.init(sourceText:cues[$0].text.replacingOccurrences(of:"\n",with:" "),clientIdentifier:String($0))})
    for x in r{if let i=x.clientIdentifier.flatMap({Int($0)}),cues.indices.contains(i){cues[i].text=x.targetText+(both ? "\n"+cues[i].text.replacingOccurrences(of:"\n",with:" "):"")}}
    part=Double(end)/Double(cues.count)
   }
   let to=FileTools.free(video.deletingPathExtension().appendingPathExtension(target+(both ? ".bilingual":"")+".srt"))
   try Cue.srt(cues).write(to:to,atomically:true,encoding:.utf8);note="字幕已保存到视频旁边";NSWorkspace.shared.activateFileViewerSelecting([to])
  }catch{note="没有翻译。这种语言可能还没有下载，或者不支持。"}
  part=nil
 }
}
@available(macOS 15,*) private struct Translating:View{
 @ObservedObject var m:Model
 @ObservedObject var t=Translator.shared
 var body:some View{
  VStack(alignment:.leading,spacing:12){
   Picker("字幕",selection:$t.file){ForEach(t.files,id:\.self){Text(verbatim:$0.lastPathComponent).tag(URL?.some($0))}}
   Picker("翻译成",selection:$t.target){ForEach(t.all,id:\.self){Text(verbatim:t.title($0)).tag($0)}}
   Toggle("保留原文，做成双语字幕",isOn:$t.both)
   Text("在这台 Mac 上翻译，字幕不会上传。第一次使用一种语言时，macOS 会询问是否从 Apple 下载。").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
   if let p=t.part{ProgressView(value:p)}
   if !t.note.isEmpty{Text(tr(t.note)).fixedSize(horizontal:false,vertical:true)}
   HStack{Spacer();Button("翻译"){t.begin()}.disabled(t.file==nil || t.target.isEmpty || t.part != nil).keyboardShortcut(.defaultAction);Button("关闭"){m.page=""}.keyboardShortcut(.cancelAction)}
  }.task{await t.open()}.translationTask(t.config){s in await t.work(s)}
 }
}
