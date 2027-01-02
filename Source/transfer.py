# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
# Copyright (c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""Adaptive HTTP range transport. Intervals are half-open."""
import concurrent.futures as futures
import email.utils,errno,os,random,re,sys,json,http.client,time,threading,signal,hashlib,urllib.parse
revision='6c7473fb00aff6741f8c'
# 只在连接 ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠VPN 时下载：把连接绑在 VPN 的接口上，断开后就连不出去；本机地址不受影响
def bound(name):
    import ipaddress,socket
    for how in('connect','connect_ex'):
        def make(plain):
            def connect(s,address):
                if s.family in(socket.AF_INET,socket.AF_INET6):
                    try:local=ipaddress.ip_address(address[0].split('%')[0]).is_loopback
                    except ValueError:local=address[0]=='localhost'
                    if not local:
                        six=s.family==socket.AF_INET6
                        s.setsockopt(socket.IPPROTO_IPV6 if six else socket.IPPROTO_IP,125 if six else 25,socket.if_nametoindex(name))
                return plain(s,address)
            return connect
        setattr(socket.socket,how,make(getattr(socket.socket,how)))
if os.environ.get('FLUX_IF'):bound(os.environ['FLUX_IF'])
# 指定从哪个网络接口连出去，用来同时使用 Wi-Fi、网线和手机热点
def through(name,address,timeout):
    import socket
    last=OSError('没有地址')
    for family,kind,proto,_,at in socket.getaddrinfo(address[0],address[1],0,socket.SOCK_STREAM):
        s=socket.socket(family,kind,proto)
        try:
            six=family==socket.AF_INET6;s.settimeout(timeout)
            s.setsockopt(socket.IPPROTO_IPV6 if six else socket.IPPROTO_IP,125 if six else 25,socket.if_nametoindex(name))
            s.connect(at);s.setsockopt(socket.IPPROTO_TCP,socket.TCP_NODELAY,1);return s
        except OSError as e:last=e;s.close()
    raise last
# 经过代理：⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠http 代理对 https 用隧道，对 http 直接转发；socks5h 由代理去查网址
def socks(address,host,port,timeout):
    import socket
    s=socket.create_connection(address,timeout)
    try:
        def need(n):
            d=b''
            while len(d)<n:
                x=s.recv(n-len(d))
                if not x:raise OSError('代理断开')
                d+=x
            return d
        s.setsockopt(socket.IPPROTO_TCP,socket.TCP_NODELAY,1)
        s.sendall(b'\x05\x01\x00')
        if need(2)!=b'\x05\x00':raise OSError('代理不接受连接')
        try:name=host.encode('ascii')
        except UnicodeError:name=host.encode('idna')
        if not 0<len(name)<256:raise OSError('网址')
        s.sendall(b'\x05\x01\x00\x03'+bytes([len(name)])+name+port.to_bytes(2,'big'))
        r=need(4)
        if r[1]:raise OSError('代理连不上网站')
        need({1:4,4:16}.get(r[3]) or need(1)[0]);need(2);return s
    except BaseException:s.close();raise
class DiskFull(Exception):pass
FULL=(errno.ENOSPC,getattr(errno,'EDQUOT',errno.ENOSPC))
def flush(fd):
    # macOS 的 fsync 不清空硬盘缓存，F_FULLFSYNC 才保证断电后数据已落盘
    try:
        import fcntl
        if hasattr(fcntl,'F_FULLFSYNC'):
            fcntl.fcntl(fd,fcntl.F_FULLFSYNC);return
    except OSError:pass
    os.fsync(fd)
from pathlib import Path

class Different(Exception):"""新地址的文件与已下载的部分不同"""
MOVED=(301,302,303,307,308)
BUSY=(408,429,500,502,503,504)
class Source:
    """文件的一个来源。follow 时先跟随跳转，之后直接向最终地址请求。"""
    def __init__(self,url,cfg,tag='',validator='ETag',net=''):
        self.net=net;self.url=url;self.cfg=cfg;self.tag=tag;self.validator=validator;self.total=cfg['size']
        self.load=0;self.bytes=0;self.strikes=0;self.cooldown=0.0;self.state='checking';self.follow=False;self.lock=threading.Lock();self.version=0;self.renewed=0;self.jumped=False
        # 网站一次最⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠多接受几条连接。None 是还没碰到上限；calm 到了就试着加一条，被拒绝就隔更久再试
        self.cap=None;self.calm=0.0;self.step=10.0;self.raised=False
        p=urllib.parse.urlsplit((cfg.get('proxies') or {}).get(url) or '');self.proxy=p if p.hostname and not net else None
        self.aim(url)
    def aim(self,url):
        u=urllib.parse.urlsplit(url)
        if u.scheme not in ('http','https') or u.username or not u.hostname:raise ValueError('URL')
        self.at=u;self.endpoint=urllib.parse.urlunsplit(('','',u.path or '/',u.query,''))
    @property
    def alive(self):return self.state=='used'
    def connect(self):
        cls=http.client.HTTPSConnection if self.at.scheme=='https' else http.client.HTTPConnection
        p=self.proxy
        if p and p.scheme=='http':
            c=cls(p.hostname,p.port or 80,timeout=self.cfg['timeout'])
            if self.at.scheme=='https':c.set_tunnel(self.at.hostname,self.at.port or 443)
            return c
        c=cls(self.at.hostname,self.at.port,timeout=self.cfg['timeout'])
        if p:c._create_connection=lambda a,t=None,s=None:socks((p.hostname,p.port or 1080),a[0],a[1],t)
        if self.net:c._create_connection=lambda a,t=None,s=None:through(self.net,a,t)
        return c
    def ask(self,conn,start,end):
        headers={'Range':f'bytes={start}-{end-1}','Accept-Encoding':'identity','User-Agent':self.cfg.get('ua') or 'DownloadManager/0.12'}
        if self.cfg.get('referer'):headers['Referer']=self.cfg['referer']
        # 空标识表示用户选择续传时忽略修改时间：只按长度和区间校验
        if self.tag:headers['If-Range']=self.tag
        whole=self.proxy and self.proxy.scheme=='http' and self.at.scheme=='http'
        conn.request('GET',urllib.parse.urlunsplit(('http',self.at.netloc,self.at.path or '/',self.at.query,'')) if whole else self.endpoint,headers=headers)
        return conn.getresponse()
    def good(self,r,start,end):
        return r.status==206 and r.getheader('Content-Range')==f'bytes {start}-{end-1}/{self.total}' and (not self.tag or r.getheader(self.validator)==self.tag)
    def read(self,conn,start,end):
        r=self.ask(conn,start,end)
        if r.status in BUSY:raise OSError('服务器暂时不可用')
        if r.status in (401,403):raise PermissionError('需要登录')
        if r.getheader('Content-Encoding','identity')!='identity' or not self.good(r,start,end):raise ValueError('服务器文件或分段响应发生变化')
        data=r.read()
        if len(data)!=end-start:raise EOFError('连接提前关闭')
        return data
    def resolve(self,learn=False):
        """跟随跳转，不允许从 https 降到 http。learn：记下这个来源自己的版本标识"""
        here=self.url
        for _ in range(9):
            u=urllib.parse.urlsplit(here)
            if self.at.scheme=='https' and u.scheme!='https':raise ValueError('URL')
            self.aim(here);conn=self.connect()
            try:
                if learn:self.tag=''
                r=self.ask(conn,0,1)
                if r.status in MOVED:
                    here=urllib.parse.urljoin(here,r.getheader('Location') or '')
                    if not r.getheader('Location'):raise ValueError('跳转')
                    continue
                if r.status in BUSY:raise OSError('服务器暂时不可用')
                if r.status in (401,403):raise PermissionError('需要登录')
                if learn:
                    e=r.getheader('ETag') or ''
                    self.tag,self.validator=(e,'ETag') if e.startswith('"') else (r.getheader('Last-Modified') or '','Last-Modified')
                if not self.good(r,0,1):raise ValueError('服务器文件或分段响应发生变化')
                self.version+=1;self.follow=True;self.jumped=here!=self.url;return
            finally:conn.close()
        raise ValueError('跳转次数过多')
    def again(self,version):
        """跳转得到的地址可能有时效，失效时从原地址重新取；别的连接已经取过就直接用。连续三次没收到数据则放弃"""
        with self.lock:
            if not self.follow:return False
            if self.version==version:
                if self.renewed>=3:return False
                self.renewed+=1;self.resolve()
            return True
def same(source,pieces,local):
    """比较若干小段的内容"""
    conn=source.connect()
    try:return all(source.read(conn,a,b)==local(a,b) for a,b in pieces)
    finally:conn.close()
def patient(cfg,act):
    for n in range(cfg['retries']+1):
        try:return act()
        except (OSError,http.client.HTTPException,EOFError) as e:
            if isinstance(e,PermissionError) or n>=cfg['retries']:raise
            time.sleep(min(5,n+1))
# 记住每个网⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠站能接受几条连接，下次直接从这个数开始。只存网址的摘要，七天后忘掉
def recall(cfg,key,value=-1):
    try:f=Path(cfg['memory'])
    except KeyError:return
    now=time.time()
    try:old={k:v for k,v in json.loads(f.read_text()).items() if isinstance(v,list) and len(v)==2 and type(v[0]) is int and 0<v[0]<=64 and 0<=now-v[1]<604800}
    except (OSError,ValueError,TypeError,AttributeError):old={}
    if value==-1:return old[key][0] if key in old else None
    if value is None:
        if old.pop(key,None) is None:return
    else:old[key]=[value,now]
    try:
        t=f.with_name(f.name+f'.{os.getpid()}');t.write_text(json.dumps(old));t.replace(f)
    except OSError:pass
def fingerprint(url):return hashlib.sha256(url.encode()).hexdigest()
def convert(cfg):
    """把固定分片的进度换成动态区间，才能更换地址或同时使用多个地址"""
    stamp=Path('stamp')
    try:m=re.fullmatch(r'v3/(.*)/(\d+)/(\d+)/(\d+)/([^/]*|".*")',stamp.read_text(),re.S)
    except (OSError,ValueError):return
    parts=sorted(Path('.').glob('part[0-9]*'))
    if m and 1<=int(m[2])<=512 and int(m[3])>0 and any(p.stat().st_size for p in parts):
        blocks,total=int(m[2]),int(m[3]);rs=[];step=total//blocks
        with open('payload','wb') as out:
            out.truncate(total)
            for i in range(blocks):
                a=step*i;c=total if i==blocks-1 else a+step;p=Path(f'part{i}');pos=a
                if p.exists():
                    out.seek(a)
                    with p.open('rb') as f:
                        while pos<c and (d:=f.read(min(1<<20,c-pos))):out.write(d);pos+=len(d)
                rs.append([a,pos,c])
            out.flush();flush(out.fileno())
        ident=hashlib.sha256(json.dumps([m[1],m[5],total]).encode()).hexdigest()
        Path('ranges.next').write_text(json.dumps(dict(id=ident,src=fingerprint(m[1]),ranges=rs,active=[],speeds={},splits=0)));Path('ranges.next').replace('ranges.json')
    stamp.unlink()
    for p in parts:p.unlink()

def transfer(cfg):
    primary=Source(cfg['url'],cfg,cfg['tag'],cfg['validator'])
    if cfg.get('follow'):patient(cfg,primary.resolve);convert(cfg)
    primary.state='used';sources=[primary]
    place=hashlib.sha256((urllib.parse.urlsplit(cfg['url']).netloc+(' '+primary.proxy.netloc if primary.proxy else '')).lower().encode()).hexdigest()[:24]
    known=recall(cfg,place)
    if known and known<cfg['count']:primary.cap=known;primary.calm=time.monotonic()+primary.step
    total=cfg['size']
    tag=cfg['tag']
    count=cfg['count']
    minimum=262144
    out=Path('payload')
    index=Path('ranges.json')
    ident=hashlib.sha256(json.dumps([cfg['url'],tag,total]).encode()).hexdigest()
    # 服务器没给版本标识，没法确认还是同一个文件：不接着上次的进度
    if cfg.get('fresh'):index.unlink(missing_ok=True)
    try:
        state=json.loads(index.read_text())
        if not isinstance(state,dict):state={}
    except (OSError,ValueError):state={}
    rate=cfg.get('rate',0)*1048576
    next_slot=time.monotonic()
    paced=[0,0]
    def pace():
        # 应用要求让⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠出网速时，在任务目录里写下这个任务的上限
        now=time.monotonic()
        if now-paced[0]>.4:
            paced[0]=now
            try:paced[1]=max(16384,int(Path('pace').read_text()))
            except (OSError,ValueError):paced[1]=0
        return min(rate or paced[1],paced[1] or rate)
    src=fingerprint(cfg['url'])
    def delay(value,attempt):
        try:return max(0,int(value))
        except (TypeError,ValueError):
            try:return max(0,email.utils.parsedate_to_datetime(value).timestamp()-time.time())
            except (TypeError,ValueError,AttributeError,OverflowError):return min(30,2**attempt)
    def valid(rs,total=total):
        if not isinstance(rs,list) or len(rs)>100000:return False
        last=0
        try:
            for a,b,c in sorted(rs):
                if not all(type(v) is int for v in (a,b,c)) or a!=last or not a<=b<=c or c<=a:return False
                last=c
        except (TypeError,ValueError):return False
        return last==total
    held=state.get('ranges',[])
    # 地址换了：内容与已下载的部分一致才接着用，否则保留原进度并报错
    if state.get('id')!=ident and state.get('src')!=src and out.exists() and valid(held,out.stat().st_size) and any(b>a for a,b,c in held):
        have=[(a,b) for a,b,c in sorted(held) if b>a];pieces=[]
        for a,b in {have[0],have[-1],*random.sample(have,min(3,len(have)))}:
            n=min(65536,b-a);k=random.randint(a,b-n);pieces.append((k,k+n))
        with out.open('rb') as f:
            def local(a,b):f.seek(a);return f.read(b-a)
            matched=out.stat().st_size==total and patient(cfg,lambda:same(primary,pieces,local))
        if matched:state['id']=ident
        elif state.get('src'):raise Different()
    ranges=held if state.get('id')==ident and out.exists() and out.stat().st_size==total else []
    if not valid(ranges):
        out.write_bytes(b'')
        ranges=[[0,0,total]]
    ranges=[r[:] for r in ranges]
    fd=os.open(out,os.O_RDWR)
    os.ftruncate(fd,total)
    lock=threading.Lock()
    stop=threading.Event()
    signal.signal(signal.SIGTERM,lambda *_:stop.set())
    live=set()
    splits=[]
    speeds={}
    checkpoint=time.monotonic()
    retries=0
    started=time.monotonic()
    net_bytes=0
    durable=[r[:] for r in ranges]
    waiting=[]
    def join(m):
        # 其他地址要⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠大小相同、抽查的内容也相同才使用；抽查位置每次随机
        try:
            m.resolve(learn=True)
            n=min(16384,total);spots={0,(total-n)//2,total-n,*(random.randint(0,total-n) for _ in range(5))};pieces=[(k,k+n) for k in sorted(spots)]
            conn=primary.connect()
            try:mine={p:primary.read(conn,*p) for p in pieces}
            finally:conn.close()
            ok=same(m,pieces,lambda a,b:mine[a,b])
        except Exception:ok=False
        with lock:
            if ok:m.state='used';waiting.remove(m);sources.append(m)
            else:m.state='dropped'
    def lightest():return min((x for x in sources if x.alive and (x.cap is None or x.load<x.cap)),key=lambda x:x.load,default=None)
    def drop(x):
        # 还有别的可用来源时才停用这一个
        with lock:
            if not any(y.alive for y in sources if y is not x):return False
            x.state='dropped';return True
    def save(sync=False):
        # range⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠s 只记录已经落盘的快照；live 仅供界面显示实时进度
        nonlocal checkpoint,durable
        with lock:
            snap=[r[:] for r in ranges]
            meta=dict(active=list(live),speeds=dict(speeds),splits=len(splits),retries=retries,average=int(net_bytes/max(.001,time.monotonic()-started)),sources=[dict(host=x.at.hostname if x.state!='checking' else urllib.parse.urlsplit(x.url).hostname or '',state=x.state,bytes=x.bytes,net=x.net) for x in sources+waiting] if waiting or len(sources)>1 else [])
        if sync or time.monotonic()-checkpoint>=1:
            flush(fd)
            durable=snap
            checkpoint=time.monotonic()
        temp=Path('ranges.next')
        temp.write_text(json.dumps(dict(id=ident,src=src,ranges=durable,live=sum(b-a for a,b,c in snap),stamp=time.time(),**meta)))
        temp.replace(index)
    # 边下边看：播放器停在哪里，就先下那里往后的一段。位置由应用写在任务目录的 want 里
    block,ahead=4<<20,32<<20
    focus=[0,None]
    def wanted():
        now=time.monotonic()
        if now-focus[0]>.2:
            focus[0]=now
            try:n=int(Path('want').read_text());focus[1]=n if 0<=n<total else None
            except (OSError,ValueError):focus[1]=None
        return focus[1]
    def urgent():
        # 找出要先下⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的一小段，占住并返回编号。调用时已持有锁
        at=wanted()
        if at is None:return
        for i,(a,b,c) in sorted(enumerate(ranges),key=lambda x:x[1][0]):
            if c<=at or b>=c:continue
            if a>=at+ahead:return
            # 有连接正在下的，只管它马上就要下到的一小段
            here=max(b,at) if i not in live else b+block if b+minimum>=at else max(b+minimum,min(at,c-minimum)) # 离结尾太近就往前一点，MP4 的目录常在最末尾
            if here>=min(c,at+ahead) or c-here<(minimum if i in live else 1):continue
            if here>b:
                ranges[i][2]=here;ranges.append([here,here,c]);i=len(ranges)-1
            if c-here>=2*block:
                ranges[i][2]=here+block;ranges.append([here+block,here+block,c])
            live.add(i);return i
    def take():
        with lock:
            i=urgent()
            if i is not None:return i
            todo=[(end-pos,i) for i,(_,pos,end) in enumerate(ranges) if i not in live and pos<end]
            if todo:
                _,i=max(todo)
            else:
                # Give ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠an idle connection the back half of the slowest outstanding interval.
                candidates=[((ranges[j][2]-ranges[j][1])/max(1,speeds.get(j,1048576)),j) for j in live if ranges[j][2]-ranges[j][1]>=2*minimum]
                if not candidates:return
                _,j=max(candidates)
                _,pos,end=ranges[j]
                mid=(pos+end)//2
                ranges[j][2]=mid
                i=len(ranges)
                ranges.append([mid,mid,end])
                splits.append((j,i))
            live.add(i)
            return i
    # 每条连接正在做什么。at 是上次收到数据（或发出请求）的时间，用来找出卡住的连接
    class Line:
        def __init__(self):self.use=self.home=self.i=self.sock=None;self.phase='idle';self.born=self.at=self.since=self.mark=time.monotonic();self.got=self.seen=0;self.rate=None;self.kicked=False;self.patience=5.0;self.again=0.0;self.gap=30.0
    lines=[]
    def others(me,doing=('ask','read','pace')):return [x for x in lines if x is not me and x.use is me.use and x.phase in doing]
    def healthy(me):
        # 别的连接还⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠在收数据，说明网络和网站都没问题
        now=time.monotonic();return any(x is not me and (x.phase=='pace' or x.phase=='read' and x.got and now-x.at<3) for x in lines)
    def kick(x,now):
        # 只断开，不关闭：正在读的线程自己收尾。用最底层的 shutdown，避免加密连接被当成明文继续读
        import socket
        if x.sock is None:return
        x.kicked=True;x.at=now
        try:socket.socket.shutdown(x.sock,socket.SHUT_RDWR)
        except OSError:pass
    def watch():
        now=time.monotonic()
        with lock:
            for x in sources:
                if x.alive and x.cap is not None and now>=x.calm and any(y.use is x and y.phase in('read','pace') for y in lines):
                    x.cap+=1;x.raised=True;x.calm=now+x.step
                    if x.cap>=count:x.cap=None
            for x in lines:
                if x.phase=='read' and now-x.mark>=5:x.rate=(x.got-x.seen)/(now-x.mark);x.mark=now;x.seen=x.got
                if x.phase not in('ask','read') or x.kicked:continue
                # 别的连接都⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠能收到数据，这一条却一直没动静：换一条，再卡就等久一点
                if now-x.at>=x.patience and any(y is not x and y.got for y in lines):kick(x,now);x.patience=min(x.patience*2,cfg['timeout']);continue
                # 比别的连接慢得多，而且还要下很久：换一条
                if x.phase=='read' and x.rate is not None and now-x.since>=6 and now>=x.again and not pace():
                    peers=sorted(y.got/max(.5,y.at-y.born) for y in lines if y is not x and y.home is x.use and y.got)
                    left=ranges[x.i][2]-ranges[x.i][1]
                    if peers and x.rate*8<peers[len(peers)//2] and left>10*max(1,x.rate):kick(x,now);x.again=now+x.gap;x.gap*=2
    def worker():
        nonlocal next_slot,retries,net_bytes
        me=Line();conn=None;use=None;jump=None;refused=0;renewed=False;denied=0
        with lock:lines.append(me)
        def shut():
            nonlocal conn
            me.sock=None
            if conn:conn.close();conn=None
        def move(to):
            nonlocal use
            shut()
            if use:use.load-=1
            use=me.use=to
            if to:to.load+=1;me.home=to
        def full(i):
            """网站不肯再多接一条连接。第一次稍等再试（可能是上一条还没来得及断开），再被拒绝就少用一条，把这一段让出来"""
            nonlocal refused
            refused+=1
            with lock:
                me.phase='wait';mates=len(others(me))
                if refused>1 and mates:
                    use.cap=min(use.cap or count,mates);use.step=min(use.step*2,120) if use.raised else use.step;use.raised=False;use.calm=max(use.calm,time.monotonic()+use.step)
                    live.discard(i);move(None);refused=0;return True
            stop.wait(.4);return False
        try:
            while not stop.is_set():
                with lock:
                    if use is None or not use.alive:move(lightest())
                    if use is None and all(b==c for a,b,c in ranges):return
                if use is None:
                    # 名额用完，⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠等别的连接空出来
                    if jump is not None:
                        with lock:live.discard(jump)
                        jump=None
                    stop.wait(.15);continue
                i,jump=(take(),None) if jump is None else (jump,None)
                if i is None:return
                attempt=0;kicks=0
                while True:
                    if stop.is_set():return
                    with lock:
                        if not use.alive:move(lightest())
                        if use is None:live.discard(i);i=None;break
                    while use.cooldown>time.monotonic():
                        left=use.cooldown-time.monotonic()
                        with lock:me.phase='wait';alone=not others(me)
                        if left>120 and alone:raise ValueError('服务器要求较长等待，请稍后再试')
                        if stop.wait(min(1,max(0,left))):return
                    with lock:_,start,end=ranges[i]
                    if start==end:break
                    taken=me.got
                    try:
                        me.phase='open';me.kicked=False;me.i=i
                        if conn is None:conn=use.connect()
                        if conn.sock is None:conn.connect()
                        with lock:me.sock=conn.sock;me.phase='ask';me.at=me.since=me.mark=time.monotonic();me.seen=me.got;me.rate=None
                        version=use.version;response=use.ask(conn,start,end)
                        if response.status in BUSY:
                            hint=response.getheader('Retry-After');seconds=delay(hint,attempt)
                            with lock:
                                mates=others(me)
                                # 还有别的连接在请求或收数据：可能只是多了这一条，不让大家都停下来等
                                if not mates:use.cooldown=max(use.cooldown,time.monotonic()+seconds)
                                elif hint:use.calm=max(use.calm,time.monotonic()+min(seconds,600))
                            if mates:
                                shut()
                                if full(i):i=None;break
                                continue
                            if seconds>120:raise ValueError('服务器要求较长等待，请稍后再试')
                            raise OSError('服务器暂时不可用')
                        # 跳转得到的⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠地址才可能过期。重新取过一次还是不行，就先等等或少用一条，不连着问
                        if use.follow and not renewed and (response.status in MOVED or use.jumped and response.status in (401,403,404,410)):
                            shut();renewed=True
                            if use.again(version):continue
                        if response.status in (401,403):raise PermissionError('需要登录')
                        if response.status in MOVED:raise LookupError('跳转')
                        if response.getheader('Content-Encoding','identity')!='identity':raise ValueError('响应编码发生变化')
                        if not use.good(response,start,end):raise ValueError('服务器文件或分段响应发生变化')
                        began=time.monotonic()
                        recent=0
                        moved=False
                        refused=denied=0;renewed=False
                        with lock:me.phase='read';me.at=began
                        while not stop.is_set():
                            with lock:
                                _,pos,limit=ranges[i]
                                # 播放器在等别处的数据，而手上这段暂时用不到
                                at=wanted()
                                if at is not None and pos<limit and not at-minimum<=pos<at+ahead:
                                    jump=urgent()
                                    if jump is not None:break
                                # 新来源加入⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠或有来源停用后，把连接重新分匀
                                if pos<limit and len(sources)>1:
                                    to=lightest()
                                    if to is not None and (not use.alive or use.load>to.load+1):move(to);moved=True;break
                            if pos==limit:break
                            # read1 有多少取多少，慢的连接也能及时看出来还活着
                            chunk=response.read1(min(65536,limit-pos))
                            if not chunk:raise EOFError('连接提前关闭')
                            limited=pace()
                            if limited:
                                with lock:
                                    next_slot=max(next_slot,time.monotonic())+len(chunk)/limited
                                    wait=next_slot-time.monotonic();me.phase='pace'
                                if stop.wait(max(0,wait)):return
                            with lock:
                                limit=ranges[i][2]
                                data=chunk[:limit-pos]
                                if os.pwrite(fd,data,pos)!=len(data):raise OSError('写入失败')
                                ranges[i][1]+=len(data)
                                net_bytes+=len(data);use.bytes+=len(data);use.strikes=0;use.renewed=0
                                recent+=len(data);me.got+=len(data);me.at=time.monotonic();me.phase='read'
                                dt=me.at-began
                                if dt>=.12 or ranges[i][1]==limit:
                                    instant=recent/max(.001,dt)
                                    speeds[i]=int(.65*speeds.get(i,instant)+.35*instant)
                                    began=time.monotonic()
                                    recent=0
                        with lock:me.phase='idle'
                        if moved:continue
                        if jump is not None or ranges[i][1]!=end:shut()
                        else:response.read()
                        break
                    except (PermissionError,LookupError,ValueError) as e:
                        with lock:mates=others(me);me.phase='idle'
                        shut()
                        # 别的连接下⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠得好好的，只有多出来的这条被拒绝：也是连接数到了上限
                        if isinstance(e,PermissionError) and mates and not (len(sources)>1 and drop(use)):
                            renewed=False
                            if full(i):i=None;break
                            continue
                        if not drop(use):
                            # 前面都下得好好的，只剩这一条时才被拒绝：网站可能还没算上刚断开的那几条，等等再试
                            if not isinstance(e,PermissionError) or not net_bytes or denied>=3:raise
                            denied+=1;renewed=False
                            with lock:me.phase='wait'
                            stop.wait(denied)
                    except (OSError,http.client.HTTPException,EOFError) as e:
                        fine=me.got>taken;kicked=me.kicked
                        with lock:good=healthy(me);mates=others(me,('read','pace'));me.phase='wait'
                        shut()
                        if getattr(e,'errno',None) in FULL:raise DiskFull() from e
                        with lock:use.strikes+=1;tired=use.strikes>=3;retries+=1
                        if fine:attempt=kicks=0;me.patience=5.0
                        # 我们主动换⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠掉的、这次有进展的、别的连接都正常的，不算失败
                        if kicked and kicks<3:kicks+=1;free=True
                        else:free=good or fine
                        if (tired or attempt>=cfg['retries'] and not free) and drop(use):attempt=0;continue
                        if not fine and mates and full(i):i=None;break
                        if free:stop.wait(.2);continue
                        if attempt>=cfg['retries']:raise
                        attempt+=1
                        if use.cooldown<=time.monotonic():stop.wait(min(5,attempt))
                # i 为空表示已经让出去，可能正由别的连接在下
                with lock:live.discard(i)
        except Exception:
            stop.set()
            raise
        finally:
            with lock:me.phase='idle';move(None)
    for u in dict.fromkeys(cfg.get('mirrors') or []):
        if u==cfg['url']:continue
        try:m=Source(u,cfg)
        except ValueError:continue
        waiting.append(m)
    # 同一地址再⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠从其他网络连一遍，同样要核对内容
    for n in dict.fromkeys(cfg.get('nets') or []):waiting.append(Source(cfg['url'],cfg,net=n))
    for m in list(waiting):threading.Thread(target=join,args=(m,),daemon=True).start()
    try:
        save()
        with futures.ThreadPoolExecutor(count) as pool:
            tasks=[pool.submit(worker) for _ in range(count)]
            while not all(t.done() for t in tasks):
                save();watch()
                time.sleep(.2)
            for t in tasks:t.result()
        last=0
        for a,b,c in sorted(ranges):
            if a!=last or b!=c:raise ValueError('分段未完成')
            last=c
        if last!=total:raise ValueError('长度异常')
    finally:
        save(True)
        if primary.cap is not None:recall(cfg,place,primary.cap)
        elif known and known<cfg['count']:recall(cfg,place,None)
        os.close(fd)
if __name__=='__main__':
    try:transfer(json.load(sys.stdin))
    except LookupError:sys.exit(10)
    except PermissionError:sys.exit(11)
    except ValueError:sys.exit(12)
    except DiskFull:sys.exit(13)
    except Different:sys.exit(14)
    except OSError as exc:
        if exc.errno in FULL:sys.exit(13)
        print(str(exc),file=sys.stderr)
        sys.exit(1)
    except Exception as exc:
        print(str(exc),file=sys.stderr)
        sys.exit(1)
