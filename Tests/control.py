# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""在隔离环境里启动 Download Manager，走一遍命令行、MCP、签名和重放、网站规则、校验值、来源网站、防睡眠、直播录制、视频片段和封面。只用本机服务器。"""
import hashlib,hmac,http.client,http.server,json,os,plistlib,re,shutil,subprocess,sys,tempfile,threading,time
from pathlib import Path
G=Path(__file__).resolve().parents[1];A=G/'DownloadManager.app/Contents';FF=os.environ.get('FLUX_TEST_FFMPEG') or shutil.which('ffmpeg') or sys.exit('测试需要带 libx264 的 ffmpeg：brew install ffmpeg')
DATA=os.urandom(3<<20);SLOW=os.urandom(6<<20);seen=[];peak={'now':0,'max':0};lock=threading.Lock();start=time.time()
class S(http.server.BaseHTTPRequestHandler):
    def handle(s):
        try:super().handle()
        except (BrokenPipeError,ConnectionResetError):pass
    def log_message(*a):pass
    def send(s,b,t='application/octet-stream',code=200,**h):
        s.send_response(code);s.send_header('Content-Type',t);s.send_header('Content-Length',str(len(b)))
        for k,v in h.items():s.send_header(k.replace('_','-'),v)
        s.end_headers()
        if s.command=='GET':s.wfile.write(b)
    do_HEAD=lambda s:s.do_GET()
    def do_GET(s):
        p=s.path.split('?')[0];seen.append((p,s.headers.get('Referer')))
        if p in('/slow.bin','/rule.bin'):
            m=re.match(r'bytes=(\d+)-(\d*)',s.headers.get('Range') or '');a=int(m[1]) if m else 0;b=min(len(SLOW),int(m[2])+1 if m and m[2] else len(SLOW))
            s.send_response(206 if m else 200);s.send_header('ETag','"v1"');s.send_header('Content-Length',str(b-a))
            if m:s.send_header('Content-Range',f'bytes {a}-{b-1}/{len(SLOW)}')
            s.end_headers()
            with lock:
                if p=='/rule.bin' and b-a>1:peak['now']+=1;peak['max']=max(peak['max'],peak['now'])
            try:
                for i in range(a,b,65536):s.wfile.write(SLOW[i:min(b,i+65536)]);time.sleep(.02 if b-a>1 else 0)
            finally:
                with lock:
                    if p=='/rule.bin' and b-a>1:peak['now']-=1
            return
        if p=='/live/live.m3u8':
            # 每秒多一段，第 6 秒后结束
            n=min(8,2+int(time.time()-live[0])) if live else 2
            if not live:live.append(time.time())
            return s.send(('#EXTM3U\n#EXT-X-VERSION:3\n#EXT-X-TARGETDURATION:1\n#EXT-X-MEDIA-SEQUENCE:0\n'+''.join(f'#EXTINF:1.0,\ns{i}.ts\n' for i in range(n))+('#EXT-X-ENDLIST\n' if n==8 else '')).encode(),'application/vnd.apple.mpegurl')
        f=W/'www'/p.lstrip('/')
        if p=='/hot.jpg' and s.headers.get('Referer')!='https://gallery.example/':return s.send(b'no',code=403)
        s.send(f.read_bytes(),{'.html':'text/html','.jpg':'image/jpeg','.m3u8':'application/vnd.apple.mpegurl'}.get(f.suffix,'application/octet-stream')) if f.is_file() else s.send(b'',code=404)
live=[];srv=http.server.ThreadingHTTPServer(('127.0.0.1',0),S);threading.Thread(target=srv.serve_forever,daemon=True).start();U=f'http://127.0.0.1:{srv.server_port}/'
with tempfile.TemporaryDirectory(prefix='flux-control-') as t:
    W=Path(os.path.realpath(t));www=W/'www';(www/'live').mkdir(parents=True);out=W/'out';out.mkdir();rules=W/'rules';H=W/'home';D=H/'Library/Application Support/FluxLocal';D.mkdir(parents=True)
    run=lambda *a:subprocess.run([FF,'-v','error','-y',*map(str,a)],check=True)
    run('-f','lavfi','-i','testsrc=s=320x180:r=25:d=8','-f','lavfi','-i','sine=d=8','-c:v','libx264','-g','25','-c:a','aac','-hls_time','1','-hls_list_size','0','-hls_segment_filename',www/'live/s%d.ts',www/'live/vod.m3u8')
    run('-f','lavfi','-i','testsrc=s=320x180:d=1','-frames:v','1',www/'cover.jpg');(www/'hot.jpg').write_bytes((www/'cover.jpg').read_bytes());(www/'ok.bin').write_bytes(DATA)
    day=re.search(r'legalVersion="([\d-]+)"',(G/'Source/legal.swift').read_text())[1];(D/'state.plist').write_bytes(plistlib.dumps(dict(agreedTerms=day,extensionOffered=True,limit=8)))
    base=dict(adaptive=True,sound=False,completed=False,clip=False,compact=False,autoClassify=True,retries=1,timeout=10,fragments=4,proxy='',exceptions='',skipped='',directory=str(out),extensions='zip',progressView='不显示',cli=True)
    (D/'settings.json').write_text(json.dumps(dict(base,rules=[dict(host='127.0.0.1',count=2,folder=str(rules))])))
    def item(n,**k):return dict(dict(id=f'00000000-0000-4000-8000-{n:012d}',name=f'{n}.mp4',count=4,total=0,done=0,speed=0,state='等待中',queued=True,folder=out.as_uri()+'/'),**k)
    (D/'items.json').write_text(json.dumps([
        item(1,url=U+'live/live.m3u8',stream=True),item(2,url=U+'live/vod.m3u8',stream=True,options=dict(**{'from':'0:02','to':'5','lang':'','cover':False})),
        item(3,url=U+'ok.bin',name='good.bin',sum=hashlib.sha256(DATA).hexdigest()),item(4,url=U+'ok.bin?2',name='bad.bin',sum='0'*64),
        item(5,url=U+'hot.jpg',name='hot.jpg',referer='https://gallery.example/'),
        # 列表很长时，命令行也要能找到最后一个
        *[item(n,url=U+f'gone{n}.bin',name=f'{n}.bin',state='已暂停',queued=False) for n in range(1000,1230)]]))
    env=dict(HOME=str(H),CFFIXED_USER_HOME=str(H),PATH='/usr/bin:/bin');app=subprocess.Popen([A/'MacOS/DownloadManager'],env=env,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    cli=lambda *a,**k:subprocess.run([A/'Resources/dm',*a],env=env,capture_output=True,text=True,timeout=60,**k)
    def wait(f,why,n=300):
        for _ in range(n):
            v=f()
            if v:return v
            time.sleep(.1)
        raise AssertionError((why,cli('list','--json').stdout[-3000:],[str(p) for p in D.rglob('*')][:30]))
    items=lambda:{x['id']:x for x in json.loads(cli('list','--json').stdout or '[]')}
    try:
        C=D/'control.json';wait(lambda:C.exists() and json.loads(C.read_text())['port'],'没有启动控制端口');assert C.stat().st_mode&0o777==0o600
        k=json.loads(C.read_text())
        assert subprocess.run(['lsof','-nP','-a','-p',str(app.pid),'-iTCP','-sTCP:LISTEN'],capture_output=True,text=True).stdout.count('127.0.0.1:')==1,'只应监听本机'
        # 签名：错误密钥、改动内容、过期时间和重放都要拒绝
        def raw(key=k['key'],ts=None,nonce=None,path='/api/list',signed=None,method='GET'):
            ts=str(int(time.time()) if ts is None else ts);nonce=nonce or os.urandom(16).hex();mac=hmac.new(key.encode(),'\n'.join([method,signed or path,ts,nonce,'']).encode(),hashlib.sha256).hexdigest()
            c=http.client.HTTPConnection('127.0.0.1',k['port'],timeout=10);c.request(method,path,headers={'X-Flux':f'{ts}.{nonce}.{mac}'});return c.getresponse().status
        assert raw()==200 and raw(key=k['phone'])==401 and raw(ts=time.time()//1-900)==401 and raw(signed='/x')==401 and raw(nonce='a'*32)==200 and raw(nonce='a'*32)==401 and raw(path='/')==404
        c=http.client.HTTPConnection('127.0.0.1',k['port'],timeout=10);c.request('GET','/api/list');r=c.getresponse();assert r.status==401 and not r.getheader('Access-Control-Allow-Origin')
        # 命令行：添加、查看、暂停、继续、等待；同时检查防睡眠和网站规则
        a=cli('add',U+'rule.bin');i=a.stdout.strip();assert a.returncode==0 and len(i)==36,a
        awake=lambda:f'pid {app.pid}(' in subprocess.run(['pmset','-g','assertions'],capture_output=True,text=True).stdout
        wait(lambda:items()[i]['done']>300000,'没有开始');wait(awake,'下载时没有阻止睡眠',30)
        assert cli('pause',i[:8]).stdout.strip()=='1';wait(lambda:not items()[i]['active'],'没有暂停');assert cli('resume',i).stdout.strip()=='1'
        w=cli('wait',i);assert w.returncode==0,(w,items()[i]);assert Path(items()[i]['path'])==rules/'rule.bin' and (rules/'rule.bin').read_bytes()==SLOW and peak['max']==2,peak
        assert cli('add','file:///etc/passwd').returncode==1 and cli('pause','zzz').returncode==1 and cli('add',U+'rule.bin#','ftp://u:p@h/x').returncode==1
        # MCP
        q=[dict(id=1,method='initialize',params=dict(protocolVersion='2025-06-18')),dict(method='notifications/initialized'),dict(id=2,method='tools/list'),dict(id=3,method='tools/call',params=dict(name='add_download',arguments=dict(urls=[U+'ok.bin?mcp']))),dict(id=4,method='tools/call',params=dict(name='delete',arguments={})),dict(id=5,method='nope')]
        m=[json.loads(l) for l in cli('mcp',input='\n'.join(json.dumps(dict(x,jsonrpc='2.0')) for x in q)+'\n').stdout.splitlines()]
        assert [x['id'] for x in m]==[1,2,3,4,5] and len(m[1]['result']['tools'])==4 and not m[2]['result']['isError'] and m[3]['result']['isError'] and m[4]['error']['code']==-32601,m
        n=json.loads(m[2]['result']['content'][0]['text'])['added'][0];wait(lambda:items()[n]['finished'],'MCP 添加的没有下载')
        I=lambda n:items()[item(n)['id'].upper()]
        wait(lambda:I(3)['finished'] and I(5)['finished'] and I(2)['finished'],'普通任务没有完成');assert (out/'good.bin').read_bytes()==DATA and (out/'hot.jpg').stat().st_size>500
        wait(lambda:not I(4)['active'] and not I(4)['waiting'],'校验');assert not list(out.glob('*bad*'))
        def length(f):
            e=subprocess.run([FF,'-i',str(f)],capture_output=True,text=True).stderr;m=re.search(r'Duration: (\d+):(\d+):([\d.]+)',e);return int(m[1])*3600+int(m[2])*60+float(m[3]),e
        assert 2<length(out/'2.mp4')[0]<4.5,length(out/'2.mp4')
        wait(lambda:I(1)['finished'],'直播没有存下');d,e=length(out/'1.mp4');assert 7<d<9 and 'h264' in e and 'aac' in e,(d,e)
        wait(lambda:not awake(),'下载完仍阻止睡眠',50)
        # 第 200 个以后的也能找到；给 AI 工具的清单只列最近 200 个；太长的文件名截短后扩展名还在
        far=item(1229)['id'];assert far in items() and len(items())>230 and cli('pause',far).stdout.strip()=='1'
        m=json.loads(cli('mcp',input=json.dumps(dict(jsonrpc='2.0',id=1,method='tools/call',params=dict(name='list_downloads',arguments={})))+'\n').stdout);assert len(json.loads(m['result']['content'][0]['text'])['items'])==200
        i=cli('add',U+'%E9%95%BF'*100+'.tar.gz').stdout.strip();x=items()[i]['name'];assert x.endswith('长.tar.gz') and len(x.encode())<=200,x
    finally:
        app.terminate();app.wait(10)
    assert 'not running' in cli('list').stderr
print('PASS 命令行、MCP、签名、网站规则、校验值、来源网站、防睡眠、直播和片段')
