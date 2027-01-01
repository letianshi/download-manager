# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
# Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""在隔离环境里启动 Download Manager：断线后自动接着下、订阅、自动命名、只存声音、带密码自动解压、内容重复、统计和 aria2 接口。另查屏蔽 BT 客户端和本机字幕。只用本机服务器。"""
import hashlib,http.client,http.server,json,os,plistlib,re,shutil,socket,subprocess,sys,tempfile,threading,time
from pathlib import Path
G=Path(__file__).resolve().parents[1];A=G/'DownloadManager.app/Contents';FF=os.environ.get('FLUX_TEST_FFMPEG') or shutil.which('ffmpeg') or sys.exit('测试需要带 libx264 的 ffmpeg：brew install ffmpeg')
BIG=os.urandom(8<<20);SAME=os.urandom(300000);down=[False];seen=[]
class S(http.server.BaseHTTPRequestHandler):
    def log_message(*a):pass
    def handle(s):
        try:super().handle()
        except OSError:pass
    do_HEAD=lambda s:s.do_GET()
    def do_GET(s):
        p=s.path.split('?')[0];seen.append((p,s.headers.get('Referer')))
        if p=='/big.bin' and down[0]:s.connection.shutdown(socket.SHUT_RDWR);s.close_connection=True;return
        b={'/big.bin':BIG,'/one.bin':SAME,'/two.bin':SAME,'/ep.mp3':SAME[:9999],'/rpc.bin':SAME[:7777]}.get(p)
        if p=='/feed':b=f'<rss><channel><title>Pod</title><item><title>New show</title><guid>n</guid><enclosure url="{U}ep.mp3"/></item><item><title>Old</title><guid>old</guid><enclosure url="{U}old.mp3"/></item></channel></rss>'.encode()
        f=W/'www'/p.lstrip('/');b=f.read_bytes() if b is None and f.is_file() else b
        if b is None:s.send_response(404);s.send_header('Content-Length','0');s.end_headers();return
        m=re.match(r'bytes=(\d+)-(\d*)',s.headers.get('Range') or '');a=int(m[1]) if m else 0;e=min(len(b),int(m[2])+1 if m and m[2] else len(b))
        s.send_response(206 if m else 200);s.send_header('ETag','"v1"');s.send_header('Accept-Ranges','bytes');s.send_header('Content-Length',str(e-a))
        if m:s.send_header('Content-Range',f'bytes {a}-{e-1}/{len(b)}')
        s.end_headers()
        if s.command!='GET':return
        for i in range(a,e,65536):
            if p=='/big.bin':
                if down[0]:s.connection.shutdown(socket.SHUT_RDWR);return
                time.sleep(.03)
            s.wfile.write(b[i:min(e,i+65536)])
srv=http.server.ThreadingHTTPServer(('127.0.0.1',0),S);threading.Thread(target=srv.serve_forever,daemon=True).start();U=f'http://127.0.0.1:{srv.server_port}/'
def bt(W):
    # 名称以 -XL 开头的下载端连不上，别的能连上
    def enc(x):
        if isinstance(x,int):return b'i%de'%x
        if isinstance(x,str):x=x.encode()
        return b'%d:'%len(x)+x if isinstance(x,bytes) else b'd'+b''.join(enc(k)+enc(v) for k,v in sorted(x.items()))+b'e'
    d=W/'bt';(d/'s').mkdir(parents=True);data=os.urandom(1<<20);(d/'s/f.bin').write_bytes(data);H=enc({'name':'f.bin','length':len(data),'piece length':65536,'pieces':b''.join(hashlib.sha1(data[i:i+65536]).digest() for i in range(0,len(data),65536))})
    class T(http.server.BaseHTTPRequestHandler):
        def log_message(*a):pass
        def do_GET(s):b=enc({'interval':3,'min interval':1,'peers':b'' if 'port=17201' in s.path else socket.inet_aton('127.0.0.1')+(17201).to_bytes(2,'big')});s.send_response(200);s.send_header('Content-Length',str(len(b)));s.end_headers();s.wfile.write(b)
    t=http.server.ThreadingHTTPServer(('127.0.0.1',0),T);threading.Thread(target=t.serve_forever,daemon=True).start();(d/'t.torrent').write_bytes(b'd'+enc('announce')+enc(f'http://127.0.0.1:{t.server_port}/a')+enc('info')+H+b'e')
    run=lambda to,port,*a,**k:subprocess.Popen([A/'MacOS/aria2c','--no-conf','--enable-dht=false','--enable-dht6=false','--bt-enable-lpd=false','--listen-port',str(port),'--dir',d/to,*a,d/'t.torrent'],stdout=subprocess.DEVNULL,env=dict(PATH='/usr/bin:/bin',HOME=str(d),**k))
    s=run('s',17201,'-V','--seed-ratio=0',FLUX_BLOCK='-XL,-SD');time.sleep(1);x=run('x',17211,'--peer-id-prefix=-XL0019-','--seed-time=0','--bt-stop-timeout=12');y=run('y',17221,'--seed-time=0','--bt-stop-timeout=12')
    try:
        y.wait(30);x.wait(40);f=d/'x/f.bin';assert (d/'y/f.bin').read_bytes()==data,'普通客户端应能下载'
        assert x.returncode!=0 and (not f.exists() or f.read_bytes()!=data),'没有屏蔽'
    finally:
        for p in(s,x,y):
            if p.poll() is None:p.terminate();p.wait()
    # 主程序确实把名单交给 aria2
    s=(G/'Source/bittorrent.swift').read_text();assert s.count('Aria.block(')==2
with tempfile.TemporaryDirectory(prefix='flux-auto-') as t:
    W=Path(os.path.realpath(t));www=W/'www';(www/'v').mkdir(parents=True);out=W/'out';out.mkdir();H=W/'home';D=H/'Library/Application Support/FluxLocal';D.mkdir(parents=True);errs=[]
    def guard(f,*a):
        try:f(*a)
        except BaseException as e:errs.append(repr(e))
    side=threading.Thread(target=guard,args=(bt,W));side.start()
    subprocess.run([FF,'-v','error','-y','-f','lavfi','-i','testsrc=s=320x180:r=25:d=4','-f','lavfi','-i','sine=d=4','-c:v','libx264','-g','25','-c:a','aac','-hls_time','2','-hls_list_size','0',www/'v/a.m3u8'],check=True)
    (W/'in').mkdir();(W/'in/x.txt').write_text('inside');subprocess.run(['/usr/bin/zip','-q','-P','open me',www/'locked.zip','x.txt'],cwd=W/'in',check=True);shutil.copy(www/'locked.zip',www/'other.zip')
    subprocess.run(['/usr/bin/zip','-q','-P','unknown',www/'other.zip','x.txt'],cwd=W/'in');(www/'other.zip').unlink();subprocess.run(['/usr/bin/zip','-q','-P','unknown',www/'other.zip','x.txt'],cwd=W/'in',check=True)
    day=re.search(r'legalVersion="([\d-]+)"',(G/'Source/legal.swift').read_text())[1];(D/'state.plist').write_bytes(plistlib.dumps(dict(agreedTerms=day,extensionOffered=True,limit=8)))
    port_free=subprocess.run(['lsof','-nP','-iTCP:6800','-sTCP:LISTEN'],capture_output=True).returncode!=0
    (D/'settings.json').write_text(json.dumps(dict(adaptive=True,sound=False,completed=False,clip=False,compact=False,autoClassify=False,retries=0,timeout=5,fragments=4,proxy='',exceptions='',skipped='',directory=str(out),extensions='zip',progressView='不显示',cli=True,aria=True,unpack=True,naming=dict(on=True,file='{site} {name}',sub='sub/{site}'))))
    (D/'archive.json').write_text('["wrong","open me"]')
    (D/'feeds.json').write_text(json.dumps([dict(id='00000000-0000-4000-8000-0000000000aa',url=U+'feed',title='Pod',words='',video=False,on=True,seen=['old'])]))
    def item(n,**k):return dict(dict(id=f'00000000-0000-4000-8000-{n:012d}',name=f'{n}.mp4',count=4,total=0,done=0,speed=0,state='等待中',queued=True,folder=out.as_uri()+'/'),**k)
    (D/'items.json').write_text(json.dumps([item(1,url=U+'big.bin',name='big.bin'),item(2,url=U+'v/a.m3u8',name='clip.mp4',stream=True,options=dict(**{'from':'','to':'','lang':'','cover':False,'cap':720,'sound':'mp3'})),
        item(3,url=U+'locked.zip',name='locked.zip'),item(4,url=U+'other.zip',name='other.zip'),item(5,url=U+'one.bin',name='one.bin')]))
    env=dict(HOME=str(H),CFFIXED_USER_HOME=str(H),PATH='/usr/bin:/bin');app=subprocess.Popen([A/'MacOS/DownloadManager'],env=env,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    cli=lambda *a:subprocess.run([A/'Resources/dm',*a],env=env,capture_output=True,text=True,timeout=60)
    def items():
        try:return {x['id']:x for x in json.loads((D/'items.json').read_text())}
        except (ValueError,OSError):return {}
    def wait(f,why,n=400):
        for _ in range(n):
            v=f()
            if v:return v
            time.sleep(.1)
        raise AssertionError((why,cli('list','--json').stdout[-3000:],items()))
    I=lambda n:items().get(f'00000000-0000-4000-8000-{n:012d}',{})
    live=lambda:json.loads(cli('list','--json').stdout or '[]')
    try:
        C=D/'control.json';wait(lambda:C.exists() and json.loads(C.read_text())['port'],'没有启动')
        big=lambda:next(x for x in live() if x['name']=='big.bin');wait(lambda:big()['done']>1<<20,'没有开始');down[0]=True
        wait(lambda:big()['waiting'] and not big()['active'],'断线后应等待重试');assert (I(1)['state']=='网络中断，恢复后自动继续' or I(1)['state'].startswith('等待重试 · ')) and not I(1).get('file'),I(1);had=big()['done'];assert had>0
        time.sleep(1);down[0]=False;wait(lambda:I(1).get('file'),'没有自动接着下');assert (out/'big.bin').read_bytes()==BIG
        wait(lambda:I(2).get('file'),'声音');assert I(2)['name']=='clip.mp3' and (out/'clip.mp3').exists() and not (out/'clip.mp4').exists()
        e=subprocess.run([FF,'-i',out/'clip.mp3'],capture_output=True,text=True).stderr;assert 'Audio: mp3' in e and 'Video:' not in e,e
        wait(lambda:(out/'locked/x.txt').exists(),'没有自动解压');assert (out/'locked/x.txt').read_text()=='inside'
        wait(lambda:I(4)['state']!='已完成' and I(4).get('file'),'密码不对应说明',80);assert not (out/'other').exists() and '密码' in I(4)['state'],I(4)
        wait(lambda:(out/'sub/127.0.0.1/127.0.0.1 New show.mp3').exists(),'订阅没有下载');assert not any(p=='/old.mp3' for p,_ in seen);f=json.loads((D/'feeds.json').read_text())[0];assert f['checked'] and set(f['seen'])=={'n','old'}
        n=cli('add',U+'two.bin').stdout.strip();same=out/'sub/127.0.0.1/127.0.0.1 two.bin';wait(lambda:same.exists(),'自动命名');wait(lambda:items().get(n,{}).get('state')=='已完成 · 内容与已有文件相同','没有提示内容重复',60)
        s=json.loads((D/'stats.json').read_text())['days'];assert sum(v['127.0.0.1'][1] for v in s.values())>=6 and (D/'stats.json').stat().st_size<500
        if port_free:
            key=wait(lambda:json.loads(C.read_text()).get('aria'),'没有密钥');assert C.stat().st_mode&0o777==0o600
            def rpc(m,*a,k=key,raw=None,path='/jsonrpc'):
                c=http.client.HTTPConnection('127.0.0.1',6800,timeout=10);c.request('POST',path,raw or json.dumps(dict(jsonrpc='2.0',id=7,method=m,params=([f'token:{k}'] if k is not None else [])+list(a))));r=c.getresponse();b=r.read();return r,json.loads(b or b'null')
            for bad in(None,'','x'*len(key)):r,b=rpc('aria2.addUri',[U+'rpc.bin'],k=bad);assert b['error']['message']=='Unauthorized' and r.status==400,b
            assert not any(p=='/rpc.bin' for p,_ in seen)
            r,b=rpc('aria2.addUri',[U+'rpc.bin'],dict(out='../../named.bin',dir='/tmp',header=['Referer: https://from.example/','Cookie: a=b']));g=b['result'];assert len(g)==16 and not r.getheader('Access-Control-Allow-Origin'),b
            wait(lambda:rpc('aria2.tellStatus',g)[1]['result']['status']=='complete','RPC 任务没有完成');q=rpc('aria2.tellStatus',g,['status','files'])[1]['result'];assert set(q)=={'status','files'} and q['files'][0]['path']==str(out/'named.bin') and (out/'named.bin').read_bytes()==SAME[:7777],q
            assert ('/rpc.bin','https://from.example/') in seen
            for m,*a in(('aria2.remove',g),('aria2.changeGlobalOption',{'dir':'/'}),('aria2.shutdown',),('aria2.tellStatus','ffffffffffffffff'),('aria2.addUri',['file:///etc/passwd']),('aria2.addUri','x')):assert 'error' in rpc(m,*a)[1],m
            assert rpc('aria2.getVersion')[1]['result']['version'] and int(rpc('aria2.getGlobalStat')[1]['result']['numStopped'])>=6 and rpc('aria2.tellActive')[1]['result']==[]
            b=rpc('',raw=json.dumps(dict(id=1,method='system.multicall',params=[[dict(methodName='aria2.getVersion',params=['token:'+key]),dict(methodName='aria2.getVersion',params=[]),dict(methodName='system.multicall',params=[])]])))[1]['result'];assert isinstance(b[0],list) and b[1]['code']==1 and b[2]['code']==1,b
            assert len(rpc('',raw=json.dumps([dict(id=1,method='system.listMethods'),dict(id=2,method='nope')]))[1])==2 and rpc('aria2.getVersion',path='/')[0].status==404
            c=http.client.HTTPConnection('127.0.0.1',6800,timeout=10);c.request('GET','/jsonrpc');assert c.getresponse().status==404
            assert '127.0.0.1:6800' in subprocess.run(['lsof','-nP','-a','-p',str(app.pid),'-iTCP:6800','-sTCP:LISTEN'],capture_output=True,text=True).stdout
        else:print('跳过 aria2 接口：6800 端口被占用')
    finally:
        app.terminate();app.wait(10);side.join()
    assert not errs,errs
print('PASS 断线重试、订阅、自动命名、声音、解压密码、重复内容、统计、aria2 接口和 BT 屏蔽')
