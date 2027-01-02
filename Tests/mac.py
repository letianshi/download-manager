# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
# Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""网站公布的校验值、开发者签名、访达信息、改名和移动、转 MP4；再在隔离环境里启动 Download Manager，检查按网站代理、监视文件夹和访达信息。只用本机服务器。"""
import hashlib,http.server,json,os,plistlib,re,shutil,subprocess,sys,tempfile,threading,time
from pathlib import Path
G=Path(__file__).resolve().parents[1];A=G/'DownloadManager.app/Contents';FF=os.environ.get('FLUX_TEST_FFMPEG') or shutil.which('ffmpeg') or sys.exit('测试需要带 libx264 的 ffmpeg：brew install ffmpeg')
MAIN='''import Foundation
let a=CommandLine.arguments
func check(_ ok:Bool,_ why:String){if !ok{print("FAIL",why);exit(1)}}
let f=URL(fileURLWithPath:a[2])
do{switch a[1]{
case "pure":
 let h=String(repeating:"aB",count:32),l=h.lowercased(),z=String(repeating:"0",count:64)
 check(SiteSums.find("\\(z)  other.iso\\n\\(h) *a b.iso\\n","a b.iso",alone:false)==l,"星号和空格")
 check(SiteSums.find("SHA256 (a (1).iso) = \\(h)\\r\\n","a (1).iso",alone:false)==l,"BSD 格式")
 check(SiteSums.find("\\(h)  ./a.iso","a.iso",alone:false)==l,"./ 前缀")
 check(SiteSums.find(h+"\\n","a.iso",alone:true)==l && SiteSums.find(h,"a.iso",alone:false)==nil,"只有校验值")
 for s in ["\\(h)  xa.iso","\\(h)  a.iso.sig","\\(h.dropLast())  a.iso","<html>\\(h)  a.iso</html>","","a.iso  \\(h)"]{check(SiteSums.find(s,"a.iso",alone:true)==nil,s)}
 let p=SiteSums.places(URL(string:"https://u:p@h.example/d/a%20b.iso?token=1#x")!)
 check(p.first?.url.absoluteString=="https://h.example/d/a%20b.iso.sha256" && p.contains{$0.url.absoluteString=="https://h.example/d/SHA256SUMS" && !$0.alone} && !p.contains{$0.url.absoluteString.contains("token") || $0.url.absoluteString.contains("u:p")},"\\(p)")
 check(SiteSums.places(URL(string:"ftp://h/a")!).isEmpty && SiteSums.places(URL(string:"https://h.example/")!).isEmpty,"不适用的地址")
 check(FinderInfo.plain(URL(string:"https://u:p@h.example/a?sig=1#b"))=="https://h.example/a" && FinderInfo.plain(URL(string:"magnet:?xt=1"))==nil && FinderInfo.plain(nil)==nil,"来源")
 check(Route.pick(nil,"http://m:1")=="http://m:1" && Route.pick("-","http://m:1")=="" && Route.pick("socks5h://r:2","")=="socks5h://r:2" && Route.pick(nil,"")=="","代理")
 check(!Route.ok("http://u:p@h:1") && !Route.ok("file:///x") && !Route.ok("h:1") && Route.ok("-") && Route.ok(""),"代理地址")
 print("ok")
case "sum":print(SiteSums.fetch(URL(string:a[3])!,a.count>4 ? a[4]:"") ?? "nil")
case "sign":let r=Signature.look(f);print(r.mark,r.who ?? "-")
case "rename":print(try FileTools.rename(f,a[3]).path)
case "move":print(try FileTools.move(f,URL(fileURLWithPath:a[3])).path)
case "tag":FinderInfo.tag(f,"甲");FinderInfo.tag(f,"乙");FinderInfo.tag(f,"甲");print("ok")
default:print(try FileTools.mp4(f,URL(fileURLWithPath:a[3])).path)
}}catch{print("ERR",error.localizedDescription)}
'''
DATA=os.urandom(200000);GOOD=hashlib.sha256(DATA).hexdigest();seen=[];proxied=[]
class S(http.server.BaseHTTPRequestHandler):
    def log_message(*a):pass
    do_HEAD=lambda s:s.do_GET()
    def do_GET(s):
        # 以完整网址请求的，说明把这里当成了代理
        full=s.path.startswith('http://');p='/'+s.path.split('/',3)[3] if full else s.path;p=p.split('?')[0]
        seen.append((s.path,dict(s.headers)))
        if full:proxied.append(s.path)
        b={'/one/a.bin.sha256':GOOD.encode(),'/two/SHA256SUMS':f'{"0"*64}  b.bin\n{GOOD}  a.bin\n'.encode(),'/bad/a.bin.sha256':b'<html>no</html>'}.get(p) or (DATA if p.endswith('.bin') else None)
        if b is None:s.send_response(404);s.send_header('Content-Length','0');s.end_headers();return
        s.send_response(200);s.send_header('Content-Length',str(len(b)));s.end_headers()
        if s.command=='GET':s.wfile.write(b)
srv=http.server.ThreadingHTTPServer(('127.0.0.1',0),S);threading.Thread(target=srv.serve_forever,daemon=True).start();P=srv.server_port;U=f'http://127.0.0.1:{P}/'
def enc(x):
    if isinstance(x,int):return b'i%de'%x
    if isinstance(x,str):x=x.encode()
    return b'%d:'%len(x)+x if isinstance(x,bytes) else b'd'+b''.join(enc(k)+enc(v) for k,v in sorted(x.items()))+b'e'
def tools(d):
    (d/'main.swift').write_text(MAIN);p=(G/'Source/plus.swift').read_text();i=p.index('extension FileTools{');(d/'plus.swift').write_text('import Foundation\n'+p[i:p.index('\nextension Model{',i)])
    subprocess.run(['swiftc','-module-cache-path',d/'cache',G/'Source/tools.swift',G/'Source/mactools.swift',d/'plus.swift',d/'main.swift','-o',d/'t'],env=dict(os.environ,DEVELOPER_DIR='/Library/Developer/CommandLineTools'),check=True)
    go=lambda *x:subprocess.run([d/'t',*map(str,x)],capture_output=True,text=True,timeout=120).stdout.strip()
    look=lambda f:subprocess.run([FF,'-hide_banner','-i',f],capture_output=True,text=True).stderr
    assert go('pure',d)=='ok',go('pure',d)
    assert go('sum',d,U+'one/a.bin?k=secret')==GOOD and go('sum',d,U+'two/a.bin')==GOOD and go('sum',d,U+'bad/a.bin')=='nil' and go('sum',d,U+'none/a.bin')=='nil'
    n=len(proxied);assert go('sum',d,'http://sums.example/two/a.bin',U)==GOOD and len(proxied)>n and proxied[-1]=='http://sums.example/two/SHA256SUMS',proxied
    assert not any('secret' in p or 'Cookie' in h for p,h in seen)
    w=d/'w';w.mkdir();(w/'a.txt').write_text('1');(w/'b.txt').write_text('2');(d/'to').mkdir();(d/'to/A.txt').write_text('3')
    assert go('rename',w/'a.txt','../x/y')==str(w/'_x_y.txt') and go('rename',w/'_x_y.txt','b.txt')==str(w/'1-b.txt') and go('rename',w/'1-b.txt','  ...').startswith('ERR') and go('rename',w/'b.txt','B.txt')==str(w/'B.txt')
    m=w/'m.mp4';m.write_text('5');assert go('rename',m,'第 2 季 Vol.2')==str(w/'第 2 季 Vol.2.mp4') and go('rename',w/'第 2 季 Vol.2.mp4','a.m4v')==str(w/'a.m4v') and go('rename',w/'a.m4v','Mr.Robot')==str(w/'Mr.Robot.m4v');(w/'Mr.Robot.m4v').unlink()
    assert sorted(p.name for p in w.iterdir())==['1-b.txt','B.txt'] and (w/'B.txt').read_text()=='2'
    (w/'A.txt').write_text('4');assert go('move',w/'A.txt',d/'to')==str(d/'to/1-A.txt') and (d/'to/A.txt').read_text()=='3' and (d/'to/1-A.txt').read_text()=='4' and go('move',d/'to/A.txt',d/'to')==str(d/'to/A.txt')
    go('tag',w/'B.txt');t=plistlib.loads(bytes.fromhex(re.sub(r'\s','',subprocess.run(['xattr','-px','com.apple.metadata:_kMDItemUserTags',w/'B.txt'],capture_output=True,text=True).stdout)));assert [x.split('\n')[0] for x in t]==['甲','乙'],t
    # 签名：系统应用、没有证书的应用、被改过的应用、磁盘映像和安装包
    assert go('sign','/System/Applications/Calculator.app')=='checked Apple',go('sign','/System/Applications/Calculator.app')
    app=d/'X.app';shutil.copytree(A.parent,app,symlinks=True);assert go('sign',app)=='none -',go('sign',app)
    (d/'img').mkdir();shutil.copytree(app,d/'img/X.app',symlinks=True);(app/'Contents/Resources/added.txt').write_text('x');assert go('sign',app)=='broken -',go('sign',app)
    subprocess.run(['hdiutil','create','-quiet','-fs','HFS+','-volname','T','-srcfolder',d/'img',d/'i.dmg'],check=True);assert go('sign',d/'i.dmg')=='none -',go('sign',d/'i.dmg')
    assert str(d/'i.dmg') not in subprocess.run(['hdiutil','info'],capture_output=True,text=True).stdout,'没有推出磁盘映像'
    subprocess.run(['pkgbuild','--quiet','--root',w,'--identifier','x.y',d/'p.pkg'],check=True,stdout=subprocess.DEVNULL);assert go('sign',d/'p.pkg')=='none -',go('sign',d/'p.pkg')
    for n in('bad.dmg','bad.pkg'):(d/n).write_bytes(b'x'*5000);assert go('sign',d/n)=='unknown -',(n,go('sign',d/n))
    # 转 MP4：画面逐包相同，放不进 MP4 的声音转成 AAC，不合适的画面不动
    v=['-f','lavfi','-i','testsrc2=s=320x180:d=2','-f','lavfi','-i','sine=d=2'];T=A/'MacOS/ffmpeg'
    raw=lambda p:subprocess.run([FF,'-v','error','-i',p,'-map','0:v','-c','copy','-bsf:v','h264_mp4toannexb','-f','h264','-'],capture_output=True,check=True).stdout
    for n,c,s in(('a.ts',['-c:a','aac'],'aac'),('b.mkv',['-c:a','flac'],'aac'),('c.mkv',['-c:a','ac3'],'ac3')):
        subprocess.run([FF,'-v','error',*v,'-c:v','libx264',*c,d/n],check=True);o=go('mp4',d/n,T);r=look(o);assert o==str((d/n).with_suffix('.mp4')) and f'Audio: {s}' in r and 'mov,mp4' in r,(o,r)
        assert len(raw(o))>1000 and raw(o)==raw(d/n) if n!='a.ts' else len(raw(o))>1000,n
    subprocess.run([FF,'-v','error',*v,'-c:v','mpeg2video','-c:a','aac',d/'m.mkv'],check=True);assert go('mp4',d/'m.mkv',T).startswith('ERR') and not (d/'m.mp4').exists() and not list(d.glob('.*'))
def live(W):
    out=W/'out';drop=W/'drop';H=W/'home';D=H/'Library/Application Support/FluxLocal'
    for p in(out,drop,D):p.mkdir(parents=True)
    def torrent(n,k):return b'd'+enc('info')+enc({'name':n,'length':9,'piece length':65536,'pieces':bytes([k])*20})+b'e'
    (drop/'old.torrent').write_bytes(torrent('old.bin',1));s=(drop/'old.torrent').stat()
    day=re.search(r'legalVersion="([\d-]+)"',(G/'Source/legal.swift').read_text())[1]
    (D/'state.plist').write_bytes(plistlib.dumps(dict(agreedTerms=day,extensionOffered=True,limit=8,watchSeen=[f'{drop}/old.torrent|{int(s.st_mtime)}|{s.st_size}'])))
    (D/'settings.json').write_text(json.dumps(dict(adaptive=True,sound=False,completed=False,clip=False,compact=False,autoClassify=False,retries=0,timeout=5,fragments=4,proxy='',exceptions='',skipped='',directory=str(out),extensions='zip',progressView='不显示',
        cli=True,whereFrom=True,finderTags=True,watch=str(drop),rules=[dict(host='via.example',proxy=f'http://127.0.0.1:{P}')])))
    def item(n,**k):return dict(dict(id=f'00000000-0000-4000-8000-{n:012d}',count=4,total=0,done=0,speed=0,state='等待中',queued=True,folder=out.as_uri()+'/'),**k)
    (D/'items.json').write_text(json.dumps([item(1,url='http://via.example/p.bin?key=hide',name='p.bin',referer='http://page.example/x?u=me'),item(2,url=U+'q.bin',name='q.bin')]))
    env=dict(HOME=str(H),CFFIXED_USER_HOME=str(H),PATH='/usr/bin:/bin');app=subprocess.Popen([A/'MacOS/DownloadManager'],env=env,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    def items():
        try:return json.loads((D/'items.json').read_text())
        except (ValueError,OSError):return []
    def wait(f,why,n=300):
        for _ in range(n):
            v=f()
            if v:return v
            time.sleep(.1)
        raise AssertionError((why,items()))
    done=lambda n:next((x for x in items() if x['name']==n and x.get('file')),None)
    try:
        wait(lambda:done('p.bin') and done('q.bin'),'没有下完');assert (out/'p.bin').read_bytes()==DATA==(out/'q.bin').read_bytes()
        v=[p for p in proxied if 'sums.example' not in p];assert v and all(p.startswith('http://via.example/') for p in v),v
        x=lambda f,k:plistlib.loads(bytes.fromhex(re.sub(r'\s','',subprocess.run(['xattr','-px','com.apple.metadata:'+k,f],capture_output=True,text=True).stdout)))
        wait(lambda:b'WhereFroms' in subprocess.run(['xattr',out/'p.bin'],capture_output=True).stdout,'没有来源',50);assert x(out/'p.bin','kMDItemWhereFroms')==['http://via.example/p.bin','http://page.example/x'];assert len(x(out/'p.bin','_kMDItemUserTags'))==1
        (drop/'new.torrent').write_bytes(torrent('new.bin',2));(drop/'junk.torrent').write_bytes(b'nope')
        (drop/'m.meta4').write_text(f'<metalink xmlns="urn:ietf:params:xml:ns:metalink"><file name="z.bin"><hash type="sha-256">{GOOD}</hash><url>{U}z.bin</url></file></metalink>')
        wait(lambda:done('z.bin') and any(i['name']=='new.bin' for i in items()),'没有读取监视的文件夹');time.sleep(4)
        n=[i['name'] for i in items()];assert sorted(n)==['new.bin','p.bin','q.bin','z.bin'],n;assert sorted(p.name for p in drop.iterdir())==['junk.torrent','m.meta4','new.torrent','old.torrent']
    finally:app.terminate();app.wait(15)
with tempfile.TemporaryDirectory(prefix='flux-mac-') as t:
    W=Path(os.path.realpath(t));errs=[]
    def guard(f,d):
        d.mkdir()
        try:f(d)
        except BaseException as e:import traceback;errs.append(traceback.format_exc()[-1500:])
    q=threading.Thread(target=guard,args=(tools,W/'t'));q.start();guard(live,W/'l');q.join()
    if errs:sys.exit('\n'.join(errs))
# 菜单栏图标的宽度要跟着百分比变，固定宽度会折成两行
assert 's.length=NSStatusItem.variableLength' in (Path(__file__).resolve().parents[1]/'Source/mac.swift').read_text()
print('PASS 校验值、签名、访达信息、改名移动、转 MP4、按网站代理和监视文件夹')
