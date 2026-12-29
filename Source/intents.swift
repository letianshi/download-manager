// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import AppIntents
import AppKit

// 快捷指令⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠里的操作。名称和参数的译文与界面共用一份
// 改动这里⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠以后要用 Xcode 的 appintentsmetadataprocessor 重新生成 Remote/Metadata.appintents
struct AddDownload:AppIntent{
 static var title:LocalizedStringResource{"添加 URL"}
 static var openAppWhenRun:Bool{true}
 @Parameter(title:"地址") var urls:[URL]
 @Parameter(title:"视频",default:false) var video:Bool
 @MainActor func perform() async throws->some IntentResult & ReturnsValue<Int>{
  guard agreed else{return .result(value:0)}
  return .result(value:urls.prefix(100).compactMap{model.addRemote($0.absoluteString,video)}.count)
 }
}
struct PauseDownloads:AppIntent{
 static var title:LocalizedStringResource{"全部停止"}
 static var openAppWhenRun:Bool{true}
 @MainActor func perform() async throws->some IntentResult{model.pauseAll();return .result()}
}
struct ResumeDownloads:AppIntent{
 static var title:LocalizedStringResource{"开始队列"}
 static var openAppWhenRun:Bool{true}
 @MainActor func perform() async throws->some IntentResult{if agreed{model.resumeAll()};return .result()}
}
