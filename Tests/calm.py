# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""在隔离环境里启动 Download Manager：别的应用用网时放慢、丢失的文件、按分类解压、坏压缩包、编号分段、PAC、Click'n'Load、网站换了新版、图集日期参数。只用本机服务器和临时文件夹。"""
import http.client,http.server,json,os,plistlib,re,shutil,subprocess,sys,tempfile,threading,time,zipfile
from base64 import b64encode
from pathlib import Path
from urllib.parse import quote_plus,urlsplit
G=Path(__file__).resolve().parents[1];A=G/'DownloadManager.app/Contents';FF=os.environ.get('FLUX_TEST_FFMPEG') or shutil.which('ffmpeg') or sys.exit('测试需要带 libx264 的 ffmpeg：brew install ffmpeg')
DATA=os.urandom(24<<20);tag=['"one"'];via=[];asked=[]
class S(http.server.BaseHTTPRequestHandler):
    def log_message(*a):pass
    def handle(s):
        try:super().handle()
        except (BrokenPipeError,ConnectionResetError):pass
    def do_GET(s):
        u=urlsplit(s.path);p=u.path;f=W/'www'/p[1:]
        if u.hostname:via.append(s.path)
        asked.append(p)
        if p=='/p.pac':d=("function FindProxyForURL(u,h){return h=='files.test'?'PROXY 127.0.0.1:%d':'DIRECT'}"%srv.server_port).encode()
        elif f.is_file():d=f.read_bytes()
        elif p.endswith('.bin'):d=DATA
        else:s.send_response(404);s.send_header('Content-Length','0');s.end_headers();return
        m=re.match(r'bytes=(\d+)-(\d*)',s.headers.get('Range') or '');a=int(m[1]) if m else 0;b=min(len(d),int(m[2])+1 if m and m[2] else len(d))
        s.send_response(206 if m else 200);s.send_header('ETag',tag[0]);s.send_header('Content-Type','application/octet-stream');s.send_header('Content-Length',str(b-a))
        if m:s.send_header('Content-Range',f'bytes {a}-{b-1}/{len(d)}')
        s.end_headers()
        for i in range(a,b,65536):s.wfile.write(d[i:min(b,i+65536)]);time.sleep(.04 if p.endswith('.bin') and b-a>1 else 0)
srv=http.server.ThreadingHTTPServer(('127.0.0.1',0),S);threading.Thread(target=srv.serve_forever,daemon=True).start();U=f'http://127.0.0.1:{srv.server_port}/'
def wait(f,why,n=300):
    for _ in range(n):
        if v:=f():return v
        time.sleep(.1)
    raise AssertionError(why,here.cli('list').stdout)
class Run:
    def __init__(s,name,items,prefs={},env={}):
        s.H=W/name;s.D=s.H/'Library/Application Support/FluxLocal';(s.D/'Backups').mkdir(parents=True);s.out=s.H/'out';s.out.mkdir()
        (s.D/'state.plist').write_bytes(plistlib.dumps(dict(agreedTerms=day,extensionOffered=True,limit=8)))
        (s.D/'settings.json').write_text(json.dumps(dict(dict(adaptive=True,sound=False,completed=False,clip=False,compact=False,autoClassify=False,retries=1,timeout=10,fragments=4,proxy='',exceptions='',skipped='',directory=str(s.out),extensions='zip',progressView='none',notify=False,cli=True),**prefs)))
        (s.D/'items.json').write_text(json.dumps([s.item(**x) for x in items]));s.env=dict(HOME=str(s.H),CFFIXED_USER_HOME=str(s.H),PATH='/usr/bin:/bin',**env)
    def item(s,i,u,**k):return dict(dict(id=ID%i,url=u,name=f'{i}.bin',count=2,total=0,done=0,speed=0,state='等待中',queued=True,folder=s.out.as_uri()+'/'),**k)
    def __enter__(s):global here;here=s;s.p=subprocess.Popen([A/'MacOS/DownloadManager','-AppleLanguages','(zh-Hans)'],env=s.env,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL);wait(lambda:s.cli('list').returncode==0,'启动');return s
    def __exit__(s,*a):s.p.terminate();s.p.wait(20)
    def cli(s,*a):return subprocess.run([A/'Resources/dm',*map(str,a)],env=s.env,capture_output=True,text=True,timeout=60)
    def look(s):return {int(x['id'][-12:]) if x['id'].startswith('00000000') else x['name']:x for x in json.loads(s.cli('list','--json').stdout or '{}')}
    def saved(s):return {int(x['id'][-12:]):x for x in json.loads((s.D/'items.json').read_text())}
ID='00000000-0000-4000-8000-%012d'
def calm():
    "别的应用用网时放慢，空下来恢复；多连接和单连接（curl）都要"
    who=W/'others';who.write_text('0')
    r=Run('a',[dict(i=1,u=U+'1.bin'),dict(i=2,u=U+'2.bin',count=1)],{'yield':True},dict(FLUX_TEST_OTHERS=str(who)))
    def speed(n=3):
        a={k:x['done'] for k,x in r.look().items()};t=time.time();time.sleep(n);b=r.look();return {k:(b[k]['done']-a[k])/(time.time()-t) for k in a}
    with r:
        wait(lambda:all(x['done']>1<<19 for x in r.look().values()),'都在下载');who.write_text('9000000')
        wait(lambda:list(r.D.rglob('pace')),'开始让出',80);time.sleep(1);v=speed();assert all(0<x<900_000 for x in v.values()),v;assert all(x['active'] for x in r.look().values())
        who.write_text('0');wait(lambda:not list(r.D.rglob('pace')),'恢复',100);v=speed(1);wait(lambda:all(x['finished'] for x in r.look().values()),'完成',500)
        for i in(1,2):assert (r.out/f'{i}.bin').read_bytes()==DATA,i
def files():
    "丢失、解压、坏压缩包、换了新版"
    with zipfile.ZipFile(W/'www/good.zip','w') as z:z.writestr('in.txt','hello'*999)
    b=bytearray((W/'www/good.zip').read_bytes());b[60]^=255;(W/'www/bad.zip').write_bytes(b);(W/'www/doc.dat').write_bytes(b'x'*5000)
    r=Run('b',[dict(i=1,u=U+'good.zip',name='good.zip'),dict(i=2,u=U+'bad.zip',name='bad.zip'),dict(i=3,u=U+'doc.dat',name='doc.dat',watch=True),dict(i=4,u='http://127.0.0.1:9/x',name='far.bin',state='已完成',file='file:///Volumes/no%20such%20disk/far.bin')],dict(after={'压缩文件':'unpack'}))
    with r:
        wait(lambda:all(x['finished'] for x in r.look().values()),'完成');wait(lambda:list(r.out.rglob('in.txt')),'按分类解压');x=wait(lambda:(x:=r.look()) and '损坏' in x[2]['state'] and x,'坏压缩包要说明');assert '损坏' not in x[1]['state'] and len(list(r.out.rglob('in.txt')))==1,x
        assert '位置' not in x[4]['state'],('没插硬盘不算丢失',x[4]);time.sleep(4);assert '新版本' not in r.look()[3]['state'],'没变化不提醒';n=asked.count('/doc.dat');assert n>=3
        tag[0]='"two"';(W/'www/doc.dat').write_bytes(b'y'*6000);wait(lambda:'新版本' in r.look()[3]['state'],'有新版');assert (r.out/'doc.dat').read_bytes()==b'x'*5000,'只提醒，不改动文件'
        (r.out/'doc.dat').rename(r.out/'moved');wait(lambda:'不在原来的位置' in r.look()[3]['state'],'丢失');(r.out/'moved').rename(r.out/'doc.dat');wait(lambda:'新版本' in r.look()[3]['state'],'放回来就恢复')
def paper():
    "保存的网页转成 PDF：长网页分页，不联网，原来的网页文件换掉"
    page=lambda n:('<!doctype html><meta charset=utf-8><style>div{height:500px;font:20px sans-serif}</style><img src="'+U+'leak.png"><script>document.title="x"</script>'+''.join(f'<div>第 {i} 段 word{i}</div>' for i in range(n))).encode()
    (W/'www/s.html').write_bytes(page(3));(W/'www/l.html').write_bytes(page(60));asked.clear()
    r=Run('p',[dict(i=1,u=U+'s.html',name='短.html',pdf=True),dict(i=2,u=U+'l.html',name='long.html',pdf=True)])
    with r:x=wait(lambda:(x:=r.look()) and all(x[i]['finished'] and x[i]['name'].endswith('.pdf') and x[i]['state']=='已完成' for i in(1,2)) and x,'转换')
    a,b=(r.out/'短.pdf').read_bytes(),(r.out/'long.pdf').read_bytes();assert a[:4]==b[:4]==b'%PDF' and not list(r.out.glob('*.html')) and '/leak.png' not in asked,asked
    n=lambda f:subprocess.run(['osascript','-l','JavaScript','-e',f'ObjC.import("Quartz");const d=$.PDFDocument.alloc.initWithURL($.NSURL.fileURLWithPath("{f}"));d.pageCount+" "+(d.string.js.includes("word{59 if "long" in str(f) else 2}")?1:0)'],capture_output=True,text=True).stdout.split()
    a,b=n(r.out/"短.pdf"),n(r.out/"long.pdf");assert a==["1","1"] and b==["3","1"],(a,b)
def parts():
    "编号分段：普通、独立 MP4、带开头文件；中间缺一段要报错"
    q=lambda *a:subprocess.run([FF,'-v','error','-nostdin','-y',*map(str,a)],cwd=W/'www',check=True)
    q('-f','lavfi','-i','testsrc=size=320x180:rate=25:duration=30','-f','lavfi','-i','sine=duration=30','-c:v','libx264','-g','25','-pix_fmt','yuv420p','-c:a','aac','-shortest','v.mp4')
    q('-i','v.mp4','-c','copy','-f','hls','-hls_time','1','-hls_list_size','0','-hls_segment_filename','t%03d.ts','t.m3u8');q('-i','v.mp4','-c','copy','-f','hls','-hls_time','1','-hls_list_size','0','-hls_segment_type','fmp4','-hls_segment_filename','f%d.m4s','-hls_fmp4_init_filename','init.mp4','f.m3u8')
    q('-i','v.mp4','-c','copy','-f','segment','-segment_time','5','-reset_timestamps','1','w%d.mp4');shutil.copy(W/'www/t000.ts',W/'www/h0.ts');shutil.copy(W/'www/t002.ts',W/'www/h2.ts')
    def c(i,pat,first=None):return dict(i=i,u=U+'x',name=f'{i}.mp4',parts=dict(dict(pattern=U+pat),**({'first':U+first} if first else {})))
    r=Run('c',[c(1,'t[000-400].ts'),c(2,'w[0-40].mp4'),c(3,'f[0-99].m4s','init.mp4'),c(4,'f[0-99].m4s'),c(5,'h[0-9].ts'),c(6,'none[1-50].ts')])
    asked.clear()
    with r:
        wait(lambda:all((x:=r.look())[i]['finished'] for i in(1,2,3)) and not any(x[i]['active'] or x[i]['waiting'] for i in(4,5,6)),'合成',500);x=r.look()
        for i in(1,2,3):
            o=subprocess.run([FF,'-hide_banner','-i',r.out/f'{i}.mp4','-f','null','-'],capture_output=True,text=True).stderr;m=re.search(r'Duration: 00:00:(\d+\.\d+)',o);assert m and 29<=float(m[1])<=31 and 'Video: h264' in o and 'Audio: aac' in o,(i,o[-900:])
            n=re.findall(r'frame=\s*(\d+)',o)[-1];assert 745<=int(n)<=755,(i,n)
        assert not any(x[i]['finished'] for i in(4,5,6)) and 'init' in x[4]['state'],x;n=[int(p[2:5]) for p in asked if re.fullmatch(r'/t\d{3}\.ts',p)];assert n and max(n)<72,('到头就停',len(n),max(n))  # 每批 24 个，第三批全都没有就停；忙时会重试，不看总数
def pac():
    "PAC：按网址选代理；读不到脚本时不能直接连接"
    via.clear();r=Run('d',[dict(i=1,u='http://files.test/doc.dat'),dict(i=2,u=U+'doc.dat')],dict(pac=U+'p.pac'));(W/'www/doc.dat').write_bytes(b'z'*7000)
    with r:wait(lambda:all(x['finished'] for x in r.look().values()),'经代理完成')
    assert via and all(x.startswith('http://files.test/') for x in via),via;assert (r.out/'1.bin').read_bytes()==b'z'*7000
    asked.clear();r=Run('e',[dict(i=1,u=U+'doc.dat')],dict(pac=U+'gone.pac'))
    with r:x=wait(lambda:(x:=r.look()[1]) and not x['active'] and '代理' in x['state'] and x,'要说明原因');assert '/doc.dat' not in asked and not x['finished']
def click():
    "Click'n'Load：只在本机、只列出不下载、别的域名和坏内容不理"
    r=Run('f',[],dict(click=True));key='31323334353637383930393837363534'
    def ask(m,p,b=None,host='127.0.0.1:9666',**h):
        c=http.client.HTTPConnection('127.0.0.1',9666,timeout=10);c.putrequest(m,p,skip_host=True);c.putheader('Host',host)
        for k,v in h.items():c.putheader(k,v)
        if b is not None:c.putheader('Content-Length',str(len(b)))
        c.endheaders(b);q=c.getresponse();return q.status,q.read().decode()
    with r:
        def up():
            try:return ask('GET','/jdcheck.js')
            except OSError:return None
        s,b=wait(up,'9666');assert s==200 and 'jdownloader=true' in b;assert ask('GET','/flash/')[1].startswith('JDownloader');assert ask('GET','/flash/',host='evil.example')[0]==404 and ask('GET','/x')[0]==404
        assert ask('POST','/flash/add',b'urls=file%3A%2F%2F%2Fetc%2Fpasswd')[0]==400 and ask('POST','/flash/addcrypted2',b'jk=alert(1)&crypted=AAAA')[0]==400
        enc=subprocess.run(['openssl','enc','-aes-128-cbc','-K',key,'-iv',key,'-nopad'],input=(U+'doc.dat\r\n'+U+'1.bin').encode().ljust(96,b'\0'),capture_output=True,check=True).stdout
        body=('package=My+set&passwords=pw&source=https%3A%2F%2Fsite.example%2Fpage&jk='+quote_plus("function f(){ return '%s';}"%key)+'&crypted='+quote_plus(b64encode(enc).decode())).encode()
        s,b=ask('POST','/flash/addcrypted2',body);assert s==200 and b.startswith('success'),(s,b);s,b=ask('POST','/flash/add',b'urls='+quote_plus(U+'2.bin').encode());assert s==400,'已经开着页面时不打断'
        time.sleep(1.5);assert r.look()=={},'确认之前不下载'
    r=Run('g',[]);
    with r:
        time.sleep(1)
        try:ask('GET','/jdcheck.js');raise AssertionError('默认应关闭')
        except OSError:pass
with tempfile.TemporaryDirectory(prefix='flux-calm-') as t:
    W=Path(t).resolve();(W/'www').mkdir();day=re.search(r'legalVersion="([^"]+)"',(G/'Source/legal.swift').read_text())[1]
    want=sys.argv[1:];bad=[]
    for f in(calm,files,paper,parts,pac,click):
        if want and f.__name__ not in want:continue
        try:f();print('PASS',f.__doc__,flush=True)
        except BaseException as e:bad.append((f.__name__,repr(e)[:3000]))
    if bad:sys.exit('\n'.join(map(str,bad)))
