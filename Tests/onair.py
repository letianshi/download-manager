# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
# Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""在隔离环境里启动 Download Manager：FLV 直播能录、录够就停；再试也没用的错误说清楚原因，也不反复重试；应用意外退出后不留下还在录的进程。只用本机服务器和临时文件夹。"""
import http.server,json,os,plistlib,re,shutil,subprocess,sys,tempfile,threading,time,urllib.parse as U
from pathlib import Path
G=Path(__file__).resolve().parents[1];A=G/'DownloadManager.app/Contents';FF=os.environ.get('FLUX_TEST_FFMPEG') or shutil.which('ffmpeg') or sys.exit('测试需要带 libx264 的 ffmpeg：brew install ffmpeg')
DATA=os.urandom(6<<20);air={}
class S(http.server.BaseHTTPRequestHandler):
    def log_message(*a):pass
    def handle(s):
        try:super().handle()
        except (BrokenPipeError,ConnectionResetError):pass
    def send(s,d,t='application/octet-stream',code=200,more={}):
        s.send_response(code);s.send_header('Content-Type',t);s.send_header('Content-Length',str(len(d)))
        for k,v in more.items():s.send_header(k,v)
        s.end_headers();s.wfile.write(d)
    def do_GET(s):
        p=U.urlsplit(s.path).path;r=s.headers.get('Range')
        # FLV 直播：不说总长度，一直发；普通 FLV 文件有长度
        if p.startswith('/live') and p.endswith('.flv'):
            s.send_response(200);s.send_header('Content-Type','video/x-flv');s.end_headers();d=(W/'www/v.flv').read_bytes();t=time.time()
            for i in range(0,len(d),4096):
                s.wfile.write(d[i:i+4096]);time.sleep(max(0,t+30*i/len(d)-time.time()))
            return
        if p=='/page':return s.send('<html><title>没有视频</title><p>文字</p></html>'.encode(),'text/html; charset=utf-8')
        # 空文件：常见服务器对 Range 请求返回 416，并带一页错误说明
        if p=='/empty.bin':return s.send(b'<h1>416</h1>','text/html',416,{'Content-Range':'bytes */0'}) if r else s.send(b'')
        # 只认整份下载、拒绝 Range 的服务器
        if p=='/whole.bin':return s.send(b'no range','text/plain',416) if r else s.send(DATA[:300000])
        if m:=re.fullmatch(r'/(air\w*)\.m3u8',p):
            x=air.get(m[1]);
            if not x or not x['on']:return s.send(b'',code=404)
            n=3+int(time.time()-x['at']);a=max(0,n-6);return s.send(('#EXTM3U\n#EXT-X-VERSION:3\n#EXT-X-TARGETDURATION:1\n#EXT-X-MEDIA-SEQUENCE:%d\n'%a+''.join(f'#EXTINF:1.0,\ns{i%14}.ts\n' for i in range(a,n))).encode(),'application/vnd.apple.mpegurl')
        f=W/'www'/p[1:]
        if f.is_file():return s.send(f.read_bytes(),'application/vnd.apple.mpegurl' if f.suffix=='.m3u8' else 'application/octet-stream')
        if not p.endswith('.bin'):return s.send(b'',code=404)
        m=re.match(r'bytes=(\d+)-(\d*)',r or '');a=int(m[1]) if m else 0;b=min(len(DATA),int(m[2])+1 if m and m[2] else len(DATA))
        s.send_response(206 if m else 200);s.send_header('ETag','"v"');s.send_header('Content-Length',str(b-a))
        if m:s.send_header('Content-Range',f'bytes {a}-{b-1}/{len(DATA)}')
        s.end_headers()
        for i in range(a,b,32768):s.wfile.write(DATA[i:min(b,i+32768)]);time.sleep(.04 if b-a>1 else 0)
srv=http.server.ThreadingHTTPServer(('127.0.0.1',0),S);threading.Thread(target=srv.serve_forever,daemon=True).start();B=f'http://127.0.0.1:{srv.server_port}/'
here=threading.local();ID='00000000-0000-4000-8000-%012d';O=lambda **k:dict({'from':'','to':'','lang':'','cover':False},**k)
def wait(f,why,n=300):
    for _ in range(n):
        if v:=f():return v
        time.sleep(.1)
    raise AssertionError(why,here.run.cli('list','--json').stdout[-2500:])
class Run:
    def __init__(s,name,items,prefs={},env={}):
        s.H=W/name;s.D=s.H/'Library/Application Support/FluxLocal';s.D.mkdir(parents=True);s.out=s.H/'out';s.out.mkdir()
        (s.D/'state.plist').write_bytes(plistlib.dumps(dict(agreedTerms=day,extensionOffered=True,limit=8)))
        (s.D/'settings.json').write_text(json.dumps(dict(dict(adaptive=True,sound=False,completed=False,clip=False,compact=False,autoClassify=False,retries=1,timeout=10,fragments=4,proxy='',exceptions='',skipped='',directory=str(s.out),extensions='zip',progressView='不显示',notify=False,cli=True),**prefs)))
        (s.D/'items.json').write_text(json.dumps([dict(dict(id=ID%i,name=f'{i}.bin',count=2,total=0,done=0,speed=0,state='等待中',queued=False,folder=s.out.as_uri()+'/'),**x) for i,x in enumerate(items,1)]));s.env=dict(HOME=str(s.H),CFFIXED_USER_HOME=str(s.H),PATH='/usr/bin:/bin',**env)
    def __enter__(s):here.run=s;s.p=subprocess.Popen([A/'MacOS/DownloadManager','-AppleLanguages','(zh-Hans)'],env=s.env,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL);wait(lambda:s.cli('list').returncode==0,'启动');return s
    def __exit__(s,*a):s.p.terminate();s.p.wait(20)
    def cli(s,*a):return subprocess.run([A/'Resources/dm',*map(str,a)],env=s.env,capture_output=True,text=True,timeout=60)
    def look(s):return {int(x['id'][-12:]):x for x in json.loads(s.cli('list','--json').stdout or '[]')}
def flv():
    "FLV 直播：录够就停，存成 MP4；有总长度的 FLV 照常当文件下"
    r=Run('flv',[dict(url=B+'live1.flv',name='直播.mp4',stream=True,options=O(stop=4)),dict(url=B+'v.flv',name='文件.flv')])
    with r:
        for i in(1,2):r.cli('resume',ID%i)
        x=wait(lambda:(x:=r.look()) and all(v['finished'] for v in x.values()) and x,'录完',400)
        t=subprocess.run([FF,'-nostdin','-hide_banner','-i',x[1]['path']],capture_output=True,text=True).stderr;d=re.search(r'Duration: 00:00:(\d+)',t);assert d and 3<=int(d[1])<=8 and 'h264' in t and 'aac' in t,t[-600:]
        assert Path(x[2]['path']).read_bytes()==(W/'www/v.flv').read_bytes()
def plain():
    "没有视频的网页、网站已删的文件：说清楚原因，不反复重试"
    r=Run('plain',[dict(url=B+'page',name='网页.mp4',stream=True,queued=True),dict(url=B+'gone.zip',name='没了.zip',queued=True)])
    with r:
        for i in(1,2):r.cli('resume',ID%i)
        x=wait(lambda:(x:=r.look()) and not any(v['active'] for v in x.values()) and all(v['state'] not in('等待中','连接中') for v in x.values()) and x,'停下',500)
        assert x[1]['state']=='没有在这个网页里找到视频' and x[2]['state']=='文件不存在',x
        # 引擎用的是系统信任的证书
        assert (r.D/'roots.pem').read_text().count('BEGIN CERTIFICATE')>50
        time.sleep(3);assert {i:v['state'] for i,v in r.look().items()}=={i:v['state'] for i,v in x.items()} and not any(v['waiting'] for v in r.look().values()),r.look()
def killed():
    "应用被强行结束：录制进程几秒内自己停下，已录的还在"
    r=Run('killed',[dict(url=B+'live2.flv',name='直播.mp4',stream=True)]);kids=lambda:[l for l in subprocess.run(['/bin/ps','-Ao','pid=,command='],capture_output=True,text=True).stdout.splitlines() if B+'live2.flv' in l and '/MacOS/ffmpeg' in l]
    r.__enter__()
    try:r.cli('resume',ID%1);wait(lambda:r.look()[1]['done']>50000,'开始录');assert kids()
    finally:r.p.kill();r.p.wait(20)
    t=time.time()
    while kids() and time.time()-t<15:time.sleep(.3)
    assert not kids(),kids();assert any(f.stat().st_size>50000 for f in (r.D/(ID%1)).glob('live-*'))
with tempfile.TemporaryDirectory(prefix='flux-onair-') as t:
    W=Path(os.path.realpath(t));www=W/'www';www.mkdir();day=re.search(r'legalVersion="([\d-]+)"',(G/'Source/legal.swift').read_text())[1]
    subprocess.run([FF,'-nostdin','-v','error','-y','-f','lavfi','-i','testsrc=s=320x180:r=25:d=30','-f','lavfi','-i','sine=d=30','-c:v','libx264','-g','25','-c:a','aac','-f','flv','v.flv'],check=True,cwd=www)
    want=sys.argv[1:];bad=[]
    def run(f):
        try:f();print('PASS',f.__doc__,flush=True)
        except BaseException as e:bad.append((f.__name__,repr(e)[:1600]))
    T=[threading.Thread(target=run,args=(f,)) for f in(flv,plain,killed) if not want or f.__name__ in want];[x.start() for x in T];[x.join() for x in T]
    if bad:sys.exit('\n'.join(map(str,bad)))
