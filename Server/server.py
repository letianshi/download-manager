#!/usr/bin/env python3
# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""Download Manager server: downloads files and videos on a NAS or any always-on computer, controlled from the Mac app or a phone.
Needs Python 3.10 or later. Videos also need ffmpeg and yt-dlp. Settings are environment variables:
  DMS_DIR    where finished files go   (default: ./downloads)
  DMS_DATA   key and download list     (default: ./data)
  DMS_PORT   port                      (default: 47822)
  DMS_LIMIT  downloads at the same time (default: 3)
Every request must be signed with the key, and a signature works only once. The traffic itself is not encrypted:
use it on your home network or through a VPN, and don't open the port to the internet."""
import hashlib,hmac,html,json,math,os,re,secrets,shutil,signal,subprocess,sys,threading,time,urllib.error,urllib.parse,urllib.request,uuid
from http.server import BaseHTTPRequestHandler,ThreadingHTTPServer
from pathlib import Path
HERE=Path(__file__).resolve().parent;ROOT=HERE.parent if (HERE.parent/'Source/transfer.py').exists() else HERE
TRANSFER=ROOT/'Source/transfer.py';PAGE=ROOT/'Remote/remote.html';LOCALE=ROOT/'Locale'
DIR=Path(os.environ.get('DMS_DIR') or 'downloads').resolve();DATA=Path(os.environ.get('DMS_DATA') or 'data').resolve()
PORT=int(os.environ.get('DMS_PORT') or 47822);LIMIT=max(1,min(8,int(os.environ.get('DMS_LIMIT') or 3)));WORK=DIR/'.flux-partial'
AGENT='DownloadManager/0.30'
lock=threading.RLock();items=[];running={};closing=threading.Event();seen={}
class Bad(Exception):
    """不重试的错误，文字会显示给用户"""
def store(path,data,mode=0o600):
    tmp=path.with_name(path.name+'.new');tmp.unlink(missing_ok=True);fd=os.open(tmp,os.O_WRONLY|os.O_CREAT|os.O_EXCL,mode)
    with os.fdopen(fd,'w') as f:f.write(data);f.flush();os.fsync(f.fileno())
    tmp.replace(path)
def save():
    with lock:store(DATA/'items.json',json.dumps([{k:v for k,v in x.items() if k!='speed'} for x in items],ensure_ascii=False))
def key():
    f=DATA/'key'
    if not f.exists():store(f,secrets.token_urlsafe(32))
    return f.read_text().strip()
def clean(s,most=200):
    """文件名里不能有路径和控制字符，也不能以点开头"""
    s=re.sub(r'[\x00-\x1f\x7f/\\:*?"<>|\u202a-\u202e\u2066-\u2069]','_',s).strip().lstrip('.').strip() or 'download'
    base,ext=os.path.splitext(s);ext=ext if len(ext.encode())<20 else '';base=base if ext else s
    while len((base+ext).encode())>most:base=base[:-1]
    return base+ext
def free(name):
    p=DIR/name;k=1
    while p.exists():p=DIR/f'{k}-{name}';k+=1
    return p
def good(u):
    if not isinstance(u,str) or len(u)>16000 or re.search(r'[\s\x00-\x1f]',u):return False
    try:x=urllib.parse.urlsplit(u);return x.scheme.lower() in('http','https') and bool(x.hostname) and not x.username and not x.password and (x.port is None or x.port>0)
    except ValueError:return False
class Job:
    """一个正在进行的下载"""
    def __init__(self,x):self.x=x;self.dir=WORK/x['id'];self.stop=threading.Event();self.p=None
    def cancel(self):
        self.stop.set()
        with lock:p=self.p
        if p and p.poll() is None:
            try:os.killpg(p.pid,signal.SIGTERM)
            except (OSError,ProcessLookupError):pass
    def spawn(self,a,**k):
        with lock:
            if self.stop.is_set():raise InterruptedError
            self.p=subprocess.Popen(a,cwd=self.dir,start_new_session=True,**k);return self.p
    def tell(self,done,total,speed):
        with lock:self.x.update(done=int(done),total=int(total or 0),speed=int(speed))
    def run(self):
        self.dir.mkdir(parents=True,exist_ok=True);f=self.video() if self.x['video'] else self.file()
        if self.stop.is_set():raise InterruptedError
        with lock:
            to=free(self.x['name']);shutil.move(f,to);n=to.stat().st_size
            self.x.update(name=to.name,path=str(to),done=n,total=n,speed=0,finished=True,state='已完成')
        shutil.rmtree(self.dir,ignore_errors=True)
    def ask(self,ranged=True):
        h={'User-Agent':AGENT,'Accept-Encoding':'identity'}
        if ranged:h['Range']='bytes=0-0'
        try:return urllib.request.build_opener(Web).open(urllib.request.Request(self.x['url'],headers=h),timeout=30)
        except urllib.error.HTTPError as e:
            if ranged and e.code==416:return self.ask(False)
            if e.code in(401,403):raise Bad('需要登录或无权访问') from None
            if e.code in(404,410):raise Bad('文件不存在') from None
            if e.code<400:raise Bad('无法下载这个网址') from None
            raise OSError(str(e.code)) from None
    def file(self):
        with self.ask() as r:
            m=re.fullmatch(r'bytes 0-0/(\d+)',r.headers.get('Content-Range') or '') if r.status==206 else None
            total=int(m[1]) if m else 0;e=r.headers.get('ETag') or '';tag,kind=(e,'ETag') if e.startswith('"') else (r.headers.get('Last-Modified') or '','Last-Modified')
            if not self.x.get('named'):
                with lock:self.x['name']=self.named(r);self.x['named']=True
        if total>0 and tag:
            job=dict(url=self.x['url'],size=total,count=8 if total>=4<<20 else 1,tag=tag,validator=kind,timeout=30,retries=5,follow=True,ua=AGENT)
            p=self.spawn([sys.executable,'-I','-B',str(TRANSFER)],stdin=subprocess.PIPE,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL);p.stdin.write(json.dumps(job).encode());p.stdin.close()
            last,at=None,time.monotonic();speed=0
            while p.poll() is None:
                time.sleep(.5)
                try:n=json.loads((self.dir/'ranges.json').read_text()).get('live',0)
                except (OSError,ValueError):continue
                now=time.monotonic()
                if last is not None:speed=.6*speed+.4*max(0,n-last)/max(.1,now-at)
                last,at=n,now;self.tell(n,total,speed)
            if self.stop.is_set():raise InterruptedError
            if p.returncode==11:raise Bad('需要登录或无权访问')
            if p.returncode==13:raise Bad('磁盘空间不足')
            if p.returncode:raise OSError('transfer')
            return self.dir/'payload'
        out=self.dir/'plain';n=0;began=time.monotonic()
        with self.ask(False) as r,open(out,'wb') as f:
            want=int(r.headers.get('Content-Length') or 0)
            while b:=r.read(1<<18):
                if self.stop.is_set():raise InterruptedError
                f.write(b);n+=len(b);self.tell(n,want,n/max(.1,time.monotonic()-began))
        if want and n!=want:raise OSError('short')
        return out
    def named(self,r):
        d=r.headers.get('Content-Disposition') or '';m=re.search(r"filename\*=\s*(?:UTF-8|utf-8)''([^;\s]+)",d)
        if m:return clean(urllib.parse.unquote(m[1]))
        m=re.search(r'filename="?([^";]+)"?',d)
        if m:
            try:return clean(m[1].encode('latin-1').decode())
            except UnicodeError:return clean(m[1])
        return clean(urllib.parse.unquote(urllib.parse.urlsplit(r.url).path.rsplit('/',1)[-1]))
    def video(self):
        p=self.spawn([sys.executable,'-m','yt_dlp','--ignore-config','--no-plugin-dirs','--no-cache-dir','--no-playlist','--newline','--progress','--no-warnings','--no-simulate','--print','before_dl:FLUXNAME %(title)s','--progress-template','download:FLUX %(progress.downloaded_bytes)s %(progress.total_bytes)s %(progress.total_bytes_estimate)s %(progress.speed)s','--concurrent-fragments','4','--merge-output-format','mp4','--remux-video','mp4','-o','media.%(ext)s','--',self.x['url']],stdin=subprocess.DEVNULL,stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True,errors='replace')
        log=[];t=threading.Thread(target=lambda:log.extend(p.stderr.read(200000).splitlines()[-20:]),daemon=True);t.start();past=now=whole=0
        for l in p.stdout:
            if l.startswith('FLUXNAME '):
                with lock:self.x.update(name=clean(l[9:].strip()+'.mp4'),named=True)
            elif l.startswith('FLUX '):
                a=[float(v) if re.fullmatch(r'[\d.]+',v) else 0 for v in l.split()[1:]]
                if len(a)==4:
                    # 画面和声音⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠分两个文件，换文件时把前一个的大小加上
                    if a[0]<now:past+=now
                    now=a[0];whole=max(a[1] or a[2],now);self.tell(past+now,past+whole,a[3])
        p.wait();t.join(5);err='\n'.join(log)
        if self.stop.is_set():raise InterruptedError
        if p.returncode:
            if 'No module named' in err:raise Bad('服务器缺少 FFmpeg 或 yt-dlp')
            if re.search('ffmpeg.*not (found|installed)|ffprobe',err):raise Bad('服务器缺少 FFmpeg 或 yt-dlp')
            if re.search('HTTP Error (5..|429)|timed out|Connection|Temporary failure',err):raise OSError('network')
            raise Bad('无法下载这个网址')
        f=[x for x in self.dir.glob('media.*') if x.suffix not in('.part','.ytdl')]
        if not f:raise Bad('无法下载这个网址')
        return max(f,key=lambda x:x.stat().st_size)
class Web(urllib.request.HTTPRedirectHandler):
    """跳转后仍须是网址，不从 https 降到 http"""
    def redirect_request(self,req,fp,code,msg,headers,to):
        if not good(urllib.parse.quote(to,safe="%/:=&?~#+!$,;'@()*[]")) or req.full_url.startswith('https:') and not to.startswith('https:'):raise urllib.error.HTTPError(to,403,'redirect',headers,fp)
        return super().redirect_request(req,fp,code,msg,headers,to)
def work(j):
    x=j.x
    try:j.run()
    except InterruptedError:pass
    except Bad as e:x.update(state='下载失败 · '+str(e))
    except OSError as e:
        if e.errno==28:x.update(state='下载失败 · 磁盘空间不足')
        elif not j.stop.is_set():
            n=x['tries']=x.get('tries',0)+1
            if n>8:x.update(state='下载失败')
            else:x.update(state='网络中断，恢复后自动继续',next=time.time()+min(600,10*2**n))
    except Exception as e:x.update(state='下载失败');print('error',type(e).__name__,file=sys.stderr,flush=True)
    finally:
        with lock:
            running.pop(x['id'],None);x['speed']=0
            if x.get('gone'):shutil.rmtree(j.dir,ignore_errors=True)
            elif j.stop.is_set() and not x['finished']:x['state']='等待中' if closing.is_set() else '已暂停'
        if x['finished']:x.pop('tries',None)
        save()
def pump():
    while not closing.wait(.5):
        with lock:
            for x in items:
                if len(running)>=LIMIT:break
                if x['id'] in running or x['finished'] or not (x['state']=='等待中' or x['state'].startswith('网络中断') and x.get('next',0)<=time.time()):continue
                x['state']='下载中';j=running[x['id']]=Job(x);threading.Thread(target=work,args=(j,),daemon=True).start()
def add(urls,video):
    out=[]
    with lock:
        for u in urls[:100]:
            if not good(u):continue
            old=next((x for x in items if x['url']==u and x['video']==video and not x['finished']),None)
            if old:out.append(old['id']);continue
            path=urllib.parse.unquote(urllib.parse.urlsplit(u).path);x=dict(id=str(uuid.uuid4()).upper(),url=u,video=video or path.lower().endswith(('.m3u8','.mpd')),name=clean(path.rsplit('/',1)[-1] or urllib.parse.urlsplit(u).hostname),state='等待中',done=0,total=0,speed=0,finished=False,added=int(time.time()))
            items.insert(0,x);out.append(x['id'])
        # 只留最近的⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ 1000 条记录
        while len(items)>1000 and items[-1]['finished']:items.pop()
        save()
    return out
def pick(i):
    if i=='all':return [x for x in items if not x['finished']]
    return [x for x in items if x['id']==str(i).upper()]
def act(what,o):
    with lock:
        if what=='GET /api/list':
            return 200,dict(items=[dict(id=x['id'],name=x['name'],state=x['state'],done=x['done'],total=x['total'],speed=x['speed'],active=x['id'] in running,waiting=x['state']=='等待中' or x['state'].startswith('网络中断'),finished=x['finished']) for x in items[:200]],free=shutil.disk_usage(DIR).free)
        if what=='POST /api/add':
            u=o.get('urls');return 200,dict(added=add(u,o.get('video') is True) if isinstance(u,list) else [])
        l=pick(o.get('id'))
        if what=='POST /api/pause':
            for x in l:
                if x['id'] in running:running[x['id']].cancel()
                elif not x['finished']:x['state']='已暂停'
        elif what=='POST /api/resume':
            for x in l:
                if x['id'] not in running and not x['finished']:x.update(state='等待中',tries=0)
        elif what=='POST /api/remove':
            # 只删除记录⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠和没下完的部分，已经下好的文件不动
            if o.get('id')=='all':return 400,{}
            for x in l:
                items.remove(x)
                if x['id'] in running:x['gone']=True;running[x['id']].cancel()
                else:shutil.rmtree(WORK/x['id'],ignore_errors=True)
        else:return 404,{}
        save();return 200,dict(count=len(l))
def signed(head,method,path,body):
    a=(head or '').split('.');now=time.time()
    if len(a)!=3 or not re.fullmatch(r'\d{1,12}',a[0]) or not re.fullmatch(r'[\w-]{16,64}',a[1]) or abs(now-int(a[0]))>=300:return False
    if not hmac.compare_digest(hmac.new(KEY.encode(),'\n'.join([method,path,a[0],a[1],'']).encode()+body,hashlib.sha256).hexdigest(),a[2].lower()):return False
    with lock:
        for k in [k for k,t in seen.items() if now-t>700]:del seen[k]
        if a[1] in seen:return False
        seen[a[1]]=now;return True
def words(accept):
    """按浏览器的语言选译文；没有就用英语。简体中文就是原文"""
    have={p.stem.lower():p for p in LOCALE.glob('*.tsv')};want=[t.split(';')[0].strip().lower() for t in (accept or '').split(',')][:20]
    for w in want:
        if w.startswith('zh'):
            if re.search('hant|tw|hk|mo',w) and 'zh-hant' in have:return 'zh-hant',read(have['zh-hant'])
            return 'zh',{}
        for c in(w,w.split('-')[0]):
            if c in have:return c,read(have[c])
    return 'en',read(have['en']) if 'en' in have else {}
cache={}
def read(p):
    if p not in cache:cache[p]=dict(l.split('\t') for l in p.read_text().splitlines() if l.count('\t')==1)
    return cache[p]
def page(accept):
    lang,t=words(accept);s=PAGE.read_text()
    for k,v in dict(add='添加',pause='暂停',resume='继续',all='全部停止',video='视频',link='每行一个 HTTP、HTTPS 或 FTP 链接',expired='密钥不对，或两台设备的时间相差太多',offline='连接失败，请稍后再试').items():s=s.replace('{{%s}}'%k,html.escape(t.get(v,v)))
    return s.replace('{{dir}}','rtl' if lang in('ar','fa','he','ur') else 'ltr').encode()
class Handler(BaseHTTPRequestHandler):
    server_version='Download Manager';sys_version='';timeout=20
    def log_message(self,*a):pass
    def reply(self,code,b,kind='application/json'):
        self.send_response(code)
        for k,v in(('Content-Type',kind+'; charset=utf-8'),('Content-Length',str(len(b))),('X-Time',str(int(time.time()))),('Cache-Control','no-store'),('X-Content-Type-Options','nosniff'),('X-Frame-Options','DENY'),('Referrer-Policy','no-referrer')):self.send_header(k,v)
        self.end_headers();self.wfile.write(b)
    def handle_one_request(self):
        try:super().handle_one_request()
        except (ConnectionError,TimeoutError):self.close_connection=True
    def do_GET(self):
        if self.command=='GET' and self.path=='/':return self.reply(200,page(self.headers.get('Accept-Language')),'text/html')
        try:n=int(self.headers.get('Content-Length') or 0)
        except ValueError:n=-1
        if not 0<=n<=2<<20 or self.headers.get('Transfer-Encoding'):return self.reply(400,b'{}')
        body=self.rfile.read(n)
        if not signed(self.headers.get('X-Flux'),self.command,self.path,body):return self.reply(401,b'{}')
        try:o=json.loads(body) if body else {}
        except ValueError:o={}
        code,out=act(self.command+' '+self.path,o if isinstance(o,dict) else {})
        # 手机网页直⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠接显示状态，按浏览器的语言翻译；Mac 自己翻译
        if 'items' in out and self.headers.get('Accept-Language') and self.headers.get('X-Raw')!='1':
            t=words(self.headers['Accept-Language'])[1]
            for x in out['items']:x['state']=' · '.join(t.get(p,p) for p in x['state'].split(' · '))
        self.reply(code,json.dumps(out,ensure_ascii=False).encode())
    do_POST=do_GET
def load():
    global items
    try:old=json.loads((DATA/'items.json').read_text())
    except (OSError,ValueError):old=[]
    for x in old:
        x['speed']=0
        if x['state']=='下载中':x['state']='等待中'
    items=old
def main():
    global KEY
    os.umask(0o022)
    for d in(DIR,DATA,WORK):d.mkdir(parents=True,exist_ok=True)
    KEY=key();load();server=ThreadingHTTPServer(('',PORT),Handler);server.daemon_threads=True
    def quit(*_):closing.set();threading.Thread(target=server.shutdown,daemon=True).start()
    signal.signal(signal.SIGTERM,quit);signal.signal(signal.SIGINT,quit)
    threading.Thread(target=pump,daemon=True).start()
    print(f'Download Manager server is ready. Open this address on your phone, or paste it into the Mac app (replace NAS-ADDRESS):\n  http://NAS-ADDRESS:{server.server_port}/#{KEY}',flush=True)
    server.serve_forever()
    with lock:l=list(running.values())
    for j in l:j.cancel()
    for _ in range(80):
        if not running:break
        time.sleep(.1)
    save()
if __name__=='__main__':main()
