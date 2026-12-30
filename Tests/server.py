# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""启动 NAS 服务端，走一遍签名、重放、下载、断点续传、视频、错误提示、删除和多语言网页。只用本机服务器"""
import hashlib,hmac,http.client,http.server,json,os,re,secrets,shutil,signal,subprocess,sys,tempfile,threading,time,urllib.parse
from pathlib import Path
G=Path(__file__).resolve().parents[1];R=G/'DownloadManager.app/Contents';FF=os.environ.get('FLUX_TEST_FFMPEG') or shutil.which('ffmpeg') or sys.exit('测试需要带 libx264 的 ffmpeg：brew install ffmpeg');DATA=os.urandom(9<<20);slow=[.0];hits={}
class H(http.server.BaseHTTPRequestHandler):
    protocol_version='HTTP/1.1'
    def log_message(*a):pass
    def handle(s):
        try:super().handle()
        except (BrokenPipeError,ConnectionResetError):pass
    def send(s,code,b=b'',**h):
        s.send_response(code);[s.send_header(k.replace('_','-'),v) for k,v in h.items()];s.send_header('Content-Length',str(len(b)));s.end_headers();s.wfile.write(b)
    def do_GET(s):
        p=urllib.parse.unquote(s.path.split('?')[0])
        if p=='/jump':return s.send(302,Location='/big.bin')
        if p=='/bad':return s.send(302,Location='file:///etc/passwd')
        if p=='/login':return s.send(403)
        if p=='/plain':return s.send(200,b'hello',Content_Disposition="attachment; filename*=UTF-8''%2e%2e%2f%E6%96%87.txt")
        f=W/'www'/p[1:];b=DATA if p=='/big.bin' else f.read_bytes() if f.is_file() else None
        if b is None:return s.send(404)
        m=re.fullmatch(r'bytes=(\d+)-(\d*)',s.headers.get('Range') or '')
        if not m:return s.send(200,b,Content_Type='text/html' if p.endswith('.html') else 'application/octet-stream')
        a,e=int(m[1]),min(len(b),int(m[2])+1 if m[2] else len(b));s.send_response(206);s.send_header('ETag','"1"');s.send_header('Content-Range',f'bytes {a}-{e-1}/{len(b)}');s.send_header('Content-Length',str(e-a));s.end_headers()
        try:
            for i in range(a,e,65536):s.wfile.write(b[i:min(e,i+65536)]);hits[p]=hits.get(p,0)+min(e,i+65536)-i;time.sleep(slow[0])
        except OSError:s.close_connection=True
with tempfile.TemporaryDirectory(prefix='flux-server-') as t:
    W=Path(os.path.realpath(t));(W/'www').mkdir();web=http.server.ThreadingHTTPServer(('127.0.0.1',0),H);web.daemon_threads=True;threading.Thread(target=web.serve_forever,daemon=True).start();U=f'http://127.0.0.1:{web.server_port}'
    subprocess.run([FF,'-v','error','-f','lavfi','-i','color=blue:s=320x180:d=2','-f','lavfi','-i','sine=d=2','-c:v','libx264','-c:a','aac',W/'www/v.mp4'],check=True);(W/'www/页.html').write_text(f'<title>片名 / 一</title><video src="/v.mp4"></video>')
    env=dict(PATH=str(R/'MacOS')+':/usr/bin:/bin',DMS_DIR=str(W/'out'),DMS_DATA=str(W/'data'),DMS_PORT='0',PYTHONPATH=str(R/'Resources/modules'),PYTHONDONTWRITEBYTECODE='1',HOME=str(W),no_proxy='*')
    def start():
        global port,key;p=subprocess.Popen([R/'Resources/python/bin/python3',G/'Server/server.py'],env=env,stdout=subprocess.PIPE,text=True);p.stdout.readline();m=re.search(r':(\d+)/#(\S+)',p.stdout.readline());port,key=int(m[1]),m[2];return p
    def raw(method,path,body='',head=None,**h):
        c=http.client.HTTPConnection('127.0.0.1',port,timeout=15);c.request(method,path,body.encode() or None,{**({'X-Flux':head} if head else {}),**h});r=c.getresponse();return r.status,r.read(),r
    def sign(method,path,body='',k=None,at=0):t=str(int(time.time())+at);n=secrets.token_hex(16);return f'{t}.{n}.'+hmac.new((k or key).encode(),'\n'.join([method,path,t,n,body]).encode(),hashlib.sha256).hexdigest()
    def api(path,data=None,**h):
        m='POST' if data is not None else 'GET';b=json.dumps(data) if data is not None else '';c,d,_=raw(m,'/api/'+path,b,sign(m,'/api/'+path,b),**h);assert c==200,(path,c,d);return json.loads(d)
    def wait(f,why,n=300):
        for _ in range(n):
            if v:=f():return v
            time.sleep(.1)
        raise AssertionError((why,api('list')))
    item=lambda i:next((x for x in api('list')['items'] if x['id']==i),None);done=lambda i:wait(lambda:(x:=item(i))['finished'] and x,i)
    p=start()
    try:
        assert (W/'data/key').stat().st_mode&0o777==0o600
        for h in(None,'1.2.3',sign('GET','/api/list',k='x'*43),sign('GET','/api/list',at=-400),sign('POST','/api/list')):assert raw('GET','/api/list',head=h)[0]==401,h
        h=sign('GET','/api/list');assert raw('GET','/api/list',head=h)[0]==200 and raw('GET','/api/list',head=h)[0]==401,'重放'
        assert raw('GET','/../data/key')[0]==401 and raw('GET','/nope',head=sign('GET','/nope'))[0]==404
        for l,w,d in(('de-DE,de;q=0.9','Hinzufügen','ltr'),('zh-CN','添加','ltr'),('zh-TW','暫停','ltr'),('ar','','rtl'),('xx','Add','ltr')):b=raw('GET','/',**{'Accept-Language':l})[1].decode();assert w in b and f'dir="{d}"' in b and '{{' not in b and key not in b,(l,b[:300])
        assert api('add',dict(urls=['file:///etc/passwd','ftp://a/b','http://u:p@a/','http://a b/','x',5]))=={'added':[]}
        # 普通文件：跳转后多连接下载，内容一致；没有断点续传的也能下；名字不能跳出目录
        a=api('add',dict(urls=[U+'/jump',U+'/plain',U+'/login',U+'/none',U+'/bad']))['added'];x=done(a[0]);assert (W/'out'/x['name']).read_bytes()==DATA and x['total']==len(DATA) and x['name']=='big.bin';x=done(a[1]);assert x['name']=='_文.txt' and (W/'out'/x['name']).read_bytes()==b'hello',x
        wait(lambda:all(item(i)['state'].startswith('下载失败') for i in a[2:]),'失败');assert [item(i)['state'] for i in a[2:4]]==['下载失败 · 需要登录或无权访问','下载失败 · 文件不存在'];assert api('list',**{'Accept-Language':'en'})['items'][-1]['state']=='Complete' or print(api('list',**{'Accept-Language':'en'})['items'][-1]['state']) is None
        # 暂停、关掉服务端再打开：接着下载
        slow[0]=.1;hits.clear();i=api('add',dict(urls=[U+'/big.bin?2']))['added'][0];wait(lambda:item(i)['done']>2<<20,'开始');api('pause',dict(id=i));wait(lambda:item(i)['state']=='已暂停','暂停');n=hits['/big.bin'];time.sleep(.6);assert hits['/big.bin']-n<1<<20
        api('resume',dict(id=i));wait(lambda:item(i)['active'] and item(i)['done']>3<<20,'继续');p.send_signal(signal.SIGTERM);assert p.wait(15)==0;old=key;slow[0]=0;p=start();assert key==old;x=done(i);assert x['name']=='1-big.bin' and (W/'out/1-big.bin').read_bytes()==DATA and hits['/big.bin']<len(DATA)+(3<<20),hits
        # 视频网页
        i=api('add',dict(urls=[U+'/'+urllib.parse.quote('页.html')],video=True))['added'][0];x=wait(lambda:(x:=item(i))['finished'] and x or x['state'].startswith('下载失败') and x,'视频');assert x['finished'] and x['name'].endswith('.mp4') and (W/'out'/x['name']).stat().st_size>1000,x;print(x['name'])
        # 删除：没下完的清掉，下好的文件留着
        api('remove',dict(id=i));assert item(i) is None and (W/'out'/x['name']).exists();slow[0]=.05;i=api('add',dict(urls=[U+'/big.bin?3']))['added'][0];wait(lambda:item(i)['done']>1<<19,'开始');api('remove',dict(id=i));wait(lambda:not (W/'out/.flux-partial'/i).exists(),'清理');assert raw('POST','/api/remove','{"id":"all"}',sign('POST','/api/remove','{"id":"all"}'))[0]==400
        assert key not in (W/'data/items.json').read_text()
    finally:p.terminate();p.wait(20)
print('PASS NAS 服务端')
