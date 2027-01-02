# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""在隔离环境里启动 Download Manager：扩展里看进度、暂停和继续，不留记录的下载，在电视和平板上看（WebDAV），直播从头录，按网页标题命名，BT 的屏蔽名单和手动连接对象。只用本机服务器和临时目录。"""
import base64,datetime,hashlib,http.client,http.server,json,os,plistlib,re,select,shutil,socket,struct,subprocess,sys,tempfile,threading,time,urllib.parse as U
import xml.etree.ElementTree as X
from pathlib import Path
G=Path(__file__).resolve().parents[1];A=G/'DownloadManager.app/Contents';FF=os.environ.get('FLUX_TEST_FFMPEG') or shutil.which('ffmpeg') or sys.exit('测试需要带 libx264 的 ffmpeg：brew install ffmpeg')
DATA=os.urandom(24<<20);born={}
class S(http.server.BaseHTTPRequestHandler):
    def log_message(*a):pass
    def handle(s):
        try:super().handle()
        except (BrokenPipeError,ConnectionResetError):pass
    def do_GET(s):
        p=U.urlsplit(s.path).path;d=None;t='application/octet-stream'
        if p in('/dvr.m3u8','/now.m3u8'):
            n=min(18,10+int(time.time()-born.setdefault(p,time.time())));d=('#EXTM3U\n#EXT-X-TARGETDURATION:1\n#EXT-X-MEDIA-SEQUENCE:0\n'+''.join(f'#EXTINF:1.0,\ns{i}.ts\n' for i in range(n))+('#EXT-X-ENDLIST\n' if n==18 else '')).encode();t='application/vnd.apple.mpegurl'
        elif p in('/watch','/blank'):d=('<html><head><title>海浪: 第 1/2 集</title></head><body>'+('<video src="/clip.mp4"></video>' if p=='/watch' else 'text')+'</body></html>').encode();t='text/html; charset=utf-8'
        elif (W/'www'/p[1:]).is_file():d=(W/'www'/p[1:]).read_bytes()
        elif p.endswith('.bin'):d=DATA
        if d is None:s.send_response(404);s.send_header('Content-Length','0');s.end_headers();return
        m=re.match(r'bytes=(\d+)-(\d*)',s.headers.get('Range') or '');a=int(m[1]) if m else 0;b=min(len(d),int(m[2])+1 if m and m[2] else len(d))
        s.send_response(206 if m else 200);s.send_header('ETag','"v"');s.send_header('Content-Type',t);s.send_header('Content-Length',str(b-a))
        if m:s.send_header('Content-Range',f'bytes {a}-{b-1}/{len(d)}')
        s.end_headers()
        for i in range(a,b,65536):s.wfile.write(d[i:min(b,i+65536)]);time.sleep(.05 if d is DATA and b-a>1 else 0)
    do_HEAD=do_GET
srv=http.server.ThreadingHTTPServer(('127.0.0.1',0),S);srv.daemon_threads=True;threading.Thread(target=srv.serve_forever,daemon=True).start();B=f'http://127.0.0.1:{srv.server_port}/'
ID='00000000-0000-4000-8000-%012d'
def wait(f,why,n=300):
    for _ in range(n):
        if v:=f():return v
        time.sleep(.1)
    raise AssertionError(why)
def spare():
    with socket.socket() as s:s.bind(('127.0.0.1',0));return s.getsockname()[1]
class Run:
    def __init__(s,name,items,prefs={},env={}):
        s.H=W/name;s.D=s.H/'Library/Application Support/FluxLocal';s.D.mkdir(parents=True);s.out=s.H/'out';s.out.mkdir()
        (s.D/'state.plist').write_bytes(plistlib.dumps(dict(agreedTerms=day,extensionOffered=True,limit=8)))
        (s.D/'settings.json').write_text(json.dumps(dict(dict(adaptive=True,sound=False,completed=False,clip=False,compact=False,autoClassify=False,retries=1,timeout=10,fragments=4,proxy='',exceptions='',skipped='',directory=str(s.out),extensions='zip',progressView='不显示',notify=False,cli=True),**prefs)))
        (s.D/'items.json').write_text(json.dumps([dict(dict(id=ID%i,name=f'{i}.bin',count=2,total=0,done=0,speed=0,state='等待中',queued=True,folder=s.out.as_uri()+'/'),**x) for i,x in enumerate(items,1)]));s.env=dict(HOME=str(s.H),CFFIXED_USER_HOME=str(s.H),PATH='/usr/bin:/bin',**env)
    def __enter__(s):s.p=subprocess.Popen([A/'MacOS/DownloadManager','-AppleLanguages','(zh-Hans)'],env=s.env,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL);wait(lambda:s.cli('list').returncode==0,'启动');return s
    def __exit__(s,*a):s.p.terminate();s.p.wait(20)
    def cli(s,*a):return subprocess.run([A/'Resources/dm',*map(str,a)],env=s.env,capture_output=True,text=True,timeout=60)
    def look(s):return {int(x['id'][-12:]):x for x in json.loads(s.cli('list','--json').stdout or '[]') if x['id'].startswith('00000000')}
    def saved(s):return json.loads((s.D/'items.json').read_text())
class Host:
    "扩展和应用之间的小程序"
    def __init__(s,home):s.p=subprocess.Popen([A/'Resources/python/bin/python3','-I','-B',A/'Resources/bridge.py'],env=dict(HOME=str(home),PATH='/usr/bin:/bin'),stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.DEVNULL);s.say(watch=True)
    def say(s,**k):b=json.dumps(k).encode();s.p.stdin.write(struct.pack('<I',len(b))+b);s.p.stdin.flush()
    def read(s,limit=8):
        if not select.select([s.p.stdout],[],[],limit)[0]:raise AssertionError('没有回答')
        return json.loads(s.p.stdout.read(struct.unpack('<I',s.p.stdout.read(4))[0]))
    def until(s,f,why):
        t=time.time()
        while time.time()-t<15:
            m=s.read()
            if f(m):return m
        raise AssertionError(why,m)
    def close(s):s.p.stdin.close();assert s.p.wait(5)==0
def glance():
    "扩展里看进度、暂停、继续；窗口关掉后不留文件，应用没开时不会被打开"
    home=W/'none';home.mkdir();h=Host(home);assert h.read()=={'status':'idle'};h.close()
    r=Run('glance',[dict(url=B+'a.bin',speedLimit=1),dict(url=B+'b.bin',state='已暂停',queued=False)])
    with r:
        I=r.D/'Inbox';I.mkdir(exist_ok=True);t=I/'3.tmp';t.write_text(json.dumps(dict(url='https://c.example/p.zip',name='p.zip',size=5)));t.rename(I/f'{ID%3}.json');wait(lambda:any('确认' in x['state'] for x in r.look().values()),'等确认');h=Host(r.H);m=h.until(lambda m:m['status']=='now' and m['tasks'] and m['tasks'][0]['done']>0,'看到进度');assert len(m['tasks'])==2 and m['tasks'][0]['id']==ID%1 and m['tasks'][0]['busy'] and not m['tasks'][1]['busy'] and m['more']==0,m
        assert (r.D/'now.json').stat().st_mode&0o77==0;h.say(act='pause',id=ID%1);h.until(lambda m:m['status']=='now' and not any(t['busy'] for t in m['tasks']),'暂停');h.say(act='resume',id=ID%2);h.until(lambda m:any(t['busy'] and t['id']==ID%2 for t in m['tasks']),'继续')
        h.say(act='remove',id=ID%2);h.say(act='pause',id='../../x');h.say(act='resume',id=ID%3);time.sleep(1.5);x=r.look();assert not x[3]['active'] and '确认' in x[3]['state'] and len(x)==3 and not list((r.D/'Inbox').glob('*.act'))
        h.close();wait(lambda:not (r.D/'now.json').exists() and not (r.D/'look').exists(),'关掉后删掉',90)
def hush():
    "不留记录的下载：文件在，列表、统计、备份里都没有"
    r=Run('hush',[dict(url=B+'e1.mp3',name='私.mp3',hush=True),dict(url=B+'e1.mp3?2',name='公.mp3')],dict(whereFrom=True))
    with r:
        wait(lambda:len(r.saved())==1,'从列表里拿掉');assert r.saved()[0]['name']=='公.mp3' and (r.out/'私.mp3').read_bytes()==(W/'www/e1.mp3').read_bytes()
        t=json.loads((r.D/'stats.json').read_text());assert '私' not in json.dumps(t,ensure_ascii=False) and sum(d['files'] if isinstance(d,dict) and 'files' in d else 0 for d in (t.get('days') or {}).values()) in(0,1),t
    a=lambda n:subprocess.run(['xattr',r.out/n],capture_output=True,text=True).stdout;assert 'WhereFroms' not in a('私.mp3') and 'WhereFroms' in a('公.mp3') and 'quarantine' in a('私.mp3')
    for f in r.D.rglob('*'):assert not f.is_file() or '私.mp3'.encode() not in f.read_bytes() and b'\\u79c1' not in f.read_bytes(),f
def shelf():
    "电视和平板：要密码、只读、只有视频和音乐，拖动进度也行；换成关闭就连不上"
    port=spare();o=W/'media';o.mkdir();(o/'电影 #1.mp4').write_bytes(DATA[:3<<20]);(o/'电影 #1.zh.srt').write_text('1\n00:00:01,000 --> 00:00:02,000\n你好\n');(o/'密.pdf').write_text('x');(o/'集').mkdir();(o/'集/01.mp4').write_bytes(b'one');(o/'集/备注.txt').write_text('x');(o/'集/out.mp4').symlink_to(o/'密.pdf');(o/'b').mkdir();(o/'b/电影 #1.mp4').write_bytes(b'two');(o/'歌.mp3').write_bytes(b'song');(o/'藏.mp4').write_bytes(b'h')
    done=lambda f,**k:dict(dict(url=B+U.quote(f)+'?x',name=Path(f).name,state='已完成',queued=False,file=(o/f).as_uri()),**k)
    r=Run('shelf',[done('电影 #1.mp4'),done('b/电影 #1.mp4'),done('密.pdf'),done('歌.mp3'),done('集',category='视频'),done('藏.mp4',hush=True)],dict(shelf=True),dict(FLUX_TEST_SHELF=str(port)))
    def ask(m,p,auth=True,**h):
        c=http.client.HTTPConnection('127.0.0.1',port,timeout=2 if auth is None else 8);word=json.loads((r.D/'shelf.json').read_text())['password'] if auth is True else auth
        if auth:h['Authorization']='Basic '+base64.b64encode(f'dm:{word}'.encode()).decode()
        c.request(m,p,b'<x/>' if m=='PROPFIND' else None,{k.replace('_','-'):v for k,v in h.items()});a=c.getresponse();return a.status,a.read(),a.headers
    def ls(p):
        s,b,_=ask('PROPFIND',p,Depth='1');assert s==207,(p,s);D='{DAV:}';return [(U.unquote(e.findtext(D+'href')),e.find(f'.//{D}collection') is not None,e.findtext(f'.//{D}getcontentlength')) for e in X.fromstring(b).iter(D+'response')]
    # 打开时端口正被别的程序占着：放开以后要自己恢复
    hog=socket.socket();hog.bind(('',port));hog.listen(1);threading.Timer(4,hog.close).start()
    with r:
        def up():
            try:return ask('GET','/',auth=None)[0]==401
            except (OSError,ValueError,http.client.HTTPException):return False
        while hog.fileno()>=0:time.sleep(.1)
        wait(up,'开始服务',100);assert (r.D/'shelf.json').stat().st_mode&0o77==0
        s,b,h=ask('PROPFIND','/',auth=None);assert s==401 and h['WWW-Authenticate'].startswith('Basic');assert ask('GET','/',auth='wrong')[0]==401
        s,b,h=ask('OPTIONS','/');assert s==200 and h['DAV']=='1' and 'PUT' not in h['Allow']
        for m in('PUT','DELETE','MOVE','MKCOL','PROPPATCH','LOCK','POST'):assert ask(m,'/%E8%A7%86%E9%A2%91/x')[0]==405,m
        assert ls('/')==[('/',True,None),('/视频/',True,None),('/音乐/',True,None)],ls('/')
        l=ls(U.quote('/视频/'));assert l==[('/视频/',True,None),('/视频/电影 #1.mp4',False,str(3<<20)),('/视频/电影 #1.zh.srt',False,str((o/'电影 #1.zh.srt').stat().st_size)),('/视频/电影 #1 (2).mp4',False,'3'),('/视频/集/',True,None)],l
        assert ls(U.quote('/视频/集/'))==[('/视频/集/',True,None),('/视频/集/01.mp4',False,'3')],ls(U.quote('/视频/集/'))
        f=U.quote('/视频/电影 #1.mp4');s,b,h=ask('GET',f);assert s==200 and b==DATA[:3<<20] and h['Content-Type']=='video/mp4';s,b,h=ask('GET',f,Range='bytes=1000000-1000009');assert s==206 and b==DATA[1000000:1000010];s,b,h=ask('HEAD',f);assert s==200 and b==b'' and h['Content-Length']==str(3<<20)
        assert ask('GET',U.quote('/视频/集/01.mp4'))[1]==b'one' and ask('GET',U.quote('/音乐/歌.mp3'))[1]==b'song' and ask('GET',f,Range='bytes=99999999-')[0]==416
        # 范围写到最大值时要照常回答，应用不能退出
        s,b,h=ask('GET',f,Range='bytes=3145000-9223372036854775807');assert s==206 and b==DATA[3145000:3<<20],s
        for p in('/视频/密.pdf','/视频/藏.mp4','/常规','/视频/集/备注.txt','/视频/集/out.mp4','/视频/../../etc/passwd','/视频/集/..%2f..%2f密.pdf','/视频/集/%2e%2e/密.pdf'):assert ask('GET',U.quote(p,safe='/%'))[0]==404,p
        assert '集'.encode() in ask('GET',U.quote('/视频/'))[1]
        one=subprocess.run([A/'Resources/python/bin/python3','-c','pass']);assert one.returncode==0
    r=Run('shut',[],{},dict(FLUX_TEST_SHELF=str(port)))
    with r:time.sleep(1);assert socket.socket().connect_ex(('127.0.0.1',port)),'默认不开'
def begin():
    "直播从头录：网站留着的内容都录下来；不选时从现在开始"
    o=lambda **k:dict(dict({'from':'','to':''},lang='',cover=False),**k);r=Run('begin',[dict(url=B+'dvr.m3u8',name='头.mp4',stream=True,options=o(start=True)),dict(url=B+'now.m3u8',name='今.mp4',stream=True)])
    with r:x=wait(lambda:(x:=r.look()) and all(v['finished'] for v in x.values()) and x,'录完',450)
    def long(f):h,m,s=re.search(r'Duration: (\d+):(\d+):([\d.]+)',subprocess.run([FF,'-hide_banner','-i',f],capture_output=True,text=True).stderr).groups();return int(h)*3600+int(m)*60+float(s)
    a,b=long(x[1]['path']),long(x[2]['path']);assert abs(a-18)<.8 and 8<b<14,(a,b)
def title():
    "粘贴视频网页：自动用网页标题命名，自己起的名字不变；网页里没有视频时说清楚"
    r=Run('title',[dict(url=B+'watch',name='watch.mp4',stream=True),dict(url=B+'watch?2',name='我的.mp4',stream=True),dict(url=B+'blank',name='blank.mp4',stream=True)])
    with r:
        x=wait(lambda:(x:=r.look()) and x[1]['finished'] and x[2]['finished'] and '没有在这个网页里找到视频' in x[3]['state'] and x,'都有结果',400)
    n=[Path(x[i]['path']).name for i in(1,2)];assert n[0].startswith('海浪') and n[0].endswith('集.mp4') and '/' not in n[0] and n[1]=='我的.mp4' and x[1]['name']==n[0],(n,x[1]['name'])
def dash():
    "DASH 直播从头录：取回看窗口里的全部分段"
    d=W/'www/d';d.mkdir();subprocess.run([FF,'-nostdin','-v','error','-y','-f','lavfi','-i','testsrc=s=160x90:r=10:d=12','-c:v','libx264','-g','10','-seg_duration','1','-use_template','1','-use_timeline','0','-f','dash',d/'x.mpd'],check=True)
    raw=(d/'x.mpd').read_text();t0=datetime.datetime.now(datetime.timezone.utc)-datetime.timedelta(seconds=12);live=re.sub(r'mediaPresentationDuration="[^"]*"','',raw).replace('type="static"','type="dynamic" availabilityStartTime="%s" minimumUpdatePeriod="PT1S" timeShiftBufferDepth="PT60S"'%t0.isoformat())
    (d/'live.mpd').write_text(live);out={}
    def go(n,**k):
        w=W/n;w.mkdir();p=subprocess.Popen([A/'Resources/python/bin/python3','-I','-B',A/'Resources/dashlive.py'],stdin=subprocess.PIPE);p.stdin.write((json.dumps(dict(url=B+'d/live.mpd',dir=str(w),ffmpeg=str(A/'MacOS/ffmpeg'),**k))+'\n').encode());p.stdin.close()
        time.sleep(3.5);p.send_signal(2);assert p.wait(20)==0;f=list(w.glob('live-*.mkv'));h=subprocess.run([FF,'-hide_banner','-i',f[0]],capture_output=True,text=True).stderr;out[n]=float(re.search(r'Duration: 00:00:([\d.]+)',h)[1])
    T=[threading.Thread(target=go,args=('head',),kwargs=dict(start=True)),threading.Thread(target=go,args=('tail',))];[t.start() for t in T];[t.join() for t in T];assert out['head']>10.5 and out['tail']<5,out
def enc(x):
    if isinstance(x,int):return b'i%de'%x
    if isinstance(x,str):x=x.encode()
    if isinstance(x,bytes):return b'%d:'%len(x)+x
    if isinstance(x,list):return b'l'+b''.join(map(enc,x))+b'e'
    return b'd'+b''.join(enc(k)+enc(x[k]) for k in sorted(x))+b'e'
def peers():
    "BT：手动添加的连接对象能用；名单里的地址主动和被动都不连；应用把设置交给下载程序"
    data=os.urandom(2<<20);n=1<<16;t=enc({'info':{'name':'p.dat','length':len(data),'piece length':n,'pieces':b''.join(hashlib.sha1(data[i:i+n]).digest() for i in range(0,len(data),n))}});H=hashlib.sha1(t[len(b'd4:info'):-1]).hexdigest()
    d=W/'bt';(d/'seed').mkdir(parents=True);(d/'seed/p.dat').write_bytes(data);(d/'p.torrent').write_bytes(t);port=spare();(d/'deny').write_text('2130706432 2147483647\n');(d/'other').write_text('16909060 16909061\n167772160 184549375\n')
    def aria(to,p,**e):return subprocess.Popen([A/'MacOS/aria2c','--no-conf','--enable-dht=false','--bt-enable-lpd=false','--enable-peer-exchange=false','--seed-time=0' if to!='seed' else '--seed-ratio=0',*(['-V'] if to=='seed' else []),f'--listen-port={p}','--bt-stop-timeout=20',f'--dir={d/to}',d/'p.torrent'],env=dict(PATH='/usr/bin:/bin',HOME=str(d),**e),stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    seed=aria('seed',port);time.sleep(1);here=f'127.0.0.1 {port}';a=aria('ok',spare(),FLUX_PEERS=here,FLUX_DENY=str(d/'other'));b=aria('no',spare(),FLUX_PEERS=here,FLUX_DENY=str(d/'deny'));L=[seed,a,b]
    r=Run('peers',[dict(url='magnet:?xt=urn:btih:'+H,name='p.dat',torrent=True,peers=[here],total=len(data)),dict(url='magnet:?xt=urn:btih:'+H,name='q',torrent=True,peers=[here],total=len(data),state='已暂停',queued=False)])
    try:
        for i in(1,2):(r.D/(ID%i)).mkdir();(r.D/(ID%i)/'meta.torrent').write_bytes(t)
        assert a.wait(25)==0 and (d/'ok/p.dat').read_bytes()==data
        with r:
            wait(lambda:r.look()[1]['finished'],'应用里手动添加的对象');assert (r.out/'p.dat').read_bytes()==data
        (r.D/'btdeny.ranges').write_text('2130706432 2147483647\n');x=r.saved();x[1].update(state='等待中',queued=True);(r.D/'items.json').write_text(json.dumps(x))
        # 名单里的地址连过来也不理：只下载、没有名单的一方去连它
        c=aria('in',spare(),FLUX_PEERS=here);assert c.wait(20)==0
        with r:time.sleep(5);y=r.look()[2];assert not y['finished'] and y['done']==0,y
        seed.terminate();seed.wait();p2=spare();s2=aria('seed',p2,FLUX_DENY=str(d/'deny'));L.append(s2);time.sleep(1);c=aria('in2',spare(),FLUX_PEERS=f'127.0.0.1 {p2}');L.append(c);time.sleep(5);assert c.poll() is None,'对方在名单里还连上了'
        assert not (d/'no/p.dat').exists() or (d/'no/p.dat').stat().st_blocks==0 or (d/'no/p.dat').read_bytes()!=data
    finally:
        for x in L:x.terminate();x.wait()
with tempfile.TemporaryDirectory(prefix='flux-shelf-') as t:
    W=Path(os.path.realpath(t));www=W/'www';www.mkdir();day=re.search(r'legalVersion="([^"]+)"',(G/'Source/legal.swift').read_text())[1]
    def ff(*a):subprocess.run([FF,'-nostdin','-v','error','-y',*map(str,a)],check=True,cwd=www)
    ff('-f','lavfi','-i','testsrc=s=320x180:r=25:d=18','-f','lavfi','-i','sine=d=18','-c:v','libx264','-g','25','-c:a','aac','-hls_time','1','-hls_list_size','0','-hls_segment_filename','s%d.ts','v.m3u8');ff('-i','v.m3u8','-c','copy','-t','3','clip.mp4');ff('-f','lavfi','-i','sine=d=2','e1.mp3')
    want=sys.argv[1:];bad=[]
    def run(f):
        try:f();print('PASS',f.__doc__,flush=True)
        except BaseException as e:import traceback;bad.append((f.__name__,traceback.format_exc()[-1800:]))
    T=[threading.Thread(target=run,args=(f,)) for f in(glance,hush,shelf,begin,title,dash,peers) if not want or f.__name__ in want];[x.start() for x in T];[x.join() for x in T]
    if bad:sys.exit('\n'.join(a+'\n'+b for a,b in bad))
