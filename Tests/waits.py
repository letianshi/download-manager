# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
# Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""在隔离环境里启动 Download Manager：写着“自动继续”的任务要真的继续，用户暂停的不能自己动，重启后也一样；空文件能下载；录得很久的直播顺序不乱。只用本机服务器和临时文件夹。"""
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
def battery():
    "用电池时停下的，接上电源后都要继续，不管在不在队列里；中途重启也一样；这期间用户暂停的不动"
    f=W/'power.txt';f.write_text('ac 90');r=Run('battery',[dict(url=B+f'p{i}.bin') for i in(1,2,3)],dict(battery=100),dict(FLUX_TEST_POWER=str(f)))
    with r:
        wait(lambda:all(x['done']>1<<19 for x in r.look().values()),'开始');f.write_text('battery 90');wait(lambda:all('电池' in x['state'] and not x['active'] for x in r.look().values()),'暂停')
        x=r.look();assert all(v['waiting'] for v in x.values()),('算作等待',x);r.cli('pause',ID%3);assert r.look()[3]['state']=='已暂停',r.look()[3]
        f.write_text('ac 91');wait(lambda:r.look()[1]['active'],'接上电源后继续',60);time.sleep(.3);f.write_text('battery 90');wait(lambda:all('电池' in r.look()[i]['state'] and not r.look()[i]['active'] for i in(1,2)),'又停')
    with r:
        x=wait(lambda:(x:=r.look())[1]['state'] and x,'重启');assert all('已暂停' not in x[i]['state'] for i in(1,2)) and x[3]['state']=='已暂停',('重启后仍在等电源',x)
        f.write_text('ac 92');wait(lambda:all(r.look()[i]['finished'] for i in(1,2)),'重启后接上电源下完',400);assert not r.look()[3]['finished'] and r.look()[3]['state']=='已暂停'
    for i in(1,2):assert (r.out/f'{i}.bin').read_bytes()==DATA
def quota():
    "达到下载限额后等着；用户暂停的到时间也不动，其余自动继续；重启后也一样"
    r=Run('quota',[dict(url=B+f'q{i}.bin') for i in(1,2)],dict(quotaOn=True,quotaMB=2,quotaHours=1),dict(FLUX_TEST_QUOTA='12'))
    with r:
        x=wait(lambda:(x:=r.look()) and all('限额' in v['state'] and not v['active'] for v in x.values()) and x,'到限额');assert all(v['waiting'] for v in x.values()),('算作等待',x)
        r.cli('pause',ID%2);assert r.look()[2]['state']=='已暂停',r.look()[2]
    with r:
        x=wait(lambda:(x:=r.look())[1]['state'] and x,'重启');assert '限额' in x[1]['state'] and not x[1]['active'] and x[2]['state']=='已暂停',('重启后限额还在',x)
        wait(lambda:r.look()[1]['finished'],'到时间后继续',600);assert r.look()[2]['state']=='已暂停' and not r.look()[2]['active'],r.look()[2]
    assert (r.out/'1.bin').read_bytes()==DATA
def empty():
    "空文件和拒绝分段请求的服务器也能下载；重启后不会一直写着“正在做种”“正在检查”"
    old=W/'old.bin';old.write_bytes(b'x');done=lambda s:dict(url=B+'z',name='old.bin',state=s,file=old.as_uri(),total=1,done=1)
    r=Run('empty',[dict(url=B+'empty.bin'),dict(url=B+'whole.bin'),done('已完成 · 正在做种'),done('已完成 · 正在检查')])
    with r:x=wait(lambda:(x:=r.look()) and all(x[i]['finished'] or not x[i]['active'] and not x[i]['waiting'] for i in(1,2)) and x,'完成');assert x[1]['finished'] and x[2]['finished'],x;assert x[3]['state']==x[4]['state']=='已完成',x
    assert (r.out/'1.bin').read_bytes()==b'' and (r.out/'2.bin').read_bytes()==DATA[:300000]
def long():
    "录得很久、分段超过一万个时，顺序不乱，也不会把最新的删掉"
    r=Run('long',[dict(url=B+'airlong.m3u8',name='久.mp4',stream=True,options=O(last=10),state='已暂停')],env=dict(FLUX_TEST_LULL='3'));d=r.D/(ID%1);d.mkdir(parents=True)
    for i,n in enumerate(range(9996,10000)):shutil.copy(W/f'www/s{i}.ts',d/f'live-{n}.ts')
    air['airlong']=dict(on=True,at=time.time())
    with r:
        r.cli('resume',ID%1);have=lambda:sorted(int(f.stem[5:]) for f in d.glob('live-*.ts') if f.stat().st_size>0)
        l=wait(lambda:(l:=have()) and l[-1]>=10004 and l,'录到一万以后',400);assert l[0]>9996 and l==list(range(l[0],l[-1]+1)),('删的应该是最早的',l);air['airlong']['on']=False
        x=wait(lambda:r.look()[1]['finished'] and r.look()[1],'保存',500)
    t=subprocess.run([FF,'-hide_banner','-i',x['path']],capture_output=True,text=True).stderr;assert 'Video: h264' in t,t
def lives():
    "预约的直播：暂停后主播下播，再继续时把录好的存下来；没录到内容时继续等开播，不报错"
    air['air1']=dict(on=True,at=time.time());air['air2']=dict(on=True,at=time.time())
    r=Run('lives',[dict(url=B+'air1.m3u8',name='一.mp4',stream=True,options=O(wait=True)),dict(url=B+'air3.m3u8',name='三.mp4',stream=True,options=O(wait=True))],env=dict(FLUX_TEST_LULL='12'))
    with r:
        wait(lambda:'录制直播' in r.look()[1]['state'] and r.look()[1]['done']>30000,'录制');r.cli('pause',ID%1);wait(lambda:not r.look()[1]['active'],'停');air['air1']['on']=False;r.cli('resume',ID%1)
        x=wait(lambda:r.look()[1]['finished'] and r.look()[1],'下播后存下录好的',300);assert '等待开播' in r.look()[2]['state'],r.look()[2]
        # 刚开播就暂停，一点也没录到，这时下播了：还是等开播
        air['air3']=dict(on=True,at=time.time());wait(lambda:r.look()[2]['active'],'开播');r.cli('pause',ID%2);wait(lambda:not r.look()[2]['active'],'停');air['air3']['on']=False
        for f in (r.D/(ID%2)).glob('live-*'):f.unlink()
        r.cli('resume',ID%2);time.sleep(4);assert '等待开播' in r.look()[2]['state'],r.look()[2]
    assert 'Video: h264' in subprocess.run([FF,'-hide_banner','-i',x['path']],capture_output=True,text=True).stderr
with tempfile.TemporaryDirectory(prefix='flux-waits-') as t:
    W=Path(os.path.realpath(t));www=W/'www';www.mkdir();day=re.search(r'legalVersion="([\d-]+)"',(G/'Source/legal.swift').read_text())[1]
    subprocess.run([FF,'-nostdin','-v','error','-y','-f','lavfi','-i','testsrc=s=320x180:r=25:d=14','-f','lavfi','-i','sine=d=14','-c:v','libx264','-g','25','-c:a','aac','-hls_time','1','-hls_list_size','0','-hls_segment_filename','s%d.ts','v.m3u8'],check=True,cwd=www)
    want=sys.argv[1:];bad=[]
    def run(f):
        try:f();print('PASS',f.__doc__,flush=True)
        except BaseException as e:bad.append((f.__name__,repr(e)[:1600]))
    T=[threading.Thread(target=run,args=(f,)) for f in(battery,quota,empty,long,lives) if not want or f.__name__ in want];[x.start() for x in T];[x.join() for x in T]
    if bad:sys.exit('\n'.join(map(str,bad)))
