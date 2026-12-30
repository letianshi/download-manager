# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""同一个网络里互传文件。兼容 LocalSend 协议 v2（https://github.com/localsend/protocol），另有一个给浏览器用的临时网页。
标准输入每行一条 JSON 指令，第一行是设置；标准输出每行一条 JSON 消息。收到的文件先放进 dir，由应用移到用户的文件夹。
对方要发文件时必须由用户同意。浏览器网页的地址带 128 位随机数，关掉就失效。"""
import hashlib,html,http.client,http.server,json,mimetypes,os,re,secrets,shutil,socket,ssl,struct,subprocess,sys,threading,time,urllib.parse as U
from pathlib import Path
GROUP,PORT='224.0.0.167',53317
say_lock=threading.Lock()
def say(**x):
    with say_lock:print(json.dumps(x,ensure_ascii=False),flush=True)
def clean(name):
    "去掉绝对路径、.. 和系统不接受的字符，保留文件夹"
    out=[re.sub(r'[\x00-\x1f\x7f:\u202a-\u202e\u2066-\u2069]','_',p).strip()[:200] for p in str(name).replace('\\','/').split('/')]
    return '/'.join('_'+p[1:] if p.startswith('.') else p for p in out if p not in('','.','..')) or 'file'
class Me:
    def __init__(s,cfg):
        s.cfg=cfg;s.home=Path(cfg['home']);s.box=Path(cfg['dir']);s.box.mkdir(parents=True,exist_ok=True)
        s.cert,s.key=s.home/'cert.pem',s.home/'key.pem'
        if not s.cert.exists() or not s.key.exists():
            old=os.umask(0o077)
            subprocess.run(['/usr/bin/openssl','req','-x509','-newkey','rsa:2048','-nodes','-sha256','-days','3650','-subj','/CN=LocalSend','-keyout',s.key,'-out',s.cert],check=True,stdin=subprocess.DEVNULL,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL);os.umask(old)
        s.print=hashlib.sha256(ssl.PEM_cert_to_DER_cert(s.cert.read_text())).hexdigest().upper()
        s.tls=ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER);s.tls.load_cert_chain(s.cert,s.key)
        s.lock=threading.Lock();s.session=None;s.answer=None;s.asked=threading.Event();s.sending=None;s.web=None
    def info(s,**more):return dict(alias=s.cfg['alias'],version='2.0',deviceModel='Mac',deviceType='desktop',fingerprint=s.print,port=s.port,protocol='https',download=False,**more)
me=None
def device(o,host):
    try:
        if o['fingerprint']==me.print:return False
        port=int(o.get('port') or PORT);proto='http' if o.get('protocol')=='http' else 'https'
        if not 0<port<65536:return False
        say(device=dict(id=str(o['fingerprint'])[:200],name=str(o.get('alias') or host)[:80],kind=str(o.get('deviceType') or ''),host=host,port=port,proto=proto));return True
    except (KeyError,TypeError,ValueError):return False
def roomy(n):return shutil.disk_usage(me.box).free>n+(200<<20)
class Base(http.server.BaseHTTPRequestHandler):
    protocol_version='HTTP/1.1';timeout=60
    def log_message(s,*a):pass
    def reply(s,code,body=b'',kind='application/json',**head):
        if not isinstance(body,bytes):body=json.dumps(body).encode()
        s.send_response(code);s.send_header('Content-Type',kind);s.send_header('Content-Length',str(len(body)));s.send_header('Cache-Control','no-store')
        for k,v in head.items():s.send_header(k.replace('_','-'),v)
        s.end_headers()
        if s.command!='HEAD':s.wfile.write(body)
    def drop(s):
        "不接受的请求：小的读完再答复，大的直接断开"
        s.close_connection=True
        if s.command=='POST' and 0<s.length()<=65536 and not getattr(s,'taken',False):s.rfile.read(s.length())
    def length(s):
        try:return int(s.headers.get('Content-Length') or -1)
        except ValueError:return -1
    def store(s,to,size,step):
        "把请求内容存成文件，返回 SHA-256；长度不对返回 None"
        s.taken=True;to.parent.mkdir(parents=True,exist_ok=True);h=hashlib.sha256();n=0;at=0
        chunked='chunked' in (s.headers.get('Transfer-Encoding') or '').lower();left=s.length()
        with open(to,'wb') as f:
            while True:
                if chunked:
                    k=int(s.rfile.readline(64).split(b';')[0].strip() or b'0',16)
                    if k==0:s.rfile.readline(8);break
                    if k>64<<20:return None
                    d=s.rfile.read(k);s.rfile.readline(8)
                else:
                    if left<=0:break
                    d=s.rfile.read(min(left,1<<18));left-=len(d)
                if not d:break
                n+=len(d)
                if size is not None and n>size:return None
                h.update(d);f.write(d)
                if time.monotonic()-at>0.3:at=time.monotonic();step(n)
        step(n);return h.hexdigest() if (size is None or n==size) and left<=0 else None
class Peer(Base):
    def setup(s):
        # 握手放在各⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠自的线程里，慢的连接不影响别人
        s.request.settimeout(20);s.taken=False
        if s.server.secure:s.request=me.tls.wrap_socket(s.request,server_side=True)
        super().setup()
    def handle(s):
        try:super().handle()
        except (OSError,ValueError):pass
    def json(s):
        n=s.length()
        if not 0<=n<=8<<20:return None
        try:return json.loads(s.rfile.read(n) or b'{}')
        except ValueError:return None
    def do_GET(s):
        if U.urlsplit(s.path).path in('/api/localsend/v2/info','/api/localsend/v1/info'):return s.reply(200,me.info())
        s.reply(404,{})
    def do_POST(s):
        s.taken=False;u=U.urlsplit(s.path);q=dict(U.parse_qsl(u.query));p=u.path.removeprefix('/api/localsend/v2');host=s.client_address[0]
        if p=='/register':
            o=s.json()
            if isinstance(o,dict):device(o,host)
            return s.reply(200,me.info())
        if p=='/prepare-upload':return s.prepare(host)
        if p=='/upload':return s.upload(q,host)
        if p=='/cancel':
            with me.lock:
                x=me.session
                if x and x['host']==host and q.get('sessionId')==x['id']:end(x,'cancelled')
            return s.reply(200,{})
        s.drop();s.reply(404,{})
    def prepare(s,host):
        o=s.json()
        try:
            files={str(k):dict(name=clean(v['fileName']),size=int(v['size']),sum=v.get('sha256')) for k,v in o['files'].items()};name=str(o['info'].get('alias') or host)[:80]
            if not files or len(files)>20000 or any(f['size']<0 for f in files.values()):raise ValueError
        except (KeyError,TypeError,ValueError,AttributeError):return s.reply(400,{'message':'Invalid body'})
        with me.lock:
            if me.session and time.time()-me.session['at']>120 and me.session['ready']:end(me.session,'stopped')
            if me.session:return s.reply(409,{'message':'Blocked by another session'})
            x=me.session=dict(id=secrets.token_hex(16),host=host,files=files,tokens={},done=set(),bytes={},at=time.time(),ready=False,busy=0);me.answer=None;me.asked.clear()
        total=sum(f['size'] for f in files.values())
        if not roomy(total):
            with me.lock:me.session=None
            say(note='full');return s.reply(500,{'message':'Not enough space'})
        say(ask=dict(id=x['id'],name=name,host=host,count=len(files),bytes=total,files=[f['name'] for f in list(files.values())[:8]]))
        s.request.settimeout(130);yes=me.asked.wait(120) and me.answer==(x['id'],True)
        with me.lock:
            if not yes or me.session is not x:
                if me.session is x:me.session=None
                say(closed=x['id']);return s.reply(403,{'message':'Rejected'})
            x['tokens']={k:secrets.token_hex(16) for k in files};x['ready']=True;x['at']=time.time()
        s.reply(200,dict(sessionId=x['id'],files=x['tokens']))
    def upload(s,q,host):
        k=q.get('fileId')
        with me.lock:
            x=me.session;ok=x and x['ready'] and x['id']==q.get('sessionId') and x['host']==host and k in x['tokens'] and secrets.compare_digest(x['tokens'][k],q.get('token','')) and k not in x['done']
            if ok:x['busy']+=1
        if not ok:s.drop();return s.reply(403,{'message':'Invalid token or IP address'})
        f=x['files'][k];to=me.box/x['id']/f['name'];n=1
        while to.exists():to=(me.box/x['id']/f['name']).with_name(f'{n}-'+Path(f['name']).name);n+=1
        def step(n):
            x['bytes'][k]=n;x['at']=time.time()
            if me.session is not x:raise OSError
            say(got=dict(id=x['id'],bytes=sum(x['bytes'].values()),total=sum(v['size'] for v in x['files'].values())))
        good=None
        try:good=s.store(to,f['size'],step)
        finally:
            with me.lock:
                x['busy']-=1;bad=good is None or f['sum'] and str(f['sum']).lower()!=good
                if bad:to.unlink(missing_ok=True)
                elif me.session is x:
                    x['done'].add(k)
                    if len(x['done'])==len(x['files']):end(x,'done')
        if good is None:s.drop();return s.reply(500,{'message':'Incomplete'})
        s.reply(422 if bad else 200,{'message':'Checksum mismatch'} if bad else b'')
def end(x,how):
    "调用时已持有锁"
    if me.session is x:me.session=None
    d=me.box/x['id']
    if how=='done' or x['done']:say(received=dict(id=x['id'],path=str(d),count=len(x['done']),all=how=='done'))
    else:shutil.rmtree(d,ignore_errors=True);say(closed=x['id'])
# 浏览器网页
PAGE='''<!doctype html><html dir="{dir}"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="color-scheme" content="light dark"><title>{title}</title>
<style>body{{font:17px -apple-system,system-ui,sans-serif;max-width:560px;margin:0 auto;padding:24px 18px}}h1{{font-size:22px}}h2{{font-size:17px;margin:28px 0 8px}}a.f{{display:flex;justify-content:space-between;gap:12px;padding:13px 14px;margin:8px 0;border-radius:10px;background:#8882;color:inherit;text-decoration:none;overflow-wrap:anywhere}}small{{opacity:.65;white-space:nowrap}}label{{display:block;text-align:center;padding:15px;border-radius:10px;background:#0a66d8;color:#fff}}input{{position:absolute;opacity:0;width:1px;height:1px}}label:focus-within{{outline:3px solid #7ab8ff}}progress{{width:100%}}</style>
<h1>{title}</h1>{files}<h2>{up}</h2><label>{pick}<input type="file" multiple id="i"></label><div id="o" role="status"></div>
<script>i.onchange=async()=>{{for(const f of [...i.files]){{const p=document.createElement('p'),b=document.createElement('progress');p.textContent=f.name+' ';p.append(b);o.append(p)
const ok=await new Promise(r=>{{const x=new XMLHttpRequest;x.open('POST','u?name='+encodeURIComponent(f.name));x.upload.onprogress=e=>{{b.max=e.total;b.value=e.loaded}};x.onload=()=>r(x.status==200);x.onerror=()=>r(false);x.send(f)}})
b.remove();p.textContent=(ok?'✓ ':'✗ ')+f.name}}i.value=''}}</script></html>'''
class Web(Base):
    def route(s):
        u=U.urlsplit(s.path);p=u.path.split('/');w=me.web
        if not w or len(p)<3 or not secrets.compare_digest(p[1].encode(),w['key'].encode()):s.drop();s.reply(404,b'','text/plain');return None
        return '/'.join(p[2:]),dict(U.parse_qsl(u.query)),w
    def do_GET(s):
        r=s.route()
        if not r:return
        p,_,w=r;t=w['words'];e=html.escape
        if p=='':
            rows=''.join(f'<a class="f" href="f/{i}" download="{e(f["name"].rsplit("/",1)[-1])}"><span>{e(f["name"])}</span><small>{size(f["size"])}</small></a>' for i,f in enumerate(w['files']))
            body=PAGE.format(dir='rtl' if w.get('rtl') else 'ltr',title=e(t[0]),files=f'<h2>{e(t[1])}</h2>'+rows if rows else '',up=e(t[2]),pick=e(t[3]))
            return s.reply(200,body.encode(),'text/html; charset=utf-8',Content_Security_Policy="default-src 'none';style-src 'unsafe-inline';script-src 'unsafe-inline';connect-src 'self'",Referrer_Policy='no-referrer',X_Content_Type_Options='nosniff')
        m=re.fullmatch(r'f/(\d{1,6})',p)
        if not m or int(m[1])>=len(w['files']):return s.reply(404,b'','text/plain')
        f=w['files'][int(m[1])]
        try:h=open(f['path'],'rb')
        except OSError:return s.reply(404,b'','text/plain')
        with h:
            n=os.fstat(h.fileno()).st_size;a,b,code=0,n,200
            m=re.fullmatch(r'bytes=(\d+)-(\d*)',s.headers.get('Range') or '')
            if m and int(m[1])<n:a,b,code=int(m[1]),min(n,int(m[2])+1) if m[2] else n,206
            name=U.quote(f['name'].rsplit('/',1)[-1]);s.send_response(code);s.send_header('Content-Type',mimetypes.guess_type(f['name'])[0] or 'application/octet-stream');s.send_header('Content-Length',str(max(0,b-a)));s.send_header('Accept-Ranges','bytes');s.send_header('Content-Disposition',"attachment; filename*=UTF-8''"+name);s.send_header('X-Content-Type-Options','nosniff')
            if code==206:s.send_header('Content-Range',f'bytes {a}-{b-1}/{n}')
            s.end_headers();h.seek(a)
            while a<b and s.command!='HEAD' and me.web is w:
                d=h.read(min(1<<18,b-a))
                if not d:break
                s.wfile.write(d);a+=len(d)
    do_HEAD=do_GET
    def do_POST(s):
        s.taken=False;r=s.route()
        if not r:return
        p,q,w=r;n=s.length()
        if p!='u' or n<0 or not roomy(n):s.drop();return s.reply(400,b'','text/plain')
        i=secrets.token_hex(16);d=me.box/i;to=d/clean(q.get('name') or 'file').rsplit('/',1)[-1]
        def step(k):
            if me.web is not w:raise OSError
            say(got=dict(id=i,bytes=k,total=n))
        ok=None
        try:ok=s.store(to,n,step)
        finally:
            if ok is None:shutil.rmtree(d,ignore_errors=True);say(closed=i)
        if ok is None:s.drop();return s.reply(400,b'','text/plain')
        say(received=dict(id=i,path=str(d),count=1,all=True));s.reply(200,b'')
    def handle(s):
        try:super().handle()
        except (OSError,ValueError):pass
def size(n):
    for u in('B','KB','MB','GB'):
        if n<1000 or u=='GB':return f'{n:.0f} {u}' if u in('B','KB') else f'{n:.1f} {u}'
        n/=1000
class Server(http.server.ThreadingHTTPServer):
    daemon_threads=True;allow_reuse_address=True;secure=False
    def handle_error(s,*a):pass
def serve(kind,ports,secure=False,host=''):
    for p in ports:
        try:v=Server((host,p),kind);break
        except OSError:continue
    v.secure=secure;threading.Thread(target=v.serve_forever,daemon=True).start();return v
# 发送
def connect(host,port,proto,want=None,limit=20):
    if proto=='http':return http.client.HTTPConnection(host,port,timeout=limit)
    c=ssl.SSLContext(ssl.PROTOCOL_TLS_CLIENT);c.check_hostname=False;c.verify_mode=ssl.CERT_NONE
    x=http.client.HTTPSConnection(host,port,timeout=limit,context=c);x.connect()
    # 证书是设备⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠自己签的，用它公布的指纹来核对
    if want and hashlib.sha256(x.sock.getpeercert(True)).hexdigest()!=want.lower().replace(':',''):x.close();raise ssl.SSLError('fingerprint')
    return x
def post(x,path,o):
    b=json.dumps(o).encode();x.request('POST',path,b,{'Content-Type':'application/json','Content-Length':str(len(b))});r=x.getresponse();return r.status,r.read(8<<20)
def send(o):
    job=dict(id=o['id'],stop=False);me.sending=job;to=(o['host'],o['port'],o['proto'],o['id'] if o['proto']=='https' else None);sid=None
    def close(how):
        if me.sending is job:me.sending=None
        if sid and how!='done':
            try:x=connect(*to,5);x.request('POST','/api/localsend/v2/cancel?sessionId='+sid,b'',{'Content-Length':'0'});x.getresponse().read();x.close()
            except (OSError,http.client.HTTPException):pass
        say(sent=dict(id=o['id'],how=how))
    try:
        files={}
        for i,f in enumerate(o['files']):files[str(i)]=dict(id=str(i),fileName=f['name'],size=os.path.getsize(f['path']),fileType=mimetypes.guess_type(f['name'])[0] or 'application/octet-stream')
        total=sum(f['size'] for f in files.values());info=me.info();info.pop('download')
        x=connect(*to,130);code,b=post(x,'/api/localsend/v2/prepare-upload'+('?pin='+U.quote(o['pin']) if o.get('pin') else ''),dict(info=info,files=files));x.close()
        if job['stop']:return close('cancelled')
        if code==204:return close('done')
        if code!=200:return close({401:'pin',403:'refused',409:'busy',429:'busy'}.get(code,'failed'))
        a=json.loads(b);sid=str(a['sessionId']);n=0;at=0
        for k,token in a['files'].items():
            if k not in files:continue
            x=connect(*to,60);p='/api/localsend/v2/upload?'+U.urlencode(dict(sessionId=sid,fileId=k,token=token));x.putrequest('POST',p);x.putheader('Content-Type',files[k]['fileType']);x.putheader('Content-Length',str(files[k]['size']));x.endheaders()
            left=files[k]['size']
            with open(o['files'][int(k)]['path'],'rb') as f:
                while left>0:
                    if job['stop']:x.close();return close('cancelled')
                    d=f.read(min(left,1<<18))
                    if not d:x.close();return close('failed')
                    x.send(d);left-=len(d);n+=len(d)
                    if time.monotonic()-at>0.3:at=time.monotonic();say(sending=dict(id=o['id'],bytes=n,total=total))
            r=x.getresponse();r.read(65536);x.close()
            if r.status!=200:return close('failed')
        close('done')
    except (OSError,http.client.HTTPException,ValueError,KeyError,TypeError):close('cancelled' if job['stop'] else 'failed')
# 互相发现
class Radio:
    def __init__(s):
        s.s=socket.socket(socket.AF_INET,socket.SOCK_DGRAM,socket.IPPROTO_UDP)
        s.s.setsockopt(socket.SOL_SOCKET,socket.SO_REUSEADDR,1);s.s.setsockopt(socket.SOL_SOCKET,socket.SO_REUSEPORT,1);s.s.bind(('',PORT));s.on=set()
        s.s.setsockopt(socket.IPPROTO_IP,socket.IP_MULTICAST_TTL,1);s.s.setsockopt(socket.IPPROTO_IP,socket.IP_MULTICAST_LOOP,1);s.join();s.lock=threading.Lock()
    def join(s):
        "用 MCAST_JOIN_GROUP（80）加入每个有线和无线接口，换网络后再补"
        for i,n in socket.if_nameindex():
            if i in s.on or not n.startswith(('en','bridge','lo')):continue
            try:s.s.setsockopt(socket.IPPROTO_IP,80,struct.pack('=IBBH4s120x',i,16,socket.AF_INET,0,socket.inet_aton(GROUP)));s.on.add(i)
            except OSError:pass
    def shout(s,first=True):
        b=json.dumps(me.info(announce=first,announcement=first)).encode()
        with s.lock:
            for i in list(s.on):
                try:s.s.setsockopt(socket.IPPROTO_IP,socket.IP_MULTICAST_IF,struct.pack('=4s4si',b'\0'*4,b'\0'*4,i));s.s.sendto(b,(GROUP,PORT))
                except OSError:pass
    def listen(s):
        while True:
            try:b,(host,_)=s.s.recvfrom(65535);o=json.loads(b)
            except (OSError,ValueError):continue
            if not isinstance(o,dict) or not device(o,host) or not (o.get('announce') or o.get('announcement')):continue
            threading.Thread(target=s.answer,args=(o,host),daemon=True).start()
    def answer(s,o,host):
        try:
            info=me.info();x=connect(host,int(o.get('port') or PORT),'http' if o.get('protocol')=='http' else 'https',None,5);post(x,'/api/localsend/v2/register',info);x.close()
        except (OSError,http.client.HTTPException,ValueError,TypeError):s.shout(False)
    def run(s):
        threading.Thread(target=s.listen,daemon=True).start()
        for gap in(0.4,1,2):s.shout();time.sleep(gap)
        while True:s.join();s.shout();time.sleep(8)
def main():
    global me,PORT
    cfg=json.loads(sys.stdin.readline());PORT=cfg.get('port') or PORT;me=Me(cfg)
    v=serve(Peer,[PORT,*range(53320,53330),0],True);me.port=v.server_port;web=None
    try:threading.Thread(target=Radio().run,daemon=True).start()
    except OSError:say(note='silent')
    say(ready=me.port)
    for line in sys.stdin:
        try:o=json.loads(line)
        except ValueError:continue
        c=o.get('cmd')
        if c=='send' and not me.sending:threading.Thread(target=send,args=(o,),daemon=True).start()
        elif c=='stop':
            if me.sending:me.sending['stop']=True
            with me.lock:
                if me.session and me.session['ready']:end(me.session,'cancelled')
        elif c=='answer':me.answer=(o['id'],bool(o['yes']));me.asked.set()
        elif c=='web':
            if web:me.web=None;web.shutdown();web.server_close();web=None
            if o.get('on'):
                me.web=dict(key=secrets.token_urlsafe(16),files=[dict(f,size=os.path.getsize(f['path'])) for f in o['files'] if os.path.isfile(f['path'])],words=o['words'],rtl=o.get('rtl'))
                web=serve(Web,[53318,*range(53330,53340),0]);say(web=f'{web.server_port}/{me.web["key"]}/')
            else:say(web='')
if __name__=='__main__':main()
