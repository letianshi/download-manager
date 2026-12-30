# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""安装包：全新个人目录、禁止读取 Homebrew，启动应用后登记桥接、放好扩展、下载文件和 HLS 视频；已用 register.sh 登记的旧应用不受影响。"""
import base64,hashlib,http.server,json,os,plistlib,re,shutil,struct,subprocess,sys,tempfile,threading,time,urllib.parse,uuid
from pathlib import Path
G=Path(__file__).resolve().parents[1];A=Path(os.environ.get('FLUX_TEST_APP') or G/'DownloadManager.app').resolve()/'Contents';E=A/'Resources/Extension';ID='knpplbgcnagfcnhepjaefcgjaeicjcai'
FF=os.environ.get('FLUX_TEST_FFMPEG') or shutil.which('ffmpeg') or sys.exit('测试需要带 libx264 的 ffmpeg：brew install ffmpeg')
files=lambda d:{str(p.relative_to(d)):p.read_bytes() for p in d.rglob('*') if p.is_file() and p.name!='.DS_Store'}
m=json.loads((E/'manifest.json').read_text());got=files(E);assert got==files(G/'Chrome')
fox=A/'Resources/FirefoxExtension';assert json.loads((fox/'manifest.json').read_text())['version']==m['version'] and set(files(fox))==set(got)
assert not any(b'register.sh' in v for v in got.values())
assert (G/'TERMS.md').read_bytes()==(A/'Resources/TERMS.md').read_bytes()
assert ''.join(chr(97+int(c,16)) for c in hashlib.sha256(base64.b64decode(m['key'])).hexdigest()[:32])==ID
S='(version 1)(allow default)(deny file-read* (subpath "/opt/homebrew") (subpath "/usr/local"))'
def start(h):
    return subprocess.Popen(['/usr/bin/sandbox-exec','-p',S,str(A/'MacOS/DownloadManager')],env=dict(HOME=str(h),CFFIXED_USER_HOME=str(h),PATH='/usr/bin:/bin'),stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
def until(f,why,n=100):
    for _ in range(n):
        time.sleep(.3)
        if f():return
    raise AssertionError(why)
def ask(h,host,origin=ID,**obj):
    b=json.dumps(obj).encode();r=subprocess.run([host,f'chrome-extension://{origin}/'],input=struct.pack('<I',len(b))+b,capture_output=True,env=dict(HOME=str(h),PATH='/usr/bin:/bin'),timeout=20);return json.loads(r.stdout[4:])
with tempfile.TemporaryDirectory(prefix='flux-package-') as t:
    t=Path(os.path.realpath(t));w=t/'web';h=t/'home';out=h/'Downloads';R=h/'Library/Application Support/FluxLocal';J=h/'Library/Application Support/Google/Chrome/NativeMessagingHosts/local.flux.bridge.json'
    for x in(w,out):x.mkdir(parents=True)
    # 同意协议之前什么都不登记；同意后才继续
    day=re.search(r'legalVersion="([\d-]+)"',(G/'Source/legal.swift').read_text())[1]
    p=start(h);time.sleep(4);assert p.poll() is None and not J.exists() and not (R/'Download Manager Extension').exists();p.terminate();p.wait(5)
    R.mkdir(parents=True,exist_ok=True);(R/'state.plist').write_bytes(plistlib.dumps(dict(agreedTerms=day)))
    p=start(h)
    try:until(lambda:J.exists() and (R/'Download Manager Extension').is_dir() and files(R/'Download Manager Extension')==got and (R/'state.plist').exists() and b'extensionOffered' in (R/'state.plist').read_bytes(),'首次启动没有准备好')
    finally:p.terminate();p.wait(5)
    j=json.loads(J.read_text());host=j['path'];assert Path(host)==A/'Resources/bridge-host' and j['allowed_origins']==[f'chrome-extension://{ID}/']
    if (R/'items.json').exists():(R/'items.json').unlink()
    me=dict(profile=str(uuid.uuid4()),installed=m['version']);r=ask(h,host,pending=True,**me)
    assert r['status']=='pending' and r['ids']==[] and r['latest']==m['version'] and json.loads((R/'chrome-connected.json').read_text())['version']==m['version']
    (R/'chrome-connected.json').unlink();ask(h,host,origin='a'*32,pending=True,**me);assert not (R/'chrome-connected.json').exists();assert ask(h,host,ping=True)['status']=='ready'
    # 下载；同时把扩展文件夹弄坏，启动时应恢复
    # 改名前（0.25.4 及以前）装的扩展在旧文件夹里，Chrome 仍从那里加载：没有就不建，有就一起更新
    Y=R/'Mac Download Manager Extension';assert not Y.exists();Y.mkdir();(Y/'manifest.json').write_text('{}')
    X=R/'Download Manager Extension';(X/'video.js').unlink();(X/'extra.js').write_text('x')
    body=os.urandom(24<<20);(w/'big.bin').write_bytes(body);ranges=[]
    subprocess.run([FF,'-v','error','-f','lavfi','-i','testsrc2=size=640x360:rate=25:duration=8','-f','lavfi','-i','sine=duration=8','-c:v','libx264','-g','50','-c:a','aac','-hls_time','2','-hls_list_size','0',str(w/'v.m3u8')],check=True)
    class H(http.server.BaseHTTPRequestHandler):
        protocol_version='HTTP/1.1'
        def log_message(*a):pass
        def do_HEAD(s):s.do_GET()
        def do_GET(s):
            f=w/os.path.basename(s.path)
            if not f.is_file():s.send_response(404);s.send_header('Content-Length','0');s.end_headers();return
            b=f.read_bytes();q=re.match(r'bytes=(\d+)-(\d*)',s.headers.get('Range') or '');n=len(b);lo,hi=(int(q[1]),min(int(q[2] or n-1),n-1)) if q else (0,n-1)
            s.send_response(206 if q else 200);s.send_header('Accept-Ranges','bytes');s.send_header('ETag','"%s"'%hashlib.md5(b).hexdigest())
            if q:s.send_header('Content-Range',f'bytes {lo}-{hi}/{n}');ranges.append(lo)
            s.send_header('Content-Length',str(hi-lo+1));s.end_headers()
            if s.command=='GET':
                try:
                    for i in range(lo,hi+1,262144):s.wfile.write(b[i:min(hi+1,i+262144)]);time.sleep(.01)
                except OSError:pass
    srv=http.server.ThreadingHTTPServer(('127.0.0.1',0),H);threading.Thread(target=srv.serve_forever,daemon=True).start();B=f'http://127.0.0.1:{srv.server_port}/'
    ids=[str(uuid.uuid4()).upper() for _ in range(2)]
    item=lambda i,u,n,**k:dict(id=i,url=u,name=n,count=8,done=0,total=0,speed=0,state='等待中',folder=out.as_uri()+'/',queued=False,**k)
    (R/'items.json').write_text(json.dumps([item(ids[0],B+'big.bin','big.bin'),item(ids[1],B+'v.m3u8','v.mp4',stream=True)]))
    x={}
    def done():
        try:x.update({r['id']:r for r in json.loads((R/'items.json').read_text())})
        except ValueError:return False
        return all(x[i].get('file') for i in ids)
    p=start(h)
    try:until(done,lambda:x,130);assert files(X)==got==files(Y) and not (R/'Extension.next').exists()
    except AssertionError:print([(v['name'],v['state']) for v in x.values()]);raise
    finally:p.terminate();p.wait(5)
    f=lambda i:Path(urllib.parse.unquote(urllib.parse.urlsplit(x[i]['file']).path))
    assert f(ids[0]).read_bytes()==body and len({r for r in ranges if r})>2
    e=subprocess.run([FF,'-hide_banner','-i',str(f(ids[1])),'-f','null','-'],capture_output=True,text=True).stderr
    assert '640x360' in e and 'Audio: aac' in e and re.search(r'Duration: 00:00:08',e),e[-600:]
    # 已登记的另一份应用还在时不改动；它不在了才接管
    old=t/'Old.app';old.mkdir();(R/'Runtime').mkdir(exist_ok=True);(R/'Runtime/app-path').write_text(str(old));J.write_text('{"path":"old"}')
    p=start(h);time.sleep(4);p.terminate();p.wait(5);assert J.read_text()=='{"path":"old"}'
    old.rmdir();p=start(h)
    try:until(lambda:json.loads(J.read_text())['path']==host,'旧应用不在时应接管')
    finally:p.terminate();p.wait(5)
X=G/'DownloadManager.app/Contents'
assert b'FLUX_BLOCK' in (X/'MacOS/aria2c').read_bytes(),'aria2 没有应用 aria2.patch'
r=subprocess.run(['codesign','-d','--entitlements','-','--xml',X/'PlugIns/Share.appex'],capture_output=True);assert b'app-sandbox' in r.stdout,'共享扩展缺少沙盒'
assert json.loads((X/'Info.plist').exists() and subprocess.run(['plutil','-convert','json','-o','-',X/'Info.plist'],capture_output=True).stdout)['NSServices'][0]['NSMessage']=='downloadWithFlux'
# 快捷指令的说明要和源代码一致：改了 intents.swift 却没有重新生成时失败
acts=set(re.findall(r'struct (\w+):AppIntent',(G/'Source/intents.swift').read_text()));assert set(json.loads((X/'Resources/Metadata.appintents/extract.actionsdata').read_text())['actions'])==acts and len(acts)==3
print('PASS 安装包在没有 Homebrew 的新环境里登记桥接、提供扩展、下载文件和视频，不影响已登记的应用')
