# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""迅雷、快车、旋风链接，curl、wget、aria2c 命令，以及按星期的时段。编译 Source/links.swift 单独运行"""
import os,subprocess,tempfile
from pathlib import Path
G=Path(__file__).resolve().parents[1]
MAIN=r'''import Foundation
func same(_ s:String,_ u:String,_ r:String?=nil,_ n:String?=nil){let g=Links.read(s);if g != Links.Found(url:u,referer:r,name:n){print("FAIL",s,g);exit(1)}}
func check(_ ok:Bool,_ why:String){if !ok{print("FAIL",why);exit(1)}}
func b(_ s:String)->String{Data(s.utf8).base64EncodedString()}
let u="https://a.example/f%20x.zip?a=1&b=2"
same("thunder://"+b("AA"+u+"ZZ"),u);same("Thunder://"+b("AA"+u+"ZZ").replacingOccurrences(of:"=",with:"")+"/",u)
same("flashget://"+b("[FLASHGET]"+u+"[FLASHGET]")+"&12",u);same("qqdl://"+b(u),u)
let gbk=String.Encoding(rawValue:CFStringConvertEncodingToNSStringEncoding(CFStringEncoding(CFStringEncodings.GB_18030_2000.rawValue)))
same("thunder://"+("AAhttp://a.example/电影.zipZZ".data(using:gbk)!).base64EncodedString(),"http://a.example/电影.zip")
// 换出来的不是网址就原样留着，由后面的检查拒绝
for x in ["file:///etc/passwd","javascript:1","https://a\nhttps://b"]{same("thunder://"+b("AA"+x+"ZZ"),"thunder://"+b("AA"+x+"ZZ"))}
same("thunder://***","thunder://***");same("https://a.example/curl x","https://a.example/curl x")
same("curl 'https://a.example/v.mp4?x=1&y=2' -H 'accept: */*' -H 'Referer: https://a.example/p' -b 'sid=secret' -H 'authorization: Bearer k' --compressed","https://a.example/v.mp4?x=1&y=2","https://a.example/p")
same("$ curl -L -o out.bin \\\n  --url https://a.example/b","https://a.example/b",nil,"out.bin")
same("curl.exe -sSLk -e https://a.example/ \"https://a.example/q\\\"z\" | tar x","https://a.example/q\"z","https://a.example/")
same("curl -k -s https://a.example/k","https://a.example/k")
same("wget -c -O 'my file.zip' --referer=https://b.example/ https://a.example/z?a=1","https://a.example/z?a=1","https://b.example/","my file.zip")
same("wget -O ../../../etc/x https://a.example/z","https://a.example/z",nil,"x");same("wget -O - https://a.example/z","https://a.example/z")
same("aria2c -x 16 -s 16 -k 1M -d /tmp -o n.iso --header=\"Referer: https://c.example/\" https://a.example/i","https://a.example/i","https://c.example/","n.iso")
for s in ["curl -X POST https://a.example/","curl -d a=1 https://a.example/","curl 'https://a.example/","curl file:///etc/passwd","curl --upload-file x https://a.example/"]{same(s,s)}
check(Links.lines("curl a \\\n b\r\n\n https://x")==["curl a   b","https://x"],"续行")
var c=Calendar(identifier:.gregorian);c.timeZone=TimeZone(identifier:"Asia/Shanghai")!
func d(_ day:Int,_ h:Int,_ m:Int=0)->Date{c.date(from:DateComponents(year:2026,month:12,day:day,hour:h,minute:m))!}
// 2026-12-28 是星期一
var w=Weekly(on:true,from:22*60,to:6*60,days:[2,6]);check(w.window(d(28,21,59),c)==nil,"之前");check(w.window(d(28,22),c)==d(28,22),"开始")
check(w.window(d(29,5,59),c)==d(28,22) && w.window(d(29,6),c)==nil && w.window(d(29,23),c)==nil,"过午夜算前一天");check(w.window(d(26,3),c)==d(25,22),"星期五夜里")
w.days=[];check(w.window(d(27,23),c)==d(27,22) && w.window(d(27,3),c)==d(26,22),"每天");w.to=w.from;check(w.window(d(27,22),c)==nil,"空时段");w=Weekly(on:false);check(w.window(d(27,2),c)==nil,"关闭")
print("ok")
'''
with tempfile.TemporaryDirectory(prefix='flux-links-') as d:
    d=Path(d);(d/'main.swift').write_text(MAIN)
    subprocess.run(['swiftc','-module-cache-path',d/'cache',G/'Source/links.swift',d/'main.swift','-o',d/'t'],check=True,env={**os.environ,'DEVELOPER_DIR':'/Library/Developer/CommandLineTools'})
    r=subprocess.run([d/'t'],capture_output=True,text=True);assert r.returncode==0,r.stdout;print('链接、命令和星期时段正常')
