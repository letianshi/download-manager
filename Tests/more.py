# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""在隔离环境里启动 Download Manager：直播录够就停、分文件、只留最近一段，几条音轨和字幕，用电池时暂停，自动上传，播放列表文件，批量保存标签页，订阅按时长筛选。只用本机服务器和临时文件夹。"""
import http.server,json,os,plistlib,re,shutil,subprocess,sys,tempfile,threading,time,urllib.parse as U
from pathlib import Path
G=Path(__file__).resolve().parents[1];A=G/'DownloadManager.app/Contents';FF=os.environ.get('FLUX_TEST_FFMPEG') or shutil.which('ffmpeg') or sys.exit('测试需要带 libx264 的 ffmpeg：brew install ffmpeg')
DATA=os.urandom(16<<20);born={};lock=threading.Lock();refuse=[0]
class S(http.server.BaseHTTPRequestHandler):
    def log_message(*a):pass
    def handle(s):
        try:super().handle()
        except (BrokenPipeError,ConnectionResetError):pass
    def send(s,d,t='application/octet-stream',code=200):
        m=re.match(r'bytes=(\d+)-(\d*)',s.headers.get('Range') or '');a=int(m[1]) if m else 0;b=min(len(d),int(m[2])+1 if m and m[2] else len(d))
        s.send_response(206 if m else code);s.send_header('ETag','"v"');s.send_header('Content-Type',t);s.send_header('Content-Length',str(b-a))
        if m:s.send_header('Content-Range',f'bytes {a}-{b-1}/{len(d)}')
        s.end_headers();slow=.03 if d is DATA and b-a>1 else 0
        for i in range(a,b,65536):s.wfile.write(d[i:min(b,i+65536)]);time.sleep(slow)
    def do_GET(s):
        p=U.urlsplit(s.path).path
        # 直播：每秒多一段，14 段后才结束
        if m:=re.fullmatch(r'/live(\d)\.m3u8',p):
            with lock:t=born.setdefault(m[1],time.time())
            n=min(14,3+int(time.time()-t));first=max(0,n-6);return s.send(('#EXTM3U\n#EXT-X-VERSION:3\n#EXT-X-TARGETDURATION:1\n#EXT-X-MEDIA-SEQUENCE:%d\n'%first+''.join(f'#EXTINF:1.0,\ns{i}.ts\n' for i in range(first,n))+('#EXT-X-ENDLIST\n' if n==14 else '')).encode(),'application/vnd.apple.mpegurl')
        if p=='/feed':return s.send(('<rss version="2.0" xmlns:i="x"><channel><title>P</title>'+''.join(f'<item><title>E{i}</title><guid>{i}</guid><i:duration>{d}</i:duration><enclosure url="{B}e{i}.mp3?{i}" type="audio/mpeg" length="9"/></item>' for i,d in((1,'30'),(2,'10:00'),(3,'2:00:00')))+'</channel></rss>').encode(),'application/rss+xml')
        f=W/'www'/p[1:]
        if f.is_file():return s.send(f.read_bytes(),'application/vnd.apple.mpegurl' if f.suffix=='.m3u8' else 'audio/mpeg' if f.suffix=='.mp3' else 'application/octet-stream')
        if p.endswith('.bin'):return s.send(DATA)
        s.send(b'',code=404)
    do_HEAD=do_GET
    # 最简单的 WebDAV
    def end(s,c):s.send_response(c);s.send_header('Content-Length','0');s.end_headers()
    def at(s,p):return W/'dav'/U.unquote(U.urlsplit(p).path).split('/dav',1)[-1].strip('/')
    def do_PROPFIND(s):s.end(207 if s.at(s.path).exists() else 404)
    def do_MKCOL(s):s.at(s.path).mkdir();s.end(201)
    def do_PUT(s):
        n=int(s.headers['Content-Length'])
        if refuse[0]>0:refuse[0]-=1;s.rfile.read(n);s.end(503);return
        s.at(s.path).write_bytes(s.rfile.read(n));s.end(201)
    def do_MOVE(s):s.at(s.path).rename(s.at(s.headers['Destination']));s.end(201)
    def do_DELETE(s):s.at(s.path).unlink(missing_ok=True);s.end(204)
srv=http.server.ThreadingHTTPServer(('127.0.0.1',0),S);threading.Thread(target=srv.serve_forever,daemon=True).start();B=f'http://127.0.0.1:{srv.server_port}/'
here=threading.local();ID='00000000-0000-4000-8000-%012d'
def wait(f,why,n=300):
    for _ in range(n):
        if v:=f():return v
        time.sleep(.1)
    raise AssertionError(why,here.run.cli('list','--json').stdout[-2500:])
class Run:
    def __init__(s,name,items,prefs={},env={},files={}):
        s.H=W/name;s.D=s.H/'Library/Application Support/FluxLocal';s.D.mkdir(parents=True);s.out=s.H/'out';s.out.mkdir()
        (s.D/'state.plist').write_bytes(plistlib.dumps(dict(agreedTerms=day,extensionOffered=True,limit=8)))
        (s.D/'settings.json').write_text(json.dumps(dict(dict(adaptive=True,sound=False,completed=False,clip=False,compact=False,autoClassify=False,retries=1,timeout=10,fragments=4,proxy='',exceptions='',skipped='',directory=str(s.out),extensions='zip',progressView='不显示',notify=False,cli=True),**prefs)))
        for n,x in files.items():(s.D/n).write_text(json.dumps(x))
        (s.D/'items.json').write_text(json.dumps([dict(dict(id=ID%i,name=f'{i}.bin',count=2,total=0,done=0,speed=0,state='等待中',queued=True,folder=s.out.as_uri()+'/'),**x) for i,x in enumerate(items,1)]));s.env=dict(HOME=str(s.H),CFFIXED_USER_HOME=str(s.H),PATH='/usr/bin:/bin',**env)
    def __enter__(s):here.run=s;s.p=subprocess.Popen([A/'MacOS/DownloadManager','-AppleLanguages','(zh-Hans)'],env=s.env,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL);wait(lambda:s.cli('list').returncode==0,'启动');return s
    def __exit__(s,*a):s.p.terminate();s.p.wait(20)
    def cli(s,*a):return subprocess.run([A/'Resources/dm',*map(str,a)],env=s.env,capture_output=True,text=True,timeout=60)
    def look(s):return {int(x['id'][-12:]) if x['id'].startswith('00000000') else x['name']:x for x in json.loads(s.cli('list','--json').stdout or '[]')}
    def saved(s):return json.loads((s.D/'items.json').read_text())
def about(f):return subprocess.run([FF,'-hide_banner','-i',f],capture_output=True,text=True).stderr
def long(f):h,m,x=re.search(r'Duration: (\d+):(\d+):([\d.]+)',about(f)).groups();return int(h)*3600+int(m)*60+float(x)
O=lambda **k:dict(dict({'from':'','to':''},lang='',cover=False),**k)
def live():
    "直播：录够就停、分成几个文件、只留最近一段"
    r=Run('live',[dict(url=B+'live1.m3u8',name='停.mp4',stream=True,options=O(stop=4)),dict(url=B+'live2.m3u8',name='分.mp4',stream=True,options=O(split=5)),dict(url=B+'live3.m3u8',name='留.mp4',stream=True,options=O(last=5))])
    with r:
        x=wait(lambda:(x:=r.look())[1]['finished'] and x,'录够就停',400);assert not x[2]['finished'],'别的还在录';n=long(x[1]['path']);assert 3<=n<=6.5,n
        x=wait(lambda:(x:=r.look()) and all(v['finished'] for v in x.values()) and x,'都录完',400);n=long(x[3]['path']);assert 4<=n<=8,('只留最近',n)
        d=Path(x[2]['path']);l=sorted(d.iterdir());assert d.is_dir() and d.name=='分' and [f.name for f in l]==[f'分 {i:02}.mp4' for i in range(1,len(l)+1)] and len(l) in(3,4) and abs(sum(map(long,l))-14)<2.5,[(f.name,long(f)) for f in l]
        assert all('Video: h264' in about(f) and 'Audio: aac' in about(f) for f in l)
def tracks():
    "一个视频留几条音轨和字幕"
    r=Run('tracks',[dict(url=B+'m.m3u8',name='1.mp4',stream=True,options=O(lang='en, zh',subs='en')),dict(url=B+'m.m3u8?2',name='2.mp4',stream=True,options=O(lang='all')),dict(url=B+'m.m3u8?3',name='3.mp4',stream=True,options=O(lang='zh'))])
    with r:x=wait(lambda:(x:=r.look()) and all(v['finished'] for v in x.values()) and x,'下载',500)
    a=[re.findall(r'Stream #0:\d+\S*?\((\w+)\)[^\n]*Audio',about(x[i]['path'])) for i in(1,2,3)];assert sorted(a[0])==['eng','zho'] and sorted(a[1])==['eng','fra','zho'] and len(a[2])==1,a;assert 'Subtitle: mov_text' in about(x[1]['path']) and 'Subtitle' not in about(x[2]['path'])
def power():
    "用电池时暂停，接上电源继续；用户说仍然下载就继续"
    f=W/'power.txt';f.write_text('ac 90');r=Run('power',[dict(url=B+'p.bin')],dict(battery=100),dict(FLUX_TEST_POWER=str(f)))
    with r:
        wait(lambda:r.look()[1]['done']>1<<20,'开始');f.write_text('battery 90');x=wait(lambda:(x:=r.look()[1]) and '电池' in x['state'] and not x['active'] and x,'暂停');time.sleep(1.5);assert r.look()[1]['done']==x['done'],'停着'
        f.write_text('ac 91');wait(lambda:r.look()[1]['finished'],'接上电源后下完',400)
    assert (r.out/'1.bin').read_bytes()==DATA
    f.write_text('battery 60');r=Run('power2',[dict(url=B+'p.bin')],dict(battery=50),dict(FLUX_TEST_POWER=str(f)))
    with r:wait(lambda:r.look()[1]['done']>1<<20,'电量够就不停');f.write_text('battery 40');wait(lambda:'电池' in r.look()[1]['state'],'电量低时停')
def upload():
    "下完自动上传；连不上时稍后再试；上次没传完的接着传；播放列表文件按原顺序"
    old=W/'old.mp4';old.write_bytes(b'z'*70000);refuse[0]=1;row=lambda i:dict(id=ID%99,title='我的列表',at=i)
    r=Run('upload',[dict(url=B+'a.bin',name='甲.mp3',row=row(2)),dict(url=B+'b.bin',name='乙.mp3',row=row(1)),dict(url=B+'c',name='old.mp4',state='已完成 · 正在上传 40%',file=old.as_uri(),queued=False,sent=False)],dict(depot=dict(url=B+'dav',user='',on=True)))
    with r:
        x=wait(lambda:(x:=r.look()) and all('已上传' in v['state'] for v in x.values()) and x,'都传完',500)
        for n in('甲.mp3','乙.mp3'):assert (W/'dav'/n).read_bytes()==DATA
        assert (W/'dav/old.mp4').read_bytes()==old.read_bytes() and len(list((W/'dav').iterdir()))==3 and refuse[0]==0
        t=(r.out/'我的列表.m3u8').read_text();assert t.startswith('#EXTM3U\n#PLAYLIST:我的列表\n') and [l for l in t.splitlines() if l[0]!='#']==['乙.mp3','甲.mp3'],t
    assert all(x['sent'] for x in r.saved())
def tabs():
    "一次保存的标签页直接排队、放进同一组；别的来源不能借此跳过确认"
    r=Run('tabs',[]);I=r.D/'Inbox';I.mkdir()
    def put(i,**k):t=I/f'{ID%i}.tmp';t.write_text(json.dumps(dict(dict(name=f'{i}.html',size=5,session=True,direct=True,force=True,quiet=True),**k)));t.rename(I/f'{ID%i}.json')
    with r:
        put(1,url='https://a.example/#flux-file-x1');put(2,url='https://b.example/#flux-file-x2');put(3,url='https://c.example/page.zip')
        x=wait(lambda:(x:=r.look()) and len(x)==3 and x,'收到');assert '确认' in x[3]['state'] and all('确认' not in x[i]['state'] for i in(1,2)),x
    s={int(x['id'][-12:]):x.get('set') for x in r.saved()};assert s[1]==s[2] and s[1].startswith('标签页 ') and not s.get(3),s
def feeds():
    "订阅只要合适长度的"
    f=dict(id=ID%7,url=B+'feed',title='P',words='',video=False,on=True,least=60,most=3600,seen=[],checked=0);r=Run('feeds',[],files={'feeds.json':[f]})
    with r:
        x=wait(lambda:(x:=r.look()) and x,'取到新内容');time.sleep(1.5);x=r.look();assert len(x)==1 and 'E2' in next(iter(x.values()))['name'],x
with tempfile.TemporaryDirectory(prefix='flux-more-') as t:
    W=Path(os.path.realpath(t));www=W/'www';www.mkdir();(W/'dav').mkdir();day=re.search(r'legalVersion="([^"]+)"',(G/'Source/legal.swift').read_text())[1]
    def ff(*a):subprocess.run([FF,'-nostdin','-v','error','-y',*map(str,a)],check=True,cwd=www)
    ff('-f','lavfi','-i','testsrc=s=320x180:r=25:d=14','-f','lavfi','-i','sine=d=14','-c:v','libx264','-g','25','-c:a','aac','-hls_time','1','-hls_list_size','0','-hls_segment_filename','s%d.ts','v.m3u8')
    ff('-f','lavfi','-i','testsrc=s=320x180:r=25:d=4','-c:v','libx264','-g','25','-hls_time','2','-hls_list_size','0','-hls_segment_filename','x%d.ts','video.m3u8')
    for i,l in enumerate(('en','fr','zh')):ff('-f','lavfi','-i',f'sine={300+i*200}:d=4','-c:a','aac','-hls_time','2','-hls_list_size','0','-hls_segment_filename',l+'%d.ts',l+'.m3u8');(www/f'{l}.vtt').write_text(f'WEBVTT\n\n00:00.500 --> 00:02.000\n{l} hello\n');(www/f'{l}-s.m3u8').write_text(f'#EXTM3U\n#EXT-X-TARGETDURATION:4\n#EXTINF:4,\n{l}.vtt\n#EXT-X-ENDLIST\n')
    (www/'m.m3u8').write_text('#EXTM3U\n'+''.join(f'#EXT-X-MEDIA:TYPE=AUDIO,GROUP-ID="a",NAME="{l}",LANGUAGE="{l}",DEFAULT={"YES" if l=="en" else "NO"},AUTOSELECT=YES,URI="{l}.m3u8"\n#EXT-X-MEDIA:TYPE=SUBTITLES,GROUP-ID="s",NAME="{l}",LANGUAGE="{l}",URI="{l}-s.m3u8"\n' for l in('en','fr','zh'))+'#EXT-X-STREAM-INF:BANDWIDTH=400000,RESOLUTION=320x180,CODECS="avc1.64000d,mp4a.40.2",AUDIO="a",SUBTITLES="s"\nvideo.m3u8\n')
    ff('-f','lavfi','-i','sine=d=2','e1.mp3');[shutil.copy(www/'e1.mp3',www/f'e{i}.mp3') for i in(2,3)]
    want=sys.argv[1:];bad=[]
    def run(f):
        try:f();print('PASS',f.__doc__,flush=True)
        except BaseException as e:bad.append((f.__name__,repr(e)[:3000]))
    T=[threading.Thread(target=run,args=(f,)) for f in(live,tracks,power,upload,tabs,feeds) if not want or f.__name__ in want];[x.start() for x in T];[x.join() for x in T]
    if bad:sys.exit('\n'.join(map(str,bad)))
