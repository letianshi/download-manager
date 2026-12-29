// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import SwiftUI
import AppKit
import AVFoundation
import Speech

// 用 ma⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠cOS 自带的语音识别在本机生成字幕，声音不上传。需要 macOS 26；第一次用某种语言时，系统会从 Apple 下载语音模型
enum Captions{
 static var ready:Bool{if #available(macOS 26,*){return SpeechTranscriber.isAvailable};return false}
 static func languages() async->[Locale]{
  guard #available(macOS 26,*) else{return[]}
  return await SpeechTranscriber.supportedLocales.filter{$0.identifier(.bcp47) != "mul-IN"}
 }
 @available(macOS 26,*)
 static func hear(_ wav:URL,_ locale:Locale) async throws->[Cue]{
  let t=SpeechTranscriber(locale:locale,transcriptionOptions:[],reportingOptions:[],attributeOptions:[.audioTimeRange])
  if let r=try await AssetInventory.assetInstallationRequest(supporting:[t]){try await r.downloadAndInstall()}
  let a=SpeechAnalyzer(modules:[t]),file=try AVAudioFile(forReading:wav)
  let words=Task{()->[Cue] in
   var l=[Cue]()
   for try await r in t.results where r.isFinal{for x in r.text.runs{if let s=x.audioTimeRange{l.append(Cue(from:s.start.seconds,to:s.end.seconds,text:String(r.text[x.range].characters)))}}}
   return l
  }
  do{
   if let end=try await a.analyzeSequence(from:file){try await a.finalizeAndFinish(through:end)}else{await a.cancelAndFinishNow()}
  }catch{words.cancel();throw error}
  return try await words.value
 }
 static func make(_ f:URL,_ locale:Locale,_ ffmpeg:URL)throws->URL{
  guard #available(macOS 26,*) else{throw FileTools.Problem("自动生成字幕需要 macOS 26 或更高版本")}
  let wav=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString+".wav");defer{try? FileManager.default.removeItem(at:wav)}
  let r=FileTools.run(ffmpeg,["-nostdin","-v","error","-y","-i",f.path,"-map","0:a:0","-vn","-ac","1","-ar","16000","-c:a","pcm_s16le",wav.path])
  guard r.code==0 else{throw FileTools.Problem("没有可保存的声音")}
  var got:Result<[Cue],Error>?;let done=DispatchSemaphore(value:0)
  Task.detached{do{got = .success(try await hear(wav,locale))}catch{got = .failure(error)};done.signal()}
  done.wait()
  let cues=Cue.split(try got!.get());guard !cues.isEmpty else{throw FileTools.Problem("没有识别到说话声")}
  let to=FileTools.free(f.deletingPathExtension().appendingPathExtension(locale.identifier(.bcp47)+".srt"))
  try Cue.srt(cues).write(to:to,atomically:true,encoding:.utf8);return to
 }
}
extension Model{
 func caption(_ x:Item){
  guard Captions.ready else{tell("自动生成字幕需要 macOS 26 或更高版本");return}
  Task{@MainActor in
   let show=Locale(identifier:language),all=await Captions.languages().map{($0,show.localizedString(forIdentifier:$0.identifier) ?? $0.identifier)}.sorted{$0.1.localizedCompare($1.1) == .orderedAscending}
   present{self.pickCaption(x,all)}
  }
 }
 private func pickCaption(_ x:Item,_ all:[(Locale,String)]){
   guard !all.isEmpty else{tell("连接失败，请稍后再试");return}
   let a=NSAlert(),pop=NSPopUpButton(frame:NSRect(x:0,y:0,width:300,height:26));pop.addItems(withTitles:all.map(\.1))
   let last=store.string(forKey:"captionLanguage") ?? Locale.preferredLanguages.first ?? "en-US"
   pop.selectItem(at:all.firstIndex{$0.0.identifier(.bcp47)==last} ?? all.firstIndex{$0.0.identifier(.bcp47).prefix(2)==last.prefix(2)} ?? 0)
   a.messageText=tr("自动生成字幕…");a.informativeText=tr("选择视频里说的语言。识别在这台 Mac 上进行，声音不会上传。第一次使用一种语言时，macOS 会从 Apple 下载语音模型。")
   a.accessoryView=pop;a.addButton(withTitle:tr("确定"));a.addButton(withTitle:tr("取消"))
   guard a.runModal() == .alertFirstButtonReturn else{return}
   let l=all[pop.indexOfSelectedItem].0;store.set(l.identifier(.bcp47),forKey:"captionLanguage")
   process(x){[try Captions.make($0,l,ffmpegTool)]}
 }
}
