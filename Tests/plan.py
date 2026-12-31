# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""在隔离环境里启动 Download Manager：同一网站的同时下载数、多个网络、预约直播、按星期开始队列、完成后发消息、命令行添加迅雷链接。只用本机服务器"""
import base64,http.server,json,os,plistlib,re,shutil,subprocess,sys,tempfile,threading,time
from pathlib import Path
G=Path(__file__).resolve().parents[1];A=G/'DownloadManager.app/Contents';FF=os.environ.get('FLUX_TEST_FFMPEG') or shutil.which('ffmpeg') or sys.exit('测试需要带 libx264 的 ffmpeg：brew install ffmpeg')
DATA=os.urandom(6<<20);lock=threading.Lock();busy={};most={};told=[];air=[None];asked=[0];show=dict(look=0,cut=0);heard=set()
class S(http.server.BaseHTTPRequestHandler):
    def handle(s):
        try:super().handle()
        except (BrokenPipeError,ConnectionResetError):pass
    def log_message(*a):pass
    def send(s,b,code=200,t='application/octet-stream'):s.send_response(code);s.send_header('Content-Type',t);s.send_header('Content-Length',str(len(b)));s.end_headers();s.wfile.write(b)
    def do_POST(s):told.append((s.path,json.loads(s.rfile.read(int(s.headers['Content-Length'])))));s.send(b'')
    def do_GET(s):
        p=s.path.split('?')[0]
        if p=='/live.m3u8':
            asked[0]+=1
            if not air[0]:return s.send(b'',404)
            n=min(6,2+int(time.time()-air[0]));return s.send(('#EXTM3U\n#EXT-X-VERSION:3\n#EXT-X-TARGETDURATION:1\n#EXT-X-MEDIA-SEQUENCE:0\n'+''.join(f'#EXTINF:1.0,\ns{i}.ts\n' for i in range(n))+('#EXT-X-ENDLIST\n' if n==6 else '')).encode(),200,'application/vnd.apple.mpegurl')
        # 直播间：前两次打不开；主播中途断过一次，断开时网页仍说在播
        if p=='/show':
            player=(s.headers.get('User-Agent') or '').startswith('Lavf');show['look']+=not player
            if show['look']<3 or show['cut']>1:return s.send(b'',503)
            a=3*min(1,show['cut']);show['cut']+=player
            return s.send(('#EXTM3U\n#EXT-X-VERSION:3\n#EXT-X-TARGETDURATION:1\n#EXT-X-MEDIA-SEQUENCE:%d\n'%a+''.join(f'#EXTINF:1.0,\ns{i}.ts\n' for i in range(a,a+3))+('#EXT-X-ENDLIST\n' if player else '')).encode(),200,'application/vnd.apple.mpegurl')
        f=W/'www'/p[1:]
        if f.is_file():return s.send(f.read_bytes())
        m=re.match(r'bytes=(\d+)-(\d*)',s.headers.get('Range') or '');a=int(m[1]) if m else 0;b=min(len(DATA),int(m[2])+1 if m and m[2] else len(DATA))
        s.send_response(206 if m else 200);s.send_header('ETag','"v"');s.send_header('Content-Length',str(b-a))
        if m:s.send_header('Content-Range',f'bytes {a}-{b-1}/{len(DATA)}')
        s.end_headers()
        with lock:
            busy[p]=busy.get(p,0)+1;k=p[1:2];on={x for x,n in busy.items() if n and x[1:2]==k};most[k]=max(most.get(k,0),len(on))
        try:
            for i in range(a,b,65536):s.wfile.write(DATA[i:min(b,i+65536)]);time.sleep(.04 if b-a>1 else 0)
        finally:
            with lock:busy[p]-=1
srv=http.server.ThreadingHTTPServer(('127.0.0.1',0),S);threading.Thread(target=srv.serve_forever,daemon=True).start();U=f'http://127.0.0.1:{srv.server_port}/';V=f'http://localhost:{srv.server_port}/'
with tempfile.TemporaryDirectory(prefix='flux-plan-') as t:
    W=Path(os.path.realpath(t));(W/'www').mkdir();out=W/'out';out.mkdir();H=W/'home';D=H/'Library/Application Support/FluxLocal';D.mkdir(parents=True)
    subprocess.run([FF,'-v','error','-f','lavfi','-i','testsrc=s=320x180:r=25:d=6','-f','lavfi','-i','sine=d=6','-c:v','libx264','-g','25','-c:a','aac','-hls_time','1','-hls_list_size','0','-hls_segment_filename',W/'www/s%d.ts',W/'v.m3u8'],check=True)
    day=re.search(r'legalVersion="([\d-]+)"',(G/'Source/legal.swift').read_text())[1];n=time.localtime();now=n.tm_hour*60+n.tm_min;off=lambda d:(now+d)%1440;today=(n.tm_wday+1)%7+1
    # 现在就在时段里的队列要开始；只在别的日子的不开始
    weeks={'夜里':dict(on=True,**{'from':off(-1),'to':off(600)},days=[]),'别的日子':dict(on=True,**{'from':off(-1),'to':off(5)},days=[(today+2)%7+1])}
    (D/'state.plist').write_bytes(plistlib.dumps(dict(agreedTerms=day,extensionOffered=True,limit=8,queueNames=['主下载队列','夜里','别的日子'],queueWeeks=json.dumps(weeks).encode())))
    (D/'settings.json').write_text(json.dumps(dict(adaptive=True,sound=False,completed=False,clip=False,compact=False,autoClassify=True,retries=1,timeout=10,fragments=4,proxy='',exceptions='',skipped='',directory=str(out),extensions='zip',progressView='不显示',cli=True,nets=True,perSite=2,rules=[dict(host='127.0.0.1',files=1)],hook=U+'hook')))
    def item(i,u,**k):return dict(dict(id=f'00000000-0000-4000-8000-{i:012d}',url=u,name=f'{i}.bin',count=4,total=0,done=0,speed=0,state='等待中',queued=True,folder=out.as_uri()+'/'),**k)
    (D/'items.json').write_text(json.dumps([item(1,U+'a1'),item(2,U+'a2'),item(3,V+'b1'),item(4,V+'b2'),item(5,V+'b3'),
        item(6,V+'live.m3u8',name='6.mp4',stream=True,options=dict(**{'from':'','to':''},lang='',cover=False,wait=True)),
        item(7,'http://127.1.2.3:1/x',state='已暂停',queueName='别的日子'),item(8,U+'c1',state='已暂停',queueName='夜里'),
        item(9,V+'show',name='9.mp4',stream=True,options=dict(**{'from':'','to':''},lang='',cover=False,wait=True))]))
    env=dict(HOME=str(H),CFFIXED_USER_HOME=str(H),PATH='/usr/bin:/bin',FLUX_TEST_NETS='lo0');app=subprocess.Popen([A/'MacOS/DownloadManager'],env=env,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    cli=lambda *a:subprocess.run([A/'Resources/dm',*a],env=env,capture_output=True,text=True,timeout=60)
    def look():
        l={int(x['id'][-12:]):x for x in json.loads(cli('list','--json').stdout or '[]') if x['id'].startswith('00000000')}
        if 9 in l:heard.add(l[9]['state'])
        return l
    def wait(f,why,n=400):
        for _ in range(n):
            if v:=f():return v
            time.sleep(.1)
        raise AssertionError((why,cli('list').stdout,most,asked))
    try:
        wait(lambda:cli('list').returncode==0,'启动');nets=set()
        def two():
            for f in D.rglob('ranges.json'):
                try:nets.update((x.get('net'),x['state'],x['bytes']>0) for x in json.loads(f.read_text())['sources'])
                except (OSError,ValueError,KeyError):pass
            return {('','used',True),('lo0','used',True)}<=nets
        wait(two,'两个网络');wait(lambda:asked[0]>1 and look()[6]['state'].lower().startswith(('waiting','等待开播')),'等待开播');assert not look()[6]['active'];air[0]=time.time()
        wait(lambda:all(look()[i]['finished'] for i in(1,2,3,4,5,8)),'完成');assert most['a']==1 and most['b']==2,most
        for i in(1,2,3,4,5,8):assert (out/f'{i}.bin').read_bytes()==DATA,i
        x=wait(lambda:look()[6]['finished'] and look()[6],'录制');r=subprocess.run([FF,'-hide_banner','-i',x['path']],capture_output=True,text=True).stderr;assert 'Video: h264' in r and re.search(r'Duration: 00:00:0[3-6]',r),r
        # 打不开网页不能当成没开播；中途断开后要接着录，合成一个文件
        x=wait(lambda:look()[9]['finished'] and look()[9],'断开后接着录');r=subprocess.run([FF,'-hide_banner','-i',x['path']],capture_output=True,text=True).stderr;assert 'Video: h264' in r and re.search(r'Duration: 00:00:0[5-7]',r),(show,heard,r)
        assert any('没查到' in h or "Couldn't check" in h for h in heard),heard
        assert not look()[7]['finished'] and not look()[7]['active'] and not look()[7]['waiting'],look()[7]
        link='thunder://'+base64.b64encode(f'AA{V}d1.binZZ'.encode()).decode();i=cli('add',link).stdout.strip();wait(lambda:cli('wait',i).returncode==0,'迅雷链接');assert (out/'d1.bin').read_bytes()==DATA
        wait(lambda:len(told)>=8,'消息');x=next(b for p,b in told if b['name']=='1.bin');assert x['event']=='finished' and x['size']==len(DATA) and x['site']=='127.0.0.1' and all(p=='/hook' and '://' not in json.dumps(b) for p,b in told),told
    finally:app.terminate();app.wait(20)
print('PASS 按网站、按星期、多网络、预约直播和完成消息')
