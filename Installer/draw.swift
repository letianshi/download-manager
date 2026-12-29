// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import AppKit
// 画安装窗⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠口的背景：上面是从 Mac Download Manager 指向“应用程序”的箭头，下面用各种语言写同一句话。用法：draw text.json 输出目录
let W=720.0,H=660.0,out=URL(fileURLWithPath:CommandLine.arguments[2])
let all=try! JSONSerialization.jsonObject(with:Data(contentsOf:URL(fileURLWithPath:CommandLine.arguments[1]))) as! [String:[String:Any]]
let first=["en","zh-Hans","zh-Hant","ja","ko","es","fr","de","it","pt","nl","sv","pl","cs","hu","ro","el","ru","uk","tr","ar","fa","he","ur","hi","bn","ta","th","vi","id","ms","fil"]
precondition(Set(first)==Set(all.keys),"语言列表与 text.json 不一致")
func text(_ s:String,_ size:Double,_ color:NSColor,_ bold:Bool=false,_ align:NSTextAlignment = .center,rtl:Bool=false,_ lang:String="en")->NSAttributedString{
 let p=NSMutableParagraphStyle();p.alignment=align;p.lineBreakMode = .byClipping;p.baseWritingDirection=rtl ? .rightToLeft:.leftToRight
 return NSAttributedString(string:s,attributes:[.font:bold ? NSFont.boldSystemFont(ofSize:size):NSFont.systemFont(ofSize:size),.foregroundColor:color,.paragraphStyle:p,NSAttributedString.Key(kCTLanguageAttributeName as String):lang])
}
for scale in [1.0,2.0]{
 let r=NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:Int(W*scale),pixelsHigh:Int(H*scale),bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
 r.size=NSSize(width:W,height:H)
 let g=NSGraphicsContext(bitmapImageRep:r)!;NSGraphicsContext.current=g
 // 坐标从左⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠上角算起，与访达的图标位置一致
 g.cgContext.translateBy(x:0,y:H);g.cgContext.scaleBy(x:1,y:-1);NSGraphicsContext.current=NSGraphicsContext(cgContext:g.cgContext,flipped:true)
 NSColor(white:0.97,alpha:1).setFill();NSRect(x:0,y:0,width:W,height:H).fill()
 let blue=NSColor(red:0.10,green:0.42,blue:0.86,alpha:1)
 func badge(_ n:String,_ x:Double,_ y:Double){blue.setFill();NSBezierPath(ovalIn:NSRect(x:x-12,y:y-12,width:24,height:24)).fill();text(n,14,.white,true).draw(in:NSRect(x:x-12,y:y-9,width:24,height:20))}
 let a=NSBezierPath();a.lineWidth=6;a.lineCapStyle = .round;a.lineJoinStyle = .round;a.move(to:NSPoint(x:295,y:130));a.line(to:NSPoint(x:425,y:130));a.move(to:NSPoint(x:403,y:108));a.line(to:NSPoint(x:425,y:130));a.line(to:NSPoint(x:403,y:152));blue.setStroke();a.stroke()
 badge("1",360,96);badge("2",275,282)
 NSColor(white:0.86,alpha:1).setFill();NSRect(x:30,y:372,width:W-60,height:1).fill()
 for (i,c) in first.enumerated(){
  let t=all[c]!,rtl=NSLocale.characterDirection(forLanguage:c) == .rightToLeft
  let s=(t["drag"] as! String).replacingOccurrences(of:"{a}",with:(t["names"] as! [String:String])["a"]!)
  let box=NSRect(x:i%2==0 ? 18:366,y:383+Double(i/2)*15.8,width:336,height:16);var size=11.0
  while text(s,size,.black).size().width>box.width{size-=0.25}
  if size<9.5{fatalError("\(c) 太长：\(s)")}
  text(s,size,NSColor(white:0.25,alpha:1),false,.center,rtl:rtl,c).draw(in:box)
 }
 NSGraphicsContext.current=nil
 try! r.representation(using:.png,properties:[:])!.write(to:out.appendingPathComponent(scale==1 ? "bg.png":"bg@2x.png"))
}
