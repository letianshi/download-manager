# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
# Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""不好伺候的网站：限制连接数、连接卡住、某条特别慢、老是断线、要经过代理、没有版本标识。都要下完，内容一字不差。只用本机服务器和临时文件夹。"""
import hashlib,json,os,plistlib,re,socket,ssl,subprocess,sys,tempfile,threading,time,urllib.parse as U
from pathlib import Path
G=Path(__file__).resolve().parents[1];A=G/'DownloadManager.app/Contents';CODE=G/'Source/transfer.py';M=1<<20
DATA=b''.join(hashlib.shake_256(bytes([i])).digest(M) for i in range(64))
class Site:
    """mode 写在网址第一段：cap 每秒 2 MB、最多 4 条；deny 多出来的给 403；later 带 Retry-After；stall 第三条卡住；crawl 第三条极慢；drop 常断线；bare 没有版本标识、最多 4 条；slow 和 gone 断开 1.2 秒后才算空出来，期间给 403，gone 发够 5 MB 后一直 403"""
    def __init__(s,tls=None):
        s.tls=tls;s.now={};s.sent={};s.count={};s.no={};s.top={};s.lock=threading.Lock();s.k=socket.socket();s.k.bind(('127.0.0.1',0));s.k.listen(256);s.port=s.k.getsockname()[1];s.url=('https' if tls else 'http')+f'://localhost:{s.port}/'
        threading.Thread(target=s.run,daemon=True).start()
    def run(s):
        while True:threading.Thread(target=s.serve,args=(s.k.accept()[0],),daemon=True).start()
    def serve(s,c):
        b=b'';held=None
        try:
            if s.tls:c=s.tls.wrap_socket(c,server_side=True)
            while True:
                while b'\r\n\r\n' not in b:
                    d=c.recv(65536)
                    if not d:return
                    b+=d
                head,b=b.split(b'\r\n\r\n',1);head=head.decode('latin1');path=head.split()[1];mode=path.split('/')[1];size=int(path.split('/')[2])*M;r=re.search(r'(?i)\r\nrange: bytes=(\d+)-(\d*)',head)
                a,e=(int(r[1]),min(size,int(r[2])+1 if r[2] else size)) if r else (0,size);big=e-a>1
                with s.lock:
                    if big:s.count[path]=n=s.count.get(path,0)+1
                    over=big and (mode in('cap','deny','later','bare','long') and s.now.get(path,0)>=4 or mode in('slow','gone') and held is None and s.now.get(path,0)>=4 or mode=='gone' and s.sent.get(path,0)>=5*M)
                    if over:s.no[path]=s.no.get(path,0)+1
                    elif big and held is None:held=path;s.now[path]=s.now.get(path,0)+1;s.top[path]=max(s.top.get(path,0),s.now[path])
                if over:c.sendall((f'HTTP/1.1 {403 if mode in("deny","slow","gone") else 503} No\r\n'+('Retry-After: 1\r\n' if mode=='later' else 'Retry-After: 60\r\n' if mode=='long' else '')+'Content-Length: 0\r\nConnection: close\r\n\r\n').encode());return
                c.sendall((f'HTTP/1.1 {206 if r else 200} OK\r\nContent-Type: application/octet-stream\r\nContent-Length: {e-a}\r\n'+('' if mode in('bare','vague') else 'ETag: "v"\r\n')+(f'Content-Range: bytes {a}-{e-1}/{'*' if mode=='vague' else size}\r\n' if r else '')+'\r\n').encode())
                speed=2*M if mode in('slow','gone','cap','deny','later','bare','long','vague') else 20000 if mode=='crawl' and big and n==3 else 8*M if mode=='crawl' else 0;t=time.time();pos=a
                while pos<e:
                    d=DATA[pos:min(e,pos+(4096 if speed==20000 else 65536))]
                    if mode=='drop' and big and pos>a and hash((pos,n))%40==0:return
                    if mode=='stall' and big and n==3 and pos-a>200000:time.sleep(60);return
                    c.sendall(d);pos+=len(d);s.sent[path]=s.sent.get(path,0)+len(d)
                    if speed and (w:=t+(pos-a)/speed-time.time())>0:time.sleep(w)
                if held and mode not in('slow','gone'):
                    with s.lock:s.now[held]-=1;held=None
        except (OSError,ValueError):pass
        finally:
            c.close()
            if held:
                if mode in('slow','gone'):time.sleep(1.2)
                with s.lock:s.now[held]-=1
class Proxy:
    def __init__(s,socks):
        s.socks=socks;s.n=0;s.tunnels=0;s.k=socket.socket();s.k.bind(('127.0.0.1',0));s.k.listen(128);s.url=('socks5h' if socks else 'http')+f'://127.0.0.1:{s.k.getsockname()[1]}';threading.Thread(target=s.run,daemon=True).start()
    def run(s):
        while True:threading.Thread(target=s.serve,args=(s.k.accept()[0],),daemon=True).start()
    def pipe(s,a,b,cut=b''):
        try:
            while d:=a.recv(262144):b.sendall(d.replace(cut,b'') if cut else d)
        except OSError:pass
        for x in(a,b):
            try:x.shutdown(socket.SHUT_RDWR)
            except OSError:pass
    def serve(s,c):
        s.n+=1;cut=b'';first=b''
        def need(n):
            d=b''
            while len(d)<n:
                x=c.recv(n-len(d))
                if not x:raise OSError
                d+=x
            return d
        try:
            if s.socks:
                need(need(2)[1]);c.sendall(b'\5\0');assert need(4)[3]==3;h=need(need(1)[0]).decode();p=int.from_bytes(need(2),'big');reply=b'\5\0\0\1\0\0\0\0\0\0'
            else:
                while b'\r\n\r\n' not in first:first+=need(1)
                m,u,_=first.split(b'\r\n',1)[0].decode().split()
                if m=='CONNECT':s.tunnels+=1;h,p=u.split(':');reply=b'HTTP/1.1 200 OK\r\n\r\n';first=b''
                else:x=U.urlsplit(u);h,p,reply=x.hostname,x.port or 80,b'';cut=('http://'+x.netloc).encode();first=first.replace(cut,b'')
            o=socket.create_connection((h,int(p)));c.sendall(reply);o.sendall(first);threading.Thread(target=s.pipe,args=(c,o,cut),daemon=True).start();s.pipe(o,c)
        except OSError:pass
        finally:c.close()
def get(name,url,count=8,code=0,limit=30,env={},**k):
    d=W/name;d.mkdir(exist_ok=True);size=int(U.urlsplit(url).path.split('/')[2])*M;t=time.time()
    cfg=dict(dict(url=url,size=size,count=count,tag='"v"',validator='ETag',timeout=15,retries=2,follow=True),**k)
    p=subprocess.run([sys.executable,'-B',CODE],input=json.dumps(cfg),text=True,cwd=d,capture_output=True,timeout=60,env=dict(os.environ,**env));t=time.time()-t
    assert p.returncode==code,(name,p.returncode,p.stderr[-600:])
    if not code:assert (d/'payload').read_bytes()==DATA[:size],(name,'内容不对');assert t<limit,(name,'太慢',t)
    return t
def caps():
    "网站只准 4 条连接：开 16 条也能下完，只碰几次壁，下次记得只开 4 条"
    mem=W/'mem.json';u=S.url+'cap/24/a';get('cap',u,16,limit=8,memory=str(mem));assert S.top['/cap/24/a']==4 and S.no['/cap/24/a']<40,S.no
    (v,),t=json.loads(mem.read_text()).values(),mem.read_text();assert v[0]==4 and 'localhost' not in t,t
    get('cap2',S.url+'cap/16/b',16,limit=6,memory=str(mem));assert S.no.get('/cap/16/b',0)<=3,S.no
    # 过期的、写坏的都不算
    k=next(iter(json.loads(t)));mem.write_text(json.dumps({k:[1,time.time()-8*86400],'x':'y'}));get('cap3',S.url+'cap/16/c',4,memory=str(mem),limit=6)
    mem.write_text(json.dumps({k:[4,time.time()]}));get('few',S.url+'cap/8/f',2,memory=str(mem));assert json.loads(mem.read_text())[k][0]==4,'只用 2 条连接的下载把记住的上限删掉了'
    get('long',S.url+'long/24/g',8,limit=8)
    get('deny',S.url+'deny/24/d',12,limit=8);get('later',S.url+'later/16/e',8,limit=12)
def tail():
    "快下完时只剩一条连接也被拒绝：等网站空出来再试，不当成要登录，也不连着问；链接真失效时照样报错"
    get('slow',S.url+'slow/12/a',12,limit=15);assert S.no['/slow/12/a']<80,S.no
    t=get('gone',S.url+'gone/12/a',12,code=11);assert t<20 and S.no['/gone/12/a']<80,(t,S.no)
def stuck():
    "一条连接卡住或特别慢：几秒内换掉，不等超时；加密连接也一样"
    def one(f,*a,**k):
        try:f(*a,**k)
        except BaseException as e:bad.append(e)
    bad=[];T=[threading.Thread(target=one,args=(get,n,u),kwargs=k) for n,u,k in(('stall',S.url+'stall/48/a',dict(limit=11)),('crawl',S.url+'crawl/64/a',dict(limit=13)),('tls',L.url+'stall/32/a',dict(limit=11,env=TLS)))];[x.start() for x in T];[x.join() for x in T]
    if bad:raise bad[0]
def drops():
    "经常断线：有进展就接着下，不算失败次数"
    get('drop',S.url+'drop/48/a',retries=0,limit=20);get('drop1',S.url+'drop/16/b',1,limit=20)
def proxies():
    "经过 HTTP、SOCKS 代理：照样分段；代理连不上就报错，不会绕过它直接连"
    for n,p,u,e in(('h',H,S.url+'cap/16/p',{}),('s',K,S.url+'cap/16/q',{}),('t',H,L.url+'plain/32/r',TLS),('st',K,L.url+'plain/32/s',TLS)):
        was=p.n;get('proxy'+n,u,limit=12,proxies={u:p.url},env=e);assert p.n-was>=3,(n,p.n-was)
    assert H.tunnels>=3;u=S.url+'plain/8/never';get('dead',u,code=1,retries=0,proxies={u:'http://127.0.0.1:9'});assert '/plain/8/never' not in S.count
def fresh():
    "没有版本标识：不接着旧进度，整份重新下"
    d=W/'fresh';d.mkdir();u=S.url+'bare/8/a';size=8*M;(d/'payload').write_bytes(bytes(size));ident=hashlib.sha256(json.dumps([u,'',size]).encode()).hexdigest()
    (d/'ranges.json').write_text(json.dumps(dict(id=ident,src=hashlib.sha256(u.encode()).hexdigest(),ranges=[[0,size,size]])));get('fresh',u,tag='',fresh=True)
def app():
    "在应用里：经过代理、没有版本标识、只准 4 条连接、不说总长，一次就下完；没法续传的换了新地址就重新下"
    H0=W/'home';D=H0/'Library/Application Support/FluxLocal';D.mkdir(parents=True);out=H0/'out';out.mkdir();day=re.search(r'legalVersion="([\d-]+)"',(G/'Source/legal.swift').read_text())[1]
    (D/'state.plist').write_bytes(plistlib.dumps(dict(agreedTerms=day,extensionOffered=True,limit=8)))
    base=dict(adaptive=True,sound=False,completed=False,clip=False,compact=False,autoClassify=False,retries=2,timeout=15,fragments=4,proxy=H.url,exceptions='',skipped='',directory=str(out),extensions='zip',progressView='不显示',notify=False,cli=True);(D/'settings.json').write_text(json.dumps(base))
    ID='00000000-0000-4000-8000-%012d';(D/'items.json').write_text(json.dumps([dict(id=ID%i,url=S.url+f'{m}/24/app',name=f'{m}.bin',count=8,total=0,done=0,speed=0,state='等待中',queued=False,folder=out.as_uri()+'/') for i,m in((1,'bare'),(2,'cap'),(3,'vague'))]))
    # 下到一半换了新地址：4 号原本就不能续传，5 号原本能
    l=json.loads((D/'items.json').read_text())
    for i,n,r in((4,'swap','否'),(5,'keep','是')):
        d=D/(ID%i);d.mkdir();(d/'resume').write_text(r);(d/'payload').write_bytes(bytes(24*M));(d/'ranges.json').write_text(json.dumps(dict(id='x',src='0'*64,ranges=[[0,5*M,24*M]],live=5*M,active=[],speeds={},splits=0,retries=0)))
        l.append(dict(l[0],id=ID%i,url=S.url+f'bare/24/new{i}',name=n+'.bin',state='已暂停'))
    (D/'items.json').write_text(json.dumps(l))
    # 列表里没有、很久没动过的任务文件夹要清掉；新近的、列表里有的和别的文件夹不能动
    box=D/'Inbox';box.mkdir(exist_ok=True);past=time.time()-5*86400
    def left(n,age):
        d=D/n;d.mkdir(exist_ok=True);(d/'payload').write_bytes(b'x')
        for f in(d/'payload',d):os.utime(f,(past,past) if age else None)
        return d
    gone=[left(ID%90,True)];stay=[left(ID%91,False),left('Keepme',True),D/(ID%5)]
    for f in(box/(ID%92+'.need'),box/(ID%5+'.hold')):f.touch();os.utime(f,(past,past))
    gone.append(box/(ID%92+'.need'));stay.append(box/(ID%5+'.hold'))
    env=dict(HOME=str(H0),CFFIXED_USER_HOME=str(H0),PATH='/usr/bin:/bin');dm=lambda *a:subprocess.run([A/'Resources/dm',*a],env=env,capture_output=True,text=True,timeout=30);was=H.n
    p=subprocess.Popen([A/'MacOS/DownloadManager','-AppleLanguages','(zh-Hans)'],env=env,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    try:
        for _ in range(150):
            if dm('list').returncode==0:break
            time.sleep(.1)
        for i in(1,2,3,4):dm('resume',ID%i)
        states=set();t=time.time()
        while time.time()-t<40:
            l=json.loads(dm('list','--json').stdout or '[]');states|={x['state'] for x in l}
            l=[x for x in l if x['name']!='keep.bin']
            if l and all(x['finished'] for x in l):break
            time.sleep(.1)
        assert all(x['finished'] for x in l) and not any('重试' in x for x in states),states
        for m in('bare','cap','vague'):assert (out/f'{m}.bin').read_bytes()==DATA[:24*M],m
        assert (out/'swap.bin').read_bytes()==DATA[:24*M]
        assert not any(f.exists() for f in gone) and all(f.exists() for f in stay),([f.name for f in gone if f.exists()],[f.name for f in stay if not f.exists()])
        # 原来能续传的，新地址不支持时要拒绝并留着进度；再点一次也一样
        for _ in range(2):
            dm('resume',ID%5);time.sleep(.5)
            for _ in range(60):
                x=next(x for x in json.loads(dm('list','--json').stdout) if x['name']=='keep.bin')
                if '新地址不支持续传' in x['state']:break
                time.sleep(.1)
            assert '新地址不支持续传' in x['state'],x['state'];assert json.loads((D/(ID%5)/'ranges.json').read_text())['ranges'][0][1]==5*M,'进度没了'
        assert H.n-was>=6 and max(S.count[f'/{m}/24/app'] for m in('bare','cap'))<60,S.count;assert (D/'hosts.json').is_file()
    finally:p.terminate();p.wait(20)
with tempfile.TemporaryDirectory(prefix='flux-limits-') as t:
    W=Path(os.path.realpath(t))
    subprocess.run(['/usr/bin/openssl','req','-x509','-newkey','rsa:2048','-nodes','-keyout',W/'k.pem','-out',W/'c.pem','-days','2','-subj','/CN=localhost','-addext','subjectAltName=DNS:localhost'],check=True,capture_output=True)
    x=ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER);x.load_cert_chain(W/'c.pem',W/'k.pem');TLS=dict(SSL_CERT_FILE=str(W/'c.pem'));S=Site();L=Site(x);H=Proxy(False);K=Proxy(True);want=sys.argv[1:];bad=[]
    def run(f):
        try:t=time.time();f();print('PASS',f.__doc__,round(time.time()-t,1),flush=True)
        except BaseException as e:bad.append((f.__name__,repr(e)[:1500]))
    T=[threading.Thread(target=run,args=(f,)) for f in(caps,tail,stuck,drops,proxies,fresh,app) if not want or f.__name__ in want];[x.start() for x in T];[x.join() for x in T]
    if bad:sys.exit('\n'.join(map(str,bad)))
