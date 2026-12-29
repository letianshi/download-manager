// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import AppKit
let out=URL(fileURLWithPath:CommandLine.arguments[1])
let names=["添加 URL","继续","停止","全部停止","删除","删除已完成","选项","计划任务","开始队列","停止队列","站点抓取","告诉朋友","Mac Download Manager"]
func color(_ v:Int)->NSColor{NSColor(srgbRed:CGFloat(v>>16)/255,green:CGFloat(v>>8&255)/255,blue:CGFloat(v&255)/255,alpha:1)}
func point(_ x:CGFloat,_ y:CGFloat)->NSPoint{NSPoint(x:x,y:y)}
func path(_ a:[CGFloat],_ close:Bool=true)->NSBezierPath{
 let p=NSBezierPath();p.move(to:point(a[0],a[1]))
 for i in stride(from:2,to:a.count,by:2){p.line(to:point(a[i],a[i+1]))}
 if close{p.close()};p.lineJoinStyle = .round;p.lineCapStyle = .round;return p
}
func oval(_ x:CGFloat,_ y:CGFloat,_ d:CGFloat)->NSBezierPath{NSBezierPath(ovalIn:NSRect(x:x,y:y,width:d,height:d))}
func rect(_ x:CGFloat,_ y:CGFloat,_ w:CGFloat,_ h:CGFloat,_ r:CGFloat=1)->NSBezierPath{NSBezierPath(roundedRect:NSRect(x:x,y:y,width:w,height:h),xRadius:r,yRadius:r)}
func stroke(_ p:NSBezierPath,_ c:Int,_ w:CGFloat=1){p.lineWidth=w;color(c).setStroke();p.stroke()}
func fill(_ p:NSBezierPath,_ a:Int,_ b:Int,_ edge:Int){
 NSGradient(starting:color(a),ending:color(b))!.draw(in:p,angle: -90);stroke(p,edge,0.9)
}
func solid(_ p:NSBezierPath,_ c:Int){color(c).setFill();p.fill()}
func globe(){
 let circle=oval(3,3,34)
 fill(circle,0x83eeff,0x0946af,0x002b78)
 NSGraphicsContext.saveGraphicsState();circle.addClip()
 for i in [7,13]{stroke(NSBezierPath(ovalIn:NSRect(x:i,y:3,width:40-2*i,height:34)),0x68bcff,0.8)}
 for y in [11,20,29]{stroke(path([3,CGFloat(y),37,CGFloat(y)],false),0x87dafa,0.8)}
 NSColor.white.withAlphaComponent(0.38).setFill();NSBezierPath(ovalIn:NSRect(x:8,y:24,width:21,height:11)).fill()
 NSGraphicsContext.restoreGraphicsState()
}
func arrow(){
 let a=path([19,30,31,30,31,17,38,17,25,3,11,17,19,17])
 stroke(a,0xffffff,2.7);fill(a,0xc2ff58,0x069519,0x116300)
 stroke(path([21,28,21,15,17,15],false),0xf0ffac,1.5)
}
func stack(){
 for i in 0...2{let j=CGFloat(i*4)
 fill(rect(3+j,12-j,24,23,2),0xffffff,0xb4d5f8,0x30538b)
 for n in 0...2{let y=30-j-CGFloat(n*5);stroke(path([7+j,y,22+j,y],false),0x5484b5,1.4)}
 }
}
func box(_ c:Int){
 fill(path([5,24,30,30,37,23,37,10,12,3,5,9]),0x8996ff,c,0x1b2269)
 fill(path([5,24,29,30,37,23,13,17]),0x3356aa,0x151659,0x142277)
}
func paper(_ x:CGFloat,_ y:CGFloat){
 fill(path([x,y,x+17,y-6,x+25,y+8,x+8,y+13]),0xfffd83,0xffc91c,0x96720a)
}
func gear(_ x:CGFloat,_ y:CGFloat,_ r:CGFloat,_ c:Int){
 for j in 0..<8{NSGraphicsContext.saveGraphicsState();var t=AffineTransform();t.translate(x:x,y:y);t.rotate(byDegrees:CGFloat(j)*45);(t as NSAffineTransform).concat();fill(rect(-r/4,r*0.67,r/2,r*0.62),0xeeefff,c,0x384259);NSGraphicsContext.restoreGraphicsState()}
 fill(oval(x-r,y-r,r*2),0xe4ecfe,c,0x48526a);fill(oval(x-r*0.34,y-r*0.34,r*0.68),0x173459,0xaab5c2,0x334455)
}
func drawFolder(){
 fill(path([3,30,14,32,19,27,34,26,34,6,4,10]),0xfff584,0xba8008,0x876300)
 fill(path([3,23,30,20,34,5,6,9]),0xfffe8c,0xffcb23,0x987211)
}
func draw(_ i:Int){
 let shadow=NSShadow();shadow.shadowColor=NSColor.black.withAlphaComponent(0.22);shadow.shadowBlurRadius=1.2;shadow.shadowOffset=NSSize(width:0.3,height:-1);shadow.set()
 switch i{
 case 0:
  box(0x1b2acb);paper(7,19);paper(8,24)
 case 1:
  drawFolder();arrow()
 case 2,3:
  if i==3{drawFolder()}
  fill(oval(4,6,27),0xfcb387,0xca0900,0x7f2100)
  stroke(path([10,12,25,27],false),0xffffff,4)
  if i==3{fill(oval(22,21,15),0xffcca8,0xd91c09,0x8f2e00);stroke(path([25,28,34,28],false),0xffffff,2)}
 case 4,5:
  fill(path([7,28,34,28,30,5,13,2]),0x9594ff,0x2218a0,0x191660)
  fill(path([7,28,20,32,34,28,21,22]),0x141557,0x4a35b2,0x1b2260)
  if i==5{paper(10,25);paper(8,21)}else{fill(path([17,24,13,36,26,37,30,28,24,22]),0xfff979,0xc49506,0xab7810)}
  stroke(path([13,19,16,6],false),0xcdcbff,1.5)
 case 6:gear(26,26,10,0x44618a);gear(11,11,7,0xa8650c)
 case 7:
  fill(oval(10,5,26),0xffe192,0x9a4f0a,0x774709);fill(oval(5,5,25),0xffffff,0xf8f8d6,0xb36d11)
  fill(oval(6,29,8),0xffea60,0xa34506,0x96580a);fill(oval(23,28,8),0xffea60,0xa34506,0x96580a)
  stroke(path([16,27,18,17,12,20],false),0x173879,2);solid(oval(16,15,4),0xe14400)
 case 8,9:
  drawFolder()
  if i==8{
   fill(rect(5,22,31,12),0xffffff,0xfbfae0,0x888888)
   ("START" as NSString).draw(at:point(7,24),withAttributes:[.font:NSFont.boldSystemFont(ofSize:8),.foregroundColor:NSColor.black])
  }else{stroke(path([5,35,36,16,34,8],false),0xb32215,4);stroke(path([5,36,36,17],false),0xff897a,1)}
 case 10:
  drawFolder();stroke(path([4,35,17,17],false),0x2e373b,5);fill(oval(15,17,20),0xf0fbff,0x6880b4,0x384964);stroke(path([29,21,37,10],false),0x343b4f,4)
 case 11:
  fill(path([3,19,25,15,24,5,2,10]),0xfffcde,0xe0c787,0xa2863d)
  fill(path([15,8,25,35,39,31,29,3]),0xdef2ff,0x33658d,0x3d6589)
  for y in [12,16,20,24,28]{let k=CGFloat(y);stroke(path([17+k/3,k,25+k/3,k-2],false),0xebedff,1.5)}
 default:fill(rect(2,2,36,36,8),0xe8fbff,0xb2d6f3,0x92abc3);globe();arrow()
 }
}
func write(_ i:Int,_ px:Int,_ file:URL){
 let b=NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:px,pixelsHigh:px,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
 NSGraphicsContext.saveGraphicsState();NSGraphicsContext.current=NSGraphicsContext(bitmapImageRep:b)
 let scale=CGFloat(px)/40;NSGraphicsContext.current!.cgContext.scaleBy(x:scale,y:scale)
 draw(i);NSGraphicsContext.restoreGraphicsState()
 try! b.representation(using:.png,properties:[:])!.write(to:file)
}
for i in 0..<12{write(i,96,out.appendingPathComponent(names[i]+".png"))}
let folder=out.appendingPathComponent("Flux.iconset")
try! FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
for d in [16,32,128,256,512]{for mult in [1,2]{
 write(12,d*mult,folder.appendingPathComponent("icon_\(d)x\(d)"+(mult==1 ? "":"@2x")+".png"))
}}
