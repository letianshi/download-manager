# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""在隔离环境里启动 Download Manager：坏掉的列表用备份恢复、空间不够和拔掉硬盘时停下并自动继续、马上下载、慢速模式、定时、手机播客、订阅只留最近几期、直播断流。只用本机服务器和临时磁盘映像。"""
import http.client,http.server,json,os,plistlib,re,shutil,subprocess,sys,tempfile,threading,time
from email.utils import formatdate
from pathlib import Path
G=Path(__file__).resolve().parents[1];A=G/'DownloadManager.app/Contents';FF=os.environ.get('FLUX_TEST_FFMPEG') or shutil.which('ffmpeg') or sys.exit('测试需要带 libx264 的 ffmpeg：brew install ffmpeg')
DATA=os.urandom(9<<20);busy={};peak=[0];lock=threading.Lock();episodes=[1,2,3];born=[]
class S(http.server.BaseHTTPRequestHandler):
    def handle(s):
        try:super().handle()
        except (BrokenPipeError,ConnectionResetError):pass
    def log_message(*a):pass
    def send(s,b,t='application/octet-stream',code=200):s.send_response(code);s.send_header('Content-Type',t);s.send_header('Content-Length',str(len(b)));s.end_headers();s.wfile.write(b)
    def do_HEAD(s):s.send_response(200);s.send_header('Content-Length',str(len(DATA)));s.end_headers()
    def do_GET(s):
        p=s.path.split('?')[0]
        if p=='/feed':return s.send(('<rss version="2.0"><channel><title>P</title>'+''.join(f'<item><title>E{i}</title><guid>{i}</guid><pubDate>{formatdate(1.7e9+i*86400)}</pubDate><enclosure url="{U}e{i}.mp3" type="audio/mpeg" length="9"/></item>' for i in reversed(episodes))+'</channel></rss>').encode(),'application/rss+xml')
        if p.startswith('/e') and p.endswith('.mp3'):return s.send(SOUND)
        # 直播：放出 9 段后列表不再更新，也没有结束标记
        if p=='/live.m3u8':
            born.append(time.time());n=min(9,3+int(born[-1]-born[0]));return s.send(('#EXTM3U\n#EXT-X-VERSION:3\n#EXT-X-TARGETDURATION:1\n#EXT-X-MEDIA-SEQUENCE:0\n'+''.join(f'#EXTINF:1.0,\ns{i}.ts\n' for i in range(n))).encode(),'application/vnd.apple.mpegurl')
        f=W/'www'/p[1:]
        if f.is_file():return s.send(f.read_bytes())
        n=200<<20 if p=='/huge.bin' else len(DATA);m=re.match(r'bytes=(\d+)-(\d*)',s.headers.get('Range') or '');a=int(m[1]) if m else 0;b=min(n,int(m[2])+1 if m and m[2] else n)
        s.send_response(206 if m else 200);s.send_header('ETag','"v"');s.send_header('Content-Length',str(b-a))
        if m:s.send_header('Content-Range',f'bytes {a}-{b-1}/{n}')
        s.end_headers();slow=.12 if p.startswith('/s') else .02
        with lock:busy[p]=busy.get(p,0)+1;peak[0]=max(peak[0],len([1 for v in busy.values() if v]))
        try:
            for i in range(a,b,65536):s.wfile.write((DATA+DATA)[i%len(DATA):][:min(b,i+65536)-i]);time.sleep(slow if b-a>1 else 0)
        finally:
            with lock:busy[p]-=1
srv=http.server.ThreadingHTTPServer(('127.0.0.1',0),S);threading.Thread(target=srv.serve_forever,daemon=True).start();U=f'http://127.0.0.1:{srv.server_port}/'
NAME='flux 测试盘';DISK=Path('/Volumes')/NAME
here=threading.local()
def attach(img):subprocess.run(['hdiutil','attach','-nobrowse','-quiet',img],check=True)
def wait(f,why,n=300):
    for _ in range(n):
        if v:=f():return v
        time.sleep(.1)
    raise AssertionError(why,here.run.cli('list').stdout if hasattr(here,'run') else '')
class Run:
    def __init__(s,name,items,state={},prefs={},env={}):
        s.H=W/name;s.D=s.H/'Library/Application Support/FluxLocal';(s.D/'Backups').mkdir(parents=True);s.out=s.H/'out';s.out.mkdir()
        (s.D/'state.plist').write_bytes(plistlib.dumps(dict(agreedTerms=day,extensionOffered=True,limit=8,**state)))
        (s.D/'settings.json').write_text(json.dumps(dict(dict(adaptive=True,sound=False,completed=False,clip=False,compact=False,autoClassify=False,retries=1,timeout=10,fragments=4,proxy='',exceptions='',skipped='',directory=str(s.out),extensions='zip',progressView='不显示',cli=True),**prefs)))
        s.put(items);s.env=dict(HOME=str(s.H),CFFIXED_USER_HOME=str(s.H),PATH='/usr/bin:/bin',**env)
    def put(s,items):(s.D/'items.json').write_text(json.dumps(items))
    def item(s,i,u,**k):return dict(dict(id=f'00000000-0000-4000-8000-{i:012d}',url=u,name=f'{i}.bin',count=2,total=0,done=0,speed=0,state='等待中',queued=True,folder=s.out.as_uri()+'/'),**k)
    def __enter__(s):here.run=s;s.p=subprocess.Popen([A/'MacOS/DownloadManager','-AppleLanguages','(en)'],env=s.env,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL);wait(lambda:s.cli('list').returncode==0,'启动');return s
    def __exit__(s,*a):s.p.terminate();s.p.wait(20)
    def cli(s,*a):return subprocess.run([A/'Resources/dm',*map(str,a)],env=s.env,capture_output=True,text=True,timeout=60)
    def look(s):return {int(x['id'][-12:]) if x['id'].startswith('00000000') else x['name']:x for x in json.loads(s.cli('list','--json').stdout or '{}')}
    def saved(s):return json.loads((s.D/'items.json').read_text())
ID='00000000-0000-4000-8000-%012d'
def lists():
    "列表：整个坏掉用备份，坏一条保留其余"
    r=Run('a',[]);good=[r.item(i,U+f'x{i}',state='已暂停') for i in(1,2)];(r.D/'Backups/items-20260101-000000.json').write_text(json.dumps(good));(r.D/'items.json').write_text('[{"id":"0000')
    with r:
        assert set(r.look())=={1,2};r.cli('resume',ID%1);wait(lambda:r.look()[1]['finished'],'恢复后能下载')
        assert any(f.name.startswith('damaged-') for f in (r.D/'Backups').iterdir()) and len(r.saved())==2
        # 定时：到时间才开始
    r.put([r.item(1,U+'t1',scheduled=time.time()-978307200+7),r.item(2,U+'t2',state='已暂停'),{'id':'坏'}]);(r.out/'1.bin').unlink()
    with r:
        x=r.look();assert set(x)=={1,2} and x[1]['waiting'] and not x[1]['active'] and re.search(r'\d\d:\d\d',x[1]['state']),x
        wait(lambda:r.look()[1]['finished'],'定时开始')
def turns():
    "马上下载和慢速模式"
    r=Run('b',[]);r.put([r.item(i,U+f's{i}') for i in(1,2,3)])
    with r:
        wait(lambda:sum(x['active'] for x in r.look().values())==3,'三个一起下');r.cli('pause',ID%3);assert r.cli('first',ID%3).stdout.strip()=='1'
        wait(lambda:(x:=r.look()) and x[3]['active'] and not x[1]['active'] and not x[2]['active'] and x[1]['waiting'] and x[2]['waiting'],'其余让路');wait(lambda:r.look()[3]['finished'],'先完成');wait(lambda:(x:=r.look()) and x[1]['active'] and x[2]['active'],'让路后继续')
        assert r.cli('slow').stdout.strip()=='on';x=wait(lambda:(x:=r.look()) and sorted((x[i]['active'],x[i]['waiting']) for i in(1,2))==[(False,True),(True,False)] and x,'只下一个',100);k=next(i for i in(1,2) if x[i]['active']);z=r.look()[k]['done'];wait(lambda:r.look()[k]['done']>z,'慢速时仍在下载');a=r.look()[k]['done'];t=time.time();time.sleep(3);b=wait(lambda:(n:=r.look()[k]['done'])>a and n,'慢速时继续前进');assert 0<(b-a)/(time.time()-t)<1.6*2**20,(a,b)
        assert r.cli('slow','off').stdout.strip()=='off';wait(lambda:all(x['finished'] for x in r.look().values()),'恢复全速后完成',500)
        for i in(1,2,3):assert (r.out/f'{i}.bin').read_bytes()==DATA,i
def drive():
    "空间和拔掉硬盘"
    img=W/'d.dmg';subprocess.run(['hdiutil','create','-size','160m','-fs','HFS+','-volname',NAME,'-quiet',img],check=True);attach(img)
    try:
        r=Run('c',[]);to=dict(folder=DISK.as_uri()+'/');r.put([r.item(1,U+'huge.bin',total=200<<20,**to),r.item(2,U+'s8',**to),r.item(3,U+'n1',folder='file:///Volumes/no%20such%20disk/x/')])
        with r:
            wait(lambda:(x:=r.look()) and x[2]['active'] and x[2]['done']>1<<19,'能放下的照常下');x=r.look();assert x[1]['waiting'] and not x[1]['active'] and re.search('disk space',x[1]['state'],re.I) and 'no such disk' in x[3]['state'] and x[3]['waiting'],x
            subprocess.run(['hdiutil','detach','-quiet',DISK],check=True);wait(lambda:(x:=r.look()[2]) and x['waiting'] and not x['active'] and NAME in x['state'],'拔掉后等待');time.sleep(2);assert not r.look()[2]['active'] and not DISK.exists()
            attach(img);wait(lambda:r.look()[2]['finished'],'插回后继续',400);assert (DISK/'2.bin').read_bytes()==DATA
    finally:
        if DISK.exists():subprocess.run(['hdiutil','detach','-quiet','-force',DISK])
def cast():
    "手机播客、订阅只留最近几期"
    fid='11111111-0000-4000-8000-000000000001';r=Run('d',[],dict(),dict(cast=True,castFeeds=True))
    old=[r.item(i,U+f'e{i}.mp3',name=f'E{i}.mp3',file=(r.out/f'E{i}.mp3').as_uri(),state='已完成',feed=fid,added=i*86400.,finished=i*86400.) for i in(1,2)]
    for i in(1,2):(r.out/f'E{i}.mp3').write_bytes(SOUND)
    (r.out/'E1.srt').write_text('x');(r.out/'E1 mine.txt').write_text('keep');r.put([r.item(9,U+'z',name='私人 & <b>.mp3',file=(r.out/'p.mp3').as_uri(),state='已完成'),*old]);(r.out/'p.mp3').write_bytes(SOUND)
    (r.D/'feeds.json').write_text(json.dumps([dict(id=fid,url=U+'feed',title='P',words='',video=False,on=True,seen=['1','2'],keep=2)]))
    def get(p,h={}):
        c=http.client.HTTPConnection('127.0.0.1',47822,timeout=10);c.request('GET',p,headers=h);q=c.getresponse();b=q.read();return q.status,b,dict(q.getheaders())
    with r:
        wait(lambda:any(v['finished'] and k not in(1,2,9) for k,v in r.look().items()),'订阅下载');wait(lambda:1 not in r.look(),'旧的移除');x=r.look();assert 2 in x and 9 in x and not (r.out/'E1.mp3').exists() and not (r.out/'E1.srt').exists() and (r.out/'E1 mine.txt').exists() and (r.out/'E2.mp3').exists() and (r.D/'Trash/E1.mp3').exists(),x
        f=r.D/'cast.json';key=json.loads(f.read_text())['key'];assert f.stat().st_mode&0o777==0o600 and len(key)>20
        s,b,h=wait(lambda:(q:=get(f'/{key}/feed.xml')) and q[0]==200 and q,'播客');t=b.decode();assert t.count('<item>')==1 and '<title>E3</title>' in t and '私人' not in t,t
        u=re.search(r'enclosure url="http://127.0.0.1:47822([^"]+)" length="(\d+)" type="audio/mpeg"',t);assert int(u[2])==len(SOUND);assert get(u[1])[1]==SOUND
        s,b,h=get(u[1],{'Range':'bytes=10-19'});assert s==206 and b==SOUND[10:20] and h['Content-Range']==f'bytes 10-19/{len(SOUND)}';assert get(u[1],{'Range':'bytes=-5'})[1]==SOUND[-5:] and get(u[1],{'Range':f'bytes={len(SOUND)}-'})[0]==416
        # 没有密钥、没选中的文件、其他路径都不给
        for p in('/','/feed.xml',f'/{key[:-1]}x/feed.xml',f'/{key}/f/{ID%9}.mp3',f'/{key}/f/../../state.plist',f'/{key}/../items.json'):assert get(p)[0]==404,p
        assert b'<audio' in get(f'/{key}/')[1]
def live():
    "直播断流：保存已经录到的"
    r=Run('e',[],env=dict(FLUX_TEST_LULL='4'));r.put([r.item(1,U+'live.m3u8',name='1.mp4',stream=True)])
    with r:x=wait(lambda:(x:=r.look()[1])['finished'] and x,'断流后保存',500)
    q=subprocess.run([FF,'-hide_banner','-i',x['path']],capture_output=True,text=True).stderr;assert 'Video: h264' in q and re.search(r'Duration: 00:00:0[5-9]',q),q
with tempfile.TemporaryDirectory(prefix='flux-desk-') as t:
    W=Path(os.path.realpath(t));(W/'www').mkdir();day=re.search(r'legalVersion="([\d-]+)"',(G/'Source/legal.swift').read_text())[1]
    subprocess.run([FF,'-v','error','-f','lavfi','-i','testsrc=s=320x180:r=25:d=9','-f','lavfi','-i','sine=d=9','-c:v','libx264','-g','25','-c:a','aac','-hls_time','1','-hls_list_size','0','-hls_segment_filename',W/'www/s%d.ts',W/'v.m3u8'],check=True)
    subprocess.run([FF,'-v','error','-f','lavfi','-i','sine=d=2','-c:a','libmp3lame',W/'e.mp3'],check=True);SOUND=(W/'e.mp3').read_bytes()
    want=sys.argv[1:];bad=[]
    def run(f):
        try:f()
        except BaseException as e:bad.append((f.__name__,repr(e)[:3000]))
    T=[threading.Thread(target=run,args=(f,)) for f in(lists,turns,drive,cast,live) if not want or f.__name__ in want];[x.start() for x in T];[x.join() for x in T]
    if bad:sys.exit('\n'.join(map(str,bad)))
print('PASS 列表恢复、空间、硬盘、让路、慢速、定时、播客、订阅和断流')
