# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""Adaptive HTTP range transport. Intervals are half-open."""
import concurrent.futures as futures
import email.utils,errno,os,sys,json,http.client,time,threading,signal,hashlib,urllib.parse
revision='6c7473fb00aff6741f8c'
class DiskFull(Exception):pass
FULL=(errno.ENOSPC,getattr(errno,'EDQUOT',errno.ENOSPC))
def flush(fd):
    # macOS⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ 的 fsync 不清空硬盘缓存，F_FULLFSYNC 才保证断电后数据已落盘
    try:
        import fcntl
        if hasattr(fcntl,'F_FULLFSYNC'):
            fcntl.fcntl(fd,fcntl.F_FULLFSYNC);return
    except OSError:pass
    os.fsync(fd)
from pathlib import Path

def transfer(cfg):
    url=urllib.parse.urlsplit(cfg['url'])
    if url.scheme not in ('http','https') or url.username:raise ValueError('URL')
    endpoint=urllib.parse.urlunsplit(('', '',url.path or '/',url.query,''))
    total=cfg['size']
    tag=cfg['tag']
    count=cfg['count']
    minimum=262144
    out=Path('payload')
    index=Path('ranges.json')
    ident=hashlib.sha256(json.dumps([cfg['url'],tag,total]).encode()).hexdigest()
    try:
        state=json.loads(index.read_text())
        if not isinstance(state,dict):state={}
    except (OSError,ValueError):state={}
    rate=cfg.get('rate',0)*1048576
    next_slot=time.monotonic()
    cooldown=0.0
    def delay(value,attempt):
        try:return max(0,int(value))
        except (TypeError,ValueError):
            try:return max(0,email.utils.parsedate_to_datetime(value).timestamp()-time.time())
            except (TypeError,ValueError,AttributeError,OverflowError):return min(30,2**attempt)
    def valid(rs):
        if not isinstance(rs,list) or len(rs)>100000:return False
        last=0
        try:
            for a,b,c in sorted(rs):
                if not all(type(v) is int for v in (a,b,c)) or a!=last or not a<=b<=c or c<=a:return False
                last=c
        except (TypeError,ValueError):return False
        return last==total
    ranges=state.get('ranges',[]) if state.get('id')==ident and out.exists() and out.stat().st_size==total else []
    if not valid(ranges):
        out.write_bytes(b'')
        ranges=[[0,0,total]]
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
    def save(sync=False):
        # range⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠s 只记录已经落盘的快照；live 仅供界面显示实时进度
        nonlocal checkpoint,durable
        with lock:
            snap=[r[:] for r in ranges]
            meta=dict(active=list(live),speeds=dict(speeds),splits=len(splits),retries=retries,average=int(net_bytes/max(.001,time.monotonic()-started)))
        if sync or time.monotonic()-checkpoint>=1:
            flush(fd)
            durable=snap
            checkpoint=time.monotonic()
        temp=Path('ranges.next')
        temp.write_text(json.dumps(dict(id=ident,ranges=durable,live=sum(b-a for a,b,c in snap),stamp=time.time(),**meta)))
        temp.replace(index)
    def take():
        with lock:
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
    def worker():
        nonlocal next_slot,cooldown,retries,net_bytes
        conn=None
        try:
            while not stop.is_set():
                i=take()
                if i is None:return
                for attempt in range(cfg['retries']+1):
                    if stop.is_set():return
                    while cooldown>time.monotonic():
                        if stop.wait(max(0,cooldown-time.monotonic())):return
                    with lock:_,start,end=ranges[i]
                    if start==end:break
                    try:
                        if conn is None:
                            cls=http.client.HTTPSConnection if url.scheme=='https' else http.client.HTTPConnection
                            conn=cls(url.hostname,url.port,timeout=cfg['timeout'])
                        headers={'Range':f'bytes={start}-{end-1}','Accept-Encoding':'identity','User-Agent':cfg.get('ua') or 'Flux/0.12'}
                        # 空标识表示⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠用户选择续传时忽略修改时间：只按长度和区间校验
                        if tag:headers['If-Range']=tag
                        conn.request('GET',endpoint,headers=headers)
                        response=conn.getresponse()
                        if response.status in (408,429,500,502,503,504):
                            seconds=delay(response.getheader('Retry-After'),attempt)
                            with lock:cooldown=max(cooldown,time.monotonic()+seconds)
                            if seconds>120:raise ValueError('服务器要求较长等待，请稍后再试')
                            raise OSError('服务器暂时不可用')
                        if response.status in (401,403):raise PermissionError('需要登录')
                        if response.status in (301,302,303,307,308):raise LookupError('跳转')
                        if response.getheader('Content-Encoding','identity')!='identity':raise ValueError('响应编码发生变化')
                        if response.status!=206 or response.getheader('Content-Range')!=f'bytes {start}-{end-1}/{total}' or (tag and response.getheader(cfg['validator'])!=tag):
                            raise ValueError('服务器文件或分段响应发生变化')
                        began=time.monotonic()
                        recent=0
                        while not stop.is_set():
                            with lock:_,pos,limit=ranges[i]
                            if pos==limit:break
                            chunk=response.read(min(65536,limit-pos))
                            if not chunk:raise EOFError('连接提前关闭')
                            if rate:
                                with lock:
                                    next_slot=max(next_slot,time.monotonic())+len(chunk)/rate
                                    wait=next_slot-time.monotonic()
                                if stop.wait(max(0,wait)):return
                            with lock:
                                limit=ranges[i][2]
                                data=chunk[:limit-pos]
                                if os.pwrite(fd,data,pos)!=len(data):raise OSError('写入失败')
                                ranges[i][1]+=len(data)
                                net_bytes+=len(data)
                                recent+=len(data)
                                dt=time.monotonic()-began
                                if dt>=.12 or ranges[i][1]==limit:
                                    instant=recent/max(.001,dt)
                                    speeds[i]=int(.65*speeds.get(i,instant)+.35*instant)
                                    began=time.monotonic()
                                    recent=0
                        if ranges[i][1]!=end:
                            response.close();conn.close();conn=None
                        break
                    except PermissionError:raise
                    except (OSError,http.client.HTTPException,EOFError) as e:
                        if conn:conn.close();conn=None
                        if getattr(e,'errno',None) in FULL:raise DiskFull() from e
                        if attempt>=cfg['retries']:raise
                        with lock:retries+=1
                        if cooldown<=time.monotonic():stop.wait(min(5,attempt+1))
                with lock:live.discard(i)
        except Exception:
            stop.set()
            raise
        finally:
            if conn:conn.close()
    try:
        save()
        with futures.ThreadPoolExecutor(count) as pool:
            tasks=[pool.submit(worker) for _ in range(count)]
            while not all(t.done() for t in tasks):
                save()
                time.sleep(.2)
            for t in tasks:t.result()
        last=0
        for a,b,c in sorted(ranges):
            if a!=last or b!=c:raise ValueError('分段未完成')
            last=c
        if last!=total:raise ValueError('长度异常')
    finally:
        save(True)
        os.close(fd)
if __name__=='__main__':
    try:transfer(json.load(sys.stdin))
    except LookupError:sys.exit(10)
    except PermissionError:sys.exit(11)
    except ValueError:sys.exit(12)
    except DiskFull:sys.exit(13)
    except OSError as exc:
        if exc.errno in FULL:sys.exit(13)
        print(str(exc),file=sys.stderr)
        sys.exit(1)
    except Exception as exc:
        print(str(exc),file=sys.stderr)
        sys.exit(1)
