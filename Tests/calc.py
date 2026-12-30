# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""让速判断、批量改名、文件版本、压缩包检查、Click'n'Load、PAC、编号分段、歌曲信息、音乐资料库、离线网站更新、按要求放慢。编译需要的源文件单独运行，网页来自本机服务器。"""
import http.server,json,os,re,shutil,subprocess,sys,tempfile,threading,time,zipfile
from base64 import b64encode
from pathlib import Path
from urllib.parse import quote_plus
G=Path(__file__).resolve().parents[1];A=G/'DownloadManager.app/Contents';FF=os.environ.get('FLUX_TEST_FFMPEG') or shutil.which('ffmpeg') or sys.exit('测试需要带 libx264 的 ffmpeg：brew install ffmpeg')
MAIN=r'''import Foundation
let a=CommandLine.arguments
func check(_ ok:Bool,_ why:String){if !ok{print("FAIL",why);exit(1)}}
let ff=URL(fileURLWithPath:a[2]),d=URL(fileURLWithPath:a[3])
switch a[1]{
case "pure":
 // 让速：偶尔一次不算，连续几次才放慢；空下来一阵才恢复
 var s=Sharing();check(!s.step(total:9e6,own:5e6) && !s.step(total:9e6,own:5e6) && s.step(total:9e6,own:5e6),"连续三次")
 for _ in 0..<7{check(s.step(total:1e6,own:1e6),"先等等")};check(!s.step(total:1e6,own:1e6),"恢复")
 s.reset();for _ in 0..<20{check(!s.step(total:10.9e6,own:1e7),"协议开销不算别人在用")};for _ in 0..<20{check(!s.step(total:250_000,own:100_000),"零星流量不算")}
 _=s.step(total:9e6,own:0);_=s.step(total:9e6,own:0);s.skip();check(!s.step(total:9e6,own:0),"算不准时重新数")
 check(Sharing.pace(1e7)==1_500_000 && Sharing.pace(0)==262144,"让出多少");check(Sharing.grown(["en0":UInt32.max-9,"en1":5],["en0":10,"en1":5,"en7":999])==20,"计数从头再来");check(!Sharing.received().isEmpty,"网卡")
 // 改名
 check(Batch.name("第{n}集 {name}","a{n}.mp4",0,12,from:1)=="第01集 a{n}.mp4" && Batch.name("{n}","b.tar.gz",98,120,from:3)=="101.gz" && Batch.name(" ","c.zip",0,1,from:1)=="c.zip","编号")
 check(Batch.name("a/b:..","x.zip",0,1,from:1)=="a_b_...zip" && Batch.name("../../.x","y",0,1,from:1)=="_.._.x" && Batch.name("...","y.zip",0,1,from:1)=="y.zip" && Batch.name(String(repeating:"长",count:300),"y.zip",0,1,from:1).utf8.count<=204,"不会跑到别的文件夹")
 // 版本
 let r="HTTP/1.1 302 Found\r\nLocation: /x\r\nETag: \"no\"\r\n\r\nHTTP/2 206\r\ncontent-range: bytes 0-0/500\r\nETag: W/\"a\"\r\nLast-Modified: Wed, 21 Oct 2026 07:28:00 GMT\r\n\r\n",m=Mark.read(r)!
 check(m.etag=="\"a\"" && m.size==500 && m.date != nil,"读响应头");check(Mark.read("HTTP/1.1 404 Not Found\r\nETag: x\r\n\r\n")==nil && Mark.read("HTTP/1.1 200 OK\r\nContent-Type: text/html\r\nETag: x\r\n\r\n")==nil,"错误页和网页不算")
 func k(_ e:String?,_ d:String?,_ n:Int?)->Mark{var h=["etag":e,"last-modified":d].compactMapValues{$0};if let n{h["content-length"]="\(n)"};return Mark(h)!}
 let old="Wed, 21 Oct 2026 07:28:00 GMT",new="Thu, 22 Oct 2026 07:28:00 GMT"
 check(k("a",old,5).newer(than:k("a",old,6)) && k("a",new,5).newer(than:k("a",old,5)) && !k("b",old,5).newer(than:k("a",old,5)) && !k("a",old,5).newer(than:k("a",new,5)) && k("b",nil,5).newer(than:k("a",nil,5)) && !k(nil,nil,5).newer(than:k(nil,nil,5)),"换了几台服务器不算新版")
 // Click'n'Load
 let f=Click.form(Data("a=1+2%26&urls=http%3A%2F%2Fx%2F1%0D%0Ajavascript:1&b".utf8));check(f["a"]=="1 2&" && f["b"]==nil && Click.links(f["urls"]!)==["http://x/1"],"表单")
 check(Click.key("function f(){ return '31323334353637383930393837363534';}")==Array("1234567890987654".utf8) && Click.key("function f(){return alert(1)}")==nil && Click.key("return '3132'")==nil,"只认写明的密钥")
 check(Click.links("http://a/1\nhttp://a/1\nfile:///etc/passwd\nhttp://u:p@a/2\nftp://b/3\nx")==["http://a/1","ftp://b/3"] && Click.links((0..<3000).map{"http://a/\($0)"}.joined(separator:"\n")).count==1000,"只收网址")
 check(Click.local("127.0.0.1:9666") && !Click.local("evil.example:9666") && !Click.local(nil) && Click.site("https://a.example/x?y=1")=="https://a.example/" && Click.site("javascript:1")==nil,"来源")
 let e=a[4].components(separatedBy:"|");check(Click.open(e[0],"return \"\(e[1])\"")=="http://a.example/1\r\nhttp://a.example/2","解开");check(Click.open("%%%","return '\(e[1])'")==nil && Click.open(String(e[0].dropLast(4)),"return '\(e[1])'")==nil,"坏内容")
 // PAC
 let js="function FindProxyForURL(u,h){if(h=='a.example')return 'PROXY p.example:8080; DIRECT';if(shExpMatch(h,'*.b.example'))return 'SOCKS5 s.example:1080';if(dnsDomainIs(h,'.c.example'))return 'HTTPS t.example:443';return 'DIRECT'}"
 func p(_ s:String)->String{Pac.find(js,URL(string:s)!)}
 check(p("https://a.example/x")=="http://p.example:8080" && p("https://x.b.example/")=="socks5h://s.example:1080" && p("https://z.example/")=="" && Pac.find("bad(",URL(string:"https://a/")!)=="",p("https://x.b.example/"))
 check(Pac.source("http://x/p.pac") != nil && Pac.source("/tmp/a b.pac")?.path=="/tmp/a b.pac" && Pac.source("ftp://x/p") == nil && Pac.source("javascript:1")==nil && Pac.source("")==nil,"PAC 地址")
 // 编号
 check(Parts.end([true,true,false,false])==2 && Parts.end([true,false,true])==nil && Parts.end([false,false])==nil && Parts.end([true])==1,"末尾和中间")
 check(Series.expand("http://x/[1-3000].ts",5000).count==3000 && Series.expand("http://x/[1-3000].ts").count==1 && Series.expand("http://x/[008-011].ts",5000)[2]=="http://x/010.ts","数量")
case "kind":for x in a[3...]{print(Parts.kind(try! Data(contentsOf:URL(fileURLWithPath:x))))}
case "zip":for x in a[3...]{print(FileTools.broken(URL(fileURLWithPath:x)))}
case "song":
 var s=Song();s.title="晴天";s.artist="A";s.album="B";s.band="C";s.year="2003";s.track="3/11";s.genre="Pop";try! FileTools.retag(d,s,nil,ff);let t=Song(FileTools.tags(d,ff));check(t==s,"\(t)")
 s.genre="";try! FileTools.retag(d,s,nil,ff);check(Song(FileTools.tags(d,ff)).genre.isEmpty,"清空")
case "shelf":
 let home=URL(fileURLWithPath:a[4]);do{try FileTools.shelve(d,home,ff);check(false,"没有资料库时应报错")}catch{}
 let box=home.appendingPathComponent("Music/Music/Media.localized/Automatically Add to Music.localized");try! FileManager.default.createDirectory(at:box,withIntermediateDirectories:true)
 try! FileTools.shelve(d,home,ff);try! FileTools.shelve(d,home,ff);print(try! FileManager.default.contentsOfDirectory(atPath:box.path).sorted().joined(separator:"|"))
default:break}
'''
with tempfile.TemporaryDirectory(prefix='flux-calc-') as t:
    W=Path(t);(W/'main.swift').write_text(MAIN)
    # after.swift 里只有这一段不依赖界面
    (W/'after.swift').write_text('import Foundation\n'+re.search(r'extension FileTools\{.*?\n\}\n',(G/'Source/after.swift').read_text(),re.S)[0])
    subprocess.run(['swiftc','-module-cache-path',W/'cache',*[G/f'Source/{x}.swift' for x in('calc','rules','tools','clips','convert')],W/'after.swift',W/'main.swift','-o',W/'t'],env=dict(os.environ,DEVELOPER_DIR='/Library/Developer/CommandLineTools'),check=True)
    def run(*a):
        r=subprocess.run([W/'t',*map(str,a)],capture_output=True,text=True);assert r.returncode==0,(a[0],r.stdout[-600:],r.stderr[-600:]);return r.stdout.split('\n')[:-1]
    ff=A/'MacOS/ffmpeg';key='31323334353637383930393837363534'
    enc=subprocess.run(['openssl','enc','-aes-128-cbc','-K',key,'-iv',key,'-nopad'],input=(b'http://a.example/1\r\nhttp://a.example/2').ljust(48,b'\0'),capture_output=True,check=True).stdout
    run('pure',ff,W,b64encode(enc).decode()+'|'+key);print('PASS 计算')
    # 压缩包：好的、坏的、截断的、要密码的、不是压缩包的
    def z(n,f):
        with zipfile.ZipFile(W/n,'w',zipfile.ZIP_DEFLATED) as o:o.writestr('a.bin',f)
        return W/n
    data=os.urandom(200000);good=z('good.zip',data);b=bytearray(good.read_bytes());b[90000]^=255;(W/'bad.zip').write_bytes(b);(W/'cut.zip').write_bytes(good.read_bytes()[:99999]);(W/'a.txt').write_bytes(data)
    subprocess.run(['zip','-qj','-P','pw',W/'lock.zip',W/'a.txt'],check=True);subprocess.run(['tar','-czf',W/'g.tgz','-C',W,'a.txt'],check=True);(W/'cut.tgz').write_bytes((W/'g.tgz').read_bytes()[:50000]);(W/'page.zip').write_text('<html>404</html>');(W/'odd.rar').write_bytes(b'Rar!\x1a\x07\x01\0'+data)
    got=run('zip',ff,*[W/n for n in('good.zip','bad.zip','cut.zip','lock.zip','g.tgz','cut.tgz','page.zip')]);assert got==['false','true','true','false','false','true','true'],got;print('PASS 压缩包')
    # 分段类型
    q=lambda *a:subprocess.run([FF,'-v','error','-nostdin','-y',*map(str,a)],cwd=W,check=True)
    q('-f','lavfi','-i','testsrc=size=160x90:rate=10:duration=4','-f','lavfi','-i','sine=duration=4','-c:v','libx264','-g','10','-pix_fmt','yuv420p','-c:a','aac','-shortest','v.mp4')
    q('-i','v.mp4','-c','copy','-f','hls','-hls_time','1','-hls_list_size','0','-hls_segment_type','fmp4','-hls_segment_filename','f%d.m4s','-hls_fmp4_init_filename','init.mp4','f.m3u8');q('-i','v.mp4','-c','copy','-f','hls','-hls_time','1','-hls_list_size','0','-hls_segment_filename','t%d.ts','t.m3u8')
    got=run('kind',ff,W/'t0.ts',W/'v.mp4',W/'init.mp4',W/'f0.m4s',W/'good.zip');assert got==['plain','whole','plain','piece','unknown'],got;print('PASS 分段')
    for n,c in(('a.mp3',['-c:a','libmp3lame']),('a.m4a',['-c:a','aac']),('a.flac',['-c:a','flac'])):q('-f','lavfi','-i','sine=duration=1',*c,n);run('song',ff,W/n)
    H=W/'home';H.mkdir();got=run('shelf',ff,W/'a.mp3',H);assert got[0].count('|')==1 and all(x.endswith('.mp3') for x in got[0].split('|')),got
    H=W/'home2';H.mkdir();got=run('shelf',ff,W/'a.flac',H);assert all(x.endswith('.m4a') for x in got[0].split('|')) and (W/'a.flac').exists(),got;print('PASS 歌曲信息和音乐资料库')

    # 离线网站：第二次只取有变化的
    hits=[];page={'/':'<link rel=stylesheet href="/s.css"><img src="/a.png"><a href="/p">p</a>','/p':'<p>one</p><a href="/r">r</a>','/r':'<p>r</p>','/s.css':'body{background:url(b.png)}','/a.png':'A1','/b.png':'B1'};off=set()
    class S(http.server.BaseHTTPRequestHandler):
        def log_message(*a):pass
        def do_GET(s):
            p=s.path;x=page.get(p)
            if x is None or p in off:s.send_response(503 if p in off else 404);s.send_header('Content-Length','0');s.end_headers();return
            tag='"%d"'%(hash(x)&0xffffff);same=s.headers.get('If-None-Match')==tag;hits.append((p,304 if same else 200));s.send_response(304 if same else 200);s.send_header('ETag',tag)
            if not same:s.send_header('Content-Type','text/css' if p.endswith('css') else 'image/png' if p.endswith('png') else 'text/html; charset=utf-8');s.send_header('Content-Length',str(len(x)))
            s.end_headers();same or s.wfile.write(x.encode())
    srv=http.server.ThreadingHTTPServer(('127.0.0.1',0),S);threading.Thread(target=srv.serve_forever,daemon=True).start();U=f'http://127.0.0.1:{srv.server_port}'
    py=A/'Resources/python/bin/python3';env=dict(PATH='/usr/bin:/bin',PYTHONDONTWRITEBYTECODE='1')
    def grab(again=None):
        hits.clear();r=subprocess.run([py,'-I','-B',G/'Source/grabber.py'],input=json.dumps(dict(start=U+'/',types='zip',exclude='',folder=str(W/'site'),depth=2,pages=9,tree=True,offline=True,again=again)),capture_output=True,text=True,env=env,timeout=60);o=json.loads(r.stdout);assert 'error' not in o or not o['error'],o;return o
    o=grab();d=Path(o['index']).parent;assert o['kept']==0 and len(hits)==6 and all(c==200 for _,c in hits),(o,hits);css=next(x for x in d.glob('asset-*.css'));assert 'asset-' in css.read_text()
    first={x.name:x.read_bytes() for x in d.iterdir() if x.is_file()}
    o=grab(str(d));assert o['index']==str(d/'index.html') and o['kept']==6 and all(c==304 for _,c in hits),(o,hits);assert {x.name:x.read_bytes() for x in d.iterdir() if x.is_file()}==first,'没变化时内容相同'
    page['/p']='<p>two</p><a href="/r">r</a><img src="/c.png">';page['/c.png']='C1';page['/b.png']='B2';off.add('/a.png')
    o=grab(str(d));assert sorted(p for p,c in hits if c==200)==['/b.png','/c.png','/p'],hits;new={x.name:x.read_bytes() for x in d.iterdir() if x.is_file()};assert set(first)<set(new) and any(b'two' in v for v in new.values()) and b'B2' in new.values() and b'A1' in new.values() and b'asset-' in new['index.html'],'取不到的保留上次的'
    (d/'.site/index.json').write_text('{"start":"'+U+'/","files":{"x":{"name":"../../evil"}}}');o=grab(str(d));assert Path(o['index']).parent!=d,'记录不对就重新保存一份';print('PASS 离线网站更新')

    # 按要求放慢，取消后立刻恢复
    BIG=os.urandom(12<<20)
    class B(http.server.BaseHTTPRequestHandler):
        protocol_version='HTTP/1.1'
        def log_message(*a):pass
        def handle(s):
            try:super().handle()
            except OSError:pass
        def do_GET(s):
            m=re.match(r'bytes=(\d+)-(\d*)',s.headers.get('Range') or '');a=int(m[1]) if m else 0;b=min(len(BIG),int(m[2])+1 if m and m[2] else len(BIG));s.send_response(206 if m else 200);s.send_header('ETag','"v"');s.send_header('Content-Type','video/mp4');s.send_header('Accept-Ranges','bytes');s.send_header('Content-Length',str(b-a))
            if m:s.send_header('Content-Range',f'bytes {a}-{b-1}/{len(BIG)}')
            s.end_headers()
            try:s.wfile.write(BIG[a:b])
            except OSError:pass
    s2=http.server.ThreadingHTTPServer(('127.0.0.1',0),B);threading.Thread(target=s2.serve_forever,daemon=True).start();V=f'http://127.0.0.1:{s2.server_port}/v.mp4'
    def slowly(name,start,size):
        w=W/name;w.mkdir();(w/'pace').write_text(str(1<<20));p=start(w);t0=time.time()
        while size(w)<1<<19 and time.time()-t0<20:time.sleep(.05)
        a=size(w);t1=time.time();time.sleep(3);rate=(size(w)-a)/(time.time()-t1);assert p.poll() is None and rate<2.2*(1<<20),(name,rate);(w/'pace').unlink();t2=time.time();p.wait(30);assert p.returncode==0 and time.time()-t2<9,(name,p.returncode,time.time()-t2);return w
    def direct(w):
        p=subprocess.Popen([py,'-I','-B',G/'Source/transfer.py'],cwd=w,env=env,stdin=subprocess.PIPE,stdout=subprocess.DEVNULL);p.stdin.write(json.dumps(dict(url=V,tag='"v"',validator='ETag',size=len(BIG),count=4,rate=0,retries=1,timeout=10)).encode());p.stdin.close();return p
    def moved(w):
        try:return sum(b-a for a,b,c in json.loads((w/'ranges.json').read_text())['ranges'])
        except (OSError,ValueError,KeyError):return 0
    w=slowly('direct',direct,moved);assert (w/'payload').read_bytes()==BIG
    def engine(w):return subprocess.Popen([py,'-P',G/'Source/engine.py','--ignore-config','--no-cache-dir','-o','media.%(ext)s','--',V],cwd=w,env=dict(env,PYTHONPATH=str(A/'Resources/modules'),HOME=str(w)),stdout=subprocess.DEVNULL)
    w=slowly('engine',engine,lambda w:sum(f.stat().st_size for f in w.glob('media.*')));assert (w/'media.mp4').read_bytes()==BIG;print('PASS 按要求放慢')
