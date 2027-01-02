# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""录制 DASH 直播。标准输入读 JSON {url,referer,height,start,dir,ffmpeg}，从最新位置开始存（start 为真时从网站还留着的最早位置），收到停止信号后把画面和声音合成 live-NNNN.mkv。
只录没有加密的直播。退出码：0 正常，4 没有录到，5 有版权保护，6 不支持的写法。"""
import datetime,email.utils,http.client,json,os,re,signal,subprocess,sys,time,urllib.error,urllib.parse as U,urllib.request as R
import xml.etree.ElementTree as X
from pathlib import Path
class Stop(Exception):
    def __init__(s,code):s.code=code
halt=False
def ask(*a):
    global halt;halt=True
def seconds(s,none=0.0):
    m=re.fullmatch(r'P(?:(\d+)D)?(?:T(?:(\d+)H)?(?:(\d+)M)?(?:([\d.]+)S)?)?',s or '')
    return sum(float(v or 0)*k for v,k in zip(m.groups(),(86400,3600,60,1))) if m else none
def moment(s):
    if not s:return 0.0
    t=datetime.datetime.fromisoformat(s.replace('Z','+00:00'))
    return (t if t.tzinfo else t.replace(tzinfo=datetime.timezone.utc)).timestamp()
def name(e):return e.tag.rsplit('}',1)[-1]
def kids(e,n):return [x for x in e if name(x)==n]
class Live:
    def __init__(s,job):
        s.job=job;s.dir=Path(job['dir']);s.url=job['url'];s.skew=0.0;s.init={};s.last={'video':set(),'audio':set()};s.files={};s.got=0
    def get(s,url,cap=200<<20):
        head={'User-Agent':'Mozilla/5.0'}
        if s.job.get('referer'):head['Referer']=s.job['referer']
        if U.urlsplit(url).scheme not in('http','https'):raise Stop(6)
        # 传到一半断⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠开的不能当成完整的一段，算没取到，稍后再取
        try:
            with R.urlopen(R.Request(url,headers=head),timeout=20) as r:
                d=r.read(cap+1);n=r.headers.get('Content-Length') or ''
                if len(d)>cap:raise Stop(6)
                if n.isdigit() and len(d)<int(n):raise OSError('short')
                return d,r
        except http.client.HTTPException as e:raise OSError(str(e)) from None
    def manifest(s):
        d,r=s.get(s.url,8<<20)
        if b'<!DOCTYPE' in d or b'<!ENTITY' in d:raise Stop(6)
        when=email.utils.parsedate_to_datetime(r.headers['Date']).timestamp() if r.headers.get('Date') else time.time()
        s.skew=when-time.time();root=X.fromstring(d)
        if any(name(e)=='ContentProtection' for e in root.iter()):raise Stop(5)
        return root,r.url
    def tracks(s,root,base):
        """每一段内容里最好的画面和声音，以及它们现在能取到的分段"""
        def join(b,e):
            for x in kids(e,'BaseURL')[:1]:b=U.urljoin(b,(x.text or '').strip())
            return b
        begin=moment(root.get('availabilityStartTime'));live=root.get('type')=='dynamic';now=time.time()+s.skew
        base=join(base,root);out=[];at=0.0
        for i,p in enumerate(kids(root,'Period')):
            at=seconds(p.get('start'),at) if p.get('start') else at
            long=seconds(p.get('duration'),None) if p.get('duration') else None
            pb=join(base,p);best={}
            for a in kids(p,'AdaptationSet'):
                for r in kids(a,'Representation'):
                    kind=(r.get('mimeType') or a.get('mimeType') or a.get('contentType') or '').split('/')[0]
                    codec=(r.get('codecs') or a.get('codecs') or '')
                    if kind not in('video','audio'):continue
                    h=int(r.get('height') or a.get('height') or 0);want=s.job.get('height')
                    rank=(0 if want and h>want else 1,h if not want or h<=want else -h,int(r.get('bandwidth') or 0))
                    if kind not in best or rank>best[kind][0]:best[kind]=(rank,a,r,codec)
            for kind,(_,a,r,codec) in best.items():
                t={}
                lines=None
                for e in(p,a,r):
                    for x in kids(e,'SegmentTemplate')[:1]:
                        t.update(x.attrib);lines=(kids(x,'SegmentTimeline') or [lines])[0]
                if not t.get('media'):raise Stop(6)
                b=join(join(pb,a),r);scale=int(t.get('timescale') or 1);first=int(t.get('startNumber') or 1)
                def fill(m,n=0,z=0):
                    v={'RepresentationID':r.get('id') or '','Bandwidth':r.get('bandwidth') or '0','Number':n,'Time':z}
                    def one(g):
                        if not g[1]:return '$'
                        x=v.get(g[1]);return x if x is not None and not g[2] and isinstance(x,str) else format(int(x),(g[2] or '%d')[1:])
                    return U.urljoin(b,re.sub(r'\$(RepresentationID|Bandwidth|Number|Time|)(%0\d+d)?\$',one,m))
                # 从头录时，⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠取网站还留着的全部分段
                depth=seconds(root.get('timeShiftBufferDepth'),None)
                back=lambda d:400 if not s.job.get('start') else 100000 if depth is None else max(3,int(depth/d)-1)
                rows=[];offset=int(t.get('presentationTimeOffset') or 0)
                edge=now-begin-at if live else (long or seconds(root.get('mediaPresentationDuration')))
                if long:edge=min(edge,long)
                if lines is not None:
                    z=0;n=first
                    for e in kids(lines,'S'):
                        z=int(e.get('t') or z);d=int(e.get('d'));c=int(e.get('r') or 0)
                        if d<=0:raise Stop(6)
                        if c<0:c=max(0,int((edge*scale+offset-z)/d)-1)
                        for _ in range(min(c,100000)+1):rows.append((n,z));n+=1;z+=d
                elif t.get('duration'):
                    d=int(t['duration'])/scale;top=int(edge/d) if live else -(-edge//d)
                    if d<=0:raise Stop(6)
                    rows=[(first+k,int(k*d*scale)+offset) for k in range(max(0,int(top)-back(d)),int(top))]
                else:raise Stop(6)
                out.append(dict(kind=kind,order=(i,p.get('id') or str(at)),init=fill(t['initialization']) if t.get('initialization') else '',rows=[((i,p.get('id') or str(at)),n,fill(t['media'],n,z)) for n,z in rows]))
        return out,live
    def seal(s):
        """把已存的画面和声音合成一个文件"""
        for f in s.files.values():f.close()
        s.files={};s.init={}
        parts=[p for p in(s.dir/'rec.video',s.dir/'rec.audio') if p.exists() and p.stat().st_size>0]
        if parts:
            to=s.dir/('live-%04d.mkv'%len(list(s.dir.glob('live-*.mkv'))))
            cmd=[s.job['ffmpeg'],'-nostdin','-v','error','-y','-copyts']
            for p in parts:cmd+=['-i',str(p)]
            for i in range(len(parts)):cmd+=['-map',str(i)]
            r=subprocess.run([*cmd,'-c','copy','-avoid_negative_ts','make_zero',str(to)],stdin=subprocess.DEVNULL,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
            if r.returncode and to.exists():to.unlink()
            if r.returncode:return
        for p in parts:p.unlink()
    def put(s,kind,data):
        if kind not in s.files:s.files[kind]=open(s.dir/('rec.'+kind),'ab')
        s.files[kind].write(data);s.files[kind].flush();s.got+=len(data)
    def run(s):
        s.seal();quiet=time.time();seen=False;fresh=True;miss={};fails=0
        while not halt:
            try:root,at=s.manifest();list_,live=s.tracks(root,at);fails=0
            except (OSError,X.ParseError):
                fails+=1
                if fails>15:break
                time.sleep(2);continue
            if not list_:raise Stop(6)
            if fresh:
                # 从最新位置⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠往前三段开始，两个轨道都从同一时段开始；从头录就都要
                last=max(t['order'][0] for t in list_)
                for t in list_ if not s.job.get('start') else []:
                    keep=t['rows'][-3:] if t['order'][0]==last and live else [] if live else t['rows']
                    s.last.setdefault(t['kind'],set()).update(r[:2] for r in t['rows'] if r not in keep)
                fresh=False
            news=False
            for t in sorted(list_,key=lambda t:t['order'][0]):
                for row in t['rows']:
                    if halt:break
                    if row[:2] in s.last[t['kind']]:continue
                    try:
                        if s.init.get(t['kind'])!=t['init']:
                            if t['kind'] in s.init:s.seal()
                            if t['init']:s.put(t['kind'],s.get(t['init'])[0])
                            s.init[t['kind']]=t['init']
                        s.put(t['kind'],s.get(row[2])[0]);s.last[t['kind']].add(row[:2]);news=seen=True
                    except (OSError,urllib.error.HTTPError):
                        # 还没准备好⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的稍后再取，几次都取不到就跳过
                        k=(t['kind'],row[:2]);miss[k]=miss.get(k,0)+1
                        if miss[k]>4:s.last[t['kind']].add(row[:2])
                        break
            if news:quiet=time.time()
            elif not live or time.time()-quiet>60:break
            wait=min(8,max(1,seconds(root.get('minimumUpdatePeriod'),2) or 1))
            while wait>0 and not halt:time.sleep(min(0.3,wait));wait-=0.3
        s.seal()
        if not seen and not list(s.dir.glob('live-*.mkv')):raise Stop(4)
if __name__=='__main__':
    for n in(signal.SIGINT,signal.SIGTERM):signal.signal(n,ask)
    try:Live(json.loads(sys.stdin.readline())).run()
    except Stop as e:sys.exit(e.code)
    except (ValueError,KeyError,TypeError):sys.exit(6)
