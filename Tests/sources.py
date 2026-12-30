# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""换新地址后续传、多个地址同时下载、旧固定分片进度的转换。只用本机服务器。"""
import http.server,json,os,re,signal,subprocess,sys,tempfile,threading,time
from pathlib import Path
CODE=Path(__file__).resolve().parents[1]/'Source/transfer.py'
DATA=os.urandom(24<<20);OTHER=bytes(len(DATA)//2)+DATA[len(DATA)//2:];hits={};slow={};seen={}
class H(http.server.BaseHTTPRequestHandler):
    protocol_version='HTTP/1.1'
    def log_message(self,*a):pass
    def fail(self,n,**h):
        self.send_response(n)
        for k,v in h.items():self.send_header(k,v)
        self.send_header('Content-Length','0');self.end_headers()
    def do_GET(self):
        p=self.path.split('?')[0][1:];seen[p]=seen.get(p,0)+1
        if p=='jump':return self.fail(302,Location='/final%d'%(seen[p]))
        if p=='loop':return self.fail(302,Location='/loop')
        if p=='expired' or p=='final1' and seen[p]>3 and EXPIRE:return self.fail(403)
        if p=='dies' and hits.get(p,0)>2<<20:return self.fail(500)
        d={'other':OTHER,'short':DATA[:-1]}.get(p,DATA)
        if p=='norange':
            self.send_response(200);self.send_header('Content-Length',str(len(d)));self.end_headers();return
        a,b=map(int,self.headers['Range'][6:].split('-'));self.send_response(206)
        if p!='notag':self.send_header('ETag','"%s"'%p)
        self.send_header('Content-Range',f'bytes {a}-{b}/{len(d)}');self.send_header('Content-Length',str(b-a+1));self.end_headers()
        try:
            for i in range(a,b+1,32768):
                n=min(32768,b+1-i);self.wfile.write(d[i:i+n]);hits[p]=hits.get(p,0)+n;time.sleep(slow.get(p,.012))
                if p=='dies' and hits[p]>2<<20:self.close_connection=True;self.connection.close();return
        except (OSError,ValueError):self.close_connection=True
class S(http.server.ThreadingHTTPServer):
    daemon_threads=True;request_queue_size=64
    def handle_error(self,*a):pass
EXPIRE=False
s=S(('127.0.0.1',0),H);threading.Thread(target=s.serve_forever,daemon=True).start();U=f'http://127.0.0.1:{s.server_port}/'
def run(p,stop=0,want=0,**k):
    cfg=dict(url=U+p,size=len(DATA),count=6,tag='"%s"'%re.sub('jump.*','final1',p.split('?')[0]),validator='ETag',timeout=6,retries=2);cfg.update(k)
    q=subprocess.Popen([sys.executable,'-I','-B',CODE],stdin=subprocess.PIPE,stderr=subprocess.PIPE);q.stdin.write(json.dumps(cfg).encode());q.stdin.close()
    if stop:
        for _ in range(400):
            if q.poll() is not None or done()>=stop:break
            time.sleep(.02)
        q.send_signal(signal.SIGTERM)
    rc=q.wait(60);err=q.stderr.read().decode();assert stop or rc==want,(p,rc,want,err[-400:]);return rc
state=lambda:json.loads(Path('ranges.json').read_text())
def done():
    try:return sum(b-a for a,b,c in state()['ranges'])
    except (OSError,ValueError):return 0
right=lambda:Path('payload').read_bytes()==DATA
def clean():
    for f in Path('.').iterdir():f.unlink()
    hits.clear();seen.clear();slow.clear()
def fixed(url,tag,blocks=12,part=.5):
    step=len(DATA)//blocks
    for i in range(blocks):Path(f'part{i}').write_bytes(DATA[i*step:i*step+int(step*(part if i%3 else 1))])
    Path('stamp').write_text(f'v3/{url}/{blocks}/{len(DATA)}/4/{tag}');return sum(p.stat().st_size for p in Path('.').glob('part*'))
with tempfile.TemporaryDirectory(prefix='flux-src-') as t:
    os.chdir(t)
    # 换地址：接着下载，只补剩余部分
    run('a',stop=4<<20);had=done();assert 4<<20<=had<len(DATA);hits.clear();run('b?sig=2',follow=True);assert right() and hits['b']<=len(DATA)-had+(2<<20),(had,hits);print('换地址续传',had,hits)
    # 内容不同、大小不同、已过期：报错并保留进度，之后换对的地址仍能续传
    clean();run('a',stop=4<<20);had=done();before=Path('payload').read_bytes()
    for p,rc,k in(('other',14,{}),('short',14,dict(size=len(DATA)-1)),('expired',11,{})):run(p,want=rc,follow=True,**k);assert done()==had and Path('payload').read_bytes()==before,p
    run('b',follow=True);assert right();print('内容不符时保留进度')
    # 同一地址内容变了：仍然从头下载
    clean();run('a',stop=4<<20);x=state();x['id']='old';Path('ranges.json').write_text(json.dumps(x));Path('payload').write_bytes(OTHER);run('a',follow=True);assert right();print('同地址文件变化后重新下载')
    # 固定分片的旧进度
    clean();had=fixed(U+'a','"a"');run('b',follow=True);assert right() and hits['b']<=len(DATA)-had+(2<<20) and not list(Path('.').glob('part*')) and not Path('stamp').exists()
    clean();had=fixed(U+'a','"a"');run('a',follow=True);assert right() and hits['a']<=len(DATA)-had+(1<<20)
    clean();fixed(U+'a','"a"');n=done();run('other',want=14,follow=True);assert done()>0;run('b',follow=True);assert right();print('固定分片转换')
    # 多个地址：都用上；大小或内容不同、过期、循环跳转、不支持分段的不用
    clean();bad=[U+x for x in('other','short','expired','loop','norange')]+['ftp://x/y','http://127.0.0.1:1/x'];run('a',mirrors=[U+'b',U+'jump2/../jump',*bad]);h=dict(hits);assert right(),h
    got={(x['state'],x['bytes']>0) for x in state()['sources']};use=[x for x in state()['sources'] if x['state']=='used'];assert len(use)==3 and all(x['bytes']>1<<20 for x in use) and got=={('used',True),('dropped',False)},state()['sources'];assert h.get('other',0)<300000;print('多地址',[x['bytes'] for x in use])
    # 同一地址从另一个网络接口再连一遍：lo0 可用，不存在的接口停用，不影响结果
    clean();run('a',nets=['lo0','en99']);assert right();got={x['net']:(x['state'],x['bytes']>1<<20) for x in state()['sources']};assert got=={'':('used',True),'lo0':('used',True),'en99':('dropped',False)},got
    clean();run('jump',nets=['lo0'],follow=True);assert right() and sum(x['state']=='used' for x in state()['sources'])==2;print('两个网络')
    # 主地址中途失效，由其他地址完成；其他地址中途坏掉也不影响
    clean();run('dies',mirrors=[U+'b']);assert right();clean();run('a',mirrors=[U+'dies']);assert right() and any(x['state']=='dropped' and x['bytes'] for x in state()['sources']);print('来源失效后继续')
    clean();run('expired',want=11,mirrors=[U+'b']);clean();run('a',count=1,mirrors=[U+'b']);assert right()
    # 限速由全部来源共享
    clean();t0=time.time();run('a',mirrors=[U+'b'],rate=8);assert right() and time.time()-t0>=2.8
    # 跳转后的地址有时效：失效后从原地址重新取得
    clean();EXPIRE=True;run('jump',follow=True,tag='',validator='Last-Modified');EXPIRE=False;assert right() and seen['final1']>3 and seen['jump']>1,seen
print('PASS 换地址续传和多地址下载')
