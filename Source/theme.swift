// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import AppKit
import SwiftUI

// 浅色沿用⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠原来的颜色，深色另配一套
extension Color{
 // 后两个用⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠于系统设置里的“增强对比度”
 private static func pair(_ light:NSColor,_ dark:NSColor,_ strong:NSColor?=nil,_ strongDark:NSColor?=nil)->Color{
  Color(nsColor:NSColor(name:nil){
   switch $0.bestMatch(from:[.aqua,.darkAqua,.accessibilityHighContrastAqua,.accessibilityHighContrastDarkAqua]){
   case .darkAqua:return dark
   case .accessibilityHighContrastAqua:return strong ?? light
   case .accessibilityHighContrastDarkAqua:return strongDark ?? dark
   default:return light
   }
  })
 }
 static let paper=pair(.white,NSColor(white:0.12,alpha:1),.white,.black)
 static let pane=pair(NSColor(white:0.95,alpha:1),NSColor(white:0.17,alpha:1))
 static let strip=pair(NSColor(white:0.89,alpha:1),NSColor(white:0.23,alpha:1))
 static let track=pair(NSColor(white:0.88,alpha:1),NSColor(white:0.3,alpha:1),NSColor(white:0.75,alpha:1),NSColor(white:0.42,alpha:1))
 static let bar=pair(NSColor(red:0.86,green:0.89,blue:0.95,alpha:1),NSColor(red:0.17,green:0.19,blue:0.24,alpha:1))
 static let picked=pair(NSColor(red:0.79,green:0.89,blue:1,alpha:1),NSColor(red:0.16,green:0.3,blue:0.48,alpha:1),NSColor(red:0.55,green:0.76,blue:1,alpha:1),NSColor(red:0.1,green:0.38,blue:0.72,alpha:1))
}
let appearances=["跟随系统","浅色","深色"]
func applyAppearance(){
 let want:NSAppearance?=["浅色":NSAppearance(named:.aqua),"深色":NSAppearance(named:.darkAqua)][model.prefs.appearance ?? ""] ?? nil
 if NSApp.appearance?.name != want?.name{NSApp.appearance=want}
}
// 程序坞图⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠标下方显示正在下载的总进度
final class DockProgress:NSView{
 static let shared=DockProgress(frame:NSRect(x:0,y:0,width:128,height:128))
 private(set) var value:Double?
 override func draw(_ r:NSRect){
  NSApp.applicationIconImage.draw(in:bounds)
  guard let value else{return}
  let box=NSRect(x:bounds.width*0.1,y:bounds.height*0.08,width:bounds.width*0.8,height:bounds.height*0.12),round=box.height/2
  NSColor.black.withAlphaComponent(0.65).setFill();NSBezierPath(roundedRect:box,xRadius:round,yRadius:round).fill()
  let inner=box.insetBy(dx:2.5,dy:2.5);var full=inner;full.size.width=max(inner.height,inner.width*value)
  NSColor.white.setFill();NSBezierPath(roundedRect:full,xRadius:inner.height/2,yRadius:inner.height/2).fill()
 }
 // 只算知道⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠总大小的任务；没有时恢复原图标
 static func fraction(_ list:[Item])->Double?{
  let known=list.filter{$0.total>0};guard !known.isEmpty else{return nil}
  return min(1,max(0,Double(known.reduce(0){$0+min($1.done,$1.total)})/Double(known.reduce(0){$0+$1.total})))
 }
 func update(_ v:Double?){
  let next=v.map{($0*200).rounded()/200};guard next != value else{return}
  value=next;NSApp.dockTile.contentView=next==nil ? nil:self;NSApp.dockTile.display()
 }
}
