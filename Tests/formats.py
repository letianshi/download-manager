# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""0.34 新功能里不依赖界面的部分：分段进度、.ef2 列表、响应头、IP 名单、投票标题、系统文件目录、WebDAV、朗读、预览图、防抖。编译需要的源文件单独运行，不联网。"""
import os,plistlib,json,re,shutil,struct,subprocess,sys,tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
G=Path(__file__).resolve().parents[1];FF=os.environ.get('FLUX_TEST_FFMPEG') or shutil.which('ffmpeg') or sys.exit('测试需要带 libx264 的 ffmpeg：brew install ffmpeg')
MAIN=r'''import Foundation
import ImageIO
let a=CommandLine.arguments
func check(_ ok:Bool,_ why:String){if !ok{print("FAIL",why);exit(1)}}
let ff=URL(fileURLWithPath:a[2]),d=URL(fileURLWithPath:a[3])
func u(_ s:String)->URL{d.appendingPathComponent(s)}
func fails(_ why:String,_ f:()throws->Void){do{try f();check(false,why)}catch{check(((error as? FileTools.Problem)?.errorDescription ?? "").count>3,why)}}
do{switch a[1]{
case "pure":
 // 已下到的部分
 let g=Got(ranges:[[0,100,100],[200,250,400],[100,150,200],[400,400,500]])
 check(g.ready(0)==150 && g.ready(149)==1 && g.ready(150)==0 && g.ready(220)==30 && g.ready(300)==0 && g.ready(400)==0 && g.ready(999)==0,"连续可读")
 check(Got(ranges:[[0,10,10],[10,20,20],[20,30,30]]).ready(5)==25 && Got(ranges:[]).ready(0)==0,"跨段")
 // .ef2
 let ef="<\r\nhttps://a.example/f%20x.zip\r\ncookie: secret=1\r\nreferer: https://a.example/page?id=1\r\nUser-Agent: X\r\n>\r\n<\r\nhttps://b.example/2.bin\r\nfilename: C:\\x\\名字.bin\r\n>\r\n<\r\nhttps://c.example/p\r\npostdata: a=1\r\n>\r\n<\r\nhttps://u:p@d.example/x\r\n>\r\n<\r\nhttps://b.example/2.bin\r\n>\r\n"
 let l=OldList.read(ef);check(l==[OldList.One(url:"https://a.example/f%20x.zip",referer:"https://a.example/page?id=1",name:nil),OldList.One(url:"https://b.example/2.bin",referer:nil,name:"名字.bin")],"\(String(describing:l))")
 check(OldList.read("https://a.example/1\nhttps://a.example/2")==nil,"普通文本不当成 ef2");check(OldList.read("<\n>\n")==[],"空列表")
 check(OldList.text(ef.data(using:.utf16)!) == ef,"UTF-16");check(OldList.text(Data([0xEF,0xBB,0xBF])+Data("甲".utf8))=="甲","BOM");check(OldList.text(Data([0xC3,0xFB,0xD7,0xD6]))=="名字","GBK")
 // 响应头
 func h(_ s:String,_ n:String="f.zip")->Glimpse{Glimpse.read(s.replacingOccurrences(of:"\n",with:"\r\n")+"\r\n\r\n",n)}
 check(h("HTTP/1.1 302 Found\nLocation: /x\nContent-Length: 5\n\nHTTP/2 206\ncontent-range: bytes 0-0/12345\ncontent-length: 1")==Glimpse.size(12345),"跳转后的大小")
 check(h("HTTP/1.1 200 OK\nContent-Length: 77")==Glimpse.size(77) && h("HTTP/1.1 200 OK")==Glimpse.unknown && h("HTTP/1.1 206 X\ncontent-range: bytes 0-0/*")==Glimpse.unknown,"大小")
 check(h("HTTP/1.1 200 OK\nContent-Type: text/html; charset=utf-8\nContent-Length: 9")==Glimpse.page && h("HTTP/1.1 200 OK\nContent-Type: text/html\nContent-Length: 9","a.html")==Glimpse.size(9),"网页")
 check(h("HTTP/1.1 403 F")==Glimpse.bad("需要登录或已过期") && h("HTTP/1.1 404 N")==Glimpse.bad("文件不存在") && h("HTTP/1.1 500 N")==Glimpse.bad("服务器返回 500") && Glimpse.read("","x")==Glimpse.bad("连不上"),"错误")
 // IP
 let p=Peers.read("# 名单\n1.2.3.4\n1.2.3.5\n10.0.0.0/8\nBad Guys:5.6.7.0-5.6.7.255\n001.009.096.105 - 001.009.096.105 , 000 , Some organization\n9.9.9.9 - 9.9.9.9 , 200 , ok\n0.0.0.0/0x\nhello\n255.255.255.255")
 check(p.bad==2 && Peers.pack(p.list)=="17391721 17391721\n16909060 16909061\n84281088 84281343\n167772160 184549375\n4294967295 4294967295\n".split(separator:"\n").map(String.init).sorted{UInt32($0.split(separator:" ")[0])!<UInt32($1.split(separator:" ")[0])!}.joined(separator:"\n")+"\n",Peers.pack(p.list)+"\(p.bad)")
 check(Peers.line("1.2.3.0/33")==nil && Peers.line("1.2.3.9-1.2.3.1")==nil && Peers.line("1.2.3.256")==nil && Peers.line("1.2.3.4/32")! == (16909060,16909060),"坏地址");check(Peers.read("0.0.0.0-255.255.255.255\n1.1.1.1").list.count==1,"合并")
 check(Peers.hosts("1.2.3.4:6881, [2001:db8::1]:51413\n5.6.7.8:0 a.example:1 1.2.3.4:6881 9.9.9.9")==["1.2.3.4 6881","2001:db8::1 51413"],"\(Peers.hosts("1.2.3.4:6881, [2001:db8::1]:51413"))")
 // 标题
 func t(_ s:String)->String?{Honest.pick(Data(#"{"x":{"titles":[\#(s)]},"y":{"titles":[]}}"#.utf8),"x")}
 check(Honest.key("dQw4w9WgXcQ").count==4 && Honest.key("dQw4w9WgXcQ")==a[4],"摘要前四位")
 check(t(#"{"title":"How >iPhone cameras work","original":false,"votes":0,"locked":false}"#)=="How iPhone cameras work" && t(#"{"title":"A","original":true,"votes":9,"locked":true}"#)==nil && t(#"{"title":"A","original":false,"votes":-1,"locked":false}"#)==nil && t(#"{"title":"A","original":false,"votes":-1,"locked":true}"#)=="A" && t("")==nil,"投票标题")
 check(!Honest.mine("watch.mp4","X") && !Honest.mine("YOU WONT BELIEVE this.mp4","YOU WON'T BELIEVE this!!") && !Honest.mine("YOU WONT BELI.mp4","YOU WON'T BELIEVE this!!") && Honest.mine("假期.mp4","YOU WON'T"),"自己起的名字")
 // 系统文件
 let c=System.catalog(try Data(contentsOf:u("cat.plist")));check(c.count==1 && c[0].id=="1" && c[0].size==12 && c[0].about.absoluteString=="https://swdist.apple.com/1.dist","\(c)")
 check(System.about("<title>macOS Sonoma</title><dict>\n<key>BUILD</key>\n <string>23J643</string>\n<key>VERSION</key><string>14.8.10</string>").map{$0 == ("macOS Sonoma","14.8.10","23J643")}==true && System.about("<title>x</title>")==nil,"说明")
 check(System.devices(Data(#"[{"name":"iPhone 17","identifier":"iPhone18,3"},{"name":"坏","identifier":"../x"},{"name":"TV","identifier":"AppleTV1,1"}]"#.utf8))==[System.Device(name:"iPhone 17",id:"iPhone18,3")],"机型")
 let hash=String(repeating:"aB",count:32),fw=System.firmware(Data(#"{"name":"iPhone 17","firmwares":[{"version":"26.1","buildid":"23B1","url":"https://updates.cdn-apple.com/a/x.ipsw","filesize":9,"signed":false,"sha256sum":"\#(hash)","releasedate":"2026-12-21T19:05:20Z"},{"version":"26.10","buildid":"23C1","url":"https://updates.cdn-apple.com/a/y.ipsw","filesize":9,"signed":true},{"version":"9","buildid":"1","url":"https://evil.example/y.ipsw","filesize":9,"signed":true}]}"#.utf8))
 check(fw.count==2 && fw[0].sum==hash.lowercased() && fw[0].open==false && fw[0].date != nil && fw[1].sum==nil && fw.sorted(by:System.newer)[0].version=="26.10","\(fw)")
 for s in ["https://swcdn.apple.com/x","http://updates-http.cdn-apple.com/x"]{check(System.ours(s) != nil,s)};for s in ["https://apple.com.evil.example/x","https://evilapple.com/x","ftp://a.apple.com/x","https://u@a.apple.com/x",""]{check(System.ours(s)==nil,s)}
 // WebDAV
 check(Dav.split("/%E8%A7%86%E9%A2%91/a%20b.mp4?x=1")! == ["视频","a b.mp4"] && Dav.split("http://h:1/a/b")! == ["a","b"] && Dav.split("/")! == [],"路径");for s in ["/a/../b","/a/%2e%2e/b","/a/x%2Fy","/%00","/%zz"]{check(Dav.split(s)==nil,s)}
 for s in ["192.168.1.2","10.1.1.1","172.31.0.1","127.0.0.1","169.254.1.1","fe80::1%en0","::1","fd12::1","::ffff:192.168.0.2"]{check(Dav.near(s),s)};for s in ["8.8.8.8","172.32.0.1","2001:db8::1","192.169.0.1",""]{check(!Dav.near(s),s)}
 check(Dav.same("abc","abc") && !Dav.same("abc","abd") && !Dav.same("","") && !Dav.same("ab","abc"),"比较密码")
 let x=String(decoding:Dav.xml([Dav.Node(path:"/a%20b",name:"<a>&\"",size:7,folder:false,date:Date(timeIntervalSince1970:0),type:"video/mp4"),Dav.Node(path:"/d/",name:"d",size:0,folder:true,date:Date(timeIntervalSince1970:0),type:"")]),as:UTF8.self)
 check((try? XMLDocument(xmlString:x)) != nil && x.contains("<D:getcontentlength>7<") && x.contains("Thu, 01 Jan 1970 00:00:00 GMT") && x.contains("<D:collection/>"),x)
 // 朗读前整理文字
 let s=FileTools.spoken("# 标题\n\n看[这里](https://a.example/x)，**重点**。![图](x.png)\n\n```\ncode\n```\n- 一\n> 引用\n\n---\nhttps://a.example/y\nsnake_case 保留");check(s=="标题\n\n看这里，重点。\n\n一\n引用\n\nsnake_case 保留",s)
 check(FileTools.tongue("今天天气很好，我们去公园散步。")=="zh-Hans" && FileTools.tongue("The quick brown fox jumps over the lazy dog.")=="en","语言")
case "speak":
 let v=FileTools.voice(a[4]);if v==nil{print("SKIP 没有装这种语言的声音");exit(0)}
 let to=try FileTools.speak(u(a[5]),ff);check(to.pathExtension=="m4a" && MediaInfo(to,ff).length ?? 0>1,"\(to)");print(v!,MediaInfo(to,ff).length!)
case "empty":fails("没有文字"){_=try FileTools.speak(u("empty.md"),ff)}
case "sheet":
 let to=try FileTools.sheet(u(a[4]),ff),i=CGImageSourceCreateWithURL(to as CFURL,nil).flatMap{CGImageSourceCreateImageAtIndex($0,0,nil)};check(i != nil && to.lastPathComponent.hasSuffix(".preview.jpg"),"\(to)")
 print(i!.width,i!.height,to.path)
case "steady":
 var e=Edit();check(e.empty,"空");e.steady=true;check(!e.empty && e.picture,"算改动画面");let to=try FileTools.edit(u(a[4]),e,ff),i=MediaInfo(to,ff),o=MediaInfo(u(a[4]),ff)
 check(i.wide==o.wide && i.high==o.high && abs(i.length!-o.length!)<0.2 && i.audio.count==o.audio.count,"\(i) \(o)");print(to.path)
default:exit(9)}}catch{print("FAIL",a[1],(error as? FileTools.Problem)?.errorDescription ?? "\(error)");exit(1)}
print("OK")
'''
def sh(*a):subprocess.run(a,check=True,stdin=subprocess.DEVNULL,capture_output=True)
with tempfile.TemporaryDirectory() as t:
    T=Path(t);(T/'main.swift').write_text(MAIN);S=[str(G/'Source'/n) for n in('formats.swift','tools.swift','clips.swift','convert.swift','rules.swift','cues.swift')]
    exe=T/'t';r=subprocess.run(['swiftc','-swift-version','5','-target',os.uname().machine+'-apple-macos14.0',str(T/'main.swift'),*S,'-o',str(exe)],capture_output=True,text=True)
    if r.returncode:sys.exit(r.stderr[-3000:])
    d=T/'d';d.mkdir();X=lambda n,k='InstallAssistant.pkg',**e:{'Packages':[{'URL':f'https://swcdn.apple.com/{n}/{k}','Size':12}],'Distributions':{'English':f'https://swdist.apple.com/{n}.dist'},**e}
    (d/'cat.plist').write_bytes(plistlib.dumps({'Products':{'1':X(1),'2':X(2,'other.pkg'),'3':{'Packages':[{'URL':'https://evil.example/InstallAssistant.pkg','Size':1}],'Distributions':{'English':'https://swdist.apple.com/3.dist'}}}}))
    (d/'zh.md').write_text('# 春天\n\n今天天气很好，我们去公园散步，看见许多花。');(d/'en.txt').write_text('Hello there. This is a short article about reading things aloud.');(d/'empty.md').write_text('```\nx\n```\n')
    # 会抖的画面：在大图上按正弦左右上下移动取景
    sh(FF,'-v','error','-f','lavfi','-i','testsrc2=s=800x500:r=25:d=4','-f','lavfi','-i','sine=d=4','-vf',"noise=alls=20,crop=640:360:'80+14*sin(n*1.7)':'70+12*sin(n*2.3)'",'-pix_fmt','yuv420p','-c:v','libx264','-g','25','-c:a','aac',str(d/'shake.mp4'))
    sh(FF,'-v','error','-f','lavfi','-i','testsrc2=s=360x640:r=10:d=70','-pix_fmt','yuv420p','-c:v','libx264','-preset','ultrafast',str(d/'竖 屏.mp4'))
    import hashlib;key=hashlib.sha256(b'dQw4w9WgXcQ').hexdigest()[:4]
    jobs=[('pure',key),('speak','zh-Hans','zh.md'),('speak','en','en.txt'),('empty',),('sheet','shake.mp4'),('sheet','竖 屏.mp4'),('steady','shake.mp4')]
    def go(j):r=subprocess.run([exe,j[0],FF,d,*j[1:]],capture_output=True,text=True,timeout=120);return j,r.returncode,r.stdout+r.stderr
    bad=0;out={}
    with ThreadPoolExecutor(4) as p:
        for j,c,o in p.map(go,jobs):
            out[j]=o
            if c or 'FAIL' in o:bad=1;print('失败',j,o[-1500:])
    if bad:sys.exit(1)
    w,h=map(int,out['sheet','竖 屏.mp4'].split()[:2]);assert w>1500 and h>1500,(w,h)
    # 防抖以后，前后两帧的差别应当明显变小
    def move(f):
        r=subprocess.run([FF,'-v','error','-i',f,'-an','-vf','crop=iw*0.7:ih*0.7,scale=160:90,format=gray','-f','rawvideo','-'],capture_output=True,check=True).stdout;n=160*90;k=[r[i:i+n] for i in range(0,len(r)-n+1,n)]
        return sum(sum(abs(x-y) for x,y in zip(a,b)) for a,b in zip(k[10:60],k[11:61]))/n/50
    made=out['steady','shake.mp4'].splitlines()[0];before,after=move(str(d/'shake.mp4')),move(made);assert after<before*0.8,(before,after)
    if os.environ.get('KEEP'):[shutil.copy(x,os.environ['KEEP']) for x in(made,out['sheet','shake.mp4'].split(None,2)[2].splitlines()[0],out['sheet','竖 屏.mp4'].split(None,2)[2].splitlines()[0])]
print('formats：分段、.ef2、大小、IP、标题、系统文件、WebDAV、朗读、预览图、防抖通过')
