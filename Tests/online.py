# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""在隔离环境里启动 Download Manager：引擎单独更新、应用自己更新、只在连接 VPN 时下载、ZIP 里的文件、图集、无损声音和 DASH 直播。只用本机服务器。"""
import datetime,hashlib,http.server,json,os,plistlib,re,shutil,signal,socket,subprocess,sys,tempfile,threading,time,urllib.parse,zipfile
from pathlib import Path
G=Path(__file__).resolve().parents[1];A=G/'DownloadManager.app';FF=os.environ.get('FLUX_TEST_FFMPEG') or shutil.which('ffmpeg') or sys.exit('测试需要带 libx264 的 ffmpeg：brew install ffmpeg')
day=re.search(r'legalVersion="([\d-]+)"',(G/'Source/legal.swift').read_text())[1];errs=[]
def until(f,why,n=60):
    end=time.time()+n
    while time.time()<end:
        x=f()
        if x:return x
        time.sleep(.2)
    raise AssertionError(why() if callable(why) else why)
class App:
    def __init__(s,home,items=(),prefs={},app=A,**env):
        s.home=home;s.d=home/'Library/Application Support/FluxLocal';s.d.mkdir(parents=True,exist_ok=True);s.out=home/'Downloads';s.out.mkdir(exist_ok=True)
        if not (s.d/'state.plist').exists():(s.d/'state.plist').write_bytes(plistlib.dumps(dict(agreedTerms=day,extensionOffered=True)))
        base=dict(adaptive=True,sound=False,completed=False,clip=False,compact=False,autoClassify=True,retries=1,timeout=15,fragments=4,proxy='',exceptions='',skipped='',directory=str(s.out),extensions='zip');(s.d/'settings.json').write_text(json.dumps(dict(base,**prefs)))
        s.ids=['%08d-0000-4000-8000-000000000000'%i for i in range(len(items))]
        if items:(s.d/'items.json').write_text(json.dumps([dict(dict(id=i,count=4,done=0,total=0,speed=0,state='等待中',folder=s.out.as_uri()+'/',queued=False),**x) for i,x in zip(s.ids,items)]))
        s.p=subprocess.Popen([app/'Contents/MacOS/DownloadManager'],env=dict(HOME=str(home),CFFIXED_USER_HOME=str(home),PATH='/usr/bin:/bin',**env),stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    def rows(s):
        try:return {x['id']:x for x in json.loads((s.d/'items.json').read_text())}
        except (OSError,ValueError):return {}
    def file(s,n):f=s.rows().get(s.ids[n],{}).get('file');return Path(urllib.parse.unquote(urllib.parse.urlsplit(f).path)) if f else None
    def state(s):return [(x['name'],x['state']) for x in s.rows().values()]
    def end(s):
        if s.p.poll() is None:s.p.terminate();s.p.wait(10)
class H(http.server.BaseHTTPRequestHandler):
    hits=[]
    def log_message(*a):pass
    do_HEAD=lambda s:s.do_GET()
    def do_GET(s):
        p=urllib.parse.unquote(s.path.split('?')[0]);H.hits.append((s.client_address[0],p))
        if p in DROP:DROP.discard(p);s.close_connection=True;return
        b=EXTRA[p]() if p in EXTRA else (W/p.lstrip('/')).read_bytes() if (W/p.lstrip('/')).is_file() else None
        if b is None:s.send_response(404);s.send_header('Content-Length','0');s.end_headers();return
        m=re.match(r'bytes=(\d+)-(\d*)',s.headers.get('Range') or '');a=int(m[1]) if m else 0;e=min(len(b),int(m[2])+1 if m and m[2] else len(b))
        s.send_response(206 if m else 200);s.send_header('ETag','"1"');s.send_header('Content-Type',{'.jpg':'image/jpeg','.mpd':'application/dash+xml'}.get(p[-4:],'application/octet-stream'));s.send_header('Content-Length',str(e-a))
        if m:s.send_header('Content-Range',f'bytes {a}-{e-1}/{len(b)}')
        s.end_headers()
        if s.command=='GET':
            try:
                for i in range(a,e,65536):s.wfile.write(b[i:min(e,i+65536)]);time.sleep(SLOW.get(p,0))
            except OSError:pass
EXTRA={};SLOW={};DROP=set()  # DROP：第一次来就断开
def lan():
    s=socket.socket(socket.AF_INET,socket.SOCK_DGRAM)
    try:s.connect(('1.1.1.1',53));ip=s.getsockname()[0]
    except OSError:return None,None
    finally:s.close()
    for n in subprocess.run(['ifconfig','-l'],capture_output=True,text=True).stdout.split():
        if f'inet {ip} ' in subprocess.run(['ifconfig',n],capture_output=True,text=True).stdout:return ip,n
    return None,None
def engine(t):
    "比自带的新才更新；试运行不成功的不启用"
    R=A/'Contents/Resources';src=G/'vendor/modules';own=next(src.glob('yt_dlp-*.dist-info')).name[7:-10]
    def wheel(v,broken=False):
        f=W/f'yt_dlp-{v}-py3-none-any.whl'
        with zipfile.ZipFile(f,'w',zipfile.ZIP_DEFLATED,compresslevel=1) as z:
            for p in(src/'yt_dlp').rglob('*'):
                if p.is_file() and p.suffix!='.pyc':z.writestr(str(p.relative_to(src)),f"raise SystemExit(1)" if broken and p.name=='__init__.py' and p.parent.name=='yt_dlp' else re.sub(r"__version__ = '[^']+'",f"__version__ = '{v}'",p.read_text()) if p.name=='version.py' else p.read_bytes())
            z.writestr(f'yt_dlp-{v}.dist-info/METADATA','x')
        return f
    def feed(v,**k):f=wheel(v,**k);h=hashlib.sha256(f.read_bytes()).hexdigest();EXTRA['/engine.json']=lambda:json.dumps(dict(info=dict(version=v),urls=[dict(filename=f.name,url=B+f.name,digests=dict(sha256=h))])).encode()
    feed('2098.01.02',broken=True);a=App(t/'e1',prefs=dict(engineAuto=True),FLUX_TEST_UPDATES=B)
    try:
        until(lambda:any(p.endswith('.whl') for _,p in H.hits),'没有下载引擎');time.sleep(6);assert not (a.d/'Engine/current').exists(),'坏的引擎被启用了'
    finally:a.end()
    # 网络断一下会自己再试
    feed('2099.01.02');DROP.update(('/engine.json','/yt_dlp-2099.01.02-py3-none-any.whl'));a=App(t/'e1',[dict(url=B+'v/a.m3u8',name='v.mp4',stream=True,options={'from':'','to':'','lang':'','cover':False,'sound':'flac'})],dict(engineAuto=True),FLUX_TEST_UPDATES=B)
    try:
        until(lambda:(a.d/'Engine/current').exists() and (a.d/'Engine/current').read_text()=='2099.01.02','引擎没有更新');assert not DROP;f=until(lambda:a.file(0),a.state);assert f.name=='v.flac'
    finally:a.end()
    # 重新启动后用新的；旧的临时文件清掉
    (a.d/'Engine/new-x').mkdir();a=App(t/'e1',[dict(url=B+'v/a.m3u8',name='w.mp4',stream=True,options={'from':'','to':'','lang':'','cover':False,'sound':'opus'})])
    try:f=until(lambda:a.file(0),a.state);assert f.name=='w.opus' and sorted(p.name for p in(a.d/'Engine').iterdir())==['2099.01.02','current']
    finally:a.end()
    assert subprocess.run(['codesign','--verify','--deep','--strict',A]).returncode==0,'更新引擎不能改动应用'
def upgrade(t):
    "核对校验值、签名和版本后替换自己，再重新打开；内容不对时不动"
    app=t/'My Apps/DownloadManager.app';shutil.copytree(A,app,symlinks=True);new=t/'n/DownloadManager.app/Contents';(new/'MacOS').mkdir(parents=True);x=new/'MacOS/DownloadManager';x.write_text(f'#!/bin/sh\necho ok > "{t}/opened"\n');x.chmod(0o755)
    def release(id='local.flux.macdownload',good=True,v='99.1'):
        (new/'Info.plist').write_bytes(plistlib.dumps(dict(CFBundleIdentifier=id,CFBundleExecutable='DownloadManager',CFBundlePackageType='APPL',CFBundleShortVersionString=v)));subprocess.run(['codesign','-f','-s','-',new.parent],check=True,capture_output=True)
        n='DownloadManager-99.1'+('' if os.uname().machine=='arm64' else '-Intel')+'.dmg';f=W/n;f.unlink(missing_ok=True);subprocess.run(['hdiutil','create','-quiet','-volname','T','-srcfolder',t/'n','-fs','HFS+',f],check=True)
        h=hashlib.sha256(f.read_bytes()).hexdigest() if good else '1'*64;(W/'SHA256SUMS.txt').write_text(f'{h}  {n}\n');EXTRA['/app.json']=lambda:json.dumps(dict(tag_name='v99.1',assets=[dict(name=i,browser_download_url=B+i) for i in(n,'SHA256SUMS.txt')])).encode();return '/'+n
    for i,k in enumerate((dict(good=False),dict(id='other.app'),dict(v='1.0'),{})):
        n=release(**k);H.hits.clear();a=App(t/'u',app=app,FLUX_TEST_UPDATES=B,FLUX_TEST_UPGRADE='1')
        try:
            until(lambda:('127.0.0.1',n) in H.hits,'没有下载安装包')
            if k:time.sleep(4);assert a.p.poll() is None and (app/'Contents/Resources').exists(),k
            else:until(lambda:a.p.poll() is not None and (t/'opened').exists(),lambda:'没有换成新版本 '+str((a.p.poll(),plistlib.loads((app/'Contents/Info.plist').read_bytes())['CFBundleShortVersionString'],[p.name for p in app.parent.iterdir()])),30);assert plistlib.loads((app/'Contents/Info.plist').read_bytes())['CFBundleShortVersionString']=='99.1'
            until(lambda:not [p for p in app.parent.iterdir() if p.name.startswith('.dm')],lambda:'临时文件没有删掉 '+str([p.name for p in app.parent.iterdir()]),15)
        finally:a.end()
def tunnel(t):
    "没有 VPN 时一个字节都不取；有 VPN 时照常下载，断开就停"
    ip,name=lan()
    if not ip or name.startswith(('utun','ppp','ipsec')):print('（没有联网或正在用 VPN，跳过 VPN 测试）');return
    L=f'http://{ip}:{srv.server_port}/';rows=[dict(url=L+'big.bin',name='big.bin'),dict(url=L+'v/a.m3u8',name='v.mp4',stream=True)];H.hits.clear();a=App(t/'v',rows,dict(vpnOnly=True))
    try:
        until(lambda:a.state() and all('VPN' in s for _,s in a.state()),a.state,20);time.sleep(2);assert not [h for h in H.hits if h[0]==ip],H.hits
    finally:a.end()
    a=App(t/'v',rows,dict(vpnOnly=True),FLUX_TEST_TUNNEL=name)
    try:
        until(lambda:a.file(0) and a.file(1),a.state,60);assert a.file(0).read_bytes()==BIG
    finally:a.end()
def mixed(t):
    with zipfile.ZipFile(W/'pack.zip','w') as z:z.writestr('d/a.txt','想要的',zipfile.ZIP_DEFLATED);z.writestr('b.bin',BIG)
    r=json.loads(subprocess.run([sys.executable,'-I','-B',G/'Source/listing.py'],input=json.dumps(dict(url=B+'pack.zip'))+'\n',capture_output=True,text=True).stdout);z=next(x for x in r['files'] if x['path']=='d/a.txt')
    subprocess.run([FF,'-v','error','-f','lavfi','-i','color=red:s=64x64','-frames:v','1',W/'p.jpg'],check=True)
    # 直播：一边录一边增加分段，最后停止
    d=W/'dash';d.mkdir();subprocess.run([FF,'-v','error','-f','lavfi','-i','testsrc=d=60:r=10:s=320x180','-f','lavfi','-i','sine=d=60','-c:v','libx264','-pix_fmt','yuv420p','-g','10','-sc_threshold','0','-c:a','aac','-f','dash','-seg_duration','1','-use_timeline','0','-use_template','1',d/'all.mpd'],check=True)
    raw=(d/'all.mpd').read_text();t0=time.time();x=lambda live:re.sub(r'mediaPresentationDuration="[^"]*"','',raw.replace('type="static"','type="dynamic" availabilityStartTime="%s" minimumUpdatePeriod="PT1S"'%datetime.datetime.fromtimestamp(t0-6,datetime.timezone.utc).isoformat())) if live else raw.replace('PT1M0.0S','PT14S').replace('PT60.0S','PT14S')
    seen=[]
    EXTRA['/dash/live.mpd']=lambda:(seen.append(time.time()),re.sub(r'(<Period[^>]*?) duration="[^"]*"',r'\1',x(time.time()<t0+8)).encode())[1]
    a=App(t/'m',[dict(url=B+'pack.zip',name='a.txt',zip=z['zip']),dict(url=B+'p.jpg',name='图集',gallery=True),dict(url=B+'dash/live.mpd',name='live.mp4',stream=True)])
    try:
        until(lambda:any('直播' in s for _,s in a.state()) or a.file(2),a.state,20);until(lambda:all(a.file(i) for i in range(3)),a.state,60);assert a.file(0).read_text()=='想要的' and [p.name for p in a.file(1).iterdir()]!=[] and a.file(1).is_dir()
        assert next(a.file(1).iterdir()).read_bytes()==(W/'p.jpg').read_bytes();e=subprocess.run([FF,'-hide_banner','-i',a.file(2)],capture_output=True,text=True).stderr;m=re.search(r'Duration: 00:00:([\d.]+)',e);assert 'Video: h264' in e and 'Audio: aac' in e and float(m[1])>=14-(int(seen[1]-t0+6)-3)-.1,(float(m[1]),[round(k-t0,1) for k in seen[:5]],e[-900:])
        q=subprocess.run(['xattr','-p','com.apple.quarantine',next(a.file(1).iterdir())],capture_output=True,text=True).stdout;assert q.startswith('0083;'),q
    finally:a.end()
if not sys.argv[1:]:
    # 四部分互不影响，各用一个进程同时进行
    P=[(n,subprocess.Popen([sys.executable,'-B',__file__,n],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)) for n in('engine','tunnel','mixed','upgrade')]
    for n,p in P:
        o=p.communicate()[0]
        if p.returncode or '跳过' in o:print(n+'：'+o.strip()[-3000:]);errs+=[n]*(p.returncode!=0)
    if errs:sys.exit('没有通过：'+'、'.join(errs))
    print('PASS 引擎和应用更新、仅走 VPN、ZIP、图集、声音和 DASH 直播');sys.exit()
with tempfile.TemporaryDirectory(prefix='flux-online-') as t:
    T=Path(os.path.realpath(t));W=T/'www';(W/'v').mkdir(parents=True);BIG=os.urandom(6<<20);(W/'big.bin').write_bytes(BIG)
    subprocess.run([FF,'-v','error','-f','lavfi','-i','testsrc=s=320x180:r=25:d=4','-f','lavfi','-i','sine=d=4','-c:v','libx264','-g','25','-c:a','aac','-hls_time','2','-hls_list_size','0',W/'v/a.m3u8'],check=True)
    srv=http.server.ThreadingHTTPServer(('0.0.0.0',0),H);threading.Thread(target=srv.serve_forever,daemon=True).start();B=f'http://127.0.0.1:{srv.server_port}/'
    def go(f):
        d=T/f.__name__;d.mkdir()
        try:f(d)
        except BaseException as e:errs.append(f'{f.__name__}: {type(e).__name__} {e}')
    for n in sys.argv[1:]:go(dict(engine=engine,tunnel=tunnel,mixed=mixed,upgrade=upgrade)[n])
assert not errs,'\n'.join(errs)
