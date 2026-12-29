// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import AppKit
import UniformTypeIdentifiers

// 共享菜单⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠里的“Mac Download Manager”：把网址交给 Mac Download Manager，不读取网页内容
@objc(ShareLink) final class ShareLink:NSViewController{
 override func loadView(){view=NSView(frame:NSRect(x:0,y:0,width:1,height:1))}
 override func viewDidAppear(){
  super.viewDidAppear()
  let all=(extensionContext?.inputItems as? [NSExtensionItem] ?? []).flatMap{$0.attachments ?? []},group=DispatchGroup(),lock=NSLock();var urls=[String]()
  for p in all.prefix(50){
   let kind=[UTType.url,.plainText].first{p.hasItemConformingToTypeIdentifier($0.identifier)};guard let kind else{continue}
   group.enter()
   p.loadItem(forTypeIdentifier:kind.identifier){v,_ in
    let s=(v as? URL)?.absoluteString ?? (v as? Data).flatMap{String(data:$0,encoding:.utf8)} ?? v as? String ?? ""
    let found=(try? NSDataDetector(types:NSTextCheckingResult.CheckingType.link.rawValue))?.matches(in:s,range:NSRange(s.startIndex...,in:s)).compactMap{$0.url?.absoluteString}.filter{$0.hasPrefix("http://") || $0.hasPrefix("https://")} ?? []
    lock.lock();urls+=found;lock.unlock();group.leave()
   }
  }
  group.notify(queue:.main){
   var seen=Set<String>();let l=urls.filter{seen.insert($0).inserted}
   var c=URLComponents();c.scheme="fluxlocal";c.host=l.count==1 ? "add":"batch";c.queryItems=[URLQueryItem(name:l.count==1 ? "url":"urls",value:l.joined(separator:"\n"))]
   // 网址里的⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ + 不能被当成空格
   c.percentEncodedQuery=c.percentEncodedQuery?.replacingOccurrences(of:"+",with:"%2B")
   if !l.isEmpty,let u=c.url{NSWorkspace.shared.open(u)}
   self.extensionContext?.completeRequest(returningItems:nil)
  }
 }
}
