# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""图片转换、图集打包、有声书、播放列表文件、直播分段、订阅时长、上传地址、旧副本查询、几条音轨的选择。编译需要的源文件单独运行，不联网。"""
import json,os,re,shutil,subprocess,sys,tempfile,zipfile,zlib,struct
from base64 import b64decode
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
G=Path(__file__).resolve().parents[1];A=G/'DownloadManager.app/Contents';FF=os.environ.get('FLUX_TEST_FFMPEG') or shutil.which('ffmpeg') or sys.exit('测试需要带 libx264 的 ffmpeg：brew install ffmpeg')
MAIN=r'''import Foundation
let a=CommandLine.arguments
func check(_ ok:Bool,_ why:String){if !ok{print("FAIL",why);exit(1)}}
let ff=URL(fileURLWithPath:a[2]),d=URL(fileURLWithPath:a[3])
func u(_ s:String)->URL{d.appendingPathComponent(s)}
func fails(_ why:String,_ f:()throws->Void){do{try f();check(false,why)}catch{check(((error as? FileTools.Problem)?.errorDescription ?? "").count>3,why)}}
do{switch a[1]{
case "pure":
 var o=VideoOptions();o.lang="en, zh";check(o.valid && o.several,"几种语言");var g=o.args(1080);check(g.contains("--audio-multistreams") && g.contains("FLUXAUDIO:1080:en,zh"),"\(g)")
 o.lang="all";check(o.valid && o.args(nil).contains("FLUXAUDIO:0:all"),"全部");o.lang="en";g=o.args(720);check(!o.several && !g.contains("--audio-multistreams") && g.joined().contains("en"),"\(g)")
 o.lang="en;rm";check(!o.valid,"坏语言");o.lang="";o.subs="zh, en";g=o.args(nil);check(o.valid && g.contains("--embed-subs") && g.contains("zh.*,en.*,-live_chat,-danmaku"),"\(g)");o.sound="mp3";check(!o.args(nil).contains("--embed-subs"),"只要声音时不要字幕")
 o.subs="$(x)";check(!o.valid,"坏字幕语言");o=VideoOptions();o.from="1:00";o.wait=true;o.cap=1080;check(o.habit.from=="" && o.habit.wait==nil && o.habit.cap==1080,"常用设置不记时间段")
 check((try? JSONDecoder().decode(VideoOptions.self,from:Data(#"{"from":"","to":"","lang":"","cover":false}"#.utf8))) != nil,"旧记录能读")
 // 订阅
 func e(_ n:Int?,_ s:String="https://www.youtube.com/watch?v=1")->Feed.Entry{Feed.Entry(id:s+"\(n ?? 0)",url:s,title:"t",video:true,length:n)}
 var f=Feed(url:URL(string:"https://a.example/")!,title:"",words:"");check(f.fits(e(5)) && f.fits(e(nil)),"不限");f.least=60;f.most=600;check(!f.fits(e(59)) && f.fits(e(60)) && f.fits(e(600)) && !f.fits(e(601)) && f.fits(e(nil)),"时长")
 check(f.fits(e(90,"https://www.youtube.com/shorts/x")),"没关 Shorts");f.noShorts=true;check(!f.fits(e(90,"https://www.youtube.com/shorts/x")) && !f.fits(e(nil,"https://youtube.com/shorts/x")) && f.fits(e(90,"https://a.example/shorts/x")),"Shorts")
 check(f.take([e(5),e(90)],first:9).map(\.length)==[90],"取新内容");check((try? JSONDecoder().decode(Feed.Entry.self,from:Data(#"{"id":"a","url":"b","title":"c","video":true}"#.utf8))) != nil,"旧订阅")
 // 上传地址
 for s in["https://nas.example/dav","http://192.168.1.2:5005/x","http://nas.local/","http://nas/","http://172.20.0.3/","sftp://me@h.example/a b".replacingOccurrences(of:" ",with:"%20"),"http://127.0.0.1:1/"]{check(Depot.read(s) != nil,s)}
 for s in["http://nas.example/","ftp://h/","https://u:p@h.example/","https://u@h.example/","https://h.example/?a=1","file:///etc","","http://172.40.0.1/","http://192.168.1.2.evil.example/","sftp://u:p@h/"]{check(Depot.read(s)==nil,s)}
 var q=Depot(url:"https://h.example:8443/a",user:"me");let one=q.account;q.url="https://other.example/a";check(one != q.account && one.contains("8443"),"换了服务器不会用旧密码")
 // 旧副本
 for s in["https://a.example/f.zip","http://a.example/x?id=3"]{check(Relic.fits(URL(string:s)!),s)}
 for s in["https://a.example/f?token=1","https://a.example/f?X-Amz-Signature=1","http://192.168.1.3/f","http://nas.local/f","https://u:p@a.example/f","ftp://a.example/f","https://web.archive.org/web/1/http://a","https://a.example/f?Expires=1&Signature=2","https://a.example/f?u=aB3kLm9QxZ7wR2tY5vN8pD4s"]{check(!Relic.fits(URL(string:s)!),s)}
 let r=#"[["timestamp","original","mimetype"],["20200102030405","http://a.example/f.zip","application/zip"],["20210102030405","http://a.example/f.zip","text/html"]]"#,z=URL(string:"http://a.example/f.zip")!
 check(Relic.read(Data(r.utf8),z,"https://w")==Relic(date:"2020-01-02",url:URL(string:"https://w/web/20200102030405id_/http://a.example/f.zip")!),"不要登录页");check(Relic.read(Data(r.utf8),URL(string:"http://a.example/p.html")!,"https://w")?.date=="2021-01-02","网页");check(Relic.read(Data("[]".utf8),z,"https://w")==nil && Relic.read(Data("<html>".utf8),z,"https://w")==nil,"没有")
 check(Relic.ask(URL(string:"https://a.example/f?a=1&b=c+d")!,"https://w")!.absoluteString.contains("url=https://a.example/f?a%3D1%26b%3Dc%2Bd"),Relic.ask(URL(string:"https://a.example/f?a=1&b=c+d")!,"https://w")!.absoluteString)
 check(Power.low(true,100,100) && !Power.low(false,5,100) && Power.low(true,20,20) && !Power.low(true,21,20) && !Power.low(true,1,nil),"电量")
 // 播放列表
 let id=UUID().uuidString,l=[(name:"一\n二",file:u("m/#1 歌.mp3")),(name:"b",file:u("else/b.mp4"))];try FileManager.default.createDirectory(at:u("m"),withIntermediateDirectories:true)
 let m=try Tunes.save("单",id,l,u("m")),t=try String(contentsOf:m,encoding:.utf8);check(t.hasPrefix("#EXTM3U\n") && t.contains("#EXTINF:-1,一 二\n./#1 歌.mp3\n") && t.contains(u("else/b.mp4").path+"\n"),t)
 check(try Tunes.save("单",id,l,u("m"))==m,"同一个列表接着写");let n=try Tunes.save("单",UUID().uuidString,l,u("m"));check(n != m && n.lastPathComponent=="1-单.m3u8","不覆盖别的列表")
case "image":
 for (n,k) in[("a.webp","jpg"),("b.png","jpg"),("c.jpg","png"),("b.png","heic"),("turn.jpg","png")]{let x=try Pictures.convert(u(n),k);print(x.lastPathComponent)}
 fails("同一种格式"){_=try Pictures.convert(u("c.jpg"),"jpg")};fails("动图"){_=try Pictures.convert(u("move.gif"),"png")};fails("坏图片"){_=try Pictures.convert(u("bad.png"),"jpg")};fails("空文件夹"){_=try Pictures.convert(u("empty"),"jpg")}
 let x=try Pictures.convert(u("set"),"jpg");print(x.lastPathComponent,x.hasDirectoryPath,try FileManager.default.contentsOfDirectory(atPath:x.path).sorted().joined(separator:"|"))
 print(try Pictures.pack(u("set"),"cbz").lastPathComponent,try Pictures.pack(u("set"),"pdf").lastPathComponent);fails("有坏图片不打包"){_=try Pictures.pack(u("mixed"),"pdf")}
 check(try FileManager.default.contentsOfDirectory(atPath:d.path).filter{$0.hasPrefix(".")}.isEmpty,"没有留下临时文件")
case "book":
 var b=Book();b.title="书; 名=1";b.author="作者";b.image=u("c.jpg");var last=0.0;let k=NSLock()
 print(try b.make([("第一章",u("1.mp3")),("二=；",u("2.wav")),("三",u("3.m4a"))],u("书.m4b"),ff){v in k.lock();last=max(last,v);k.unlock()}.lastPathComponent);check(last==1,"进度")
 b=Book();print(try b.make([("x",u("3.m4a")),("y",u("3.m4a"))],u("书.m4b"),ff).lastPathComponent);fails("没有声音"){_=try b.make([("x",u("c.jpg"))],u("n.m4b"),ff)}
case "live":
 try FileManager.default.copyItem(at:u("long.mp4"),to:u("t.mp4"));check(FileTools.tail(u("t.mp4"),6,ff),"截取");let n=FileTools.length(u("t.mp4"),ff)!;check(n>=5.5 && n<=8.5,"\(n)");check(FileTools.tail(u("t.mp4"),60,ff),"本来就短")
 let x=FileTools.shelves(u("long.mp4"),"直播",6,ff)!;for f in try FileManager.default.contentsOfDirectory(atPath:x.path).sorted(){print(f,FileTools.length(x.appendingPathComponent(f),ff)!)};check(FileTools.shelves(u("t.mp4"),"直播",60,ff)==nil,"不够分")
default:break
}}catch{print("ERR",error.localizedDescription);exit(1)}
'''
def png(w,h,rgba):
    row=b''.join(b'\0'+bytes(rgba)*w for _ in range(h));c=lambda t,d:struct.pack('>I',len(d))+t+d+struct.pack('>I',zlib.crc32(t+d))
    return b'\x89PNG\r\n\x1a\n'+c(b'IHDR',struct.pack('>IIBBBBB',w,h,8,6,0,0,0))+c(b'IDAT',zlib.compress(row))+c(b'IEND',b'')
def pixel(f):
    r=subprocess.run([FF,'-v','error','-i',f,'-frames:v','1','-f','rawvideo','-pix_fmt','rgb24','-'],capture_output=True,check=True).stdout;return tuple(r[:3])
with tempfile.TemporaryDirectory(prefix='flux-make-') as t:
    W=Path(t).resolve();(W/'main.swift').write_text(MAIN);D=W/'d';D.mkdir();env=dict(os.environ,DEVELOPER_DIR='/Library/Developer/CommandLineTools')
    def ff(*a):subprocess.run([FF,'-nostdin','-v','error','-y',*map(str,a)],check=True,cwd=D)
    def build():subprocess.run(['swiftc','-module-cache-path',W/'cache',*[G/f'Source/{x}.swift' for x in('tools','clips','rules','convert','make')],W/'main.swift','-o',W/'t'],env=env,check=True)
    def samples():
        (D/'a.webp').write_bytes(b64decode('UklGRiIAAABXRUJQVlA4IBYAAAAwAQCdASoBAAEADsD+JaQAA3AAAAAA'));(D/'b.png').write_bytes(png(40,30,(255,0,0,0)));(D/'bad.png').write_bytes(b'\x89PNG no');(D/'empty').mkdir()
        ff('-f','lavfi','-i','color=red:s=64x32','-frames:v','1','c.jpg');ff('-f','lavfi','-i','testsrc=s=32x32:r=5:d=1','move.gif')
        # 带“需要转 90 度”标记的照片
        j=(D/'c.jpg').read_bytes();x=b'Exif\0\0MM\0*\0\0\0\x08\0\x01\x01\x12\0\x03\0\0\0\x01\0\x06\0\0\0\0\0\0';(D/'turn.jpg').write_bytes(j[:2]+b'\xff\xe1'+struct.pack('>H',len(x)+2)+x+j[2:])
        for n in('set','mixed'):(D/n).mkdir()
        for n in('10.png','2.png'):(D/'set'/n).write_bytes(png(20,20,(0,0,int(n[:-4])*20,255)))
        shutil.copy(D/'turn.jpg',D/'set/1.jpg');shutil.copy(D/'bad.png',D/'mixed');shutil.copy(D/'c.jpg',D/'mixed');(D/'set/note.txt').write_text('x')
        ff('-f','lavfi','-i','sine=300:d=3','1.mp3');ff('-f','lavfi','-i','sine=400:d=2','-ar','22050','2.wav');ff('-f','lavfi','-i','sine=500:d=4','-c:a','aac','3.m4a')
        ff('-f','lavfi','-i','testsrc=s=160x120:r=10:d=20','-f','lavfi','-i','sine=300:d=20','-c:v','libx264','-g','10','-c:a','aac','long.mp4')
    with ThreadPoolExecutor() as p:[x.result() for x in(p.submit(build),p.submit(samples))]
    def go(k):
        r=subprocess.run([W/'t',k,FF,D],capture_output=True,text=True,timeout=120);assert r.returncode==0,(k,r.stdout,r.stderr[-800:]);return r.stdout.splitlines()
    go('pure')
    o=go('image');assert o[:5]==['a.jpg','b.jpg','c.png','b.heic','turn.png'],o;assert o[5]=='set JPEG true 1.jpg|10.jpg|2.jpg' and o[6]=='set.cbz set.pdf',o
    assert min(pixel(D/'b.jpg'))>250,'透明的地方要变成白色';assert (D/'a.jpg').read_bytes()[:3]==b'\xff\xd8\xff' and b'ftypheic' in (D/'b.heic').read_bytes()[:40]
    z=zipfile.ZipFile(D/'set.cbz');assert z.namelist()==['001.jpg','002.png','003.png'] and z.read('002.png')==(D/'set/2.png').read_bytes() and all(i.compress_type==0 for i in z.infolist()),z.namelist()
    r=subprocess.run(['osascript','-l','JavaScript','-e',f'ObjC.import("Quartz");const d=$.PDFDocument.alloc.initWithURL($.NSURL.fileURLWithPath("{D/"set.pdf"}"));[0,1,2].map(i=>{{const b=d.pageAtIndex(i).boundsForBox(0);return b.size.width+"x"+b.size.height}}).join()+" "+d.pageCount'],capture_output=True,text=True).stdout.strip();assert r=='32x64,20x20,20x20 3',r
    o=go('book');assert o==['书.m4b','1-书.m4b'],o
    i=subprocess.run([FF,'-hide_banner','-i',D/'书.m4b'],capture_output=True,text=True).stderr
    c=[float(x) for x in re.findall(r'Chapter #0:\d+: start ([\d.]+)',i)];assert len(c)==3 and abs(c[1]-3)<.2 and abs(c[2]-5)<.3,i;assert all(x in i for x in('书; 名=1','作者','第一章','二=；','attached pic','Audiobook')),i
    o=go('live');assert [x.split('.mp4')[0] for x in o]==[f'直播 {i:02}' for i in range(1,len(o)+1)] and len(o) in(3,4) and abs(sum(float(x.split()[-1]) for x in o)-20)<1.5,o
# 几条音轨：用打包好的引擎里的函数直接选
code=r'''
import sys;sys.argv=['x','--version']
src=open(sys.executable.split('/python/')[0]+'/engine.py').read();a=src.index("def tongues(");b=src.index("def build_format_selector(");exec(src[a:b])
v=[dict(format_id=str(h),vcodec='avc1',acodec='none',height=h) for h in(360,720,1080)]
def s(i,l,p=-1):return dict(format_id=i,vcodec='none',acodec='opus',language=l,language_preference=p)
F=[s('en1','en',10),s('en2','en-US',10),s('zh1','zh-Hans'),s('es1','es'),s('es2','es')]+v
def ids(x):
    import re;return re.findall(r'format_id="([^"]+)"',x)
assert ids(tongues(F,1080,['en','zh']))==['en1','en2','zh1'],tongues(F,1080,['en','zh'])
assert ids(tongues(F,0,['es']))==['es2'] and ids(tongues(F,0,['all']))[0].startswith('en') and len(ids(tongues(F,0,['all'])))==4
assert ids(tongues(F,720,['fr']))==[] and '[height<=?720]' in tongues(F,720,['es'])
import yt_dlp
y=yt_dlp.YoutubeDL(dict(quiet=True,allow_multiple_audio_streams=True,ignoreconfig=True))
def pick(spec):
    f=[dict(x,url='http://a/',ext='mp4' if x['vcodec']!='none' else 'webm',protocol='https') for x in F]
    return list(y.build_format_selector(spec)(dict(formats=f,has_merged_format=False,incomplete_formats=False)))
r=pick(tongues(F,720,['en','es']));assert [x['format_id'] for x in r[0]['requested_formats']]==['720','en1','en2','es2'],[x['format_id'] for x in r[0]['requested_formats']]
print('ok')'''
r=subprocess.run([A/'Resources/python/bin/python3','-B','-P','-c',code],env=dict(PYTHONPATH=str(A/'Resources/modules'),PATH='/usr/bin:/bin'),capture_output=True,text=True,timeout=60);assert r.stdout.strip()=='ok',r.stderr[-1500:]
print('PASS 图片、有声书、播放列表文件、直播分段、几条音轨')
